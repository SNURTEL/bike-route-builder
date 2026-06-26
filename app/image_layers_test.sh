#!/usr/bin/env bash
set -euo pipefail

find_runfile() {
  local relpath="$1"
  for base in "${RUNFILES_DIR:-}" "${TEST_SRCDIR:-}"; do
    [[ -n "${base}" ]] || continue
    local path="${base}/_main/app/${relpath}"
    if [[ -f "${path}" ]]; then
      echo "${path}"
      return 0
    fi
  done
  echo "missing runfile: app/${relpath}" >&2
  exit 1
}

assert_tar_contains() {
  local tarfile="$1"
  local expected="$2"
  local listing
  listing="$(tar -tf "${tarfile}")"
  if ! grep -Fxq "${expected}" <<< "${listing}"; then
    echo "missing path in ${tarfile}: ${expected}" >&2
    exit 1
  fi
}

deps_tar="$(find_runfile python_deps_site_packages_layer.tar)"
src_tar="$(find_runfile app_src_layer.tar)"

assert_tar_contains "${deps_tar}" 'usr/local/lib/python3.12/site-packages/streamlit/static/index.html'
assert_tar_contains "${src_tar}" 'app/src/visualizer.py'
