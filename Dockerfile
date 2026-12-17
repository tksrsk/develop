FROM docker:cli AS docker-cli

FROM ubuntu:24.04

ENV TZ=Asia/Tokyo LANG=C.UTF-8
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl tzdata diffutils procps openssh-client man-db gawk \
    build-essential clang cmake automake autoconf pkgconf m4 gettext ninja-build \
    fish unzip zip xz-utils git wget ripgrep mariadb-client sqlite3 \
    php-cli composer libicu74 libssl3t64 libgssapi-krb5-2 \
    inetutils-ping inetutils-telnet inetutils-tools \
    dnsutils jq file fzf lftp && \
    ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && \
    rm -rf /var/lib/apt/lists/*

COPY --from=docker-cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker-cli /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/

ENV PATH="/root/.local/share/mise/shims:${PATH}"
RUN curl -fsSL https://mise.run -o /tmp/install-mise && \
    MISE_INSTALL_PATH=/usr/local/bin/mise sh /tmp/install-mise && \
    mise use -g node@22 zig@0.14.1 neovim@nightly python@3.12 uv@latest ruby@3.3 go@1 perl@5 dotnet@10 awscli@2 aws-sam@latest && \
    npm install -g neovim tree-sitter-cli && \
    mise reshim

ARG TARGETARCH
RUN curl -fsSL "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/ubuntu_$([ "$TARGETARCH" = amd64 ] && echo 64bit || echo "$TARGETARCH")/session-manager-plugin.deb" -o /tmp/smp.deb && \
    dpkg -i /tmp/smp.deb && rm /tmp/smp.deb

RUN curl -fsSL "https://amazon-ecs-cli.s3.amazonaws.com/ecs-cli-linux-${TARGETARCH}-latest" -o /usr/local/bin/ecs-cli && \
    chmod +x /usr/local/bin/ecs-cli

RUN curl -fsSL https://aka.ms/apm-unix -o /tmp/install-apm && \
    sh /tmp/install-apm --prefix /usr/local

RUN nvim --version && node --version && zig version && tree-sitter --version && \
    docker compose version && docker buildx version && aws --version && \
    sam --version && ecs-cli --version && session-manager-plugin --version && \
    perl -v && dotnet --version && go version && ruby --version && python3 --version && uv --version
