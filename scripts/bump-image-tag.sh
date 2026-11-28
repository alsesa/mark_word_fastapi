#!/usr/bin/env bash
# Bump image.tag in the Helm chart values.yaml (bash + python3 + git only).
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/bump-image-tag.sh [--tag <sha|latest>] [--file <path>] [--dry-run] [--commit]
  (no args)       set image.tag to the full sha of HEAD
  --tag <v>       7-40 hex chars, or "latest"
  --file <path>   values file (default: kubernetes/mark-word-fastapi-chart/values.yaml)
  --dry-run       print the diff, change nothing
  --commit        git commit the change (skipped if nothing changed)
EOF
}

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(git -C "$script_dir" rev-parse --show-toplevel)
tag=""
file="$repo_root/kubernetes/mark-word-fastapi-chart/values.yaml"
dry=0
commit=0

while [ $# -gt 0 ]; do
  case "$1" in
    --tag)
      [ $# -ge 2 ] || { echo "error: --tag needs a value" >&2; exit 2; }
      tag="$2"; shift 2 ;;
    --file)
      [ $# -ge 2 ] || { echo "error: --file needs a value" >&2; exit 2; }
      file="$2"; shift 2 ;;
    --dry-run) dry=1; shift ;;
    --commit) commit=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "$tag" ]; then
  tag=$(git -C "$repo_root" rev-parse HEAD)
fi
if [ "$tag" != "latest" ] && ! [[ "$tag" =~ ^[0-9a-f]{7,40}$ ]]; then
  echo "error: invalid tag '$tag' (want 7-40 hex chars or 'latest')" >&2
  exit 2
fi

# python exit codes: 0 = changed (or would change), 3 = already at target, 1 = error
set +e
python3 -I - "$file" "$tag" "$dry" <<'PY'
import sys, re, difflib, os

path, tag, dry = sys.argv[1], sys.argv[2], sys.argv[3] == '1'
try:
    with open(path, 'rb') as f:
        raw = f.read().decode('utf-8')
except (OSError, UnicodeDecodeError) as e:
    print('error: cannot read ' + path + ': ' + str(e), file=sys.stderr)
    sys.exit(1)

lines = raw.splitlines(keepends=True)
idx = None
in_image = False
for i, l in enumerate(lines):
    body = l.rstrip('\r\n')
    if re.match(r'^image:\s*(#.*)?$', body):
        in_image = True
        continue
    if not in_image:
        continue
    if body.strip() == '' or body.lstrip().startswith('#'):
        continue
    if not body[0].isspace():
        break
    if re.match(r'^\s+tag:', body):
        idx = i
        break

if idx is None:
    print('error: no image.tag line found in ' + path, file=sys.stderr)
    sys.exit(1)

body = lines[idx].rstrip('\r\n')
eol = lines[idx][len(body):]
pat = r'^(\s+tag:\s*)(?:"([^"]*)"|' + r"'([^']*)'" + r'|([^\s#]*))(.*)$'
m = re.match(pat, body, re.S)
if not m:
    print('error: cannot parse tag line ' + str(idx + 1) + ' in ' + path, file=sys.stderr)
    sys.exit(1)

prefix, dq, sq, bare, rest = m.groups()
if dq is not None:
    cur, q = dq, '"'
elif sq is not None:
    cur, q = sq, "'"
else:
    cur, q = bare, ''

if cur == tag:
    print('already at ' + tag)
    sys.exit(3)

new_lines = list(lines)
new_lines[idx] = prefix + q + tag + q + rest + eol

if dry:
    print('dry-run: image.tag ' + cur + ' -> ' + tag + ' (' + path + ', line ' + str(idx + 1) + ')')
    rel = os.path.relpath(path)
    sys.stdout.writelines(difflib.unified_diff(lines, new_lines, fromfile='a/' + rel, tofile='b/' + rel))
    sys.exit(0)

try:
    with open(path, 'wb') as f:
        f.write(''.join(new_lines).encode('utf-8'))
except OSError as e:
    print('error: cannot write ' + path + ': ' + str(e), file=sys.stderr)
    sys.exit(1)
print('updated image.tag ' + cur + ' -> ' + tag + ' (' + path + ', line ' + str(idx + 1) + ')')
PY
rc=$?
set -e

case $rc in
  0) ;;
  3) exit 0 ;;
  *) exit "$rc" ;;
esac

if [ "$commit" = 1 ] && [ "$dry" = 0 ]; then
  fdir=$(dirname "$file")
  git -C "$fdir" add -- "$file"
  git -C "$fdir" commit -m "chore: bump image tag to $tag" -- "$file"
fi
