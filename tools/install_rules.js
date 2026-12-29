#!/usr/bin/env node
// Cài docs/firestore.rules lên Firebase, chạy một lần theo yêu cầu của chủ app.
// Nhật ký chạy là CÔNG KHAI: không in nội dung quy tắc, email hay mã nào.
const fs = require('fs');
const { execFileSync } = require('child_process');
const { serviceAccount, accessToken } = require('./send_push');

const API = 'https://firebaserules.googleapis.com/v1';
const PROJECT = 'projects/lyson-go';
const RELEASE = `${PROJECT}/releases/cloud.firestore`;
const FILE = 'docs/firestore.rules';
const OWNERS = /in \['([^']+@[^']+)'\]/g;
const tidy = s => s.trim().split(/\r?\n/).map(l => l.trimEnd()).join('\n');

/** Bản mới, với email chủ app lấy từ bản đang chạy. Báo lỗi nếu bản đang chạy không phải bản cũ của app. */
function nextRules(live, fresh, known) {
  const owners = [...live.matchAll(OWNERS)].map(m => m[1]);
  if (owners.length !== 1) throw new Error(`bản đang chạy có ${owners.length} chỗ ghi email chủ app, cần đúng 1`);
  if (fresh.split("'EMAIL-ADMIN'").length !== 2) throw new Error('bản mới không có đúng một chỗ để điền email');
  const base = tidy(live.replace(OWNERS, "in ['EMAIL-ADMIN']"));
  if (!known.some(k => tidy(k) === base)) throw new Error('bản đang chạy không giống bản nào của app, có thể đã sửa tay: không thay');
  return fresh.replace("'EMAIL-ADMIN'", () => `'${owners[0]}'`);
}

function client(token) {
  return async (method, path, body) => {
    const r = await fetch(`${API}/${path}`, {
      method,
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      ...(body ? { body: JSON.stringify(body) } : {}),
    });
    const j = await r.json().catch(() => ({}));
    if (!r.ok) throw new Error(`${method} trả lời ${r.status} ${j.error?.status || ''}`);
    return j;
  };
}

async function install(call, fresh, known) {
  const before = (await call('GET', RELEASE)).rulesetName;
  const contentOf = async name => (await call('GET', name)).source.files[0].content;
  const live = await contentOf(before);
  const next = nextRules(live, fresh, known);
  if (tidy(next) === tidy(live)) return console.log('Firebase đã dùng đúng bản này, không cần cài.');
  const source = { files: [{ name: 'firestore.rules', content: next }] };
  const { issues = [] } = await call('POST', `${PROJECT}:test`, { source });
  const bad = issues.filter(i => i.severity === 'ERROR');
  if (bad.length) throw new Error(`Firebase báo ${bad.length} lỗi trong bản mới: chưa cài`);
  console.log('Firebase đọc bản mới: không lỗi.');
  const { name } = await call('POST', `${PROJECT}/rulesets`, { source });
  const point = rulesetName => call('PATCH', RELEASE, { release: { name: RELEASE, rulesetName } });
  try {
    await point(name);
    const now = (await call('GET', RELEASE)).rulesetName;
    if (now !== name || tidy(await contentOf(now)) !== tidy(next)) throw new Error('đọc lại không khớp');
  } catch (e) {
    await point(before);
    throw new Error(`${e.message}: đã trả lại bản cũ`);
  }
  console.log('Đã cài bản mới, đọc lại khớp. Bản cũ vẫn còn trong lịch sử của Firebase.');
}

async function main() {
  const git = (...a) => execFileSync('git', a, { encoding: 'utf8' });
  const known = git('log', '--format=%H', '--', FILE).trim().split('\n').map(h => git('show', `${h}:${FILE}`));
  const sa = serviceAccount();
  if (!sa) throw new Error('chưa có khoá');
  const token = await accessToken(sa, 'https://www.googleapis.com/auth/firebase');
  await install(client(token), fs.readFileSync(FILE, 'utf8'), known);
}

if (require.main === module) {
  main().catch(e => {
    console.error('Chưa cài được:', e.message);
    process.exitCode = 1;
  });
}
module.exports = { nextRules, install };
