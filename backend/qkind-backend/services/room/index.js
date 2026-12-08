// ROOM SERVICE (port 4002): buat room, PIN, siswa join, soal aktif
const express = require('express');
const cors = require('cors');
const { sign, auth, requireRole, INTERNAL_KEY } = require('../../shared/common');

const QUESTION_URL = process.env.QUESTION_URL || 'http://localhost:4003';
const app = express();
app.use(cors(), express.json());

const rooms = new Map(); // pin -> room
let playerSeq = 1;

const makePin = () => {
  let pin;
  do { pin = String(Math.floor(100000 + Math.random() * 900000)); } while (rooms.has(pin));
  return pin;
};

const publicQuestion = (q) => {
  if (!q) return null;
  const { correctIndex, ownerId, ...rest } = q;
  return rest;
};

const publicRoom = (r) => ({
  pin: r.pin, status: r.status, round: r.round,
  players: r.players, activeQuestion: r.activeQuestion,
});

// Pastikan user boleh melihat room ini (guru pemilik / siswa di room itu)
const canAccess = (user, room) =>
  (user.role === 'teacher' && user.id === room.teacherId) ||
  (user.role === 'student' && user.pin === room.pin);

// GURU: buat room baru
app.post('/rooms', auth, requireRole('teacher'), (req, res) => {
  const pin = makePin();
  const room = { pin, teacherId: req.user.id, status: 'lobby', round: 0, players: [], activeQuestion: null };
  rooms.set(pin, room);
  res.status(201).json(publicRoom(room));
});

// SISWA: join pakai PIN + nama (tanpa akun)
app.post('/rooms/:pin/join', (req, res) => {
  const room = rooms.get(req.params.pin);
  if (!room) return res.status(404).json({ error: 'PIN tidak ditemukan.' });
  if (room.status === 'finished') return res.status(400).json({ error: 'Room sudah selesai.' });
  const name = ((req.body || {}).name || '').trim();
  if (!name) return res.status(400).json({ error: 'Nama wajib diisi.' });
  if (room.players.some((p) => p.name.toLowerCase() === name.toLowerCase()))
    return res.status(409).json({ error: 'Nama sudah dipakai di room ini.' });

  const player = { id: `p${playerSeq++}`, name };
  room.players.push(player);
  const token = sign({ role: 'student', id: player.id, name, pin: room.pin }, '6h');
  res.status(201).json({ token, player, room: publicRoom(room) });
});

// Lobby/state room (dipanggil berkala / polling oleh app)
app.get('/rooms/:pin', auth, (req, res) => {
  const room = rooms.get(req.params.pin);
  if (!room) return res.status(404).json({ error: 'Room tidak ditemukan.' });
  if (!canAccess(req.user, room)) return res.status(403).json({ error: 'Tidak punya akses ke room ini.' });
  res.json(publicRoom(room));
});

// GURU: tampilkan soal baru (kirim questionId, atau topic untuk acak)
app.post('/rooms/:pin/question', auth, requireRole('teacher'), async (req, res) => {
  const room = rooms.get(req.params.pin);
  if (!room) return res.status(404).json({ error: 'Room tidak ditemukan.' });
  if (room.teacherId !== req.user.id) return res.status(403).json({ error: 'Bukan room kamu.' });
  if (room.status === 'finished') return res.status(400).json({ error: 'Room sudah selesai.' });

  const { questionId, topic } = req.body || {};
  const url = questionId
    ? `${QUESTION_URL}/questions/${questionId}`
    : `${QUESTION_URL}/questions/random${topic ? `?topic=${encodeURIComponent(topic)}` : ''}`;
  try {
    const r = await fetch(url, { headers: { 'x-internal-key': INTERNAL_KEY } });
    if (!r.ok) return res.status(r.status).json(await r.json());
    room.activeQuestion = publicQuestion(await r.json());
    room.status = 'playing';
    room.round += 1;
    res.json(publicRoom(room));
  } catch {
    res.status(502).json({ error: 'Question service tidak bisa dihubungi.' });
  }
});

// Soal aktif (siswa tanpa kunci jawaban)
app.get('/rooms/:pin/question', auth, (req, res) => {
  const room = rooms.get(req.params.pin);
  if (!room) return res.status(404).json({ error: 'Room tidak ditemukan.' });
  if (!canAccess(req.user, room)) return res.status(403).json({ error: 'Tidak punya akses ke room ini.' });
  res.json({ round: room.round, question: room.activeQuestion });
});

// GURU: akhiri game
app.post('/rooms/:pin/end', auth, requireRole('teacher'), (req, res) => {
  const room = rooms.get(req.params.pin);
  if (!room) return res.status(404).json({ error: 'Room tidak ditemukan.' });
  if (room.teacherId !== req.user.id) return res.status(403).json({ error: 'Bukan room kamu.' });
  room.status = 'finished';
  res.json(publicRoom(room));
});

app.listen(4002, () => console.log('[room]     http://localhost:4002'));
