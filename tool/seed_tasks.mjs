#!/usr/bin/env node
// Alat bantu pengembangan (A-RP2), BUKAN bagian aplikasi. Tanpa dependensi
// (Node 18+). Mengisi akun uji dengan banyak tugas dummy lewat API sinkron
// (`POST /relaxplan/sync/push`) untuk menguji batas pengingat (TASK-P042).
//
// PERINGATAN: login dengan X-App-Id `relaxplan` mencabut token Relaxplan
// sebelumnya milik akun yang sama. Jalankan alat ini SEBELUM masuk di HP
// (atau pakai akun uji khusus); bila tidak, aplikasi di HP akan keluar.
//
// Pemakaian:
//   SEED_EMAIL=uji@example.test SEED_PASSWORD='...' \
//   API_BASE_URL=http://localhost:8000/api/v1 \
//   node tool/seed_tasks.mjs --count 150 --kind timed
//   node tool/seed_tasks.mjs --cleanup
//
// Opsi:
//   --count N        jumlah tugas (bawaan 150)
//   --kind timed     tenggat bertanggal dan berjam (3 pengingat/tugas)
//          date      tenggat hanya tanggal (2 pengingat/tugas)
//   --start-day D    tenggat pertama D hari dari hari ini (bawaan 3)
//   --span-days S    tenggat tersebar S hari (bawaan 26)
//   --cleanup        hapus semua tugas berjudul "Uji P042 #..." milik akun
//
// Rahasia hanya dari variabel lingkungan; tidak ada yang ditulis ke berkas.
// Hanya akun `@example.test` yang diterima (RULE-P008).

import { randomUUID } from 'node:crypto';

const PREFIX = 'Uji P042 #';
const BATCH = 100; // config relaxboss.relaxplan.sync.max_mutations

function arg(name, fallback) {
  const i = process.argv.indexOf(`--${name}`);
  if (i === -1) return fallback;
  const next = process.argv[i + 1];
  return next === undefined || next.startsWith('--') ? true : next;
}

function fail(message) {
  console.error(`Galat: ${message}`);
  process.exit(1);
}

const base = (process.env.API_BASE_URL ?? '').replace(/\/+$/, '');
const email = process.env.SEED_EMAIL ?? '';
const password = process.env.SEED_PASSWORD ?? '';
if (!base) fail('API_BASE_URL belum diisi (mis. http://localhost:8000/api/v1).');
if (!email.toLowerCase().endsWith('@example.test')) {
  fail('SEED_EMAIL harus akun uji berakhiran @example.test.');
}
if (!password) fail('SEED_PASSWORD belum diisi.');

const count = Number(arg('count', 150));
const kind = String(arg('kind', 'timed'));
const startDay = Number(arg('start-day', 3));
const spanDays = Number(arg('span-days', 26));
const cleanup = arg('cleanup', false) === true;
if (!Number.isInteger(count) || count < 1 || count > 2000) fail('--count 1..2000.');
if (!['timed', 'date'].includes(kind)) fail('--kind harus timed atau date.');
if (!Number.isInteger(startDay) || startDay < 0) fail('--start-day tidak valid.');
if (!Number.isInteger(spanDays) || spanDays < 1) fail('--span-days tidak valid.');

async function call(method, path, { token, body } = {}) {
  const res = await fetch(`${base}${path}`, {
    method,
    headers: {
      Accept: 'application/json',
      'Content-Type': 'application/json',
      'X-App-Id': 'relaxplan',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (res.status === 204) return { status: 204, json: null };
  let json = null;
  try {
    json = await res.json();
  } catch {
    // Tubuh bukan JSON; status cukup untuk melaporkan.
  }
  return { status: res.status, json };
}

const pad = (n) => String(n).padStart(2, '0');
const dateOnly = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;

function buildTask(i, today) {
  const due = new Date(today.getFullYear(), today.getMonth(), today.getDate() + startDay + (i % spanDays));
  const data = {
    title: `${PREFIX}${i + 1}`,
    priority: (i % 3) + 1,
    status: 0,
    due_date: dateOnly(due),
    client_updated_at: new Date().toISOString(),
  };
  if (kind === 'timed') data.due_time = `${pad(8 + (i % 10))}:${pad((i * 7) % 60)}`;
  return { mutation_id: randomUUID(), entity: 'task', op: 'upsert', id: randomUUID(), data };
}

async function push(token, deviceId, mutations) {
  for (let i = 0; i < mutations.length; i += BATCH) {
    const chunk = mutations.slice(i, i + BATCH);
    const { status, json } = await call('POST', '/relaxplan/sync/push', {
      token,
      body: { device_id: deviceId, mutations: chunk },
    });
    if (status !== 200) fail(`push gagal (HTTP ${status}).`);
    const results = json?.data?.results ?? [];
    const bad = results.filter((r) => r.status === 'rejected');
    if (bad.length > 0) fail(`${bad.length} mutasi ditolak server (kode ${bad[0]?.error?.code}).`);
    console.log(`  terkirim ${Math.min(i + BATCH, mutations.length)}/${mutations.length}`);
  }
}

async function listSeeded(token) {
  const found = [];
  let cursor = '';
  for (let page = 0; page < 500; page++) {
    const q = `limit=500${cursor ? `&cursor=${encodeURIComponent(cursor)}` : ''}`;
    const { status, json } = await call('GET', `/relaxplan/sync/pull?${q}`, { token });
    if (status !== 200) fail(`pull gagal (HTTP ${status}).`);
    for (const c of json.data.changes) {
      if (c.entity === 'task' && !c.deleted && String(c.data?.title ?? '').startsWith(PREFIX)) {
        found.push(c.id);
      }
    }
    if (!json.data.has_more) break;
    cursor = json.data.next_cursor;
  }
  return found;
}

const login = await call('POST', '/auth/login', { body: { email, password } });
if (login.status !== 200 || !login.json?.data?.token) {
  fail(`login gagal (HTTP ${login.status}).`);
}
const token = login.json.data.token;
const deviceId = randomUUID();

try {
  if (cleanup) {
    const ids = await listSeeded(token);
    console.log(`Menghapus ${ids.length} tugas uji.`);
    await push(
      token,
      deviceId,
      ids.map((id) => ({ mutation_id: randomUUID(), entity: 'task', op: 'delete', id })),
    );
  } else {
    const today = new Date();
    const tasks = Array.from({ length: count }, (_, i) => buildTask(i, today));
    console.log(`Mengirim ${count} tugas (${kind}), tenggat hari ke-${startDay} s.d. ${startDay + spanDays - 1}.`);
    await push(token, deviceId, tasks);
  }
  console.log(cleanup ? 'Selesai.' : 'Selesai. Masuk di HP dengan akun ini; sinkron menarik semua tugas.');
} finally {
  await call('POST', '/auth/logout', { token });
}
