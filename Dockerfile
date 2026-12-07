# syntax=docker/dockerfile:1
# The syntax line must come first. ADD --checksum, used below, needs
# version 1.6 or later of the Dockerfile syntax.

# Debian's bash links against glibc. Alpine's bash links against musl, and
# musl's memory allocator is slow for the way bats uses bash: bats runs about
# 2,000 bash commands for each test, and each one allocates and frees memory.
# An empty file of 50 tests takes 2.35s on Alpine and 1.43s here.
#
# To refresh, copy the Digest from
# docker image inspect debian:trixie-slim | jq -r '.[0].RepoDigests[0]'
# and use it in both FROM lines.

# This stage downloads ShellCheck for both architectures and keeps the one
# for the machine that is building the image. ADD checks each download
# against its SHA-256 checksum. The .tar.gz files need only tar and gzip,
# which are already in the base image.
#
# The checksums come from the sha256 digests that GitHub lists for each asset
# on the release page, https://github.com/koalaman/shellcheck/releases/tag/v0.11.0
# To upgrade, change the version in the URLs and the paths below, then
# replace both checksums with the new release's digests, from its release
# page or from
# gh release view v<version> -R koalaman/shellcheck --json assets --jq '.assets[] | "\(.name) \(.digest)"'
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS shellcheck
ADD --checksum=sha256:b7af85e41cc99489dcc21d66c6d5f3685138f06d34651e6d34b42ec6d54fe6f6 \
    https://github.com/koalaman/shellcheck/releases/download/v0.11.0/shellcheck-v0.11.0.linux.x86_64.tar.gz \
    /tmp/shellcheck-amd64.tar.gz
ADD --checksum=sha256:68a8133197a50beb8803f8d42f9908d1af1c5540d4bb05fdfca8c1fa47decefc \
    https://github.com/koalaman/shellcheck/releases/download/v0.11.0/shellcheck-v0.11.0.linux.aarch64.tar.gz \
    /tmp/shellcheck-arm64.tar.gz
RUN tar -xzf "/tmp/shellcheck-$(dpkg --print-architecture).tar.gz" \
        -C /usr/local/bin --strip-components=1 shellcheck-v0.11.0/shellcheck

FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

# bats: the test runner framework
# bc:   used for float arithmetic
# gawk: used for float arithmetic
# jq:   used for JSON
# bash and the GNU coreutils are already in the base image.
RUN apt-get update && \
    apt-get install -y --no-install-recommends bats bc gawk jq && \
    rm -rf /var/lib/apt/lists/*

# shellcheck: reports problems in the solution as warnings
COPY --from=shellcheck /usr/local/bin/shellcheck /usr/local/bin/shellcheck

COPY . /opt/test-runner
WORKDIR /opt/test-runner
ENV BATS_RUN_SKIPPED=true
ENTRYPOINT ["/opt/test-runner/bin/run.sh"]

# $ docker build --rm -t exercism/bash-test-runner .
# $ docker run -it --entrypoint bash exercism/bash-test-runner -c 'for i in awk bash bats bc jq; do "$i" --version | head -n1; done'
# GNU Awk 5.2.1, API 3.2, PMA Avon 8-g1, (GNU MPFR 4.2.2, GNU MP 6.3.0)
# GNU bash, version 5.2.37(1)-release (x86_64-pc-linux-gnu)
# Bats 1.11.1
# bc 1.07.1
# jq-1.7
