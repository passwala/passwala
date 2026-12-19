// Direct PostgreSQL access with the same calls the backends already use
// (db.from('table').select().eq()..., db.rpc('fn', {...})).
//
// Why: the backends were written against supabase-js (PostgREST). This module
// answers the same calls straight from a PostgreSQL connection pool
// (DATABASE_URL), so the database can live anywhere (own server, Render,
// Neon...) and no route code has to change. Only the part of the API that the
// backends really use is implemented; anything else fails loudly.
//
// Results look like PostgREST: { data, error, count }, JSON numbers, ISO
// timestamps, embedded relations ("alias:table(cols)", "!inner").
import pg from 'pg';

const { Pool } = pg;

// ---------------------------------------------------------------- helpers
const qi = (name) => {
  if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(name)) throw new PgDbError(`bad identifier: ${name}`, 'PGRST100');
  return `"${name}"`;
};

class PgDbError extends Error {
  constructor(message, code, details = null, hint = null) {
    super(message);
    this.code = code;
    this.details = details;
    this.hint = hint;
  }
}

const toErr = (e) => ({
  message: e.message || String(e),
  code: e.code || 'PGRST000',
  details: e.detail || e.details || null,
  hint: e.hint || null,
});

// ------------------------------------------------------------- catalog
class Catalog {
  constructor(pool) {
    this.pool = pool;
    this.loaded = null;
  }

  async load(force = false) {
    if (this.loaded && !force) return this.loaded;
    const [fks, cols, pks, fns] = await Promise.all([
      this.pool.query(`
        select c.conname as name, t.relname as src, sa.attname as src_col,
               rt.relname as dst, da.attname as dst_col
          from pg_constraint c
          join pg_class t on t.oid = c.conrelid
          join pg_namespace n on n.oid = t.relnamespace and n.nspname = 'public'
          join pg_class rt on rt.oid = c.confrelid
          join pg_attribute sa on sa.attrelid = c.conrelid and sa.attnum = c.conkey[1]
          join pg_attribute da on da.attrelid = c.confrelid and da.attnum = c.confkey[1]
         where c.contype = 'f' and array_length(c.conkey, 1) = 1`),
      this.pool.query(`
        select table_name, column_name, udt_name
          from information_schema.columns where table_schema = 'public'`),
      this.pool.query(`
        select t.relname as table_name, a.attname as column_name
          from pg_index i
          join pg_class t on t.oid = i.indrelid
          join pg_namespace n on n.oid = t.relnamespace and n.nspname = 'public'
          join pg_attribute a on a.attrelid = i.indrelid and a.attnum = any(i.indkey)
         where i.indisprimary`),
      this.pool.query(`
        select p.proname as name, p.proretset as retset
          from pg_proc p join pg_namespace n on n.oid = p.pronamespace
         where n.nspname = 'public'`),
    ]);
    const colTypes = new Map();
    for (const r of cols.rows) colTypes.set(`${r.table_name}.${r.column_name}`, r.udt_name);
    const pkMap = new Map();
    for (const r of pks.rows) pkMap.set(r.table_name, [...(pkMap.get(r.table_name) || []), r.column_name]);
    const retset = new Map(fns.rows.map((r) => [r.name, r.retset]));
    this.loaded = { fks: fks.rows, colTypes, pkMap, retset, tables: new Set(cols.rows.map((r) => r.table_name)) };
    return this.loaded;
  }
}

/** The foreign key that links `base` to `target`; says which side holds it. */
function relation(cat, base, target, hint) {
  const toOne = cat.fks.filter(
    (f) => f.src === base && f.dst === target && (!hint || f.src_col === hint || f.name === hint),
  );
  if (toOne.length) return { many: false, fk: toOne[0] };
  const toMany = cat.fks.filter(
    (f) => f.src === target && f.dst === base && (!hint || f.src_col === hint || f.name === hint),
  );
  if (toMany.length) return { many: true, fk: toMany[0] };
  throw new PgDbError(`Could not find a relationship between '${base}' and '${target}'`, 'PGRST200');
}

