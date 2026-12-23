#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

repo="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && cd ../.. && pwd )"
source "${repo}/scripts/lib/common-functions.sh"

function main {
  init_nodejs
  install_pnpm_dependencies

  cd "${repo}/organisaatio-ui"
  pnpm run lint
  CI=true pnpm run test
  pnpm run build
}

function install_pnpm_dependencies {
  for bom_dir in "${repo}/playwright" \
                 "${repo}/organisaatio-ui" \
                 "${repo}/mock-api"; do
    cd ${bom_dir}
    pnpm_ci_if_needed
  done
}

main "$@"
