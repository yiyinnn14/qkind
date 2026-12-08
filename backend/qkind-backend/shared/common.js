// Helper bersama: JWT + pengecekan role (Authentication & Authorization)
const jwt = require('jsonwebtoken');

const SECRET = process.env.JWT_SECRET || 'qkind-dev-secret';
const INTERNAL_KEY = process.env.INTERNAL_KEY || 'qkind-internal';

const sign = (payload, expiresIn = '12h') => jwt.sign(payload, SECRET, { expiresIn });

function readToken(req) {
  const h = req.headers.authorization || '';
  return h.startsWith('Bearer ') ? h.slice(7) : null;
}

// Wajib login (guru atau siswa)
function auth(req, res, next) {
  const token = readToken(req);
  if (!token) return res.status(401).json({ error: 'Token tidak ada. Login dulu.' });
  try {
    req.user = jwt.verify(token, SECRET);
    next();
  } catch {
    res.status(401).json({ error: 'Token tidak valid atau kedaluwarsa.' });
  }
}

// Boleh tanpa login, tapi kalau ada token akan dibaca
function optionalAuth(req, _res, next) {
  const token = readToken(req);
  if (token) {
    try { req.user = jwt.verify(token, SECRET); } catch { /* abaikan */ }
  }
  next();
}

// Authorization: batasi berdasarkan role ('teacher' / 'student')
const requireRole = (role) => (req, res, next) =>
  req.user && req.user.role === role
    ? next()
    : res.status(403).json({ error: `Hanya ${role} yang boleh mengakses ini.` });

// Untuk komunikasi antar-service (bukan dari client)
const isInternal = (req) => req.headers['x-internal-key'] === INTERNAL_KEY;

module.exports = { sign, auth, optionalAuth, requireRole, isInternal, INTERNAL_KEY };
