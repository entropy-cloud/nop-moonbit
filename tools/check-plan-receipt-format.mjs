import { readdir, readFile } from 'fs/promises';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = fileURLToPath(new URL('.', import.meta.url));
const rootDir = process.env.AGE_REPO_ROOT
  ? path.resolve(process.env.AGE_REPO_ROOT)
  : path.join(__dirname, '..');

// Scan root: optional argv override (default docs/plans) so the script can be
// pointed at a fixture tree for self-tests.
const scanArg = process.argv[2];
const scanRoot = path.isAbsolute(scanArg ?? '')
  ? path.resolve(scanArg)
  : path.join(rootDir, scanArg ?? 'docs/plans');

// Canonical review-conclusion shape, aligned with tools/consumer-ledger.mjs:
// punctuation tolerance [：:] / [，,] and optional whitespace, verdict is any
// token (no whitelist — rejected/needs-changes iterations are legitimate
// history), and the receipt id is the LAST token of the line. Annotations must
// go on a separate indented continuation line.
const conclusionCandidatePattern = /^- .*iteration/u;
const canonicalConclusionPattern =
  /^- \d{4}-\d{2}-\d{2}[：:]\s*iteration \d+[，,]\s*共识 .+? #[^\s]+-[0-9a-f]{8}\s*$/u;
const sectionHeaderPattern = /^## /u;

async function listMarkdownFiles(dir) {
  const entries = await readdir(dir, { withFileTypes: true });
  const files = await Promise.all(
    entries.map(async (entry) => {
      const absolute = path.join(dir, entry.name);
      if (entry.isDirectory()) return listMarkdownFiles(absolute);
      if (entry.isFile() && entry.name.endsWith('.md')) return absolute;
      return [];
    }),
  );
  return files.flat().sort();
}

function findViolations(content) {
  const lines = content.split(/\r?\n/u);
  const violations = [];
  let inSection = false;

  for (let index = 0; index < lines.length; index += 1) {
    const line = lines[index];
    if (sectionHeaderPattern.test(line)) {
      inSection = line.trim() === '## Draft Review Record';
      continue;
    }
    if (!inSection) continue;
    // Only column-0 bullets are receipt lines; indented continuation lines
    // carry annotations and must not trigger.
    if (!conclusionCandidatePattern.test(line)) continue;
    if (!canonicalConclusionPattern.test(line)) {
      violations.push({ line: index + 1, text: line.trim() });
    }
  }
  return violations;
}

async function main() {
  let files;
  try {
    files = await listMarkdownFiles(scanRoot);
  } catch (error) {
    throw new Error(
      `cannot scan ${scanRoot} (${String(error.message || error).split('\n')[0]})`,
    );
  }
  if (files.length === 0) {
    throw new Error(
      `no markdown files under ${scanRoot}: zero diagnostic coverage — the scan root is wrong`,
    );
  }

  const allViolations = [];
  let sectionPlanCount = 0;
  for (const file of files) {
    const content = await readFile(file, 'utf8');
    // Plans with an empty or absent Draft Review Record (draft state) pass.
    if (!content.includes('## Draft Review Record')) continue;
    sectionPlanCount += 1;
    for (const violation of findViolations(content)) {
      allViolations.push({ file: path.relative(rootDir, file), ...violation });
    }
  }

  if (allViolations.length > 0) {
    console.error(`[check-plan-receipt-format] ${allViolations.length} malformed review conclusion line(s):`);
    for (const violation of allViolations) {
      console.error(`  ${violation.file}:${violation.line}: ${violation.text}`);
    }
    console.error(
      '[check-plan-receipt-format] Canonical shape: `- YYYY-MM-DD：iteration N，共识 <verdict> #<id>-<8hex>` ending exactly at the id; annotations go on an indented continuation line.',
    );
    process.exitCode = 1;
    return;
  }

  console.log(
    `[check-plan-receipt-format] Scanned ${files.length} plan file(s) under ${path.relative(rootDir, scanRoot) || '.'}; ` +
      `${sectionPlanCount} with a Draft Review Record; 0 malformed review conclusion lines.`,
  );
}

main().catch((error) => {
  console.error('[check-plan-receipt-format] Error:', error);
  process.exit(1);
});
