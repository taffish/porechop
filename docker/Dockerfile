FROM debian:12-slim AS builder

ARG PORECHOP_VERSION=0.2.4
ARG PORECHOP_COMMIT=109e437280436d1ec27e5a5b7a34ffb752176390
ARG PORECHOP_SHA256=44b499157d933be43f702cec198d1d693dcb9276e3c545669be63c2612493299
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            ca-certificates \
            curl \
            g++ \
            make; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/porechop-build

RUN set -eux; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL \
      "https://github.com/rrwick/Porechop/archive/refs/tags/v${PORECHOP_VERSION}.tar.gz" \
      -o porechop.tar.gz; \
    echo "${PORECHOP_SHA256}  porechop.tar.gz" | sha256sum -c -; \
    mkdir src; \
    tar -xzf porechop.tar.gz -C src --strip-components=1; \
    cd src; \
    make -j "$(nproc)" release CXXFLAGS="-Wall -Wextra -pedantic"; \
    strip porechop/cpp_functions.so; \
    install -d \
      /opt/porechop/bin \
      /opt/porechop/python/porechop \
      /opt/porechop/share/doc/porechop \
      /opt/porechop/share/licenses/porechop \
      /opt/porechop/share/testdata; \
    for file in porechop/*.py; do \
      install -m 0644 "${file}" /opt/porechop/python/porechop/; \
    done; \
    install -m 0755 porechop-runner.py /opt/porechop/bin/porechop; \
    install -m 0755 porechop/cpp_functions.so /opt/porechop/python/porechop/cpp_functions.so; \
    install -m 0644 README.md /opt/porechop/share/doc/porechop/README.md; \
    install -m 0644 LICENSE /opt/porechop/share/doc/porechop/LICENSE; \
    install -m 0644 LICENSE /opt/porechop/share/licenses/porechop/LICENSE; \
    sed -n '1,31p' porechop/include/seqan/align.h \
      > /opt/porechop/share/licenses/porechop/SEQAN-BSD-3-CLAUSE.txt; \
    install -m 0644 test/test_one_adapter_set.fastq \
      /opt/porechop/share/testdata/test_one_adapter_set.fastq; \
    install -m 0644 test/test_barcodes.fastq \
      /opt/porechop/share/testdata/test_barcodes.fastq; \
    install -m 0644 test/test_format.fasta.gz \
      /opt/porechop/share/testdata/test_format.fasta.gz; \
    cp -a test/test_albacore_directory \
      /opt/porechop/share/testdata/test_albacore_directory; \
    { \
      echo "Porechop ${PORECHOP_VERSION}"; \
      echo "source=https://github.com/rrwick/Porechop/archive/refs/tags/v${PORECHOP_VERSION}.tar.gz"; \
      echo "source_sha256=${PORECHOP_SHA256}"; \
      echo "upstream_tag=v${PORECHOP_VERSION}"; \
      echo "upstream_commit=${PORECHOP_COMMIT}"; \
      echo "build=official source-runner path plus compiled SeqAn C++ backend"; \
      echo "upstream_license=GPL-3.0-or-later"; \
      echo "bundled_seqan_headers_license=BSD-3-Clause"; \
    } > /opt/porechop/share/doc/porechop/source.txt

FROM debian:12-slim

LABEL org.opencontainers.image.title="porechop" \
      org.opencontainers.image.description="TAFFISH wrapper for Porechop Nanopore adapter trimming" \
      org.opencontainers.image.source="https://github.com/rrwick/Porechop" \
      org.opencontainers.image.licenses="Apache-2.0"

ARG PORECHOP_VERSION=0.2.4
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONPATH=/opt/porechop/python \
    PATH=/opt/porechop/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            gzip \
            grep \
            libc-bin \
            libstdc++6 \
            pigz \
            python3; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY --from=builder /opt/porechop /opt/porechop
COPY docker/porechop-smoke.sh /opt/porechop/share/testdata/porechop-smoke.sh

RUN set -eux; \
    chmod 0755 /opt/porechop/share/testdata/porechop-smoke.sh; \
    ln -s /opt/porechop/bin/porechop /usr/local/bin/porechop; \
    grep -F "source_sha256=44b499157d933be43f702cec198d1d693dcb9276e3c545669be63c2612493299" \
      /opt/porechop/share/doc/porechop/source.txt >/dev/null; \
    porechop --version 2>&1 | grep -Fx "${PORECHOP_VERSION}" >/dev/null; \
    porechop --help 2>&1 | grep -F -- "--barcode_dir" >/dev/null; \
    porechop --help 2>&1 | grep -F -- "--discard_middle" >/dev/null; \
    python3 -c 'from porechop.version import __version__; from porechop.cpp_function_wrappers import adapter_alignment; assert __version__ == "0.2.4"; assert float(adapter_alignment("ACGTACGT", "ACGTACGT", (3, -6, -5, -2)).split(",")[-1]) == 100.0'; \
    ldd /opt/porechop/python/porechop/cpp_functions.so > /tmp/porechop-ldd.txt; \
    if grep -F "not found" /tmp/porechop-ldd.txt; then exit 1; fi; \
    /opt/porechop/share/testdata/porechop-smoke.sh \
      buildtime /tmp/taf-porechop-build-check; \
    rm -rf /tmp/porechop-ldd.txt

ENV TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=porechop \
    TAFFISH_VERSION=${PORECHOP_VERSION} \
    TAFFISH_RELEASE=1

WORKDIR /work
