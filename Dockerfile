# Debian's bash links against glibc. Alpine's bash links against musl, and
# musl's memory allocator is slow for the way bats uses bash: bats runs about
# 2,000 bash commands for each test, and each one allocates and frees memory.
# An empty file of 50 tests takes 2.35s on Alpine and 1.43s here.
#
# To refresh, copy the Digest from
# docker image inspect debian:trixie-slim | jq -r '.[0].RepoDigests[0]'
# and use it in both FROM lines.

# This stage downloads ShellCheck and checks it against the SHA-256 checksums
# published with the release. To upgrade, change the version and both
# checksums (they are on the release page, or run sha256sum on the files).
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS shellcheck
ARG SHELLCHECK_VERSION=0.11.0
ARG SHELLCHECK_SHA256_X86_64=8c3be12b05d5c177a04c29e3c78ce89ac86f1595681cab149b65b97c4e227198
ARG SHELLCHECK_SHA256_AARCH64=12b331c1d2db6b9eb13cfca64306b1b157a86eb69db83023e261eaa7e7c14588
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl xz-utils && \
    case "$(dpkg --print-architecture)" in \
        amd64) arch=x86_64  sha256=$SHELLCHECK_SHA256_X86_64 ;; \
        arm64) arch=aarch64 sha256=$SHELLCHECK_SHA256_AARCH64 ;; \
        *) echo "No ShellCheck build for this architecture" >&2; exit 1 ;; \
    esac && \
    file="shellcheck-v${SHELLCHECK_VERSION}.linux.${arch}.tar.xz" && \
    curl -fsSL -o "/tmp/$file" \
        "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSION}/$file" && \
    echo "$sha256  /tmp/$file" | sha256sum --check --strict && \
    tar -xJf "/tmp/$file" -C /usr/local/bin --strip-components=1 \
        "shellcheck-v${SHELLCHECK_VERSION}/shellcheck"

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
