// AUTH SERVICE (port 4001): register & login guru. Siswa tidak perlu akun.
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const { sign, auth } = require('../../shared/common');

const app = express();
app.use(cors(), express.json());

const users = []; // { id, name, email, passwordHash }
let nextId = 1;

app.post('/auth/register', async (req, res) => {
  const { name, email, password } = req.body || {};
  if (!name || !email || !password)
    return res.status(400).json({ error: 'name, email, password wajib diisi.' });
  if (password.length < 6)
    return res.status(400).json({ error: 'Password minimal 6 karakter.' });
  if (users.find((u) => u.email === email.toLowerCase()))
    return res.status(409).json({ error: 'Email sudah terdaftar.' });

  const user = {
    id: `t${nextId++}`,
    name,
    email: email.toLowerCase(),
    passwordHash: await bcrypt.hash(password, 10),
  };
  users.push(user);
  const token = sign({ role: 'teacher', id: user.id, name: user.name });
  res.status(201).json({ token, user: { id: user.id, name: user.name, email: user.email, role: 'teacher' } });
});

app.post('/auth/login', async (req, res) => {
  const { email, password } = req.body || {};
  const user = users.find((u) => u.email === (email || '').toLowerCase());
  if (!user || !(await bcrypt.compare(password || '', user.passwordHash)))
    return res.status(401).json({ error: 'Email atau password salah.' });
  const token = sign({ role: 'teacher', id: user.id, name: user.name });
  res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: 'teacher' } });
});

app.get('/auth/me', auth, (req, res) => res.json({ user: req.user }));

app.listen(4001, () => console.log('[auth]     http://localhost:4001'));
