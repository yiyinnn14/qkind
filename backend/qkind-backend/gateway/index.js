// API GATEWAY (port 4000): satu pintu untuk Flutter -> diteruskan ke tiap service
const express = require('express');
const cors = require('cors');
const { createProxyMiddleware } = require('http-proxy-middleware');

const app = express();
app.use(cors());
// Catatan: jangan pakai express.json() di sini, supaya body diteruskan utuh.

const route = (paths, target) =>
  app.use(createProxyMiddleware(paths, { target, changeOrigin: true }));

route(['/auth'], 'http://localhost:4001');
route(['/rooms'], 'http://localhost:4002');
route(['/questions'], 'http://localhost:4003');
route(['/answers', '/score', '/leaderboard'], 'http://localhost:4004');

app.get('/', (_req, res) => res.json({ app: 'QKind API', status: 'ok' }));

app.listen(4000, () => console.log('[gateway]  http://localhost:4000  <-- URL untuk Flutter'));
