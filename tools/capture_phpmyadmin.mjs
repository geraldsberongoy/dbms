// Runs every sql/*.sql through phpMyAdmin's SQL tab and screenshots the results.
// Needs: containers mgh-mysql + mgh-pma (http://localhost:8081, root/root), Chrome or chrome-headless-shell.
// Writes submission/screenshots/*.png and docs/07_sql_results_screenshots.md.
// Usage: cd tools && node capture_phpmyadmin.mjs
import fs from 'node:fs';
import path from 'node:path';
import puppeteer from 'puppeteer-core';

const ROOT = path.resolve(import.meta.dirname, '..');
const SQL_DIR = path.join(ROOT, 'sql');
const OUT = path.join(ROOT, 'submission', 'screenshots');
const MD = path.join(ROOT, 'docs', '07_sql_results_screenshots.md');
const PMA = 'http://localhost:8081/index.php';
// Headless shell works even when the Mac display is asleep; falls back to regular Chrome.
const SHELL = fs.globSync(`${process.env.HOME}/.cache/puppeteer/chrome-headless-shell/*/*/chrome-headless-shell`)[0];
const CHROME = SHELL || '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const W = 1440;
const MAX_SLICE = 1900; // keeps each image within one PDF page
const TABLES = ['Departments', 'Patients', 'Doctors', 'Appointments', 'Consultations', 'Billing'];

const TITLES = {
  '01_schema': 'Database Creation (Task 4)',
  '02_data': 'Sample Data Insertion (Task 5)',
  '03_queries': 'SQL Query Challenges (Task 6) and Management Report Metrics',
  '04_transaction': 'Transaction Management (Task 7)',
  '05_security': 'Database Security (Task 8)',
  '06_advanced_branches': 'Advanced Industry Challenge (Section XVII)',
};

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const md = ['# Deliverables 7 and 8: Screenshots of SQL Results', '',
  'All scripts were executed through phpMyAdmin (SQL tab) connected to MySQL 8.4.', ''];
let fig = 0;
const errors = [];

// Split a script into batches at comment headers that follow a complete statement.
function batches(sql) {
  const out = [];
  let cur = [], lastCode = '', inDelimiter = false;
  for (const line of sql.split('\n')) {
    const t = line.trim();
    const hasCode = cur.some((l) => l.trim() && !l.trim().startsWith('--'));
    if (t.startsWith('--') && lastCode.endsWith(';') && !inDelimiter && hasCode) {
      out.push(cur);
      cur = [];
    }
    cur.push(line);
    const d = t.match(/^DELIMITER\s+(\S+)/i);
    if (d) inDelimiter = d[1] !== ';';
    if (t && !t.startsWith('--')) lastCode = t;
  }
  out.push(cur);
  return out
    .map((ls) => ({
      label: (ls.find((l) => l.trim().startsWith('--')) || '-- (continued)').trim().replace(/^--\s*/, ''),
      text: ls.join('\n').trim(),
    }))
    .filter((b) => b.text.split('\n').some((l) => l.trim() && !l.trim().startsWith('--') && !/^USE\s/i.test(l.trim())));
}

async function shoot(page, name, caption) {
  let h = await page.evaluate(() => document.documentElement.scrollHeight);
  await page.setViewport({ width: W, height: Math.max(900, h) });
  await sleep(400);
  h = await page.evaluate(() => document.documentElement.scrollHeight);
  const n = Math.ceil(h / MAX_SLICE);
  const sliceH = Math.ceil(h / n);
  for (let i = 0; i < n; i++) {
    const file = n > 1 ? `${name}_${String.fromCharCode(97 + i)}.png` : `${name}.png`;
    const y = i * sliceH;
    await page.screenshot({ path: path.join(OUT, file), clip: { x: 0, y, width: W, height: Math.min(sliceH, h - y) } });
    fig++;
    md.push(`![](../submission/screenshots/${file}){width=100%}`, '',
      `**Figure ${fig}.** ${caption}${n > 1 ? ` (part ${i + 1} of ${n})` : ''}`, '');
    console.log('saved', file);
  }
  await page.setViewport({ width: W, height: 900 });
}