// ----------------------------------------------------- select-string parser
function splitTop(str, sep = ',') {
  const out = [];
  let depth = 0;
  let cur = '';
  let quote = false;
  for (const ch of str) {
    if (ch === '"') quote = !quote;
    if (!quote) {
      if (ch === '(') depth++;
      if (ch === ')') depth--;
      if (ch === sep && depth === 0) {
        out.push(cur);
        cur = '';
        continue;
      }
    }
    cur += ch;
  }
  if (cur.trim()) out.push(cur);
  return out.map((s) => s.trim()).filter(Boolean);
}

/** "id, name, shop:app_shops!inner(*, cat:app_categories(id))" -> tree */
export function parseSelect(str = '*') {
  const node = { star: false, cols: [], embeds: [] };
  for (const part of splitTop(str)) {
    const open = part.indexOf('(');
    if (open === -1) {
      if (part === '*') node.star = true;
      else node.cols.push(part.replace(/::\w+$/, ''));
      continue;
    }
    let head = part.slice(0, open).trim();
    const inner = part.slice(open + 1, part.lastIndexOf(')'));
    let alias = null;
    if (head.includes(':')) [alias, head] = head.split(':');
    const bits = head.split('!');
    const table = bits[0].trim();
    let hint = null;
    let isInner = false;
    for (const b of bits.slice(1)) {
      if (b === 'inner') isInner = true;
      else if (b === 'left') isInner = false;
      else hint = b;
    }
    node.embeds.push({ alias: (alias || table).trim(), table, hint, inner: isInner, sub: parseSelect(inner || '*') });
  }
  if (!node.star && !node.cols.length && !node.embeds.length) node.star = true;
  return node;
}

// ------------------------------------------------------------ SQL context
class Ctx {
  constructor(cat) {
    this.cat = cat;
    this.params = [];
    this.n = 0;
  }
  alias() {
    return `t${++this.n}`;
  }
  param(value, table, column) {
    const type = table && column ? this.cat.colTypes.get(`${table}.${column}`) : null;
    if (value !== null && value !== undefined && typeof value === 'object' && !(value instanceof Date) && !Buffer.isBuffer(value)) {
      if (type === 'json' || type === 'jsonb' || !Array.isArray(value)) value = JSON.stringify(value);
    }
    this.params.push(value === undefined ? null : value);
    return `$${this.params.length}`;
  }
}

/**
 * Builds the JSON expression for one row of `table` (alias `a`), including
 * embedded relations. Joins needed for to-one embeds are pushed to `joins`.
 */
function rowExpr(ctx, table, a, node, joins, embedMap) {
  const parts = [];
  let base;
  if (node.star) base = `to_jsonb(${a}.*)`;
  const pairs = [];
  for (const c of node.cols) pairs.push(`'${c.replace(/'/g, "''")}', ${a}.${qi(c)}`);
  for (const e of node.embeds) {
    const rel = relation(ctx.cat, table, e.table, e.hint);
    const ea = ctx.alias();
    if (!rel.many) {
      joins.push(`${e.inner ? 'inner' : 'left'} join ${qi(e.table)} ${ea} on ${ea}.${qi(rel.fk.dst_col)} = ${a}.${qi(rel.fk.src_col)}`);
      if (embedMap && !embedMap.has(e.alias)) embedMap.set(e.alias, ea);
      const subJoins = [];
      const obj = rowExpr(ctx, e.table, ea, e.sub, subJoins, null);
      // nested joins of a to-one embed hang on the same FROM
      joins.push(...subJoins);
      pairs.push(`'${e.alias}', case when ${ea}.${qi(rel.fk.dst_col)} is null then null else ${obj} end`);
    } else {
      const subJoins = [];
      const obj = rowExpr(ctx, e.table, ea, e.sub, subJoins, null);
      pairs.push(
        `'${e.alias}', (select coalesce(jsonb_agg(${obj}), '[]'::jsonb) from ${qi(e.table)} ${ea} ${subJoins.join(' ')} where ${ea}.${qi(rel.fk.src_col)} = ${a}.${qi(rel.fk.dst_col)})`,
      );
    }
  }
  if (base) parts.push(base);
  if (pairs.length) parts.push(`jsonb_build_object(${pairs.join(', ')})`);
  return parts.join(' || ');
}

// ----------------------------------------------------------------- filters
const OPS = { eq: '=', neq: '<>', gt: '>', gte: '>=', lt: '<', lte: '<=', like: 'like', ilike: 'ilike' };

