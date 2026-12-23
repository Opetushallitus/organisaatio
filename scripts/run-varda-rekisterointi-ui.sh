#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail
source "$( dirname "${BASH_SOURCE[0]}" )/lib/common-functions.sh"

function main {
  echo "${repo}"
  export NVM_DIR="${NVM_DIR:-$HOME/.cache/nvm}"
  source "${repo}/scripts/lib/nvm.sh"

  cd "$repo"
  nvm use || nvm install -b && nvm use
  corepack enable pnpm

  cd "${repo}/varda-rekisterointi"
  pnpm_ci_if_needed
  pnpm start
}

main "$@"
