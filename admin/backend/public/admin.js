// Passwala Admin panel. Plain JavaScript, no build step.
// All text from the database is shown with textContent (never as HTML).
'use strict';

(() => {
  const API = '/api/admin';
  const TOKEN_KEY = 'pw_admin_token';
  const state = { token: sessionStorage.getItem(TOKEN_KEY), admin: null, counts: {}, cleanup: [] };

  // ---------------------------------------------------------------- DOM
  function h(tag, attrs, ...kids) {
    const el = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs || {})) {
      if (v === null || v === undefined || v === false) continue;
      if (k === 'class') el.className = v;
      // CSSOM, not the style attribute: allowed by the page's CSP.
      else if (k === 'style') el.style.cssText = v;
      else if (k.startsWith('on') && typeof v === 'function') el.addEventListener(k.slice(2), v);
      else if (k === 'value') el.value = v;
      else if (k === 'checked') el.checked = Boolean(v);
      else el.setAttribute(k, v === true ? '' : v);
    }
    append(el, kids);
    return el;
  }
  function append(el, kids) {
    for (const k of kids.flat(Infinity)) {
      if (k === null || k === undefined || k === false) continue;
      el.append(k instanceof Node ? k : document.createTextNode(String(k)));
    }
    return el;
  }
  const $ = (sel, root = document) => root.querySelector(sel);

  const ICONS = {
    dashboard: 'M3 3h7v9H3z M14 3h7v5h-7z M14 12h7v9h-7z M3 16h7v5H3z',
    bookings: 'M9 2h6a1 1 0 0 1 1 1v2H8V3a1 1 0 0 1 1-1z M8 4H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2h-2 M9 12h6 M9 16h4',
    users: 'M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2 M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z M22 21v-2a4 4 0 0 0-3-3.87 M16 3.13a4 4 0 0 1 0 7.75',
    vendors: 'M3 9l1.5-5h15L21 9 M3 9v11h18V9 M3 9c0 1.7 1.3 3 3 3s3-1.3 3-3c0 1.7 1.3 3 3 3s3-1.3 3-3c0 1.7 1.3 3 3 3s3-1.3 3-3 M9 20v-5h6v5',
    shops: 'M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z M3 6h18 M16 10a4 4 0 0 1-8 0',
    products: 'M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z M3.27 6.96 12 12.01l8.73-5.05 M12 22.08V12',
    services: 'M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z',
    events: 'M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2z M13 5v2 M13 17v2 M13 11v2',
    tickets: 'M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z M8 9h8 M8 13h5',
    reviews: 'M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z',
    categories: 'M20.59 13.41 13.42 20.58a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z M7 7h.01',
    festivals: 'M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9z M19 15l.8 2.2L22 18l-2.2.8L19 21l-.8-2.2L16 18l2.2-.8z',
    messages: 'M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9 M13.73 21a2 2 0 0 1-3.46 0',
    team: 'M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z M9 12l2 2 4-4',
    whatsapp: 'M21 11.5a8.4 8.4 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.4 8.4 0 0 1-3.8-.9L3 21l1.9-5.7a8.4 8.4 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.4 8.4 0 0 1 3.8-.9h.5a8.5 8.5 0 0 1 8 8z',
    account: 'M5 11h14v10H5z M7 11V7a5 5 0 0 1 10 0v4',
    logout: 'M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4 M16 17l5-5-5-5 M21 12H9',
    search: 'M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16z M21 21l-4.35-4.35',
    menu: 'M3 6h18 M3 12h18 M3 18h18',
    x: 'M18 6 6 18 M6 6l12 12',
    rupee: 'M6 3h12 M6 8h12 M6 13l8.5 8 M6 13h3 M9 13c6.67 0 6.67-10 0-10',
    refresh: 'M21 12a9 9 0 1 1-3-6.7L21 8 M21 3v5h-5',
    plus: 'M12 5v14 M5 12h14',
    send: 'M22 2 11 13 M22 2l-7 20-4-9-9-4z',
    trash: 'M3 6h18 M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6 M10 11v6 M14 11v6 M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2',
    check: 'M20 6 9 17l-5-5',
    left: 'M15 18l-6-6 6-6',
    right: 'M9 18l6-6-6-6',
    phone: 'M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.13.96.36 1.9.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.91.34 1.85.57 2.81.7A2 2 0 0 1 22 16.92z',
    pin: 'M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z M12 13a3 3 0 1 0 0-6 3 3 0 0 0 0 6z',
    clock: 'M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20z M12 6v6l4 2',
    list: 'M8 6h13 M8 12h13 M8 18h13 M3 6h.01 M3 12h.01 M3 18h.01',
    mail: 'M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z M22 6l-10 7L2 6',
    wallet: 'M20 12V8H6a2 2 0 0 1 0-4h12v4 M4 6v12a2 2 0 0 0 2 2h14v-4 M18 12a2 2 0 0 0 0 4h4v-4z',
    block: 'M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20z M4.93 4.93l14.14 14.14',
    trend: 'M23 6l-9.5 9.5-5-5L1 18 M17 6h6v6',
  };
  function icon(name, cls = '') {
    const ns = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(ns, 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    svg.setAttribute('class', `ic ${cls}`);
    svg.setAttribute('aria-hidden', 'true');
    const path = document.createElementNS(ns, 'path');
    path.setAttribute('d', ICONS[name] || ICONS.list);
    svg.append(path);
    return svg;
  }

  // ---------------------------------------------------------------- format
  const inr = new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 2 });
  const money = (n) => inr.format(Number(n) || 0).replace('.00', '');
  const num = (n) => new Intl.NumberFormat('en-IN').format(Number(n) || 0);
  const dateFmt = new Intl.DateTimeFormat('en-IN', { day: '2-digit', month: 'short', year: 'numeric', timeZone: 'Asia/Kolkata' });
  const timeFmt = new Intl.DateTimeFormat('en-IN', { hour: 'numeric', minute: '2-digit', timeZone: 'Asia/Kolkata' });
  const date = (v) => (v ? dateFmt.format(new Date(v)) : '-');
  const dateTime = (v) => (v ? `${dateFmt.format(new Date(v))}, ${timeFmt.format(new Date(v))}` : '-');
  function ago(v) {
    if (!v) return 'never';
    const s = Math.round((Date.now() - new Date(v).getTime()) / 1000);
    if (s < 60) return 'just now';
    if (s < 3600) return `${Math.floor(s / 60)} min ago`;
    if (s < 86400) return `${Math.floor(s / 3600)} h ago`;
    if (s < 7 * 86400) return `${Math.floor(s / 86400)} d ago`;
    return date(v);
  }
  const initials = (name) => String(name || '?').trim().split(/\s+/).slice(0, 2).map((w) => w[0]).join('').toUpperCase() || '?';
  const phoneFmt = (p) => (p ? `+91 ${String(p).slice(0, 5)} ${String(p).slice(5)}` : '-');

  const BOOKING_STATUS = {
    pending: ['Pending', 't-amber'], confirmed: ['Confirmed', 't-blue'], in_progress: ['In progress', 't-purple'],
    completed: ['Completed', 't-green'], cancelled: ['Cancelled', 't-red'],
  };
  const PAY_STATUS = { pending: ['Unpaid', 't-amber'], paid: ['Paid', 't-green'], refunded: ['Refunded', 't-blue'], failed: ['Failed', 't-red'] };
  const KIND = { shop_order: ['Order', 'shops'], service: ['Service', 'services'], event: ['Event ticket', 'events'] };
  const TICKET_STATUS = { open: ['Open', 't-amber'], in_progress: ['In progress', 't-blue'], resolved: ['Resolved', 't-green'] };
  const badge = (pair, plain) => h('span', { class: `badge ${pair?.[1] || 't-orange'}${plain ? ' plain' : ''}` }, pair?.[0] || '-');
  const bookingTitle = (b) => b.shop?.name || b.service?.name || b.event?.title || 'Removed listing';

  // ---------------------------------------------------------------- feedback
  function toast(msg, type = 'ok') {
    const t = h('div', { class: `toast ${type}` }, type === 'ok' ? h('span', { class: 'dot' }) : null, msg);
    $('#toast').append(t);
    setTimeout(() => t.remove(), type === 'error' ? 5000 : 3000);
  }
  function modal({ title, text, confirm = 'Confirm', danger = false, fields = [] }) {
    return new Promise((resolve) => {
      const inputs = fields.map((f) => {
        if (f.type === 'checkbox') {
          const box = h('input', { type: 'checkbox', checked: f.value });
          return { f, el: h('label', { class: 'cell-row', style: 'cursor:pointer;font-weight:500' }, box, f.label), get: () => box.checked };
        }
        const input = f.type === 'textarea'
          ? h('textarea', { class: 'input', placeholder: f.placeholder || '', maxlength: f.max || 400 })
          : h('input', { class: 'input', type: f.type || 'text', placeholder: f.placeholder || '', value: f.value ?? '', maxlength: f.max || 120 });
        return { f, el: h('label', { class: 'field' }, f.label, input), get: () => input.value.trim(), input };
      });
      const close = (ok) => { wrap.remove(); document.removeEventListener('keydown', onKey); resolve(ok ? Object.fromEntries(inputs.map((i) => [i.f.name, i.get()])) : null); };
      const onKey = (e) => { if (e.key === 'Escape') close(false); };
      const wrap = h('div', { class: 'modal', role: 'dialog', 'aria-modal': 'true' },
        h('div', { class: 'scrim', onclick: () => close(false) }),
        h('div', { class: 'box', style: 'position:relative;z-index:71' },
          h('h3', {}, title),
          text ? h('p', { class: 'muted', style: 'margin:0' }, text) : null,
          inputs.map((i) => i.el),
          h('div', { class: 'actions' },
            h('button', { class: 'btn ghost', onclick: () => close(false) }, 'Cancel'),
            h('button', { class: `btn ${danger ? 'danger' : 'primary'}`, onclick: () => close(true) }, confirm))));
      document.addEventListener('keydown', onKey);
      document.body.append(wrap);
      (inputs.find((i) => i.input)?.input || wrap.querySelector('.btn.ghost')).focus();
    });
  }

  let openDrawerEl = null;
  function drawer({ title, subtitle, head, body, foot }) {
    closeDrawer();
    const onKey = (e) => { if (e.key === 'Escape') closeDrawer(); };
    const el = h('div', {},
      h('div', { class: 'scrim', onclick: closeDrawer }),
      h('aside', { class: 'drawer', role: 'dialog', 'aria-modal': 'true', 'aria-label': title },
        h('div', { class: 'drawer-head' }, head || null,
          h('div', { class: 'grow' }, h('h2', {}, title), subtitle ? h('div', { class: 'muted' }, subtitle) : null),
          h('button', { class: 'icon-btn', 'aria-label': 'Close', onclick: closeDrawer }, icon('x', 'sm'))),
        h('div', { class: 'drawer-body' }, body),
        foot ? h('div', { class: 'drawer-foot' }, foot) : null));
    el._onKey = onKey;
    document.addEventListener('keydown', onKey);
    document.body.append(el);
    openDrawerEl = el;
    return el;
  }
  function closeDrawer() {
    if (!openDrawerEl) return;
    document.removeEventListener('keydown', openDrawerEl._onKey);
    openDrawerEl.remove();
    openDrawerEl = null;
  }
  function drawerLoading(title) {
    return drawer({ title, body: [1, 2, 3, 4].map(() => h('div', { class: 'skeleton', style: 'height:54px' })) });
  }

  // ---------------------------------------------------------------- API
  class ApiError extends Error { constructor(msg, status) { super(msg); this.status = status; } }
  async function api(method, path, body) {
    let res;
    try {
      res = await fetch(API + path, {
        method,
        headers: { 'Content-Type': 'application/json', ...(state.token ? { Authorization: `Bearer ${state.token}` } : {}) },
        body: body ? JSON.stringify(body) : undefined,
      });
    } catch {
      throw new ApiError('Cannot reach the server. Check the internet and try again.', 0);
    }
    let data = {};
    try { data = await res.json(); } catch { /* empty body */ }
    if (res.status === 401 && !path.startsWith('/auth/')) {
      clearSession();
      showLogin('Your session ended. Please log in again.');
      throw new ApiError('Please log in again.', 401);
    }
    if (!res.ok || data.success === false) throw new ApiError(data.error || `Something went wrong (${res.status}).`, res.status);
    return data;
  }
  const qs = (o) => {
    const p = new URLSearchParams();
    for (const [k, v] of Object.entries(o)) if (v !== '' && v !== undefined && v !== null) p.set(k, v);
    const s = p.toString();
    return s ? `?${s}` : '';
  };
  function clearSession() {
    state.token = null; state.admin = null;
    sessionStorage.removeItem(TOKEN_KEY);
  }
  async function act(button, fn, okMsg) {
    const old = button ? [...button.childNodes] : null;
    if (button) { button.disabled = true; button.textContent = 'Please wait…'; }
    try {
      const out = await fn();
      if (okMsg) toast(okMsg);
      return out;
    } catch (e) {
      if (e.status !== 401) toast(e.message, 'error');
      return undefined;
    } finally {
      if (button && button.isConnected) { button.disabled = false; button.replaceChildren(...old); }
    }
  }

  // ---------------------------------------------------------------- login
  function brand(onOrange) {
    return h('div', { class: `brand${onOrange ? ' on-orange' : ''}` },
      h('div', { class: `brand-mark${onOrange ? ' white' : ''}` }, h('img', { src: 'logo.png', alt: '' })),
      h('div', {}, h('div', { class: 'brand-name' }, 'Passwala'), h('span', { class: 'brand-tag' }, 'ADMIN')));
  }

  function showLogin(message) {
    closeDrawer();
    location.hash = '';
    const email = h('input', { class: 'input', type: 'email', autocomplete: 'username', placeholder: 'you@passwala.com', required: true });
    const password = h('input', { class: 'input', type: 'password', autocomplete: 'current-password', placeholder: 'Your password', required: true });
    const err = h('div', { class: 'error-text' }, message || '');
    const btn = h('button', { class: 'btn primary block', type: 'submit' }, 'Log in');
    const form = h('form', { class: 'login-form', novalidate: true },
      brand(false),
      h('h2', {}, 'Welcome back'),
      h('p', { class: 'muted' }, 'Log in to manage Passwala.'),
      h('div', { style: 'display:grid;gap:14px' },
        h('label', { class: 'field' }, 'Email', email),
        h('label', { class: 'field' }, 'Password', password),
        err, btn));
    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      err.textContent = '';
      if (!email.value.trim() || !password.value) { err.textContent = 'Enter your email and password.'; return; }
      btn.disabled = true; btn.textContent = 'Logging in…';
      const slow = setTimeout(() => { btn.textContent = 'Waking up the server… (up to a minute)'; }, 4000);
      try {
        const out = await api('POST', '/auth/login', { email: email.value.trim(), password: password.value });
        if (out.needCode) { showCodeStep(form, out, { email: email.value.trim(), password: password.value }); return; }
        startSession(out);
      } catch (ex) {
        err.textContent = ex.message;
        btn.disabled = false; btn.textContent = 'Log in';
      } finally { clearTimeout(slow); }
    });
    const point = (ic, text) => h('div', {}, h('span', {}, icon(ic, 'sm')), text);
    $('#app').replaceChildren(h('div', { class: 'login' },
      h('section', { class: 'login-hero' },
        brand(true),
        h('div', {},
          h('h1', {}, 'Everything on Passwala, in one place.'),
          h('p', {}, 'Orders, customers, businesses, events and support, live from the apps.'),
          h('div', { class: 'points' },
            point('bookings', 'Track and update every booking'),
            point('vendors', 'Approve or suspend businesses'),
            point('tickets', 'Reply to customer requests'))),
        h('small', { style: 'opacity:.8' }, `© ${new Date().getFullYear()} Passwala`)),
      h('section', { class: 'login-form-wrap' }, form)));
    email.focus();
  }

  function startSession(out) {
    state.token = out.token; state.admin = out.admin;
    sessionStorage.setItem(TOKEN_KEY, out.token);
    location.hash = '#/dashboard';
    showShell();
  }

  // Second login step: the 6 digit code sent on WhatsApp.
  function showCodeStep(form, first, creds) {
    let challengeId = first.challengeId;
    const code = h('input', { class: 'input code-input', inputmode: 'numeric', autocomplete: 'one-time-code', maxlength: 6, placeholder: '••••••', 'aria-label': '6 digit code' });
    const to = h('b', {}, first.sentTo.join(', '));
    const err = h('div', { class: 'error-text' });
    const btn = h('button', { class: 'btn primary block', type: 'submit' }, 'Verify and log in');
    const resend = h('button', { class: 'btn ghost', type: 'button' }, 'Send a new code');
    const back = h('button', { class: 'btn ghost', type: 'button', onclick: () => showLogin() }, icon('left', 'sm'), 'Back');
    const step = h('form', { class: 'login-form', novalidate: true },
      brand(false),
      h('div', { class: 'code-badge' }, icon('whatsapp')),
      h('h2', {}, 'Check WhatsApp'),
      h('p', { class: 'muted' }, 'We sent a 6 digit login code to ', to, '. It works for 5 minutes.'),
      h('div', { style: 'display:grid;gap:14px' },
        h('label', { class: 'field' }, 'Login code', code), err, btn,
        h('div', { class: 'code-actions' }, back, resend)));
    code.addEventListener('input', () => {
      code.value = code.value.replace(/\D/g, '').slice(0, 6);
      if (code.value.length === 6) step.requestSubmit();
    });
    step.addEventListener('submit', async (e) => {
      e.preventDefault();
      err.textContent = '';
      if (code.value.length !== 6) { err.textContent = 'Enter the 6 digit code.'; return; }
      btn.disabled = true; btn.textContent = 'Checking…';
      try {
        startSession(await api('POST', '/auth/verify-code', { challengeId, code: code.value }));
      } catch (ex) {
        err.textContent = ex.message;
        code.value = '';
        code.focus();
        btn.disabled = false; btn.textContent = 'Verify and log in';
      }
    });
    resend.addEventListener('click', async () => {
      err.textContent = '';
      const out = await act(resend, () => api('POST', '/auth/login', creds), 'New code sent on WhatsApp.');
      if (out?.needCode) { challengeId = out.challengeId; to.textContent = out.sentTo.join(', '); code.value = ''; code.focus(); }
    });
    form.replaceWith(step);
    code.focus();
  }

  // ---------------------------------------------------------------- shell
  const NAV = [
    ['', [['dashboard', 'Dashboard', 'dashboard'], ['bookings', 'Bookings', 'bookings', 'openOrders'], ['payments', 'Wallet payments', 'wallet', 'waitingPayments'], ['payouts', 'Vendor payouts', 'wallet', 'waitingPayouts']]],
    ['PEOPLE', [['users', 'Customers', 'users'], ['vendors', 'Businesses', 'vendors', 'waitingVendors']]],
    ['LISTINGS', [['shops', 'Shops', 'shops'], ['products', 'Products', 'products'], ['services', 'Services', 'services'], ['events', 'Events', 'events']]],
    ['CARE', [['tickets', 'Support', 'tickets', 'openTickets'], ['reviews', 'Reviews', 'reviews'], ['categories', 'Categories', 'categories'], ['festivals', 'Festivals', 'festivals'], ['messages', 'Send message', 'messages']]],
    ['SETTINGS', [['team', 'Team & activity', 'team', null, 'owner'], ['settings', 'Login & WhatsApp', 'whatsapp', null, 'owner'], ['account', 'My account', 'account']]],
  ];
  const PAGES = {};

  async function showShell() {
    if (!state.admin) {
      try { state.admin = (await api('GET', '/me')).admin; } catch { return; }
    }
    const side = h('aside', { class: 'side' },
      brand(false),
      h('nav', { 'aria-label': 'Main' }, NAV.map(([group, items]) => [
        group ? h('div', { class: 'group' }, group) : null,
        items.filter((i) => !i[4] || state.admin.role === i[4]).map(([route, label, ic, countKey]) =>
          h('a', { class: 'item', href: `#/${route}`, 'data-route': route },
            icon(ic, 'sm'), label, countKey ? h('span', { class: 'count', 'data-count': countKey, hidden: true }) : null)),
      ])),
      h('div', { class: 'me' },
        h('div', { class: 'avatar' }, initials(state.admin.name)),
        h('div', { class: 'who' }, h('b', {}, state.admin.name), h('small', {}, state.admin.role)),
        h('button', { class: 'icon-btn', title: 'Log out', 'aria-label': 'Log out', onclick: logout }, icon('logout', 'sm'))));
    const shell = h('div', { class: 'shell' },
      side,
      h('div', { class: 'main' },
        h('header', { class: 'top' },
          h('button', { class: 'icon-btn menu-btn', 'aria-label': 'Menu', onclick: () => shell.classList.toggle('menu-open') }, icon('menu', 'sm')),
          h('div', {}, h('h1', { id: 'page-title' }), h('div', { class: 'sub', id: 'page-sub' })),
          h('div', { class: 'spacer' }),
          h('div', { id: 'page-actions', class: 'toolbar' })),
        h('main', { class: 'content', id: 'content' })));
    shell.addEventListener('click', (e) => {
      if (e.target === shell) shell.classList.remove('menu-open');
      if (e.target.closest('.side a.item')) shell.classList.remove('menu-open');
    });
    $('#app').replaceChildren(shell);
    if (!location.hash || location.hash === '#' || location.hash === '#/') location.hash = '#/dashboard';
    route();
    refreshCounts();
  }

  async function refreshCounts() {
    try {
      const d = (await api('GET', '/dashboard')).dashboard;
      setCounts(d);
    } catch { /* shown elsewhere */ }
  }
  function setCounts(d) {
    state.counts = { openOrders: d.openOrders, openTickets: d.openTickets, waitingVendors: d.waitingVendors, waitingPayments: d.waitingPayments, waitingPayouts: d.waitingPayouts };
    for (const el of document.querySelectorAll('[data-count]')) {
      const n = state.counts[el.dataset.count] || 0;
      el.hidden = n === 0;
      el.textContent = n > 99 ? '99+' : String(n);
    }
  }

  async function logout() {
    try { await api('POST', '/auth/logout'); } catch { /* ignore */ }
    clearSession();
    showLogin('You are logged out.');
  }

  function route() {
    if (!state.token) return showLogin();
    if (!$('.shell')) return showShell();
    closeDrawer();
    for (const fn of state.cleanup.splice(0)) fn();
    const name = (location.hash.replace(/^#\/?/, '').split('?')[0]) || 'dashboard';
    const page = PAGES[name] || PAGES.dashboard;
    for (const a of document.querySelectorAll('.side a.item')) a.classList.toggle('on', a.dataset.route === (PAGES[name] ? name : 'dashboard'));
    $('#page-actions').replaceChildren();
    // Each visit gets its own box. A page that is still loading (the
    // dashboard on a slow connection) keeps writing into its old box, which
    // is no longer on screen, instead of over the page opened after it.
    const root = h('div', { class: 'page-root' });
    $('#content').replaceChildren(root);
    window.scrollTo(0, 0);
    page(root);
  }
  function setTitle(title, sub, ...actions) {
    $('#page-title').textContent = title;
    $('#page-sub').textContent = sub || '';
    $('#page-actions').replaceChildren(...actions);
    document.title = `${title} · Passwala Admin`;
  }

  // ---------------------------------------------------------------- generic list
  function listView({ endpoint, key, columns, filters = [], searchPlaceholder, onRow, empty, emptyIcon = 'list' }) {
    const st = { page: 1, q: '', f: Object.fromEntries(filters.map((f) => [f.key, f.value ?? ''])) };
    const body = h('tbody');
    const info = h('span');
    const prev = h('button', { class: 'btn ghost sm', onclick: () => { st.page -= 1; load(); } }, icon('left', 'sm'), 'Prev');
    const next = h('button', { class: 'btn ghost sm', onclick: () => { st.page += 1; load(); } }, 'Next', icon('right', 'sm'));
    let timer;
    const controls = [];
    if (searchPlaceholder) {
      const input = h('input', { class: 'input', type: 'search', placeholder: searchPlaceholder, 'aria-label': searchPlaceholder });
      input.addEventListener('input', () => { clearTimeout(timer); timer = setTimeout(() => { st.q = input.value.trim(); st.page = 1; load(); }, 300); });
      controls.push(h('div', { class: 'search' }, icon('search', 'sm'), input));
    }
    for (const f of filters) {
      if (f.type === 'chips') {
        const wrap = h('div', { class: 'chips', role: 'group', 'aria-label': f.label || f.key });
        const paint = () => wrap.querySelectorAll('.chip').forEach((c) => c.classList.toggle('on', c.dataset.v === st.f[f.key]));
        for (const [v, label] of f.options) {
          wrap.append(h('button', { class: 'chip', 'data-v': v, onclick: () => { st.f[f.key] = v; st.page = 1; paint(); load(); } }, label));
        }
        paint();
        controls.push(wrap);
      } else {
        const sel = h('select', { class: 'select', 'aria-label': f.label || f.key },
          f.options.map(([v, label]) => h('option', { value: v }, label)));
        sel.value = st.f[f.key];
        sel.addEventListener('change', () => { st.f[f.key] = sel.value; st.page = 1; load(); });
        controls.push(sel);
      }
    }
    const card = h('section', { class: 'card' },
      controls.length ? h('div', { class: 'card-head toolbar' }, controls) : null,
      h('div', { class: 'table-wrap' },
        h('table', {},
          h('thead', {}, h('tr', {}, columns.map((c) => h('th', { class: c.hideSm ? 'hide-sm' : '' }, c.label)))),
          body)),
      h('div', { class: 'pager' }, info, h('div', { class: 'btns' }, prev, next)));

    let seq = 0;
    async function load() {
      const my = ++seq;
      body.replaceChildren(...[1, 2, 3, 4, 5].map(() => h('tr', {}, h('td', { colspan: columns.length }, h('div', { class: 'skeleton', style: 'height:30px' })))));
      try {
        const out = await api('GET', endpoint + qs({ ...st.f, q: st.q, page: st.page, limit: 20 }));
        if (my !== seq) return;
        const rows = out[key];
        if (!rows.length) {
          body.replaceChildren(h('tr', {}, h('td', { colspan: columns.length },
            h('div', { class: 'empty' }, h('div', { class: 'ico t-orange' }, icon(emptyIcon, 'lg')), st.q ? `Nothing matches "${st.q}".` : empty))));
        } else {
          body.replaceChildren(...rows.map((row) => h('tr', { class: onRow ? 'click' : '', onclick: onRow ? (e) => { if (!e.target.closest('button, input, label, a')) onRow(row, load); } : null },
            columns.map((c) => h('td', { class: `${c.cls || ''}${c.hideSm ? ' hide-sm' : ''}` }, c.render(row, load))))));
        }
        const total = out.total ?? rows.length;
        const from = total ? (st.page - 1) * 20 + 1 : 0;
        info.textContent = `${num(from)}–${num(Math.min(st.page * 20, total))} of ${num(total)}`;
        prev.disabled = st.page <= 1;
        next.disabled = st.page * 20 >= total;
      } catch (e) {
        if (my !== seq) return;
        body.replaceChildren(h('tr', {}, h('td', { colspan: columns.length }, h('div', { class: 'empty' }, e.message,
          h('div', { style: 'margin-top:10px' }, h('button', { class: 'btn soft sm', onclick: load }, icon('refresh', 'sm'), 'Try again'))))));
      }
    }
    load();
    return { el: card, reload: load };
  }

  const twoLine = (main, sub, thumb) => h('div', { class: 'cell-row' }, thumb || null,
    h('div', { style: 'min-width:0' }, h('div', { class: 'main-text' }, main), sub ? h('div', { class: 'sub-text' }, sub) : null));
  function thumb(url, ic) {
    if (url && /^https:\/\//.test(url)) return h('img', { class: 'thumb', src: url, alt: '', loading: 'lazy' });
    return h('div', { class: 'thumb' }, icon(ic, 'sm'));
  }
  function toggle(checked, label, onChange) {
    const input = h('input', { type: 'checkbox', checked, 'aria-label': label });
    input.addEventListener('change', async () => {
      input.disabled = true;
      const okDone = await onChange(input.checked);
      if (!okDone) input.checked = !input.checked;
      input.disabled = false;
    });
    return h('label', { class: 'switch', title: label }, input, h('span'));
  }
  const fact = (label, value) => h('div', {}, h('small', {}, label), h('span', {}, value ?? '-'));

  // ---------------------------------------------------------------- dashboard
  PAGES.dashboard = (root) => {
    const hour = Number(new Intl.DateTimeFormat('en-IN', { hour: 'numeric', hour12: false, timeZone: 'Asia/Kolkata' }).format(new Date()));
    const hello = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    const reload = h('button', { class: 'btn ghost', onclick: () => route() }, icon('refresh', 'sm'), h('span', { class: 'hide-sm' }, 'Refresh'));
    setTitle(`${hello}, ${state.admin.name.split(' ')[0]}`, 'Here is what is happening on Passwala today.', reload);
    root.append(h('div', { class: 'stats' }, [1, 2, 3, 4, 5, 6, 7, 8].map(() => h('div', { class: 'card skeleton', style: 'height:92px' }))));
    api('GET', '/dashboard').then(({ dashboard: d }) => {
      setCounts(d);
      const stat = (cls, ic, value, label, note, to) => h('div', { class: `card stat${cls === 'hero' ? ' hero' : ''}`, role: 'link', tabindex: '0',
        onclick: () => { location.hash = to; }, onkeydown: (e) => { if (e.key === 'Enter') location.hash = to; } },
      h('div', { class: `ico ${cls === 'hero' ? '' : cls}` }, icon(ic)),
      h('div', {}, h('div', { class: 'num' }, value), h('div', { class: 'lbl' }, label), note ? h('div', { class: 'note' }, note) : null));
      root.replaceChildren(
        h('div', { class: 'stats' },
          stat('hero', 'rupee', money(d.amountToday), 'Earned today', `${money(d.amount14)} in 14 days`, '#/bookings'),
          stat('t-blue', 'bookings', num(d.bookingsToday), 'Bookings today', `${num(d.openOrders)} still open`, '#/bookings'),
          stat('t-green', 'users', num(d.users), 'Customers', `+${num(d.usersToday)} today`, '#/users'),
          stat('t-purple', 'vendors', num(d.vendors), 'Businesses', d.waitingVendors ? `${num(d.waitingVendors)} waiting for approval` : d.suspendedVendors ? `${num(d.suspendedVendors)} suspended` : 'All active', '#/vendors'),
          stat('t-orange', 'shops', num(d.shops), 'Live shops', `${num(d.products)} products`, '#/shops'),
          stat('t-blue', 'services', num(d.services), 'Live services', null, '#/services'),
          stat('t-purple', 'events', num(d.upcomingEvents), 'Upcoming events', null, '#/events'),
          stat(d.openTickets ? 't-red' : 't-green', 'tickets', num(d.openTickets), 'Open requests', d.openTickets ? 'Need a reply' : 'All answered', '#/tickets')),
        h('div', { class: 'grid-2' },
          h('section', { class: 'card' },
            h('div', { class: 'card-head' }, h('h3', {}, 'Bookings, last 14 days'), h('div', { class: 'spacer' }),
              h('span', { class: 'muted', style: 'font-size:12px' }, 'Cancelled not counted')),
            h('div', { class: 'card-body' }, barChart(d.series))),
          h('section', { class: 'card' },
            h('div', { class: 'card-head' }, h('h3', {}, 'Open support requests'), h('div', { class: 'spacer' }), h('a', { href: '#/tickets' }, 'View all')),
            h('div', { class: 'card-body rows' }, d.latestTickets.length ? d.latestTickets.map((t) => h('div', { class: 'row click', onclick: () => { location.hash = '#/tickets'; } },
              h('div', { class: 'avatar' }, initials(t.user?.full_name)),
              h('div', { class: 'grow' }, h('b', {}, t.subject), h('small', {}, `${t.user?.full_name || 'Customer'} · ${ago(t.created_at)}`)),
              badge(TICKET_STATUS[t.status])))
              : h('div', { class: 'empty' }, h('div', { class: 'ico t-green' }, icon('check', 'lg')), 'No open requests. Great job!')))),
        h('div', { class: 'grid-2' },
          h('section', { class: 'card' },
            h('div', { class: 'card-head' }, h('h3', {}, 'Latest bookings'), h('div', { class: 'spacer' }), h('a', { href: '#/bookings' }, 'View all')),
            h('div', { class: 'table-wrap' }, d.latestBookings.length ? h('table', {},
              h('thead', {}, h('tr', {}, h('th', {}, 'Booking'), h('th', { class: 'hide-sm' }, 'Customer'), h('th', {}, 'Status'), h('th', {}, 'Amount'))),
              h('tbody', {}, d.latestBookings.map((b) => h('tr', { class: 'click', onclick: () => openBooking(b.id) },
                h('td', {}, twoLine(bookingTitle(b), `${b.reference} · ${ago(b.created_at)}`, h('div', { class: 'thumb' }, icon(KIND[b.kind]?.[1] || 'bookings', 'sm')))),
                h('td', { class: 'hide-sm' }, twoLine(b.customer?.full_name || 'Customer', phoneFmt(b.customer?.phone))),
                h('td', {}, badge(BOOKING_STATUS[b.status])),
                h('td', { class: 'num-cell' }, money(b.total))))))
              : h('div', { class: 'empty' }, 'No bookings yet.'))),
          h('section', { class: 'card' },
            h('div', { class: 'card-head' }, h('h3', {}, 'New businesses'), h('div', { class: 'spacer' }), h('a', { href: '#/vendors' }, 'View all')),
            h('div', { class: 'card-body rows' }, d.latestVendors.length ? d.latestVendors.map((v) => h('div', { class: 'row click', onclick: () => openVendor(v.id) },
              h('div', { class: 'avatar' }, initials(v.business_name)),
              h('div', { class: 'grow' }, h('b', {}, v.business_name), h('small', {}, `${typeLabel(v.vendor_type)}${v.city ? ` · ${v.city}` : ''} · ${ago(v.created_at)}`)),
              badge(v.status === 'active' ? ['Active', 't-green'] : ['Suspended', 't-red'])))
              : h('div', { class: 'empty' }, 'No businesses yet.')))));
    }).catch((e) => {
      root.replaceChildren(h('div', { class: 'card empty' }, e.message, h('div', { style: 'margin-top:10px' }, h('button', { class: 'btn soft sm', onclick: () => route() }, 'Try again'))));
    });
  };

  // Single-series bar chart: one orange hue, hover tooltip, table view.
  function barChart(series) {
    const wrap = h('div', { class: 'chart' });
    const tip = h('div', { class: 'tip' });
    const ns = 'http://www.w3.org/2000/svg';
    const s = (tag, attrs) => { const el = document.createElementNS(ns, tag); for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v); return el; };
    const max = Math.max(1, ...series.map((d) => d.bookings));
    const step = max <= 4 ? 1 : Math.ceil(max / 4);
    const top = step * Math.ceil(max / step);
    const dayLabel = (iso) => new Intl.DateTimeFormat('en-IN', { day: 'numeric', month: 'short', timeZone: 'UTC' }).format(new Date(`${iso}T00:00:00Z`));

    function draw() {
      const W = Math.max(280, wrap.clientWidth || 600), H = 230, L = 30, R = 6, T = 18, B = 26;
      const svg = s('svg', { viewBox: `0 0 ${W} ${H}`, role: 'img', 'aria-label': 'Bookings per day for the last 14 days' });
      const g = s('g', { class: 'grid' }), ax = s('g', { class: 'axis' });
      for (let v = 0; v <= top; v += step) {
        const y = T + (H - T - B) * (1 - v / top);
        g.append(s('line', { x1: L, x2: W - R, y1: y, y2: y }));
        const t = s('text', { x: L - 8, y: y + 4, 'text-anchor': 'end' }); t.textContent = v; ax.append(t);
      }
      svg.append(g, ax);
      const slot = (W - L - R) / series.length;
      const bw = Math.min(28, slot * 0.62);
      const every = slot < 34 ? 2 : 1;
      series.forEach((d, i) => {
        const x = L + slot * i + (slot - bw) / 2;
        const bh = (H - T - B) * (d.bookings / top);
        const y = H - B - bh;
        const r = Math.min(4, bh);
        const isToday = i === series.length - 1;
        if (d.bookings > 0) {
          svg.append(s('path', {
            class: `bar${isToday ? ' today' : ''}`, 'data-i': i,
            d: `M${x},${H - B} V${y + r} Q${x},${y} ${x + r},${y} H${x + bw - r} Q${x + bw},${y} ${x + bw},${y + r} V${H - B} Z`,
          }));
        }
        if (isToday && d.bookings > 0) {
          const lab = s('text', { class: 'label', x: x + bw / 2, y: y - 6, 'text-anchor': 'middle' }); lab.textContent = d.bookings; svg.append(lab);
        }
        if ((series.length - 1 - i) % every === 0) {
          const t = s('text', { x: L + slot * i + slot / 2, y: H - 8, 'text-anchor': 'middle' });
          t.textContent = isToday ? 'Today' : dayLabel(d.date);
          ax.append(t);
        }
        const hit = s('rect', { class: 'hit', x: L + slot * i, y: T, width: slot, height: H - T - B });
        hit.addEventListener('mouseenter', () => {
          wrap.classList.add('hovering');
          svg.querySelectorAll('.bar').forEach((b) => b.classList.toggle('active', b.dataset.i === String(i)));
          tip.replaceChildren(h('b', {}, `${d.bookings} booking${d.bookings === 1 ? '' : 's'}`), `${money(d.amount)} · ${isToday ? 'Today' : dayLabel(d.date)}`);
          tip.style.left = `${(x + bw / 2) / W * 100}%`;
          tip.style.top = `${Math.min(y, H - B - 4)}px`;
          tip.style.opacity = '1';
        });
        hit.addEventListener('mouseleave', () => { wrap.classList.remove('hovering'); tip.style.opacity = '0'; });
        svg.append(hit);
      });
      wrap.replaceChildren(svg, tip);
    }
    const table = h('details', { class: 'chart-table' }, h('summary', {}, 'Show as table'),
      h('div', { class: 'table-wrap' }, h('table', {},
        h('thead', {}, h('tr', {}, h('th', {}, 'Day'), h('th', {}, 'Bookings'), h('th', {}, 'Amount'))),
        h('tbody', {}, [...series].reverse().map((d) => h('tr', {}, h('td', {}, dayLabel(d.date)), h('td', { class: 'num-cell' }, d.bookings), h('td', { class: 'num-cell' }, money(d.amount))))))));
    const ro = new ResizeObserver(() => draw());
    requestAnimationFrame(() => { draw(); ro.observe(wrap); });
    state.cleanup.push(() => ro.disconnect());
    return h('div', {}, wrap, table);
  }

  // ---------------------------------------------------------------- bookings
  PAGES.bookings = (root) => {
    setTitle('Bookings', 'Orders, service bookings and event tickets from the customer app.');
    const list = listView({
      endpoint: '/bookings', key: 'bookings', searchPlaceholder: 'Search booking ID, e.g. PW-7K2Q',
      empty: 'No bookings here yet.', emptyIcon: 'bookings',
      filters: [
        { type: 'chips', key: 'status', label: 'Status', value: '', options: [['', 'All'], ['open', 'Open'], ['completed', 'Completed'], ['cancelled', 'Cancelled']] },
        { type: 'select', key: 'kind', label: 'Type', value: '', options: [['', 'All types'], ['shop_order', 'Orders'], ['service', 'Services'], ['event', 'Event tickets']] },
      ],
      columns: [
        { label: 'Booking', render: (b) => twoLine(bookingTitle(b), b.reference, h('div', { class: `thumb` }, icon(KIND[b.kind]?.[1] || 'bookings', 'sm'))) },
        { label: 'Customer', hideSm: true, render: (b) => twoLine(b.customer?.full_name || 'Customer', phoneFmt(b.customer?.phone)) },
        { label: 'Type', hideSm: true, render: (b) => KIND[b.kind]?.[0] || b.kind },
        { label: 'Status', render: (b) => badge(BOOKING_STATUS[b.status]) },
        { label: 'Payment', hideSm: true, render: (b) => h('div', {}, badge(PAY_STATUS[b.payment_status], true), h('div', { class: 'sub-text', style: 'margin-top:3px' }, b.payment_method === 'wallet' ? 'Wallet' : 'Cash')) },
        { label: 'Amount', cls: 'num-cell', render: (b) => money(b.total) },
        { label: 'Placed', hideSm: true, render: (b) => twoLine(date(b.created_at), timeFmt.format(new Date(b.created_at))) },
      ],
      onRow: (b, reload) => openBooking(b.id, reload),
    });
    root.append(list.el);
  };

  async function openBooking(id, reload) {
    drawerLoading('Booking');
    let b;
    try { b = (await api('GET', `/bookings/${id}`)).booking; } catch (e) { closeDrawer(); toast(e.message, 'error'); return; }
    const business = b.shop?.vendor || b.service?.vendor || b.event?.vendor;
    const move = (status, label, cls) => h('button', { class: `btn ${cls}`, onclick: async (e) => {
      let reason;
      if (status === 'cancelled') {
        const res = await modal({ title: `Cancel ${b.reference}?`, text: 'The customer is told, any wallet payment is refunded and event seats are given back.',
          confirm: 'Cancel booking', danger: true, fields: [{ name: 'reason', label: 'Reason (shown to the customer)', placeholder: 'e.g. Shop closed today', max: 200 }] });
        if (!res) return;
        reason = res.reason;
      }
      const out = await act(e.currentTarget, () => api('PATCH', `/bookings/${b.id}/status`, { status, reason }),
        status === 'cancelled' ? 'Booking cancelled.' : 'Status updated. The customer is told.');
      if (out) { if (out.refunded) toast(`${money(b.total)} refunded to the wallet.`); reload?.(); refreshCounts(); openBooking(b.id, reload); }
    } }, label);
    const moves = {
      pending: [move('confirmed', 'Confirm', 'primary'), move('cancelled', 'Cancel', 'danger')],
      confirmed: [move('in_progress', 'Mark in progress', 'soft'), move('completed', 'Mark completed', 'success'), move('cancelled', 'Cancel', 'danger')],
      in_progress: [move('completed', 'Mark completed', 'success'), move('cancelled', 'Cancel', 'danger')],
    }[b.status] || [];
    const addr = b.address;
    drawer({
      title: bookingTitle(b),
      subtitle: `${b.reference} · ${KIND[b.kind]?.[0] || ''}`,
      head: h('div', { class: 'thumb', style: 'width:46px;height:46px' }, icon(KIND[b.kind]?.[1] || 'bookings')),
      body: [
        h('div', { class: 'chips' }, badge(BOOKING_STATUS[b.status]), badge(PAY_STATUS[b.payment_status]), h('span', { class: 'badge plain t-orange' }, b.payment_method === 'wallet' ? 'Wallet' : 'Cash')),
        h('div', { class: 'facts' },
          fact('Placed', dateTime(b.created_at)),
          b.scheduled_at && b.kind !== 'event' ? fact('Scheduled for', dateTime(b.scheduled_at)) : null,
          b.event ? fact('Event date', dateTime(b.event.starts_at)) : null,
          b.kind === 'event' ? fact('Tickets', b.quantity) : null,
          b.cancelled_at ? fact('Cancelled', dateTime(b.cancelled_at)) : null),
        h('div', {}, h('p', { class: 'section-title' }, 'Customer'),
          h('div', { class: 'row click', onclick: () => b.customer && openUser(b.customer.id) },
            h('div', { class: 'avatar' }, initials(b.customer?.full_name)),
            h('div', { class: 'grow' }, h('b', {}, b.customer?.full_name || 'Customer'), h('small', {}, [phoneFmt(b.customer?.phone), b.customer?.email].filter(Boolean).join(' · '))),
            icon('right', 'sm'))),
        business ? h('div', {}, h('p', { class: 'section-title' }, 'Business'),
          h('div', { class: 'row click', onclick: () => openVendor(business.id) },
            h('div', { class: 'avatar' }, initials(business.business_name)),
            h('div', { class: 'grow' }, h('b', {}, business.business_name), h('small', {}, phoneFmt(business.phone))), icon('right', 'sm'))) : null,
        addr ? h('div', {}, h('p', { class: 'section-title' }, 'Deliver to'),
          h('div', { class: 'note-box' }, [addr.full_name, addr.full_address, addr.landmark ? `Near ${addr.landmark}` : null, [addr.city, addr.postal_code].filter(Boolean).join(' - '), addr.mobile_number ? `Phone: ${addr.mobile_number}` : null].filter(Boolean).join('\n'))) : null,
        b.notes ? h('div', {}, h('p', { class: 'section-title' }, 'Customer note'), h('div', { class: 'note-box' }, b.notes)) : null,
        h('div', {}, h('p', { class: 'section-title' }, 'Bill'),
          (b.items || []).map((i) => h('div', { class: 'money-line' }, h('span', {}, `${i.product_name} × ${i.quantity}`), h('span', {}, money(i.line_total)))),
          h('div', { class: 'money-line muted' }, h('span', {}, 'Subtotal'), h('span', {}, money(b.subtotal))),
          Number(b.delivery_fee) ? h('div', { class: 'money-line muted' }, h('span', {}, 'Delivery'), h('span', {}, money(b.delivery_fee))) : null,
          Number(b.discount) ? h('div', { class: 'money-line muted' }, h('span', {}, 'Discount'), h('span', {}, `- ${money(b.discount)}`)) : null,
          h('div', { class: 'money-line total' }, h('span', {}, 'Total'), h('span', {}, money(b.total)))),
      ],
      foot: moves.length ? moves : null,
    });
  }

  // ---------------------------------------------------------------- customers
  PAGES.users = (root) => {
    setTitle('Customers', 'People using the Passwala app.');
    root.append(listView({
      endpoint: '/users', key: 'users', searchPlaceholder: 'Search name, phone or email', empty: 'No customers yet.', emptyIcon: 'users',
      filters: [{ type: 'chips', key: 'active', value: '', options: [['', 'All'], ['true', 'Active'], ['false', 'Blocked']] }],
      columns: [
        { label: 'Customer', render: (u) => twoLine(u.full_name || 'No name', u.email || '-', h('div', { class: 'avatar' }, initials(u.full_name))) },
        { label: 'Phone', render: (u) => phoneFmt(u.phone) },
        { label: 'Wallet', cls: 'num-cell', hideSm: true, render: (u) => money(u.wallet_balance) },
        { label: 'Last seen', hideSm: true, render: (u) => ago(u.last_login_at) },
        { label: 'Joined', hideSm: true, render: (u) => date(u.created_at) },
        { label: 'Status', render: (u) => badge(u.is_active ? ['Active', 't-green'] : ['Blocked', 't-red']) },
      ],
      onRow: (u, reload) => openUser(u.id, reload),
    }).el);
  };

  async function openUser(id, reload) {
    drawerLoading('Customer');
    let d;
    try { d = await api('GET', `/users/${id}`); } catch (e) { closeDrawer(); toast(e.message, 'error'); return; }
    const u = d.user;
    const blockBtn = h('button', { class: `btn ${u.is_active ? 'danger' : 'success'}`, onclick: async (e) => {
      if (u.is_active) {
        const ok = await modal({ title: `Block ${u.full_name || 'this customer'}?`, text: 'They are logged out on every phone and cannot log in until you unblock them.', confirm: 'Block', danger: true });
        if (!ok) return;
      }
      const out = await act(e.currentTarget, () => api('PATCH', `/users/${u.id}`, { isActive: !u.is_active }), u.is_active ? 'Customer blocked.' : 'Customer unblocked.');
      if (out) { reload?.(); openUser(u.id, reload); }
    } }, icon(u.is_active ? 'block' : 'check', 'sm'), u.is_active ? 'Block' : 'Unblock');
    const msgBtn = h('button', { class: 'btn soft', onclick: async (e) => {
      const res = await modal({ title: `Message ${u.full_name || 'customer'}`, text: 'Shows in their app under Notifications.', confirm: 'Send',
        fields: [{ name: 'title', label: 'Title', max: 80 }, { name: 'body', label: 'Message', type: 'textarea', max: 400 }] });
      if (!res) return;
      await act(e.currentTarget, () => api('POST', '/notifications', { userId: u.id, title: res.title, body: res.body }), 'Message sent.');
    } }, icon('send', 'sm'), 'Send message');
    drawer({
      title: u.full_name || 'No name',
      subtitle: `Joined ${date(u.created_at)}`,
      head: h('div', { class: 'avatar', style: 'width:46px;height:46px;font-size:16px' }, initials(u.full_name)),
      body: [
        h('div', { class: 'chips' }, badge(u.is_active ? ['Active', 't-green'] : ['Blocked', 't-red'])),
        h('div', { class: 'facts' }, fact('Phone', phoneFmt(u.phone)), fact('Email', u.email), fact('Wallet balance', money(u.wallet_balance)), fact('Last login', ago(u.last_login_at))),
        h('div', {}, h('p', { class: 'section-title' }, `Bookings (${d.bookings.length})`),
          d.bookings.length ? h('div', { class: 'rows' }, d.bookings.map((b) => h('div', { class: 'row click', onclick: () => openBooking(b.id) },
            h('div', { class: 'thumb' }, icon(KIND[b.kind]?.[1] || 'bookings', 'sm')),
            h('div', { class: 'grow' }, h('b', {}, bookingTitle(b)), h('small', {}, `${b.reference} · ${date(b.created_at)}`)),
            h('div', { style: 'text-align:right' }, h('div', { class: 'num-cell', style: 'font-weight:600' }, money(b.total)), badge(BOOKING_STATUS[b.status])))))
            : h('div', { class: 'muted' }, 'No bookings yet.')),
        d.addresses.length ? h('div', {}, h('p', { class: 'section-title' }, 'Saved addresses'),
          h('div', { class: 'rows' }, d.addresses.map((a) => h('div', { class: 'row' }, h('div', { class: 'thumb' }, icon('pin', 'sm')),
            h('div', { class: 'grow' }, h('b', {}, `${a.label}${a.is_default ? ' · Default' : ''}`), h('small', {}, [a.full_address, a.city, a.postal_code].filter(Boolean).join(', '))))))) : null,
        d.wallet.length ? h('div', {}, h('p', { class: 'section-title' }, 'Wallet history'),
          h('div', { class: 'rows' }, d.wallet.map((w) => h('div', { class: 'row' }, h('div', { class: `thumb ${['debit', 'transfer_out'].includes(w.type) ? 't-red' : 't-green'}` }, icon('wallet', 'sm')),
            h('div', { class: 'grow' }, h('b', {}, w.description || w.type), h('small', {}, dateTime(w.created_at))),
            h('div', { class: 'num-cell', style: `font-weight:700;color:var(--${['debit', 'transfer_out'].includes(w.type) ? 'red' : 'green'})` }, `${['debit', 'transfer_out'].includes(w.type) ? '-' : '+'}${money(w.amount)}`))))) : null,
        d.tickets.length ? h('div', {}, h('p', { class: 'section-title' }, 'Support requests'),
          h('div', { class: 'rows' }, d.tickets.map((t) => h('div', { class: 'row' }, h('div', { class: 'grow' }, h('b', {}, t.subject), h('small', {}, `${t.reference} · ${date(t.created_at)}`)), badge(TICKET_STATUS[t.status]))))) : null,
      ],
      foot: [msgBtn, blockBtn],
    });
  }

  // ---------------------------------------------------------------- businesses
  const typeLabel = (t) => ({ shop: 'Shop', service: 'Services', event: 'Events' }[t] || t);
  const STEP_LABEL = { owner: 'Owner details', business: 'Business details', address: 'Full address', identity: 'Aadhaar', email: 'Verified email', photo: 'Business photo' };
  /** Account state for the list and the drawer: suspended wins, then approval. */
  const vendorBadge = (v) => (v.status !== 'active' ? ['Suspended', 't-red']
    : v.approval === 'pending' ? ['Waiting approval', 't-orange']
      : v.approval === 'incomplete' ? [`Profile ${v.profile_percent}%`, 't-gray']
        : ['Active', 't-green']);
  PAGES.vendors = (root) => {
    setTitle('Businesses', 'Shops, service providers and event organisers on Passwala Business.');
    root.append(listView({
      endpoint: '/vendors', key: 'vendors', searchPlaceholder: 'Search business, owner, phone or email', empty: 'No businesses yet.', emptyIcon: 'vendors',
      filters: [
        { type: 'chips', key: 'status', value: state.counts?.waitingVendors ? 'pending' : '', options: [['', 'All'], ['pending', 'Waiting approval'], ['incomplete', 'Profile incomplete'], ['active', 'Active'], ['suspended', 'Suspended']] },
        { type: 'select', key: 'type', value: '', label: 'Type', options: [['', 'All types'], ['shop', 'Shops'], ['service', 'Services'], ['event', 'Events']] },
      ],
      columns: [
        { label: 'Business', render: (v) => twoLine(v.business_name, v.owner_id ? `${v.full_name} · added business of ${v.owner_business || 'the owner'}` : v.full_name, v.photo_url ? h('img', { class: 'avatar', src: v.photo_url, alt: '' }) : h('div', { class: 'avatar' }, initials(v.business_name))) },
        { label: 'Type', hideSm: true, render: (v) => typeLabel(v.vendor_type) },
        { label: 'Phone', render: (v) => phoneFmt(v.phone) },
        { label: 'City', hideSm: true, render: (v) => v.city || '-' },
        { label: 'Joined', hideSm: true, render: (v) => date(v.created_at) },
        { label: 'Status', render: (v) => v.approval === 'pending' && v.status === 'active'
          ? h('div', {}, badge(vendorBadge(v)), h('small', { class: 'muted', style: 'display:block;margin-top:3px' }, `opens by itself at ${timeFmt.format(new Date(v.auto_approve_at))}`))
          : badge(vendorBadge(v)) },
      ],
      onRow: (v, reload) => openVendor(v.id, reload),
    }).el);
  };

  async function openVendor(id, reload) {
    drawerLoading('Business');
    let d;
    try { d = await api('GET', `/vendors/${id}`); } catch (e) { closeDrawer(); toast(e.message, 'error'); return; }
    const v = d.vendor;
    const active = v.status === 'active';
    const btn = h('button', { class: `btn ${active ? 'danger' : 'success'}`, onclick: async (e) => {
      let body = { status: active ? 'suspended' : 'active' };
      if (active) {
        const res = await modal({ title: `Suspend ${v.business_name}?`, text: 'They are logged out of Passwala Business and cannot log in.', confirm: 'Suspend', danger: true,
          fields: [{ name: 'hide', type: 'checkbox', label: 'Also hide their shops, services and events from customers', value: true }] });
        if (!res) return;
        body.hideListings = res.hide;
      }
      const out = await act(e.currentTarget, () => api('PATCH', `/vendors/${v.id}`, body));
      if (out) {
        toast(active ? `Suspended.${out.hiddenListings ? ` ${out.hiddenListings} listing(s) hidden.` : ''}` : 'Business is active again. They can turn their listings back on.');
        reload?.(); openVendor(v.id, reload);
      }
    } }, icon(active ? 'block' : 'check', 'sm'), active ? 'Suspend' : 'Activate');
    const approve = v.approval === 'pending' && active ? h('button', { class: 'btn success', onclick: async (e) => {
      const ok = await modal({ title: `Approve ${v.business_name}?`, text: 'Their Passwala Business app opens the dashboard. They can add shops, products, services and events.', confirm: 'Approve' });
      if (!ok) return;
      const out = await act(e.currentTarget, () => api('POST', `/vendors/${v.id}/approve`), 'Business approved.');
      if (out) {
        if (state.counts?.waitingVendors) setCounts({ ...state.counts, waitingVendors: state.counts.waitingVendors - 1 });
        reload?.(); openVendor(v.id, reload);
      }
    } }, icon('check', 'sm'), 'Approve') : null;
    const approvalBox = v.approval === 'pending'
      ? h('div', { class: 'note-box approve-box' }, h('b', {}, 'Waiting for your approval'),
        `Sent ${ago(v.submitted_at)}. If nobody approves it, it opens by itself at ${dateTime(v.auto_approve_at)}.`)
      : v.approval === 'incomplete'
        ? h('div', { class: 'note-box' }, h('b', {}, `Profile ${v.profile_percent}% done`),
          `Still missing: ${v.profile_missing.map((s) => STEP_LABEL[s] || s).join(', ')}. They can send it for approval when it is 100%.`)
        : v.approved_at ? h('div', { class: 'muted' }, `Approved ${v.approved_by === 'auto' ? 'automatically ' : ''}${ago(v.approved_at)}.`) : null;
    const listing = (ic, name, sub, on) => h('div', { class: 'row' }, h('div', { class: 'thumb' }, icon(ic, 'sm')),
      h('div', { class: 'grow' }, h('b', {}, name), h('small', {}, sub)), badge(on ? ['Live', 't-green'] : ['Hidden', 't-red']));
    const items = [
      ...d.shops.map((s) => listing('shops', s.name, [s.city, s.rating_count ? `★ ${s.rating} (${s.rating_count})` : null].filter(Boolean).join(' · '), s.is_active)),
      ...d.services.map((s) => listing('services', s.name, [s.city, money(s.base_price)].filter(Boolean).join(' · '), s.is_active)),
      ...d.events.map((e) => listing('events', e.title, `${dateTime(e.starts_at)}${e.total_seats ? ` · ${e.available_seats}/${e.total_seats} seats left` : ''}`, e.is_active)),
    ];
    drawer({
      title: v.business_name,
      subtitle: `${typeLabel(v.vendor_type)} · joined ${date(v.created_at)}`,
      head: v.photo_url ? h('img', { class: 'avatar', src: v.photo_url, alt: '', style: 'width:46px;height:46px' }) : h('div', { class: 'avatar', style: 'width:46px;height:46px;font-size:16px' }, initials(v.business_name)),
      body: [
        h('div', { class: 'chips' }, badge(vendorBadge(v)), v.email_verified_at ? badge(['Email verified', 't-blue']) : null, v.owner_id ? badge(['Added business', 't-purple']) : null),
        approvalBox,
        v.photo_url ? h('img', { class: 'vendor-photo', src: v.photo_url, alt: 'Business photo' }) : null,
        h('div', { class: 'facts' },
          fact('Owner', v.full_name), fact('Phone', phoneFmt(v.phone)), fact('Email', v.email),
          fact('GST number', v.gst_number), fact('Licence number', v.licence_number),
          fact('Aadhaar', v.aadhaar_last4 ? `XXXX XXXX ${v.aadhaar_last4}` : null),
          fact('Last login', ago(v.last_login_at))),
        h('div', {}, h('p', { class: 'section-title' }, 'Business address'),
          h('div', { class: 'note-box' }, v.address_line ? [v.address_line, [v.city, v.state, v.pincode].filter(Boolean).join(', ')].join('\n') : 'Not added yet.')),
        d.otherBusinesses?.length ? h('div', {}, h('p', { class: 'section-title' }, v.owner_id ? `Same owner's other businesses (${d.otherBusinesses.length})` : `Businesses added by this owner (${d.otherBusinesses.length})`),
          h('div', { class: 'rows' }, d.otherBusinesses.map((o) => h('div', { class: 'row click', onclick: () => openVendor(o.id, reload) },
            h('div', { class: 'thumb' }, icon(o.vendor_type === 'event' ? 'events' : o.vendor_type === 'service' ? 'services' : 'shops', 'sm')),
            h('div', { class: 'grow' }, h('b', {}, o.business_name), h('small', {}, [typeLabel(o.vendor_type), o.isMain ? 'Main account' : 'Added', o.city].filter(Boolean).join(' · '))),
            badge(vendorBadge(o)))))) : null,
        h('div', {}, h('p', { class: 'section-title' }, `Listings (${items.length})`), items.length ? h('div', { class: 'rows' }, items) : h('div', { class: 'muted' }, 'Nothing listed yet.')),
      ],
      foot: [approve, btn],
    });
  }

  // ---------------------------------------------------------------- listings
  function listingPage(kind, cfg) {
    PAGES[kind] = (root) => {
      setTitle(cfg.title, cfg.sub);
      root.append(listView({
        endpoint: `/${kind}`, key: 'items', searchPlaceholder: cfg.search, empty: cfg.empty, emptyIcon: kind,
        filters: cfg.filters,
        columns: [
          ...cfg.columns,
          { label: cfg.toggleLabel || 'Shown', render: (row) => cfg.toggle(row) },
        ],
        onRow: cfg.open,
      }).el);
    };
  }
  const showToggle = (kind, noun) => (row) => toggle(row.is_active, `Show this ${noun} to customers`, (on) =>
    act(null, () => api('PATCH', `/${kind}/${row.id}`, { isActive: on }), on ? `${noun[0].toUpperCase()}${noun.slice(1)} is shown to customers.` : `${noun[0].toUpperCase()}${noun.slice(1)} is hidden from customers.`).then(Boolean));
  const activeChips = { type: 'chips', key: 'active', value: '', options: [['', 'All'], ['true', 'Shown'], ['false', 'Hidden']] };
  const byVendor = (row) => row.vendor ? h('a', { href: '#', onclick: (e) => { e.preventDefault(); openVendor(row.vendor.id); } }, row.vendor.business_name) : h('span', { class: 'muted' }, 'Passwala');

  function openListing(title, imageUrl, ic, factsList, text) {
    drawer({
      title,
      body: [
        imageUrl && /^https:\/\//.test(imageUrl) ? h('img', { src: imageUrl, alt: '', style: 'width:100%;max-height:220px;object-fit:cover;border-radius:14px' }) : null,
        h('div', { class: 'facts' }, factsList),
        text ? h('div', {}, h('p', { class: 'section-title' }, 'Description'), h('div', { class: 'note-box' }, text)) : null,
      ],
      head: h('div', { class: 'thumb', style: 'width:46px;height:46px' }, icon(ic)),
    });
  }

  listingPage('shops', {
    title: 'Shops', sub: 'Every shop customers can order from.', search: 'Search shop, city, address or phone', empty: 'No shops yet.',
    filters: [activeChips],
    columns: [
      { label: 'Shop', render: (s) => twoLine(s.name, s.category?.name || '-', thumb(s.image_url, 'shops')) },
      { label: 'Business', hideSm: true, render: byVendor },
      { label: 'City', hideSm: true, render: (s) => s.city || '-' },
      { label: 'Rating', hideSm: true, render: (s) => (s.rating_count ? `★ ${s.rating} (${s.rating_count})` : h('span', { class: 'muted' }, 'No reviews')) },
    ],
    toggle: showToggle('shops', 'shop'),
    open: (s) => openListing(s.name, s.image_url, 'shops', [fact('Category', s.category?.name), fact('Phone', phoneFmt(s.phone)), fact('Address', [s.address, s.city].filter(Boolean).join(', ')),
      fact('Delivery fee', money(s.delivery_fee)), fact('Business', s.vendor?.business_name || 'Passwala'), fact('Added', date(s.created_at))], s.description),
  });
  listingPage('services', {
    title: 'Services', sub: 'Home and local services customers can book.', search: 'Search service, city or provider', empty: 'No services yet.',
    filters: [activeChips],
    columns: [
      { label: 'Service', render: (s) => twoLine(s.name, s.category?.name || '-', thumb(s.image_url, 'services')) },
      { label: 'Provider', hideSm: true, render: (s) => twoLine(s.provider_name || '-', phoneFmt(s.provider_phone)) },
      { label: 'Price', cls: 'num-cell', render: (s) => money(s.base_price) },
      { label: 'City', hideSm: true, render: (s) => s.city || '-' },
    ],
    toggle: showToggle('services', 'service'),
    open: (s) => openListing(s.name, s.image_url, 'services', [fact('Category', s.category?.name), fact('Provider', s.provider_name), fact('Phone', phoneFmt(s.provider_phone)),
      fact('Price', money(s.base_price)), fact('Duration', s.duration_min ? `${s.duration_min} min` : null), fact('City', s.city), fact('Business', s.vendor?.business_name || 'Passwala')], s.description),
  });
  listingPage('events', {
    title: 'Events', sub: 'Events customers can buy tickets for.', search: 'Search event, city, venue or organiser', empty: 'No events yet.',
    filters: [{ type: 'chips', key: 'when', value: '', options: [['', 'All'], ['upcoming', 'Upcoming'], ['past', 'Past']] }, { ...activeChips, type: 'select', label: 'Shown', options: [['', 'Shown & hidden'], ['true', 'Shown'], ['false', 'Hidden']] }],
    columns: [
      { label: 'Event', render: (e) => twoLine(e.title, [e.venue, e.city].filter(Boolean).join(', '), thumb(e.cover_image_url, 'events')) },
      { label: 'Date', render: (e) => twoLine(date(e.starts_at), timeFmt.format(new Date(e.starts_at))) },
      { label: 'Seats left', hideSm: true, cls: 'num-cell', render: (e) => (e.total_seats ? `${e.available_seats} / ${e.total_seats}` : 'No limit') },
      { label: 'Price', hideSm: true, cls: 'num-cell', render: (e) => (Number(e.price) ? money(e.price) : 'Free') },
    ],
    toggle: showToggle('events', 'event'),
    open: (e) => openListing(e.title, e.cover_image_url, 'events', [fact('Starts', dateTime(e.starts_at)), fact('Ends', e.ends_at ? dateTime(e.ends_at) : null),
      fact('Venue', [e.venue, e.city].filter(Boolean).join(', ')), fact('Organiser', e.organizer_name), fact('Contact', e.organizer_contact),
      fact('Ticket price', Number(e.price) ? money(e.price) : 'Free'), fact('Seats left', e.total_seats ? `${e.available_seats} of ${e.total_seats}` : 'No limit'),
      fact('Business', e.vendor?.business_name || 'Passwala')], e.description),
  });

  PAGES.products = (root) => {
    setTitle('Products', 'Items sold in shops.');
    root.append(listView({
      endpoint: '/products', key: 'items', searchPlaceholder: 'Search product', empty: 'No products yet.', emptyIcon: 'products',
      filters: [{ type: 'chips', key: 'inStock', value: '', options: [['', 'All'], ['true', 'In stock'], ['false', 'Out of stock']] }],
      columns: [
        { label: 'Product', render: (p) => twoLine(p.name, p.unit || '-', thumb(p.image_url, 'products')) },
        { label: 'Shop', hideSm: true, render: (p) => twoLine(p.shop?.name || '-', p.shop?.city || '') },
        { label: 'Price', cls: 'num-cell', render: (p) => h('div', {}, money(p.price), p.mrp && Number(p.mrp) > Number(p.price) ? h('div', { class: 'sub-text', style: 'text-decoration:line-through' }, money(p.mrp)) : null) },
        { label: 'In stock', render: (p) => toggle(p.in_stock, 'In stock', (on) => act(null, () => api('PATCH', `/products/${p.id}`, { inStock: on }), on ? 'Marked in stock.' : 'Marked out of stock.').then(Boolean)) },
      ],
    }).el);
  };


  // ---------------------------------------------------------------- wallet payments (own UPI)
  const WALLET_PAY_STATUS = { created: ['Not paid yet', 't-amber'], processing: ['Check bank', 't-blue'], succeeded: ['Approved', 't-green'], failed: ['Rejected', 't-red'], cancelled: ['Cancelled', 't-amber'], expired: ['Expired', 't-amber'] };
  PAGES.payments = (root) => {
    setTitle('Wallet payments', 'Customers paid your UPI ID and sent the UTR. Check it in your bank app, then approve.');
    root.append(listView({
      endpoint: '/payments', key: 'payments', empty: 'No payments here.', emptyIcon: 'wallet',
      searchPlaceholder: 'Search reference or UTR',
      filters: [{ type: 'chips', key: 'status', value: state.counts?.waitingPayments ? 'waiting' : '', options: [['waiting', 'Check bank'], ['succeeded', 'Approved'], ['failed', 'Rejected'], ['', 'All']] }],
      columns: [
        { label: 'Amount', cls: 'num-cell', render: (p) => twoLine(money(p.amount), p.reference) },
        { label: 'Customer', hideSm: true, render: (p) => twoLine(p.user?.full_name || 'Customer', phoneFmt(p.user?.phone)) },
        { label: 'UTR', hideSm: true, render: (p) => p.utr || '-' },
        { label: 'Sent', hideSm: true, render: (p) => ago(p.utr_submitted_at || p.created_at) },
        { label: 'Status', render: (p) => badge(WALLET_PAY_STATUS[p.status]) },
      ],
      onRow: (p, reload) => openPayment(p, reload),
    }).el);
  };

  function openPayment(p, reload) {
    const amount = h('input', { class: 'input', type: 'number', step: '0.01', placeholder: `Type ${p.amount} to approve` });
    const done = p.status === 'succeeded' || p.status === 'failed';
    const approve = h('button', { class: 'btn success', onclick: async (e) => {
      const out = await act(e.currentTarget, () => api('POST', `/payments/${p.id}/approve`, { amount: Number(amount.value) }), 'Approved. Wallet credited.');
      if (out) { closeDrawer(); reload?.(); refreshCounts(); }
    } }, 'Approve & add to wallet');
    const reject = h('button', { class: 'btn danger', onclick: async (e) => {
      const r = await modal({ title: 'Reject this payment?', text: 'The customer is told it could not be verified.', confirm: 'Reject', danger: true,
        fields: [{ name: 'reason', label: 'Reason (shown to the customer)', max: 200 }] });
      if (r && await act(e.currentTarget, () => api('POST', `/payments/${p.id}/reject`, { reason: r.reason }), 'Rejected.')) { closeDrawer(); reload?.(); refreshCounts(); }
    } }, 'Reject');
    drawer({
      title: money(p.amount), subtitle: `${p.reference} · ${dateTime(p.created_at)}`,
      head: h('div', { class: 'thumb', style: 'width:46px;height:46px' }, icon('wallet')),
      body: [
        h('div', { class: 'chips' }, badge(WALLET_PAY_STATUS[p.status])),
        h('div', { class: 'row' }, h('div', { class: 'avatar' }, initials(p.user?.full_name)),
          h('div', { class: 'grow' }, h('b', {}, p.user?.full_name || 'Customer'), h('small', {}, phoneFmt(p.user?.phone)))),
        h('div', {}, h('p', { class: 'section-title' }, 'UTR (bank reference)'), h('div', { class: 'note-box' }, p.utr || 'Not sent yet')),
        p.failure_reason ? h('div', {}, h('p', { class: 'section-title' }, 'Reason'), h('div', { class: 'note-box' }, p.failure_reason)) : null,
        !done && p.utr ? h('div', { class: 'note-box' }, `Open your bank / UPI app and find a credit of ${money(p.amount)} with this UTR. Only approve if both match.`) : null,
        !done && p.utr ? h('label', { class: 'field' }, 'Amount you received (₹)', amount) : null,
      ],
      foot: done ? null : [p.utr ? approve : null, reject],
    });
  }


  // ---------------------------------------------------------------- vendor payouts
  const PAYOUT_STATUS = { requested: ['Send money', 't-blue'], paid: ['Paid', 't-green'], rejected: ['Rejected', 't-red'] };
  PAGES.payouts = (root) => {
    setTitle('Vendor payouts', 'Businesses asked to withdraw their earnings. Send the money to their UPI ID, then mark it paid.');
    root.append(listView({
      endpoint: '/payouts', key: 'payouts', empty: 'No withdrawals here.', emptyIcon: 'wallet',
      searchPlaceholder: 'Search reference or UPI ID',
      filters: [{ type: 'chips', key: 'status', value: state.counts?.waitingPayouts ? 'requested' : '', options: [['requested', 'To pay'], ['paid', 'Paid'], ['rejected', 'Rejected'], ['', 'All']] }],
      columns: [
        { label: 'Amount', cls: 'num-cell', render: (p) => twoLine(money(p.amount), p.reference) },
        { label: 'Business', hideSm: true, render: (p) => twoLine(p.vendor?.business_name || 'Business', phoneFmt(p.vendor?.phone)) },
        { label: 'UPI ID', hideSm: true, render: (p) => p.upi_id },
        { label: 'Asked', hideSm: true, render: (p) => ago(p.created_at) },
        { label: 'Status', render: (p) => badge(PAYOUT_STATUS[p.status]) },
      ],
      onRow: (p, reload) => openPayout(p, reload),
    }).el);
  };

  function openPayout(p, reload) {
    const utr = h('input', { class: 'input', inputmode: 'numeric', maxlength: 12, placeholder: '12 digit UTR of your transfer' });
    const open = p.status === 'requested';
    const paid = h('button', { class: 'btn success', onclick: async (e) => {
      const out = await act(e.currentTarget, () => api('POST', `/payouts/${p.id}/paid`, { utr: utr.value.trim() }), 'Marked paid.');
      if (out) { closeDrawer(); reload?.(); refreshCounts(); }
    } }, 'I sent it: mark paid');
    const reject = h('button', { class: 'btn danger', onclick: async (e) => {
      const r = await modal({ title: 'Reject this withdrawal?', text: 'The amount goes back to the business balance.', confirm: 'Reject', danger: true,
        fields: [{ name: 'note', label: 'Reason (shown in their history)', max: 200 }] });
      if (r && await act(e.currentTarget, () => api('POST', `/payouts/${p.id}/reject`, { note: r.note }), 'Rejected. Balance returned.')) { closeDrawer(); reload?.(); refreshCounts(); }
    } }, 'Reject');
    drawer({
      title: money(p.amount), subtitle: `${p.reference} · ${dateTime(p.created_at)}`,
      head: h('div', { class: 'thumb', style: 'width:46px;height:46px' }, icon('wallet')),
      body: [
        h('div', { class: 'chips' }, badge(PAYOUT_STATUS[p.status])),
        h('div', { class: 'row' }, h('div', { class: 'avatar' }, initials(p.vendor?.business_name)),
          h('div', { class: 'grow' }, h('b', {}, p.vendor?.business_name || 'Business'), h('small', {}, `${p.vendor?.full_name || ''} · ${phoneFmt(p.vendor?.phone)}`))),
        h('div', {}, h('p', { class: 'section-title' }, 'Send to this UPI ID'), h('div', { class: 'note-box', style: 'font-weight:700' }, p.upi_id)),
        p.utr ? h('div', {}, h('p', { class: 'section-title' }, 'UTR'), h('div', { class: 'note-box' }, p.utr)) : null,
        p.note ? h('div', {}, h('p', { class: 'section-title' }, 'Note'), h('div', { class: 'note-box' }, p.note)) : null,
        open ? h('label', { class: 'field' }, 'UTR after you pay', utr) : null,
      ],
      foot: open ? [paid, reject] : null,
    });
  }

  // ---------------------------------------------------------------- support
  PAGES.tickets = (root) => {
    setTitle('Support', 'Requests and reports sent from the customer app.');
    root.append(listView({
      endpoint: '/tickets', key: 'tickets', empty: 'No requests here.', emptyIcon: 'tickets',
      filters: [{ type: 'chips', key: 'status', value: 'unresolved', options: [['unresolved', 'Need a reply'], ['resolved', 'Resolved'], ['', 'All']] }],
      columns: [
        { label: 'Request', render: (t) => twoLine(t.subject, t.reference) },
        { label: 'Customer', hideSm: true, render: (t) => twoLine(t.user?.full_name || 'Customer', phoneFmt(t.user?.phone)) },
        { label: 'Sent', hideSm: true, render: (t) => ago(t.created_at) },
        { label: 'Status', render: (t) => badge(TICKET_STATUS[t.status]) },
      ],
      onRow: (t, reload) => openTicket(t, reload),
    }).el);
  };

  function openTicket(t, reload) {
    const reply = h('textarea', { class: 'input', placeholder: 'Write a reply. The customer sees it in their notifications.', maxlength: 1000 });
    const save = (status, label, cls) => h('button', { class: `btn ${cls}`, onclick: async (e) => {
      const text = reply.value.trim();
      if (!text && !status) { toast('Write a reply first.', 'error'); reply.focus(); return; }
      const out = await act(e.currentTarget, () => api('PATCH', `/tickets/${t.id}`, { ...(status ? { status } : {}), ...(text ? { reply: text } : {}) }),
        status === 'resolved' ? 'Marked resolved. The customer is told.' : 'Reply sent.');
      if (out) { reload?.(); refreshCounts(); openTicket(out.ticket, reload); }
    } }, label);
    drawer({
      title: t.subject,
      subtitle: `${t.reference} · ${dateTime(t.created_at)}`,
      head: h('div', { class: 'thumb', style: 'width:46px;height:46px' }, icon('tickets')),
      body: [
        h('div', { class: 'chips' }, badge(TICKET_STATUS[t.status])),
        h('div', { class: 'row click', onclick: () => t.user && openUser(t.user.id) },
          h('div', { class: 'avatar' }, initials(t.user?.full_name)),
          h('div', { class: 'grow' }, h('b', {}, t.user?.full_name || 'Customer'), h('small', {}, [phoneFmt(t.user?.phone), t.user?.email].filter(Boolean).join(' · '))), icon('right', 'sm')),
        h('div', {}, h('p', { class: 'section-title' }, 'Message'), h('div', { class: 'note-box' }, t.description)),
        t.admin_reply ? h('div', {}, h('p', { class: 'section-title' }, 'Last reply'), h('div', { class: 'note-box', style: 'background:var(--orange-soft);border-color:var(--orange-line)' }, t.admin_reply)) : null,
        h('label', { class: 'field' }, 'Reply', reply),
      ],
      foot: [
        save(t.status === 'open' ? 'in_progress' : null, 'Send reply', 'primary'),
        t.status !== 'resolved' ? save('resolved', 'Send & resolve', 'success') : save('open', 'Re-open', 'ghost'),
      ],
    });
  }

  PAGES.reviews = (root) => {
    setTitle('Reviews', 'What customers wrote. Remove spam or abuse.');
    root.append(listView({
      endpoint: '/reviews', key: 'reviews', empty: 'No reviews yet.', emptyIcon: 'reviews',
      filters: [
        { type: 'chips', key: 'rating', value: '', options: [['', 'All'], ['1', '★ 1'], ['2', '★ 2'], ['3', '★ 3'], ['4', '★ 4'], ['5', '★ 5']] },
        { type: 'select', key: 'type', value: '', label: 'For', options: [['', 'Everything'], ['shop', 'Shops'], ['product', 'Products'], ['service', 'Services'], ['event', 'Events']] },
      ],
      columns: [
        { label: 'Review', render: (r) => h('div', { style: 'max-width:420px' },
          h('div', { style: 'color:var(--orange);letter-spacing:1px' }, '★'.repeat(r.rating), h('span', { style: 'color:#e5ddd6' }, '★'.repeat(5 - r.rating))),
          r.title ? h('div', { class: 'main-text' }, r.title) : null,
          h('div', { class: 'sub-text', style: 'white-space:normal' }, r.comment || 'No comment.')) },
        { label: 'For', hideSm: true, render: (r) => twoLine(r.targetName || 'Removed', r.target_type) },
        { label: 'By', hideSm: true, render: (r) => twoLine(r.user?.full_name || 'Customer', ago(r.created_at)) },
        { label: '', render: (r, reload) => h('button', { class: 'btn danger sm', onclick: async (e) => {
          const ok = await modal({ title: 'Delete this review?', text: 'It is removed from the app and the rating is worked out again.', confirm: 'Delete', danger: true });
          if (ok && await act(e.currentTarget, () => api('DELETE', `/reviews/${r.id}`), 'Review deleted.')) reload();
        } }, icon('trash', 'sm'), 'Delete') },
      ],
    }).el);
  };

  // ---------------------------------------------------------------- categories
  PAGES.categories = (root) => {
    let kind = 'shop';
    const body = h('tbody');
    const add = h('button', { class: 'btn primary', onclick: () => edit(null) }, icon('plus', 'sm'), 'Add category');
    setTitle('Categories', 'What vendors pick and customers browse by.', add);
    const chips = h('div', { class: 'chips' }, [['shop', 'Shops'], ['service', 'Services'], ['event', 'Events']].map(([k, label]) =>
      h('button', { class: `chip${k === kind ? ' on' : ''}`, 'data-v': k, onclick: () => { kind = k; chips.querySelectorAll('.chip').forEach((c) => c.classList.toggle('on', c.dataset.v === k)); load(); } }, label)));
    root.append(h('section', { class: 'card' }, h('div', { class: 'card-head' }, chips),
      h('div', { class: 'table-wrap' }, h('table', {}, h('thead', {}, h('tr', {}, h('th', {}, 'Name'), h('th', { class: 'hide-sm' }, 'App icon'), h('th', {}, 'Order'), h('th', {}, 'Shown'), h('th', {}, ''))), body))));
    async function load() {
      body.replaceChildren(h('tr', {}, h('td', { colspan: 5 }, h('div', { class: 'skeleton', style: 'height:30px' }))));
      try {
        const rows = (await api('GET', `/categories?kind=${kind}`)).categories;
        body.replaceChildren(...(rows.length ? rows.map((c) => h('tr', {},
          h('td', {}, h('div', { class: 'main-text' }, c.name)),
          h('td', { class: 'hide-sm' }, h('code', {}, c.icon || '-')),
          h('td', { class: 'num-cell' }, c.sort_order),
          h('td', {}, toggle(c.is_active, 'Shown in the apps', (on) => act(null, () => api('PATCH', `/categories/${c.id}`, { isActive: on }), on ? 'Category shown.' : 'Category hidden.').then(Boolean))),
          h('td', {}, h('button', { class: 'btn ghost sm', onclick: () => edit(c) }, 'Edit'))))
          : [h('tr', {}, h('td', { colspan: 5 }, h('div', { class: 'empty' }, 'No categories yet.')))]));
      } catch (e) { body.replaceChildren(h('tr', {}, h('td', { colspan: 5 }, h('div', { class: 'empty' }, e.message)))); }
    }
    async function edit(c) {
      const res = await modal({
        title: c ? `Edit ${c.name}` : `New ${kind} category`, confirm: c ? 'Save' : 'Add',
        text: 'Icon is a Material icon name used by the apps, e.g. local_grocery_store, spa, celebration.',
        fields: [
          { name: 'name', label: 'Name', value: c?.name || '', max: 40 },
          { name: 'icon', label: 'App icon name', value: c?.icon || '', max: 40 },
          { name: 'sortOrder', label: 'Order (smaller shows first)', type: 'number', value: c?.sort_order ?? 0 },
        ],
      });
      if (!res) return;
      const body2 = { name: res.name, icon: res.icon || undefined, sortOrder: Number(res.sortOrder) || 0 };
      const out = await act(null, () => (c ? api('PATCH', `/categories/${c.id}`, body2) : api('POST', '/categories', { ...body2, kind })), c ? 'Category saved.' : 'Category added.');
      if (out) load();
    }
    load();
  };

  // ---------------------------------------------------------------- festivals
  const FEST_THEMES = [
    ['saffron', 'Saffron'], ['marigold', 'Marigold'], ['rose', 'Rose'], ['royal', 'Royal'],
    ['leaf', 'Leaf'], ['sky', 'Sky'], ['tricolour', 'Tricolour'],
  ];
  // Pictures bundled in the customer app (same files in /festivals/).
  const FEST_ART = ['diwali', 'uttarayan', 'holi', 'navratri', 'janmashtami', 'ganesh', 'raksha', 'republic', 'independence',
    'vasant', 'shivratri', 'ramnavami', 'gandhi', 'dussehra', 'dhanteras', 'saalmubarak', 'bhaidooj', 'christmas', 'newyear', 'celebrate'];
  const festArt = (key, cls) => h('img', { class: cls, src: `festivals/${key}.png`, alt: '' });
  const festDot = (f) => h('div', { class: `fest-dot fest-${f.theme || 'saffron'}` }, f.art ? festArt(f.art, 'fest-dot-art') : f.emoji);
  const festDays = (f) => (f.starts_on === f.ends_on ? date(f.starts_on) : `${date(f.starts_on)} to ${date(f.ends_on)}`);

  /** The card exactly as the customer app shows it on Home. */
  function festivalCard(f) {
    return h('div', { class: `fest-card fest-${f.theme || 'saffron'}${f.art ? ' has-art' : ''}` },
      h('div', { class: 'fest-glow' }),
      f.art ? null : h('div', { class: 'fest-emoji' }, f.emoji || '🎉'),
      h('div', { class: 'grow' },
        h('div', { class: 'fest-kicker' }, 'PASSWALA WISHES YOU'),
        h('div', { class: 'fest-greet' }, `${f.greeting || 'Happy Festival'}, Asha!`),
        h('div', { class: 'fest-msg' }, f.message || 'Your wishes show here.')),
      f.art ? festArt(f.art, 'fest-art') : null,
      h('div', { class: 'fest-x' }, '×'));
  }

  PAGES.festivals = (root) => {
    let when = 'upcoming';
    const list = h('div', { class: 'fest-list' });
    const add = h('button', { class: 'btn primary', onclick: () => edit(null) }, icon('plus', 'sm'), 'Add festival');
    setTitle('Festivals', 'A greeting card on the customer app\'s Home on festival days.', add);
    const chips = h('div', { class: 'chips' }, [['upcoming', 'Today & upcoming'], ['past', 'Past'], ['all', 'All']].map(([k, label]) =>
      h('button', { class: `chip${k === when ? ' on' : ''}`, 'data-v': k, onclick: () => { when = k; chips.querySelectorAll('.chip').forEach((c) => c.classList.toggle('on', c.dataset.v === k)); load(); } }, label)));
    root.append(h('section', { class: 'card' },
      h('div', { class: 'card-head' }, chips, h('span', { class: 'muted', style: 'margin-left:auto' }, 'Dates for Diwali, Holi, Navratri change every year: add next year\'s here.')),
      list));
    async function load() {
      list.replaceChildren(h('div', { class: 'skeleton', style: 'height:64px;margin:16px' }));
      try {
        const out = await api('GET', `/festivals?when=${when}`);
        const today = out.today;
        list.replaceChildren(...(out.festivals.length ? out.festivals.map((f) => {
          const live = f.is_active && f.starts_on <= today && f.ends_on >= today;
          return h('div', { class: 'fest-row' },
            festDot(f),
            h('div', { class: 'grow' },
              h('div', { class: 'main-text' }, f.name, live ? h('span', { class: 'badge t-green', style: 'margin-left:8px' }, 'Showing today') : null),
              h('div', { class: 'sub-text' }, `${f.greeting} · ${festDays(f)}`)),
            toggle(f.is_active, 'Show in the app', (on) => act(null, () => api('PATCH', `/festivals/${f.id}`, { isActive: on }), on ? 'Festival on.' : 'Festival off.').then(Boolean)),
            h('button', { class: 'btn ghost sm', onclick: () => edit(f) }, 'Edit'));
        }) : [h('div', { class: 'empty' }, when === 'past' ? 'No past festivals.' : 'No festivals coming up. Add one.')]));
      } catch (e) { list.replaceChildren(h('div', { class: 'empty' }, e.message)); }
    }

    function edit(f) {
      const v = f ? { ...f } : { name: '', greeting: '', message: '', emoji: '🎉', theme: 'saffron', art: 'celebrate', starts_on: '', ends_on: '' };
      const preview = h('div');
      const sync = () => preview.replaceChildren(festivalCard(v));
      const input = (key, label, attrs = {}) => {
        const el = h(attrs.tag || 'input', { class: 'input', value: v[key] ?? '', ...attrs, tag: null });
        if (attrs.tag === 'textarea') el.value = v[key] ?? '';
        el.addEventListener('input', () => { v[key] = el.value; if (key === 'starts_on' && (!v.ends_on || v.ends_on < el.value)) { v.ends_on = el.value; endEl.value = el.value; } sync(); });
        return [h('label', { class: 'field' }, label, el), el];
      };
      const [nameF] = input('name', 'Festival name', { maxlength: 60, placeholder: 'e.g. Diwali' });
      const [greetF] = input('greeting', 'Greeting (the customer\'s name is added after it)', { maxlength: 60, placeholder: 'e.g. Happy Diwali' });
      const [msgF] = input('message', 'Message', { tag: 'textarea', maxlength: 200, placeholder: 'e.g. May the festival of lights bring joy to your home.' });
      const [emojiF] = input('emoji', 'Emoji', { maxlength: 8, placeholder: '🪔' });
      const [startF] = input('starts_on', 'From', { type: 'date' });
      const [endF, endEl] = input('ends_on', 'To (same day for one day)', { type: 'date' });
      const swatches = h('div', { class: 'fest-swatches' }, FEST_THEMES.map(([k, label]) => h('button', {
        type: 'button', class: `fest-swatch fest-${k}${v.theme === k ? ' on' : ''}`, title: label, 'aria-label': label,
        onclick: (e) => { v.theme = k; swatches.querySelectorAll('.fest-swatch').forEach((s) => s.classList.toggle('on', s === e.currentTarget)); sync(); },
      })));
      const arts = h('div', { class: 'fest-arts' },
        h('button', { type: 'button', class: `fest-pick none${v.art ? '' : ' on'}`, 'data-art': '', title: 'No picture: show the emoji' }, 'Emoji'),
        FEST_ART.map((k) => h('button', { type: 'button', class: `fest-pick${v.art === k ? ' on' : ''}`, 'data-art': k, title: k, 'aria-label': k }, festArt(k, ''))));
      arts.addEventListener('click', (e) => {
        const b = e.target.closest('.fest-pick');
        if (!b) return;
        v.art = b.dataset.art || null;
        arts.querySelectorAll('.fest-pick').forEach((x) => x.classList.toggle('on', x === b));
        sync();
      });
      const save = h('button', { class: 'btn primary', onclick: async (e) => {
        const body = { name: v.name, greeting: v.greeting, message: v.message, emoji: v.emoji, theme: v.theme, art: v.art || null, startsOn: v.starts_on, endsOn: v.ends_on || v.starts_on };
        const out = await act(e.currentTarget, () => (f ? api('PATCH', `/festivals/${f.id}`, body) : api('POST', '/festivals', body)), f ? 'Festival saved.' : 'Festival added.');
        if (out) { closeDrawer(); load(); }
      } }, f ? 'Save' : 'Add festival');
      const del = f ? h('button', { class: 'btn danger', onclick: async (e) => {
        const ok = await modal({ title: `Delete ${f.name}?`, text: 'The card will not show on these dates.', confirm: 'Delete', danger: true });
        if (ok && await act(e.currentTarget, () => api('DELETE', `/festivals/${f.id}`), 'Festival deleted.')) { closeDrawer(); load(); }
      } }, icon('trash', 'sm'), 'Delete') : null;
      sync();
      drawer({
        title: f ? f.name : 'New festival', subtitle: f ? festDays(f) : 'Shows on the Home screen on these days',
        head: festDot(v),
        body: h('div', { style: 'display:grid;gap:14px' },
          h('p', { class: 'section-title', style: 'margin:0' }, 'Preview in the app'), preview,
          h('div', { class: 'field' }, 'Picture', arts),
          nameF, greetF, msgF,
          h('div', { class: 'grid-2', style: 'gap:12px' }, startF, endF),
          h('div', { class: 'grid-2', style: 'gap:12px;align-items:end' }, emojiF,
            h('div', { class: 'field' }, 'Colour', swatches))),
        foot: [save, del],
      });
    }
    load();
  };

  // ---------------------------------------------------------------- messages
  PAGES.messages = (root) => {
    setTitle('Send message', 'A notification in every customer\'s app.');
    const title = h('input', { class: 'input', maxlength: 80, placeholder: 'e.g. Diwali offer is live' });
    const body = h('textarea', { class: 'input', maxlength: 400, placeholder: 'e.g. Get 10% off on groceries from shops near you this week.' });
    const cat = h('select', { class: 'select', style: 'width:100%' }, h('option', { value: 'offers' }, 'Offer'), h('option', { value: 'general' }, 'News / update'));
    const preview = h('div', { class: 'row', style: 'background:#fff;border:1px solid var(--line);border-radius:16px;padding:14px;box-shadow:var(--shadow)' },
      h('div', { class: 'brand-mark', style: 'width:42px;height:42px' }, h('img', { src: 'logo.png', alt: '' })),
      h('div', { class: 'grow' }, h('b', { id: 'pv-title' }, 'Title'), h('small', { id: 'pv-body', style: 'white-space:normal;display:block' }, 'Your message')));
    const sync = () => { $('#pv-title').textContent = title.value || 'Title'; $('#pv-body').textContent = body.value || 'Your message'; };
    title.addEventListener('input', sync); body.addEventListener('input', sync);
    const send = h('button', { class: 'btn primary', onclick: async (e) => {
      if (!title.value.trim() || !body.value.trim()) { toast('Write a title and a message.', 'error'); return; }
      const ok = await modal({ title: 'Send to all customers?', text: 'Every active customer gets this in their app. This cannot be undone.', confirm: 'Send to all' });
      if (!ok) return;
      const out = await act(e.currentTarget, () => api('POST', '/notifications', { to: 'all', title: title.value, body: body.value, category: cat.value }));
      if (out) { toast(`Sent to ${num(out.sent)} customer${out.sent === 1 ? '' : 's'}.`); title.value = ''; body.value = ''; sync(); }
    } }, icon('send', 'sm'), 'Send to all customers');
    root.append(h('div', { class: 'grid-2' },
      h('section', { class: 'card' }, h('div', { class: 'card-head' }, h('h3', {}, 'Message')),
        h('div', { class: 'card-body', style: 'display:grid;gap:14px' },
          h('label', { class: 'field' }, 'Title', title), h('label', { class: 'field' }, 'Message', body), h('label', { class: 'field' }, 'Type', cat),
          h('div', {}, send),
          h('p', { class: 'muted', style: 'margin:0;font-size:12.5px' }, 'To message one person, open them in Customers and press Send message.'))),
      h('section', { class: 'card' }, h('div', { class: 'card-head' }, h('h3', {}, 'Preview')), h('div', { class: 'card-body' }, preview))));
  };

  // ---------------------------------------------------------------- team
  PAGES.team = (root) => {
    if (state.admin.role !== 'owner') { location.hash = '#/dashboard'; return; }
    const add = h('button', { class: 'btn primary', onclick: async () => {
      const res = await modal({ title: 'Add an admin', text: 'Staff can do everything except manage admins.', confirm: 'Add',
        fields: [{ name: 'name', label: 'Name' }, { name: 'email', label: 'Email', type: 'email' }, { name: 'password', label: 'Password (8+ characters, a letter and a number)', type: 'password', max: 72 },
          { name: 'owner', type: 'checkbox', label: 'Make them an owner too', value: false }] });
      if (!res) return;
      const out = await act(null, () => api('POST', '/admins', { name: res.name, email: res.email, password: res.password, role: res.owner ? 'owner' : 'staff' }), 'Admin added. Share the password with them safely.');
      if (out) loadTeam();
    } }, icon('plus', 'sm'), 'Add admin');
    setTitle('Team & activity', 'Who can use this panel, and what they changed.', add);
    const team = h('div', { class: 'rows card-body' });
    const log = h('div', { class: 'rows card-body' });
    root.append(h('div', { class: 'grid-2' },
      h('section', { class: 'card' }, h('div', { class: 'card-head' }, h('h3', {}, 'Recent activity')), log),
      h('section', { class: 'card' }, h('div', { class: 'card-head' }, h('h3', {}, 'Admins')), team)));
    async function loadTeam() {
      try {
        const admins = (await api('GET', '/admins')).admins;
        team.replaceChildren(...admins.map((a) => h('div', { class: 'row' },
          h('div', { class: 'avatar' }, initials(a.name)),
          h('div', { class: 'grow' }, h('b', {}, `${a.name}${a.id === state.admin.id ? ' (you)' : ''}`), h('small', {}, `${a.email} · ${a.role} · last login ${ago(a.lastLoginAt)}`)),
          a.id === state.admin.id ? badge(['Owner', 't-orange']) : toggle(a.isActive, 'Can log in', (on) => act(null, () => api('PATCH', `/admins/${a.id}`, { isActive: on }), on ? 'Admin can log in again.' : 'Admin turned off and logged out.').then(Boolean)))));
      } catch (e) { team.replaceChildren(h('div', { class: 'empty' }, e.message)); }
    }
    const ACTIONS = {
      login: 'Logged in', block_user: 'Blocked a customer', unblock_user: 'Unblocked a customer', suspend_vendor: 'Suspended a business', approve_vendor: 'Approved a business', activate_vendor: 'Activated a business',
      hide_shop: 'Hid a shop', show_shop: 'Showed a shop', hide_service: 'Hid a service', show_service: 'Showed a service', hide_event: 'Hid an event', show_event: 'Showed an event',
      product_in_stock: 'Marked in stock', product_out_of_stock: 'Marked out of stock', booking_confirmed: 'Confirmed a booking', booking_in_progress: 'Started a booking',
      booking_completed: 'Completed a booking', booking_cancelled: 'Cancelled a booking', update_ticket: 'Answered a request', delete_review: 'Deleted a review',
      add_category: 'Added a category', add_festival: 'Added a festival', update_festival: 'Changed a festival', delete_festival: 'Deleted a festival', update_category: 'Changed a category', send_notification: 'Sent a message', add_admin: 'Added an admin', update_admin: 'Changed an admin',
      change_password: 'Changed password', update_login_security: 'Changed login code numbers', update_whatsapp_api: 'Changed the WhatsApp API', reset_whatsapp_api: 'WhatsApp API back to server settings',
    };
    api('GET', '/audit').then(({ entries }) => {
      log.replaceChildren(...(entries.length ? entries.map((e) => {
        const d = e.details || {};
        const what = d.name || d.business || d.reference || d.title || d.email || d.phone || '';
        return h('div', { class: 'row' }, h('div', { class: 'thumb' }, icon('list', 'sm')),
          h('div', { class: 'grow' }, h('b', {}, `${ACTIONS[e.action] || e.action}${what ? `: ${what}` : ''}`), h('small', {}, `${e.admin_email || 'admin'} · ${dateTime(e.created_at)}`)));
      }) : [h('div', { class: 'empty' }, 'Nothing yet.')]));
    }).catch((e) => log.replaceChildren(h('div', { class: 'empty' }, e.message)));
    loadTeam();
  };

  // ---------------------------------------------------------------- settings
  const PROVIDER_NAMES = {
    evolution: 'Evolution API', ultramsg: 'UltraMsg', twilio: 'Twilio WhatsApp', n8n: 'n8n webhook',
    fast2sms: 'Fast2SMS (SMS, codes only)', '2factor': '2Factor (SMS, codes only)', mock: 'Off (nothing is sent)',
  };
  const KEY_NAMES = {
    EVOLUTION_API_URL: 'API URL', EVOLUTION_INSTANCE: 'Instance name', EVOLUTION_API_KEY: 'API key',
    ULTRAMSG_INSTANCE_ID: 'Instance ID', ULTRAMSG_TOKEN: 'Token',
    TWILIO_ACCOUNT_SID: 'Account SID', TWILIO_AUTH_TOKEN: 'Auth token', TWILIO_WHATSAPP_NUMBER: 'WhatsApp number (with +country code)',
    N8N_WHATSAPP_WEBHOOK_URL: 'Webhook URL', FAST2SMS_API_KEY: 'API key', TWOFACTOR_API_KEY: 'API key',
  };

  /** A list of mobile numbers with add and remove. */
  function phoneEditor(start, name) {
    const items = [...start];
    const chips = h('div', { class: 'chips' });
    const input = h('input', { class: 'input', inputmode: 'numeric', maxlength: 14, placeholder: '10 digit mobile number', 'aria-label': `Add ${name}` });
    const err = h('div', { class: 'error-text' });
    function draw() {
      chips.replaceChildren(...(items.length ? items.map((p) => h('span', { class: 'chip on phone-chip' }, `+91 ${p}`,
        h('button', { type: 'button', class: 'chip-x', title: 'Remove', 'aria-label': `Remove ${p}`, onclick: () => { items.splice(items.indexOf(p), 1); draw(); } }, '×')))
        : [h('span', { class: 'muted' }, 'No numbers yet')]));
    }
    function addOne() {
      const p = input.value.replace(/\D/g, '').replace(/^91(?=\d{10}$)/, '');
      if (!/^[6-9]\d{9}$/.test(p)) { err.textContent = 'Enter a 10 digit mobile number starting with 6, 7, 8 or 9.'; return; }
      if (!items.includes(p)) {
        if (items.length >= 5) { err.textContent = 'At most 5 numbers.'; return; }
        items.push(p);
      }
      input.value = ''; err.textContent = '';
      draw();
    }
    input.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); addOne(); } });
    draw();
    return {
      el: h('div', { style: 'display:grid;gap:8px' }, chips,
        h('div', { class: 'inline-add' }, input, h('button', { type: 'button', class: 'btn soft', onclick: addOne }, icon('plus', 'sm'), 'Add')), err),
      get: () => [...items],
    };
  }

  PAGES.settings = (root) => {
    if (state.admin.role !== 'owner') { location.hash = '#/dashboard'; return; }
    setTitle('Login & WhatsApp', 'Who gets the login code and alerts, and the WhatsApp API for all apps.');
    root.append(h('div', { class: 'empty' }, 'Loading…'));
    api('GET', '/settings').then((s) => {
      root.replaceChildren();
      if (!s.ready) {
        root.append(h('section', { class: 'card' }, h('div', { class: 'card-body' },
          h('h3', {}, 'One step left'),
          h('p', { class: 'muted' }, 'Run admin/backend/database/admin_schema.sql in Supabase (SQL Editor), then open this page again.'))));
        return;
      }
      root.append(h('div', { class: 'grid-2 settings-grid' }, securityCard(s.security), whatsappCard(s.whatsapp, s.security)));
    }).catch((e) => root.replaceChildren(h('div', { class: 'empty' }, e.message)));
  };

  function securityCard(sec) {
    const otp = phoneEditor(sec.otpPhones, 'login code number');
    const alerts = phoneEditor(sec.alertPhones, 'alert number');
    const save = h('button', { class: 'btn primary', type: 'button' }, icon('check', 'sm'), 'Save numbers');
    save.addEventListener('click', async () => {
      const otpPhones = otp.get();
      const changed = otpPhones.join() !== sec.otpPhones.join();
      if (changed && otpPhones.length) {
        const ok = await modal({ title: 'Change login code numbers?', confirm: 'Save',
          text: `The next login will need the code sent to ${otpPhones.map((p) => `+91 ${p}`).join(', ')}. Send a test message first, so you are sure WhatsApp reaches these numbers.` });
        if (!ok) return;
      }
      if (changed && !otpPhones.length) {
        const ok = await modal({ title: 'Turn off the login code?', danger: true, confirm: 'Turn off',
          text: 'Without a number, only the password is asked at login. This is less safe.' });
        if (!ok) return;
      }
      const out = await act(save, () => api('PUT', '/settings/security', { otpPhones, alertPhones: alerts.get() }), 'Numbers saved.');
      if (out) { sec.otpPhones = out.security.otpPhones; sec.alertPhones = out.security.alertPhones; }
    });
    const warn = sec.otpPhones.length && sec.codeActive === false
      ? h('div', { class: 'status-line t-red' }, icon('x', 'sm'), h('span', {}, h('b', {}, 'Login code is not working yet: '),
        'no WhatsApp API is set, so only the password is asked. Save the WhatsApp API on the right, then the code starts.'))
      : null;
    return h('section', { class: 'card' },
      h('div', { class: 'card-head' }, h('h3', {}, 'Login security')),
      h('div', { class: 'card-body', style: 'display:grid;gap:18px' },
        warn,
        h('div', { class: 'setting-block' },
          h('b', {}, 'Login code numbers'),
          h('small', { class: 'muted' }, 'After the password, a 6 digit code is sent on WhatsApp to these numbers. Only someone with the code can log in.'),
          otp.el),
        h('div', { class: 'setting-block' },
          h('b', {}, 'Alert numbers'),
          h('small', { class: 'muted' }, 'A WhatsApp alert is sent here on every admin login, and when a login is locked after 5 wrong passwords.'),
          alerts.el),
        h('div', {}, save)));
  }

  function whatsappCard(wa, sec) {
    const provider = h('select', { class: 'select', 'aria-label': 'Provider' },
      Object.keys(wa.providers).map((p) => h('option', { value: p }, PROVIDER_NAMES[p] || p)));
    provider.value = wa.savedProvider || wa.provider;
    const fieldsBox = h('div', { style: 'display:grid;gap:12px' });
    const inputs = {};
    const status = h('div', { class: 'status-line' });
    const reset = h('button', { class: 'btn ghost', type: 'button' }, 'Use server settings');
    function drawStatus() {
      status.replaceChildren(icon(wa.provider === 'mock' ? 'x' : 'check', 'sm'),
        h('span', {}, 'In use now: ', h('b', {}, PROVIDER_NAMES[wa.provider] || wa.provider),
          wa.source === 'admin' ? ' (saved here)' : ' (from the server settings on Render)'));
      status.className = `status-line ${wa.provider === 'mock' ? 't-red' : 't-green'}`;
      reset.hidden = wa.source !== 'admin';
    }
    function drawFields() {
      const keys = wa.providers[provider.value] || [];
      for (const k of Object.keys(inputs)) delete inputs[k];
      fieldsBox.replaceChildren(...(keys.length ? keys.map((k) => {
        const f = wa.fields[k] || {};
        const keep = f.saved ? `Saved ${f.hint || ''} · leave blank to keep` : f.inServerSettings ? 'Set on Render · leave blank to use it' : '';
        const input = h('input', { class: 'input', type: f.secret ? 'password' : 'text', autocomplete: 'off', value: f.value || '', placeholder: keep || KEY_NAMES[k] || k, maxlength: 500 });
        inputs[k] = input;
        return h('label', { class: 'field' }, KEY_NAMES[k] || k, input);
      }) : [h('p', { class: 'muted' }, 'No messages are sent. Login codes only show in the server log.')]));
    }
    const keysNow = () => Object.fromEntries(Object.entries(inputs).map(([k, i]) => [k, i.value.trim()]));
    provider.addEventListener('change', drawFields);

    const save = h('button', { class: 'btn primary', type: 'button' }, icon('check', 'sm'), 'Save API');
    save.addEventListener('click', async () => {
      if (provider.value === 'mock') {
        const ok = await modal({ title: 'Turn WhatsApp off?', danger: true, confirm: 'Turn off', text: 'Customers and businesses will not get their login OTP, and you will not get the admin login code.' });
        if (!ok) return;
      }
      const out = await act(save, () => api('PUT', '/settings/whatsapp', { provider: provider.value, keys: keysNow() }), 'Saved. All apps use it within a minute.');
      if (out) { Object.assign(wa, out.whatsapp); drawStatus(); drawFields(); }
    });
    reset.addEventListener('click', async () => {
      const ok = await modal({ title: 'Use the server settings?', confirm: 'Use server settings', text: 'The API saved here is removed. All apps go back to the WhatsApp settings on Render.' });
      if (!ok) return;
      const out = await act(reset, () => api('DELETE', '/settings/whatsapp'), 'Back to the server settings.');
      if (out) { Object.assign(wa, out.whatsapp); provider.value = wa.provider; drawStatus(); drawFields(); }
    });
    const testPhone = h('input', { class: 'input', inputmode: 'numeric', maxlength: 14, value: sec.otpPhones[0] || '', placeholder: '10 digit mobile number', 'aria-label': 'Test number' });
    const test = h('button', { class: 'btn soft', type: 'button' }, icon('send', 'sm'), 'Send test');
    test.addEventListener('click', () => act(test, () => api('POST', '/settings/whatsapp/test', { phone: testPhone.value, provider: provider.value, keys: keysNow() }),
      'Test message sent. Check WhatsApp.'));

    drawStatus(); drawFields();
    return h('section', { class: 'card' },
      h('div', { class: 'card-head' }, h('h3', {}, 'WhatsApp API')),
      h('div', { class: 'card-body', style: 'display:grid;gap:14px' },
        status,
        h('small', { class: 'muted' }, 'Used for every OTP and alert: the customer app, the business app and this panel. Keys are stored in your Supabase database and never shown in full again.'),
        h('label', { class: 'field' }, 'Provider', provider),
        fieldsBox,
        h('div', { class: 'toolbar' }, save, reset),
        h('div', { class: 'setting-block' },
          h('b', {}, 'Test it'),
          h('small', { class: 'muted' }, 'Sends a test message with the details above (saved or not).'),
          h('div', { class: 'inline-add' }, testPhone, test))));
  }

  // ---------------------------------------------------------------- account
  PAGES.account = (root) => {
    setTitle('My account', state.admin.email);
    const cur = h('input', { class: 'input', type: 'password', autocomplete: 'current-password' });
    const nw = h('input', { class: 'input', type: 'password', autocomplete: 'new-password', maxlength: 72 });
    const again = h('input', { class: 'input', type: 'password', autocomplete: 'new-password', maxlength: 72 });
    const err = h('div', { class: 'error-text' });
    const btn = h('button', { class: 'btn primary', type: 'submit' }, 'Change password');
    const form = h('form', { class: 'card-body', style: 'display:grid;gap:14px;max-width:420px' },
      h('label', { class: 'field' }, 'Current password', cur), h('label', { class: 'field' }, 'New password', nw), h('label', { class: 'field' }, 'New password again', again), err, h('div', {}, btn));
    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      err.textContent = '';
      if (nw.value !== again.value) { err.textContent = 'The new passwords do not match.'; return; }
      const out = await act(btn, () => api('PATCH', '/me/password', { currentPassword: cur.value, newPassword: nw.value }), 'Password changed. Other browsers are logged out.');
      if (out) form.reset();
    });
    root.append(h('div', { class: 'grid-2' },
      h('section', { class: 'card' }, h('div', { class: 'card-head' }, h('h3', {}, 'Change password')), form),
      h('section', { class: 'card' }, h('div', { class: 'card-head' }, h('h3', {}, 'You')),
        h('div', { class: 'card-body' }, h('div', { class: 'facts' }, fact('Name', state.admin.name), fact('Email', state.admin.email), fact('Role', state.admin.role), fact('Last login', ago(state.admin.lastLoginAt)))))));
  };

  // ---------------------------------------------------------------- start
  window.addEventListener('hashchange', route);
  if (state.token) showShell(); else showLogin();
})();