function unquote(v) {
  const s = String(v);
  return s.length > 1 && s.startsWith('"') && s.endsWith('"') ? s.slice(1, -1) : s;
}

function colRef(ctx, col, baseAlias, embedMap, table) {
  if (col.includes('.')) {
    const [emb, c] = col.split('.');
    const ea = embedMap.get(emb);
    if (!ea) throw new PgDbError(`unknown embedded column ${col}`, 'PGRST100');
    return { sql: `${ea}.${qi(c)}`, table: null, column: c };
  }
  return { sql: `${baseAlias}.${qi(col)}`, table, column: col };
}

function cond(ctx, f, baseAlias, embedMap, table) {
  if (f.group) {
    const inner = f.items.map((i) => cond(ctx, i, baseAlias, embedMap, table));
    return `(${inner.join(f.group === 'or' ? ' or ' : ' and ')})`;
  }
  const ref = colRef(ctx, f.col, baseAlias, embedMap, table);
  let sql;
  const op = f.op;
  if (op === 'is') {
    const v = String(f.val).toLowerCase();
    sql = `${ref.sql} is ${v === 'null' ? 'null' : v === 'true' ? 'true' : v === 'false' ? 'false' : 'unknown'}`;
  } else if (op === 'in') {
    const list = Array.isArray(f.val)
      ? f.val
      : splitTop(String(f.val).replace(/^\(/, '').replace(/\)$/, '')).map(unquote);
    sql = `${ref.sql} = any(${ctx.param(list.map((x) => (x === null ? null : String(x))), null, null)})`;
  } else if (OPS[op]) {
    // PostgREST lets "*" stand for "%" in like / ilike patterns.
    const v = op === 'like' || op === 'ilike' ? String(f.val).replace(/\*/g, '%') : f.val;
    sql = `${ref.sql} ${OPS[op]} ${ctx.param(v, ref.table, ref.column)}`;
  } else if (op === 'contains') {
    sql = `${ref.sql} @> ${ctx.param(f.val, ref.table, ref.column)}`;
  } else {
    throw new PgDbError(`filter operator not supported: ${op}`, 'PGRST100');
  }
  return f.negate ? `not (${sql})` : sql;
}

/** "a.eq.1,or(b.is.null,c.gt.2)" -> filter tree */
function parseOr(str) {
  const items = [];
  for (const part of splitTop(str)) {
    const grp = part.match(/^(and|or)\((.*)\)$/s);
    if (grp) {
      items.push({ group: grp[1], items: parseOr(grp[2]).items });
      continue;
    }
    const first = part.indexOf('.');
    const second = part.indexOf('.', first + 1);
    if (first === -1 || second === -1) throw new PgDbError(`bad or() filter: ${part}`, 'PGRST100');
    let op = part.slice(first + 1, second);
    let negate = false;
    let rest = part.slice(second + 1);
    if (op === 'not') {
      negate = true;
      const third = rest.indexOf('.');
      op = rest.slice(0, third);
      rest = rest.slice(third + 1);
    }
    items.push({ col: part.slice(0, first), op, val: op === 'in' ? rest : unquote(rest), negate });
  }
  return { group: 'or', items };
}

// ---------------------------------------------------------------- builder
class Query {
  constructor(db, table) {
    this.db = db;
    this.table = table;
    this.verb = 'select';
    this.selectStr = '*';
    this.wantRows = true;
    this.filters = [];
    this.orders = [];
    this.limitN = null;
    this.offsetN = null;
    this.single_ = null; // 'single' | 'maybe'
    this.countMode = null;
    this.head = false;
    this.payload = null;
    this.upsertOpts = {};
  }

  select(cols = '*', opts = {}) {
    this.selectStr = cols;
    if (this.verb === 'select') this.wantRows = true;
    else this.returning = true;
    if (opts.count) this.countMode = opts.count;
    if (opts.head) this.head = true;
    return this;
  }
  insert(rows) { this.verb = 'insert'; this.payload = rows; this.returning = false; return this; }
  upsert(rows, opts = {}) { this.verb = 'upsert'; this.payload = rows; this.upsertOpts = opts; this.returning = false; return this; }
  update(obj) { this.verb = 'update'; this.payload = obj; this.returning = false; return this; }
  delete() { this.verb = 'delete'; this.returning = false; return this; }

