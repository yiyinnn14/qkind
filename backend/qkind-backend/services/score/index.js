// SCORE SERVICE (port 4004): jawaban siswa, penilaian B/S guru, leaderboard
const express = require('express');
const cors = require('cors');
const { auth, requireRole, INTERNAL_KEY } = require('../../shared/common');

const QUESTION_URL = process.env.QUESTION_URL || 'http://localhost:4003';
const POINTS = 10;
const app = express();
app.use(cors(), express.json());

const answers = [];       // { id, pin, questionId, playerId, name, answer, status }
const scores = new Map(); // pin -> Map(playerId -> { name, points })
let nextId = 1;

function addPoints(pin, playerId, name, pts) {
  if (!scores.has(pin)) scores.set(pin, new Map());
  const m = scores.get(pin);
  const cur = m.get(playerId) || { name, points: 0 };
  cur.points += pts;
  m.set(playerId, cur);
}

// SISWA: kirim jawaban (mcq dinilai otomatis, essay menunggu guru)
app.post('/answers', auth, requireRole('student'), async (req, res) => {
  const { questionId, answer } = req.body || {};
  if (!questionId || answer === undefined || answer === '')
    return res.status(400).json({ error: 'questionId dan answer wajib diisi.' });
  const { id: playerId, name, pin } = req.user;
  if (answers.some((a) => a.pin === pin && a.questionId === questionId && a.playerId === playerId))
    return res.status(409).json({ error: 'Kamu sudah menjawab soal ini.' });

  let q;
  try {
    const r = await fetch(`${QUESTION_URL}/questions/${questionId}`, { headers: { 'x-internal-key': INTERNAL_KEY } });
    if (!r.ok) return res.status(404).json({ error: 'Soal tidak ditemukan.' });
    q = await r.json();
  } catch {
    return res.status(502).json({ error: 'Question service tidak bisa dihubungi.' });
  }

  const entry = { id: `a${nextId++}`, pin, questionId, playerId, name, answer, status: 'pending' };
  if (q.type === 'mcq') {
    const correct = Number(answer) === q.correctIndex;
    entry.status = correct ? 'correct' : 'wrong';
    addPoints(pin, playerId, name, correct ? POINTS : 0);
  } else {
    addPoints(pin, playerId, name, 0); // pastikan muncul di leaderboard
  }
  answers.push(entry);
  res.status(201).json(entry);
});

// GURU: lihat jawaban masuk (opsional filter per soal)
app.get('/answers/:pin', auth, requireRole('teacher'), (req, res) => {
  let list = answers.filter((a) => a.pin === req.params.pin);
  if (req.query.questionId) list = list.filter((a) => a.questionId === req.query.questionId);
  res.json(list);
});

// GURU: tombol B (benar) / S (salah)
app.post('/score', auth, requireRole('teacher'), (req, res) => {
  const { answerId, result } = req.body || {};
  const a = answers.find((x) => x.id === answerId);
  if (!a) return res.status(404).json({ error: 'Jawaban tidak ditemukan.' });
  if (!['B', 'S'].includes(result)) return res.status(400).json({ error: "result harus 'B' atau 'S'." });
  if (a.status !== 'pending') return res.status(409).json({ error: 'Jawaban ini sudah dinilai.' });
  a.status = result === 'B' ? 'correct' : 'wrong';
  if (result === 'B') addPoints(a.pin, a.playerId, a.name, POINTS);
  res.json(a);
});

// Leaderboard (guru & siswa boleh lihat, siswa hanya room-nya)
app.get('/leaderboard/:pin', auth, (req, res) => {
  const { pin } = req.params;
  if (req.user.role === 'student' && req.user.pin !== pin)
    return res.status(403).json({ error: 'Bukan room kamu.' });
  const m = scores.get(pin) || new Map();
  const board = [...m.entries()]
    .map(([playerId, v]) => ({ playerId, name: v.name, points: v.points }))
    .sort((x, y) => y.points - x.points)
    .map((row, i) => ({ rank: i + 1, ...row }));
  res.json(board);
});

app.listen(4004, () => console.log('[score]    http://localhost:4004'));
