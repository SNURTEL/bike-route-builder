#!/usr/bin/env bash
set -euo pipefail

find_runfile() {
  local relpath="$1"
  for base in "${RUNFILES_DIR:-}" "${TEST_SRCDIR:-}"; do
    [[ -n "${base}" ]] || continue
    local path="${base}/_main/db/osm_imports/${relpath}"
    if [[ -f "${path}" ]]; then
      echo "${path}"
      return 0
    fi
  done
  echo "missing runfile: db/osm_imports/${relpath}" >&2
  exit 1
}

osmfilter_tar="$(find_runfile importer_osmfilter.tar)"

expected=(
  osmfilter/all.txt
  osmfilter/cycleways.txt
  osmfilter/roads_paved.txt
  osmfilter/roads_primary.txt
  osmfilter/roads_secondary.txt
  osmfilter/roads_unpaved.txt
)

actual=()
while IFS= read -r line; do
  actual+=("${line}")
done < <(tar -tf "${osmfilter_tar}" | sort)

missing="$(comm -13 <(printf '%s\n' "${actual[@]}") <(printf '%s\n' "${expected[@]}"))"
if [[ -n "${missing}" ]]; then
  echo "missing paths in importer osmfilter layer:" >&2
  echo "${missing}" >&2
  exit 1
fi
