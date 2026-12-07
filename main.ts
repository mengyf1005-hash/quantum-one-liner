// Quantum One-Liner Sprint —
// u-adzinsyariif-quantum-one-liner-sprint-fbe18676
//
// One line, 280 characters or fewer: a joke about quantum physics,
// spoken by a quantum computer. This program writes that line,
// exactly, to <output>/entry.txt. No trailing newline: the file holds
// the line and nothing else, so its character count is the line's
// character count (132).
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const LINE =
  `My quantum computer finished the task before I asked, failed it the moment I checked, and billed me for both. Schrodinger's invoice.`;

const outDir = process.env.MAKEFUN_OUTPUT_DIR ?? "/output";
mkdirSync(outDir, { recursive: true });
writeFileSync(join(outDir, "entry.txt"), LINE, "utf8");
