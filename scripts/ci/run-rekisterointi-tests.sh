#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

repo="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && cd ../.. && pwd )"
source "${repo}/scripts/lib/common-functions.sh"

function main {
  init_nodejs
  install_pnpm_dependencies

  start_mock_api
  start_server

  cd "${repo}/rekisterointi/rekisterointi-ui"
  pnpm exec playwright install --with-deps
  HEADLESS=true pnpm run playwright:test
}

function start_mock_api {
  cd "${repo}/mock-api" && pnpm run mock-api &
  wait_for_port 9000
}

function start_server {
  select_java_version "21"

  cd "${repo}/rekisterointi/rekisterointi-ui"
  pnpm run build
  cd "${repo}/rekisterointi"

  if is_running_on_codebuild; then
    "${repo}"/mvnw clean package -DskipTests -s codebuild-mvn-settings.xml
  else
    "${repo}"/mvnw clean package -DskipTests
  fi

  java -jar \
    -Dspring.profiles.active=dev \
    -Dvirkailija.override=http://localhost:9000 \
    -Dotuva.jwt.issuer-uri=http://localhost:9000 \
    target/rekisterointi.jar &
  wait_for_port 3000
}

function install_pnpm_dependencies {
  for bom_dir in "${repo}/rekisterointi/rekisterointi-ui" \
                 "${repo}/mock-api"; do
    cd ${bom_dir}
    pnpm_ci_if_needed
  done
}

function wait_for_port {
  local -r port="$1"
  while ! nc -z localhost $port; do
    sleep 1; echo "Waiting for port $port to respond"
  done
}

main "$@"
