// QUESTION SERVICE (port 4003): bank soal (default + custom guru)
const express = require('express');
const cors = require('cors');
const seed = require('./questions.seed.json');
const { auth, optionalAuth, requireRole, isInternal } = require('../../shared/common');

const app = express();
app.use(cors(), express.json());

let nextId = 1;
const questions = seed.map((q) => ({ id: `q${nextId++}`, ownerId: null, ...q }));

// Siswa tidak boleh melihat kunci jawaban
const toPublic = ({ correctIndex, ownerId, ...rest }) => rest;
const canSeeKey = (req) => isInternal(req) || (req.user && req.user.role === 'teacher');
const out = (req, q) => (canSeeKey(req) ? q : toPublic(q));

app.get('/questions', optionalAuth, (req, res) => {
  const { topic, type } = req.query;
  let list = questions;
  if (topic) list = list.filter((q) => q.topic.toLowerCase() === topic.toLowerCase());
  if (type) list = list.filter((q) => q.type === type);
  res.json(list.map((q) => out(req, q)));
});

app.get('/questions/topics', (_req, res) =>
  res.json([...new Set(questions.map((q) => q.topic))]));

// Dipakai tombol "generate soal" (pengganti dadu)
app.get('/questions/random', optionalAuth, (req, res) => {
  let list = questions;
  if (req.query.topic) list = list.filter((q) => q.topic.toLowerCase() === req.query.topic.toLowerCase());
  if (!list.length) return res.status(404).json({ error: 'Soal tidak ditemukan.' });
  res.json(out(req, list[Math.floor(Math.random() * list.length)]));
});

app.get('/questions/:id', optionalAuth, (req, res) => {
  const q = questions.find((x) => x.id === req.params.id);
  if (!q) return res.status(404).json({ error: 'Soal tidak ditemukan.' });
  res.json(out(req, q));
});

// Guru membuat soal custom (teks atau gambar via imageUrl)
app.post('/questions', auth, requireRole('teacher'), (req, res) => {
  const { topic, type, text, options, correctIndex, imageUrl } = req.body || {};
  if (!topic || !text || !['mcq', 'essay'].includes(type))
    return res.status(400).json({ error: 'topic, text, dan type (mcq/essay) wajib diisi.' });
  if (type === 'mcq') {
    if (!Array.isArray(options) || options.length < 2)
      return res.status(400).json({ error: 'Soal mcq butuh minimal 2 options.' });
    if (!Number.isInteger(correctIndex) || correctIndex < 0 || correctIndex >= options.length)
      return res.status(400).json({ error: 'correctIndex tidak valid.' });
  }
  const q = { id: `q${nextId++}`, ownerId: req.user.id, topic, type, text, imageUrl };
  if (type === 'mcq') { q.options = options; q.correctIndex = correctIndex; }
  questions.push(q);
  res.status(201).json(q);
});

app.delete('/questions/:id', auth, requireRole('teacher'), (req, res) => {
  const i = questions.findIndex((x) => x.id === req.params.id);
  if (i < 0) return res.status(404).json({ error: 'Soal tidak ditemukan.' });
  if (questions[i].ownerId !== req.user.id)
    return res.status(403).json({ error: 'Hanya pembuat soal yang boleh menghapus.' });
  questions.splice(i, 1);
  res.json({ deleted: true });
});

app.listen(4003, () => console.log('[question] http://localhost:4003'));
