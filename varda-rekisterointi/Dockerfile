FROM maven:3.10.3-amazoncorretto-21-al2023@sha256:f4b8761050882c5a4b252503f8ad834d53b9f8f4954da0ff21ff60ca5507f4f6 AS build

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV NVM_DIR=/opt/nvm

WORKDIR /app


COPY .nvmrc ./
COPY scripts/lib/nvm.sh ${NVM_DIR}/nvm.sh

RUN source "$NVM_DIR/nvm.sh" --no-use \
  && nvm install

COPY varda-rekisterointi/package.json .
COPY varda-rekisterointi/pnpm-lock.yaml .
COPY varda-rekisterointi/pnpm-workspace.yaml .
RUN source "$NVM_DIR/nvm.sh" --no-use \
    && nvm use \
    && corepack enable pnpm \
  && pnpm ci

COPY varda-rekisterointi/ ./
RUN source "$NVM_DIR/nvm.sh" --no-use \
    && nvm use \
    && pnpm run build
RUN mvn clean package -s codebuild-mvn-settings.xml -DskipTests

FROM amazoncorretto:21@sha256:8f4c6f07eb3e83f9969f04b686411b31b645c07c4bc15fa420b3e10996cad45b
WORKDIR /app

COPY --from=build /app/target/varda-rekisterointi.jar varda-rekisterointi.jar
COPY --chmod=755 <<"EOF" /app/entrypoint.sh
#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

exec java \
  -Dspring.config.additional-location=classpath:/config/aws.yml,classpath:/config/$ENV.yml \
  -jar varda-rekisterointi.jar
EOF

ENTRYPOINT [ "/app/entrypoint.sh" ]