  _f(col, op, val) { this.filters.push({ col, op, val }); return this; }
  eq(c, v) { return this._f(c, 'eq', v); }
  neq(c, v) { return this._f(c, 'neq', v); }
  gt(c, v) { return this._f(c, 'gt', v); }
  gte(c, v) { return this._f(c, 'gte', v); }
  lt(c, v) { return this._f(c, 'lt', v); }
  lte(c, v) { return this._f(c, 'lte', v); }
  like(c, v) { return this._f(c, 'like', v); }
  ilike(c, v) { return this._f(c, 'ilike', v); }
  is(c, v) { return this._f(c, 'is', v === null ? 'null' : v); }
  in(c, v) { return this._f(c, 'in', v); }
  contains(c, v) { return this._f(c, 'contains', v); }
  filter(c, op, v) { return this._f(c, op, v); }
  not(c, op, v) { this.filters.push({ col: c, op, val: v, negate: true }); return this; }
  match(obj) { for (const [k, v] of Object.entries(obj)) this.eq(k, v); return this; }
  or(str) { this.filters.push(parseOr(str)); return this; }
  order(col, opts = {}) {
    this.orders.push({ col, asc: opts.ascending !== false, nulls: opts.nullsFirst });
    return this;
  }
  limit(n) { this.limitN = n; return this; }
  range(from, to) { this.offsetN = from; this.limitN = to - from + 1; return this; }
  single() { this.single_ = 'single'; return this; }
  maybeSingle() { this.single_ = 'maybe'; return this; }

  then(resolve, reject) {
    return this._run().then(resolve, reject);
  }

  async _run() {
    try {
      const cat = await this.db.catalog.load();
      if (!cat.tables.has(this.table)) {
        throw new PgDbError(`Could not find the table 'public.${this.table}' in the schema cache`, 'PGRST205');
      }
      return await this._exec(cat);
    } catch (e) {
      if (['42703', '42P01'].includes(e.code)) this.db.catalog.loaded = null; // schema changed: reload next time
      return { data: null, error: toErr(e), count: null, status: 400 };
    }
  }

  _where(ctx, baseAlias, embedMap) {
    const parts = this.filters.map((f) => cond(ctx, f, baseAlias, embedMap, this.table));
    return parts.length ? `where ${parts.join(' and ')}` : '';
  }

  async _exec(cat) {
    const ctx = new Ctx(cat);
    const wantsRows = this.verb === 'select' || this.returning;
    let source = qi(this.table);
    let prefix = '';
    let count = null;

    if (this.verb !== 'select') {
      const { sql, wantsReturn } = this._mutation(ctx, cat);
      if (!wantsReturn) {
        await this.db.pool.query(sql, ctx.params);
        return { data: null, error: null, count: null, status: 204 };
      }
      prefix = `with m as (${sql} returning *) `;
      source = 'm';
    }

    const parsed = parseSelect(this.selectStr);
    const embedMap = new Map();
    const joins = [];
    const expr = rowExpr(ctx, this.table, 'b0', parsed, joins, embedMap);
    const where = this.verb === 'select' ? this._where(ctx, 'b0', embedMap) : '';

    if (this.countMode) {
      const cres = await this.db.pool.query(
        `${prefix}select count(*)::int as n from ${source} b0 ${joins.join(' ')} ${where}`,
        ctx.params,
      );
      count = cres.rows[0].n;
      if (this.head) return { data: null, error: null, count, status: 200 };
    }

    const order = this.orders.length
      ? 'order by ' + this.orders
          .map((o) => {
            const r = colRef(ctx, o.col, 'b0', embedMap, this.table).sql;
            return `${r} ${o.asc ? 'asc' : 'desc'}${o.nulls === true ? ' nulls first' : o.nulls === false ? ' nulls last' : ''}`;
          })
          .join(', ')
      : '';
    const lim = this.limitN != null ? `limit ${Number(this.limitN) | 0}` : '';
    const off = this.offsetN ? `offset ${Number(this.offsetN) | 0}` : '';
    const sql = `${prefix}select coalesce(jsonb_agg(r.o), '[]'::jsonb) as data from (select ${expr} as o from ${source} b0 ${joins.join(' ')} ${where} ${order} ${lim} ${off}) r`;
    const res = await this.db.pool.query(sql, ctx.params);
    let data = res.rows[0].data;
    void wantsRows;

    if (this.single_) {
      if (data.length !== 1) {
        if (this.single_ === 'maybe' && data.length === 0) return { data: null, error: null, count, status: 200 };
        return {
          data: null,
          error: {
            message: 'JSON object requested, multiple (or no) rows returned',
            code: 'PGRST116',
            details: `The result contains ${data.length} rows`,
            hint: null,
          },
          count,
          status: 406,
        };
      }
      data = data[0];
    }
    return { data, error: null, count, status: 200 };
  }

