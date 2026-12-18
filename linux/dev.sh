#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

uuid=panel-stats@lu5je0
export CARGO_TARGET_DIR="$PWD/target"
out="$CARGO_TARGET_DIR/debug/$uuid"
cargo build --locked >&2
cargo test --locked >&2
node --test linux/tests/linux.test.mjs >&2

mkdir -p "$out"
cp "linux/$uuid/"{metadata.json,stylesheet.css} "$out/"
{
    printf '#!%s\n' "$BASH"
    printf 'export LD_LIBRARY_PATH=%q:"${LD_LIBRARY_PATH:-}"\n' "$LD_LIBRARY_PATH"
    printf 'export PATH=%q:"$PATH"\n' "$(dirname "$(command -v iw)")"
    printf 'exec %q "$@"\n' "$CARGO_TARGET_DIR/debug/panel-stats-gpui"
} > "$out/panel-stats-gpui"
chmod +x "$out/panel-stats-gpui"
esbuild "linux/$uuid/extension.ts" --bundle --format=esm --packages=external \
    --platform=neutral --target=es2022 --outfile="$out/extension.js"
node --input-type=module - "$out" <<'JS'
import fs from 'node:fs';
const dir = process.argv[2];
const file = dir + '/extension.js';
const source = fs.readFileSync(file, 'utf8');
const marker = '"@panel-stats-gpui@"';
if (!source.includes(marker)) throw Error('Missing panel executable placeholder');
fs.writeFileSync(file, source.replace(marker, () => JSON.stringify(dir + '/panel-stats-gpui')));
JS
printf '%s\n' "$out"
