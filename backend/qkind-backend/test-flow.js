// Tes otomatis alur penuh. Jalankan server dulu (npm start), lalu: npm run test:flow
const BASE = process.env.BASE || 'http://localhost:4000';
const call = async (method, path, body, token) => {
  const r = await fetch(BASE + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: r.status, data: await r.json() };
};
const check = (label, cond, extra = '') => {
  console.log(`${cond ? 'PASS' : 'FAIL'}  ${label} ${cond ? '' : JSON.stringify(extra)}`);
  if (!cond) process.exitCode = 1;
};

(async () => {
  const email = `guru${Date.now()}@test.com`;
  let r = await call('POST', '/auth/register', { name: 'Bu Guru', email, password: 'rahasia123' });
  check('Register guru', r.status === 201, r); const tTeacher = r.data.token;

  r = await call('POST', '/auth/login', { email, password: 'salah' });
  check('Login password salah ditolak', r.status === 401, r);

  r = await call('POST', '/rooms', null, tTeacher);
  check('Guru buat room', r.status === 201, r); const pin = r.data.pin;

  r = await call('POST', `/rooms/${pin}/join`, { name: 'Budi' });
  check('Siswa join', r.status === 201, r); const tStudent = r.data.token;

  r = await call('POST', '/rooms', null, tStudent);
  check('Siswa DILARANG buat room (403)', r.status === 403, r);

  r = await call('POST', `/rooms/${pin}/question`, { questionId: 'q1' }, tTeacher);
  check('Guru tampilkan soal MCQ', r.status === 200 && r.data.activeQuestion, r);
  check('Kunci jawaban tidak bocor ke siswa', r.data.activeQuestion && r.data.activeQuestion.correctIndex === undefined);

  r = await call('POST', '/answers', { questionId: 'q1', answer: 2 }, tStudent);
  check('MCQ benar dinilai otomatis', r.data.status === 'correct', r);

  await call('POST', `/rooms/${pin}/question`, { questionId: 'q5' }, tTeacher);

  r = await call('POST', '/answers', {
    questionId: 'q5',
    answer: 'Karena jika satu akun diretas, akun lainnya juga berisiko diretas.'
  }, tStudent);

  check('Essay status pending', r.data.status === 'pending', r);
  const aid = r.data.id;

  r = await call('POST', '/score', { answerId: aid, result: 'B' }, tTeacher);
  check('Guru nilai essay B', r.data.status === 'correct', r);

  r = await call('GET', `/leaderboard/${pin}`, null, tTeacher);
  check('Leaderboard Budi = 20 poin', r.data[0] && r.data[0].points === 20, r);
  })();