  _mutation(ctx, cat) {
    const t = this.table;
    const rows = Array.isArray(this.payload) ? this.payload : [this.payload];
    const val = (col, v) => ctx.param(v, t, col);
    const wantsReturn = !!this.returning;

    if (this.verb === 'insert' || this.verb === 'upsert') {
      if (!rows.length) return { sql: `select 1`, wantsReturn: false };
      const cols = [...new Set(rows.flatMap((r) => Object.keys(r)))];
      const values = rows
        .map((r) => `(${cols.map((c) => (r[c] === undefined ? 'default' : val(c, r[c]))).join(', ')})`)
        .join(', ');
      let sql = `insert into ${qi(t)} (${cols.map(qi).join(', ')}) values ${values}`;
      if (this.verb === 'upsert') {
        const target = this.upsertOpts.onConflict
          ? this.upsertOpts.onConflict.split(',').map((s) => s.trim())
          : cat.pkMap.get(t) || [];
        if (!target.length) throw new PgDbError('upsert needs onConflict or a primary key', 'PGRST100');
        const upd = cols.filter((c) => !target.includes(c));
        sql += ` on conflict (${target.map(qi).join(', ')}) `;
        sql += this.upsertOpts.ignoreDuplicates || !upd.length
          ? 'do nothing'
          : `do update set ${upd.map((c) => `${qi(c)} = excluded.${qi(c)}`).join(', ')}`;
      }
      return { sql, wantsReturn };
    }

    if (this.verb === 'update') {
      const entries = Object.entries(this.payload).filter(([, v]) => v !== undefined);
      if (!entries.length) return { sql: `select 1`, wantsReturn: false };
      const set = entries.map(([c, v]) => `${qi(c)} = ${val(c, v)}`).join(', ');
      return { sql: `update ${qi(t)} b0 set ${set} ${this._where(ctx, 'b0', new Map())}`, wantsReturn };
    }

    // delete
    return { sql: `delete from ${qi(t)} b0 ${this._where(ctx, 'b0', new Map())}`, wantsReturn };
  }
}

// ---------------------------------------------------------------- the db
export class PgDb {
  constructor(pool) {
    this.pool = pool;
    this.catalog = new Catalog(pool);
  }

  from(table) {
    return new Query(this, table);
  }

  rpc(fn, args = {}) {
    const run = async () => {
      try {
        const cat = await this.catalog.load();
        const ctx = new Ctx(cat);
        const keys = Object.keys(args);
        const call = keys.map((k) => `${qi(k)} => ${ctx.param(args[k], null, null)}`).join(', ');
        const res = await this.pool.query(
          `select coalesce(jsonb_agg(to_jsonb(f)), '[]'::jsonb) as data from ${qi(fn)}(${call}) f`,
          ctx.params,
        );
        const rows = res.rows[0].data;
        const data = cat.retset.get(fn) ? rows : rows[0] ?? null;
        return { data, error: null, count: null, status: 200 };
      } catch (e) {
        return { data: null, error: toErr(e), count: null, status: 400 };
      }
    };
    const p = run();
    p.single = () => p.then((r) => r);
    p.maybeSingle = () => p.then((r) => r);
    return p;
  }

  async end() {
    await this.pool.end();
  }
}

export function createPgDb(connectionString, { ssl = false, max = 10 } = {}) {
  const pool = new Pool({
    connectionString,
    max,
    ssl: ssl ? { rejectUnauthorized: false } : undefined,
    connectionTimeoutMillis: 10_000,
    statement_timeout: 20_000,
    idleTimeoutMillis: 30_000,
  });
  pool.on('error', (e) => console.error('postgres pool error:', e.message));
  return new PgDb(pool);
}
