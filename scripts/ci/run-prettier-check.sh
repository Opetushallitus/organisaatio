#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

repo="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && cd ../.. && pwd )"
source "${repo}/scripts/lib/common-functions.sh"

function main {
  init_nodejs

  cd "${repo}/infra"
  pnpm_ci_if_needed
  pnpm exec prettier . --check
}

main "$@"
