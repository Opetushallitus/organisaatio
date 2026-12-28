FROM amazonlinux:2023@sha256:e07470f44106801bb05869f234fb902712e1aaf5dc6c55d57bfe0c098caab92c

RUN yum update && yum install -y postgresql16 awscli jq

COPY backup.sh /backup.sh

CMD ["/backup.sh"]