async function open(page, query) {
  await page.goto(`${PMA}?${query}`, { waitUntil: 'load' });
  await sleep(800);
}

async function runSql(page, text, db) {
  await open(page, db ? `route=/database/sql&db=${db}` : 'route=/server/sql');
  await page.waitForSelector('#sqlqueryform .CodeMirror');
  await sleep(1000); // phpMyAdmin resets the editor shortly after load
  await page.evaluate((s) => {
    const cm = document.querySelector('#sqlqueryform .CodeMirror').CodeMirror;
    cm.setValue(s);
    document.querySelector('#sqlquery').value = s; // form validation reads the underlying textarea
  }, text);
  await page.waitForFunction((s) => document.querySelector('#sqlqueryform .CodeMirror').CodeMirror.getValue() === s, {}, text);
  await page.click('#button_submit_query');
  await page.waitForFunction(() => document.querySelector('#sqlqueryresultsouter .alert'), { timeout: 15000 }).catch(async (e) => { await page.screenshot({ path: '/tmp/pma_fail.png' }); throw e; });
  await sleep(1200);
  const errs = await page.evaluate(() => [...document.querySelectorAll('.alert-danger')].map((e) => e.innerText.trim()));
  errors.push(...errs);
}

fs.mkdirSync(OUT, { recursive: true });
for (const f of fs.readdirSync(OUT)) if (f.endsWith('.png')) fs.unlinkSync(path.join(OUT, f));

const browser = await puppeteer.launch({ executablePath: CHROME, headless: SHELL ? 'shell' : true, defaultViewport: { width: W, height: 900 } });
const page = await browser.newPage();
page.setDefaultTimeout(60000);
page.on('dialog', (d) => d.accept()); // phpMyAdmin asks to confirm DROP/DELETE

md.push('## phpMyAdmin Login', '');
await open(page, '');
await page.type('#input_username', 'root');
await page.type('#input_password', 'root');
await shoot(page, '00_login', 'phpMyAdmin login (server mgh-mysql)');
await Promise.all([page.waitForNavigation(), page.click('#input_go')]);
await shoot(page, '00_home', 'phpMyAdmin home after login');

for (const file of fs.readdirSync(SQL_DIR).filter((f) => f.endsWith('.sql')).sort()) {
  const stem = file.replace(/\.sql$/, '');
  md.push(`## ${file}: ${TITLES[stem] || stem}`, '');
  let n = 0;
  for (const b of batches(fs.readFileSync(path.join(SQL_DIR, file), 'utf8'))) {
    n++;
    await runSql(page, b.text, /CREATE DATABASE/i.test(b.text) ? null : 'hospital_db');
    await shoot(page, `${stem}_${String(n).padStart(2, '0')}`, b.label);
  }

  if (stem === '01_schema') {
    await open(page, 'route=/database/structure&db=hospital_db');
    await shoot(page, '01_schema_tables', 'hospital_db Structure tab: the six tables (SHOW TABLES)');
    for (const t of TABLES) {
      await open(page, `route=/table/structure&db=hospital_db&table=${t}`);
      await shoot(page, `01_schema_structure_${t}`, `${t} table structure (DESCRIBE ${t})`);
    }
  }
  if (stem === '02_data') {
    for (const t of TABLES) {
      await open(page, `route=/sql&db=hospital_db&table=${t}&pos=0`);
      await shoot(page, `02_data_browse_${t}`, `Browse ${t}: inserted sample records`);
    }
  }
  if (stem === '05_security') {
    await open(page, 'route=/server/privileges');
    await shoot(page, '05_security_user_accounts', 'User accounts overview: role-based hospital accounts');
  }
}

await browser.close();
fs.writeFileSync(MD, md.join('\n'));
console.log(errors.length ? `SQL ERRORS:\n${errors.join('\n')}` : 'no SQL errors');
