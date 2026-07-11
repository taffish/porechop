porechop 0.2.4-r1

Purpose:
  Porechop detects Oxford Nanopore adapters, trims adapters from read ends,
  splits or discards reads with internal adapters, and can perform legacy
  barcode demultiplexing.

Maintenance status:
  Upstream declared Porechop officially unsupported in October 2018. This app
  reproduces the final v0.2.4 tag and its embedded adapter catalog; verify that
  those adapters and thresholds are suitable for the ONT kit and basecaller.

Usage:
  taf-porechop porechop --version
  taf-porechop porechop --help
  taf-porechop porechop -i reads.fastq.gz -o trimmed.fastq.gz --threads 8
  taf-porechop porechop -i reads.fastq.gz -b barcode-bins --threads 8

Common workflows:
  Trim end adapters and split reads containing internal adapters:
    taf-porechop porechop -i reads.fastq.gz -o trimmed.fastq.gz

  Discard reads containing internal adapters instead of splitting them:
    taf-porechop porechop -i reads.fastq.gz -o trimmed.fastq.gz --discard_middle

  Keep reads intact while skipping internal-adapter splitting:
    taf-porechop porechop -i reads.fastq.gz -o trimmed.fastq.gz --no_split

  Demultiplex reads into barcode files:
    taf-porechop porechop -i reads.fastq.gz -b barcode-bins --require_two_barcodes

  Reconcile a historical Albacore barcode directory:
    taf-porechop porechop -i albacore-output -b reconciled-bins

Packaged command:
  porechop   Upstream Python CLI with its compiled SeqAn C++ alignment backend.

Inputs:
  FASTQ/FASTA        Plain or gzip-compressed read file.
  input directory   Recursively searched for FASTQ files; historical Albacore
                    barcode directories are understood by upstream v0.2.4.

Key outputs:
  -o FILE            Trimmed FASTQ/FASTA; .gz names use bundled pigz or gzip.
  -b DIRECTORY       One file per called barcode plus a none bin by default.
  stdout             Trimmed, uncompressed reads when neither -o nor -b is set.

Platform and resources:
  Native linux/amd64 and linux/arm64 images are built from source. Porechop
  loads reads into memory; use --threads explicitly and budget RAM for the full
  input. No database, network, GPU, MPI runtime, or license server is required.

Boundaries:
  Only plain and gzip-compressed FASTA/FASTQ are supported; bzip2 and zip input
  are rejected upstream. Named gzip output uses an unquoted upstream shell call,
  so avoid spaces and shell metacharacters in output and barcode paths.
  The embedded adapter catalog is static and can be outdated for modern kits.
  This app does not bundle basecallers, signal-space trimming, QC reports, or
  newer community reimplementations/forks.

Detailed documentation:
  https://github.com/rrwick/Porechop
  https://github.com/rrwick/Porechop/blob/v0.2.4/README.md

Wrapper options:
  taf-porechop --help       Show this TAFFISH help.
  taf-porechop --version    Show TAFFISH wrapper version.
  taf-porechop --compile    Compile the TAFFISH wrapper.
  taf-porechop -- --help    Pass option-leading arguments to the default command.
