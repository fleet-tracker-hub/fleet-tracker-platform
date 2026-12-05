#!/usr/bin/env bash
# Clone or update sibling repos under source/<name>.
# Registry: bin/sources.conf
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$ROOT/bin/sources.conf"
SOURCE_ROOT="$ROOT/source"

usage() {
  cat <<EOF
Usage: $(basename "$0") [name ...]

Clone or pull registered repos into source/<name>.
With no names, updates every entry in bin/sources.conf.

Registered sources:
EOF
  awk -F'|' '
    /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
    { printf "  %-12s %s (%s)\n", $1, $2, ($3 == "" ? "default branch" : $3) }
  ' "$CONF"
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ ! -f "$CONF" ]]; then
  echo "Missing sources registry: $CONF" >&2
  exit 1
fi

mkdir -p "$SOURCE_ROOT"

# shellcheck disable=SC2207
requested=("$@")
update_one() {
  local name="$1" url="$2" branch="${3:-}"
  local dest="$SOURCE_ROOT/$name"

  echo "==> $name → $dest"

  if [[ -d "$dest/.git" ]]; then
    local remote
    remote="$(git -C "$dest" remote get-url origin 2>/dev/null || true)"
    if [[ -n "$remote" && "$remote" != "$url" && "$remote" != "${url%.git}" && "$remote" != "${url}.git" ]]; then
      echo "error: $dest origin is '$remote', expected '$url'" >&2
      return 1
    fi
    git -C "$dest" remote set-url origin "$url"
    git -C "$dest" fetch --prune origin
    if [[ -n "$branch" ]]; then
      git -C "$dest" checkout "$branch"
      git -C "$dest" pull --ff-only origin "$branch"
    else
      git -C "$dest" pull --ff-only
    fi
    echo "updated $name"
  elif [[ -e "$dest" ]]; then
    echo "error: $dest exists but is not a git clone" >&2
    return 1
  else
    if [[ -n "$branch" ]]; then
      git clone --branch "$branch" --single-branch "$url" "$dest"
    else
      git clone "$url" "$dest"
    fi
    echo "cloned $name"
  fi
}

found_any=0
while IFS='|' read -r name url branch || [[ -n "${name:-}" ]]; do
  name="$(echo "${name:-}" | xargs)"
  url="$(echo "${url:-}" | xargs)"
  branch="$(echo "${branch:-}" | xargs)"

  [[ -z "$name" || "$name" == \#* ]] && continue
  [[ -z "$url" ]] && continue

  if ((${#requested[@]} > 0)); then
    skip=1
    for req in "${requested[@]}"; do
      if [[ "$req" == "$name" ]]; then
        skip=0
        break
      fi
    done
    ((skip)) && continue
  fi

  found_any=1
  update_one "$name" "$url" "$branch"
done < "$CONF"

if ((${#requested[@]} > 0)) && ((found_any == 0)); then
  echo "error: no matching source(s): ${requested[*]}" >&2
  echo "Add them to bin/sources.conf or pass a registered name." >&2
  usage >&2
  exit 1
fi

echo "Done. Trees are under $SOURCE_ROOT"
