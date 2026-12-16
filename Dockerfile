FROM docker:cli AS docker-cli

FROM scratch AS smp-amd64
ADD https://s3.amazonaws.com/session-manager-downloads/plugin/latest/ubuntu_64bit/session-manager-plugin.deb /smp.deb

FROM scratch AS smp-arm64
ADD https://s3.amazonaws.com/session-manager-downloads/plugin/latest/ubuntu_arm64/session-manager-plugin.deb /smp.deb

FROM smp-${TARGETARCH} AS smp

FROM ubuntu:24.04

ENV TZ=Asia/Tokyo LANG=C.UTF-8
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl tzdata diffutils procps openssh-client man-db gawk \
    build-essential clang cmake automake autoconf pkgconf m4 gettext ninja-build \
    fish unzip zip xz-utils git wget ripgrep mariadb-client sqlite3 \
    php-cli composer libicu74 libssl3t64 libgssapi-krb5-2 \
    inetutils-ping inetutils-telnet inetutils-tools \
    dnsutils jq file && \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
    rm -rf /var/lib/apt/lists/*

COPY --from=docker-cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker-cli /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/

ENV PATH="/root/.local/share/mise/shims:${PATH}"
RUN curl -fsSL https://mise.run -o /tmp/install-mise && \
    MISE_INSTALL_PATH=/usr/local/bin/mise sh /tmp/install-mise && \
    mise use -g node@22 zig@0.14.1 neovim@nightly python@3.12 ruby@3.3 go@1 perl@5 dotnet@10 awscli@2 && \
    npm install -g neovim tree-sitter-cli && \
    mise reshim

RUN --mount=from=smp,source=/smp.deb,target=/tmp/smp.deb \
    dpkg -i /tmp/smp.deb && session-manager-plugin --version

RUN curl -fsSL https://aka.ms/apm-unix -o /tmp/install-apm && \
    sh /tmp/install-apm --prefix /usr/local

RUN nvim --version && node --version && zig version && tree-sitter --version && \
    docker compose version && docker buildx version && aws --version && \
    perl -v && dotnet --version && go version && ruby --version && python3 --version
