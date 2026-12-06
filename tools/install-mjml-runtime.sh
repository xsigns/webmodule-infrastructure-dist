#!/bin/sh
set -eu

if [ "$#" -ne 1 ] || [ ! -d "$1/vendor/spatie/mjml-php/bin" ]; then
    echo 'Usage: install-mjml-runtime.sh /absolute/path/to/cms-composer-root' >&2
    exit 1
fi

command -v node >/dev/null 2>&1 || { echo 'Node.js is required for MJML mail rendering.' >&2; exit 1; }
command -v npm >/dev/null 2>&1 || { echo 'npm is required to install the pinned MJML runtime.' >&2; exit 1; }

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
runtime_dir=$(CDPATH= cd -- "$1/vendor/spatie/mjml-php/bin" && pwd)
cp "$script_dir/mjml/package.json" "$script_dir/mjml/package-lock.json" "$runtime_dir/"
npm ci --prefix "$runtime_dir" --omit=dev --no-audit --no-fund
node -e 'const fs = require("fs"); const expected = JSON.parse(fs.readFileSync(process.argv[1], "utf8")).dependencies.mjml; const installed = require(process.argv[2]).version; if (installed !== expected) process.exit(1)' \
    "$script_dir/mjml/package.json" "$runtime_dir/node_modules/mjml/package.json"
