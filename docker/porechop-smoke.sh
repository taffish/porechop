#!/bin/sh
set -eu

mode="${1:-all}"
tmp="${2:-/tmp/taf-porechop-smoke-$$}"
fixture_root=/opt/porechop/share/testdata

if [ "${mode}" = "all" ]; then
    for part in buildtime trim gzip barcode albacore fasta; do
        "$0" "${part}" "${tmp}/${part}"
    done
    exit 0
fi

case "${tmp}" in
    /tmp/taf-porechop-*) ;;
    *)
        echo "temporary path must start with /tmp/taf-porechop-" >&2
        exit 2
        ;;
esac

rm -rf "${tmp}"
mkdir -p "${tmp}"
trap 'rm -rf "${tmp}"' EXIT HUP INT TERM
cd "${tmp}"

case "${mode}" in
    buildtime)
        python3 -c 'seq = "A" * 200; print("@clean\n" + seq + "\n+\n" + "I" * 200)' > clean.fastq
        porechop \
          --input clean.fastq \
          --output clean.out.fastq \
          --adapter_threshold 100 \
          --check_reads 1 \
          --threads 1 \
          --verbosity 0
        test -s clean.out.fastq
        grep -F '@clean' clean.out.fastq >/dev/null
        grep -F "$(python3 -c 'print("A" * 200)')" clean.out.fastq >/dev/null
        ;;
    trim)
        porechop \
          --input "${fixture_root}/test_one_adapter_set.fastq" \
          --output trimmed.fastq \
          --threads 2 \
          --verbosity 0
        test "$(grep -c '^@' trimmed.fastq)" -eq 12
        grep -F '@6_1' trimmed.fastq >/dev/null
        grep -F '@6_2' trimmed.fastq >/dev/null
        grep -F '@9_1' trimmed.fastq >/dev/null
        grep -F '@9_2' trimmed.fastq >/dev/null
        ;;
    gzip)
        porechop \
          --input "${fixture_root}/test_one_adapter_set.fastq" \
          --output trimmed.fastq.gz \
          --threads 2 \
          --verbosity 1 \
          > run.log
        grep -F 'pigz found - using it to compress instead of gzip' run.log >/dev/null
        gzip -t trimmed.fastq.gz
        test "$(gzip -cd trimmed.fastq.gz | grep -c '^@')" -eq 12
        ;;
    barcode)
        porechop \
          --input "${fixture_root}/test_barcodes.fastq" \
          --barcode_dir bins \
          --format fastq.gz \
          --threads 2 \
          --verbosity 0
        for name in BC01 BC02 BC03 none; do
            test -s "bins/${name}.fastq.gz"
            gzip -t "bins/${name}.fastq.gz"
        done
        gzip -cd bins/BC01.fastq.gz | grep -F '@1' >/dev/null
        gzip -cd bins/BC02.fastq.gz | grep -F '@2' >/dev/null
        gzip -cd bins/BC03.fastq.gz | grep -F '@3' >/dev/null
        gzip -cd bins/none.fastq.gz | grep -F '@6' >/dev/null
        ;;
    albacore)
        porechop \
          --input "${fixture_root}/test_albacore_directory" \
          --barcode_dir albacore-bins \
          --threads 2 \
          --verbosity 0
        for name in BC01 BC02 BC03 none; do
            test -s "albacore-bins/${name}.fastq"
        done
        test "$(grep -c '^@' albacore-bins/BC01.fastq)" -eq 3
        test "$(grep -c '^@' albacore-bins/BC02.fastq)" -eq 3
        test "$(grep -c '^@' albacore-bins/BC03.fastq)" -eq 4
        test "$(grep -c '^@' albacore-bins/none.fastq)" -eq 23
        grep -F '@7da83605-ace3-45db-bb61-05bebf640e70' albacore-bins/BC03.fastq >/dev/null
        grep -F '@b8db6753-a98a-40c3-8f80-aadedcf4d1e4' albacore-bins/none.fastq >/dev/null
        ;;
    fasta)
        porechop \
          --input "${fixture_root}/test_format.fasta.gz" \
          --output trimmed.fasta.gz \
          --threads 1 \
          --verbosity 0
        gzip -t trimmed.fasta.gz
        test "$(gzip -cd trimmed.fasta.gz | grep -c '^>')" -eq 12
        gzip -cd trimmed.fasta.gz | grep -F '>9_2' >/dev/null
        ;;
    *)
        echo "usage: porechop-smoke.sh {buildtime|trim|gzip|barcode|albacore|fasta|all} [tmpdir]" >&2
        exit 2
        ;;
esac
