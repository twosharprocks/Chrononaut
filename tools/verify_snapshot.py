"""Verify the frozen source snapshot without requiring third-party packages."""
from pathlib import Path
import hashlib
import json
import sys

root = Path(__file__).resolve().parents[1]
manifest = json.loads((root / 'source-manifest.json').read_text(encoding='utf-8'))
bad = []
for item in manifest['files']:
    p = root / item['path']
    if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest() != item['sha256']:
        bad.append(item['path'])
if bad:
    print('Missing or changed snapshot files:\n' + '\n'.join(bad))
    sys.exit(1)
print(f"PASS: {len(manifest['files'])} snapshot files match SHA-256.")
