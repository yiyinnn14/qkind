# QKind Backend

Microservice sederhana (data disimpan di memori, hilang saat server restart).

| Service | Port | Fungsi |
|---|---|---|
| Gateway | 4000 | Pintu masuk tunggal untuk Flutter |
| Auth | 4001 | Register/login guru (JWT) |
| Room | 4002 | Room, PIN, join siswa, soal aktif |
| Question | 4003 | Bank soal default + custom guru |
| Score | 4004 | Jawaban, nilai B/S, leaderboard |

## Menjalankan
```
npm install
npm start
npm run test:flow    # di terminal lain, tes alur penuh
```
Butuh Node.js 18+. Semua request dari Flutter ke `http://<IP-laptop>:4000`.
(Emulator Android: `http://10.0.2.2:4000`)

## Endpoint (semua lewat gateway :4000)
| Method | Path | Siapa | Fungsi |
|---|---|---|---|
| POST | /auth/register | publik | Daftar guru |
| POST | /auth/login | publik | Login guru, dapat token |
| GET | /auth/me | login | Cek token |
| POST | /rooms | guru | Buat room, dapat PIN |
| POST | /rooms/:pin/join | publik | Siswa join {name}, dapat token |
| GET | /rooms/:pin | guru/siswa | State room (pemain, soal aktif) - untuk polling |
| POST | /rooms/:pin/question | guru | Tampilkan soal {questionId} atau {topic} acak |
| GET | /rooms/:pin/question | guru/siswa | Soal aktif |
| POST | /rooms/:pin/end | guru | Akhiri game |
| GET | /questions | opsional | Daftar soal (?topic=&type=) |
| GET | /questions/topics | publik | Daftar topik |
| GET | /questions/random | opsional | Soal acak (?topic=) |
| POST | /questions | guru | Buat soal custom |
| DELETE | /questions/:id | guru | Hapus soal buatan sendiri |
| POST | /answers | siswa | Kirim jawaban {questionId, answer} |
| GET | /answers/:pin | guru | Lihat jawaban masuk |
| POST | /score | guru | Nilai {answerId, result:'B'|'S'} |
| GET | /leaderboard/:pin | guru/siswa | Peringkat |

Header untuk endpoint ber-login: `Authorization: Bearer <token>`

## Format data (kontrak dengan Ririn)
- Question: `{ id, topic, type:'mcq'|'essay', text, options?, imageUrl? }` (+ `correctIndex` hanya terlihat guru)
- Player: `{ id, name }`
- Room: `{ pin, status:'lobby'|'playing'|'finished', round, players, activeQuestion }`
- Answer: `{ id, pin, questionId, playerId, name, answer, status:'pending'|'correct'|'wrong' }`
- Leaderboard: `[{ rank, playerId, name, points }]`
