// Menjalankan semua service sekaligus: npm start
const { spawn } = require('child_process');
const path = require('path');

const files = [
  'services/auth/index.js', 'services/question/index.js',
  'services/room/index.js', 'services/score/index.js', 'gateway/index.js',
];
const procs = files.map((f) =>
  spawn('node', [path.join(__dirname, f)], { stdio: 'inherit' }));
const stop = () => procs.forEach((p) => p.kill());
process.on('SIGINT', () => { stop(); process.exit(); });
process.on('exit', stop);
