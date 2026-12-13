// Error helpers shared by all routes.

export class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

/** Stop the request with a status and a message for the user. */
export const fail = (status, message) => {
  throw new HttpError(status, message);
};

/** Wrap an async handler so thrown errors reach the error middleware. */
export const handle = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

/** Unwrap a Supabase response, turning database errors into a 500. */
export function check({ data, error }) {
  if (error) {
    const err = new HttpError(500, 'Database error');
    err.cause = error;
    throw err;
  }
  return data;
}
