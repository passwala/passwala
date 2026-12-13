// Starts the Passwala Business (vendor) API.
import { env } from './config/env.js';
import { createApp } from './app.js';

const server = createApp().listen(env.port, '0.0.0.0', () => {
  console.log(`✅ Passwala Business API on http://localhost:${env.port}/api/vendor/health`);
});

// Finish open requests before exiting (Render sends SIGTERM on deploy).
for (const signal of ['SIGTERM', 'SIGINT']) {
  process.on(signal, () => server.close(() => process.exit(0)));
}
