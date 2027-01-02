# Porechop

Porechop trims adapters from Oxford Nanopore reads and can split reads that contain internal adapters.

Porechop is developed by the [Porechop project](https://github.com/rrwick/Porechop). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `porechop` · `0.2.4-r1`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/porechop/0.2.4-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/porechop) and [GHCR](https://github.com/taffish/porechop/pkgs/container/porechop).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

**Porechop 0.2.4** provides `porechop` for adapter trimming, read splitting and demultiplexing of Nanopore reads in plain or gzip-compressed FASTA or FASTQ. Upstream ended support in October 2018.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install porechop 0.2.4-r1
```

## Quick Start

Use `reads.fastq.gz` in a writable directory and keep the output name free of spaces and shell metacharacters.

```sh
taf-porechop-v0.2.4-r1 porechop  --input reads.fastq.gz  --output trimmed.fastq.gz  --threads 8
```

Look for the trimmed reads in `trimmed.fastq.gz`.

## Usage

### Upstream Maintenance Status

The upstream README declared Porechop **officially unsupported** and
"abandonware" in October 2018. Version `0.2.4` remains the newest official tag,
but its adapter catalog, defaults and assumptions predate current ONT kits and
basecallers.

This app provides a reproducible runtime for existing analyses and workflows.
It does not claim that Porechop is the preferred adapter-trimming method for new
ONT datasets. Confirm that the embedded adapter definitions and trimming
thresholds match the sequencing kit and basecalling workflow before production
use.

Show upstream version and help:

```sh
taf-porechop porechop --version
taf-porechop porechop --help
```

Trim adapters and split reads with internal adapters:

```sh
taf-porechop porechop \
  --input reads.fastq.gz \
  --output trimmed.fastq.gz \
  --threads 8
```

Discard reads with internal adapters:

```sh
taf-porechop porechop \
  --input reads.fastq.gz \
  --output trimmed.fastq.gz \
  --discard_middle \
  --threads 8
```

Demultiplex barcoded reads:

```sh
taf-porechop porechop \
  --input reads.fastq.gz \
  --barcode_dir barcode-bins \
  --require_two_barcodes \
  --threads 8
```

Write uncompressed reads to stdout:

```sh
taf-porechop porechop --input reads.fastq.gz --verbosity 0 > trimmed.fastq
```

### Command Mode

The app uses a thin TAFFISH command-mode wrapper:

```taf
<taf-app:container:ghcr.io/taffish/porechop:0.2.4-r1>
porechop ::*ARGV*::
```

Use explicit command mode for clarity:

```sh
taf-porechop porechop --help
taf-porechop porechop --version
```

Option-leading shorthand targets the default command:

```sh
taf-porechop -- --help
taf-porechop -- --version
```

### TAFFISH help

```sh
taf-porechop-v0.2.4-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/porechop/0.2.4-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

Accepted input:

- Plain or gzip-compressed FASTQ.
- Plain or gzip-compressed FASTA.
- A directory recursively searched for FASTQ files. Upstream also recognizes
  historical Albacore barcode directory names.

Output behavior:

- `--output/-o FILE` writes one trimmed FASTA/FASTQ file.
- `--barcode_dir/-b DIR` writes one file per barcode plus `none` unless
  unassigned reads are discarded.
- Without `-o` or `-b`, reads are written uncompressed to stdout and progress
  moves to stderr.
- `--format` can override filename-based format detection.
- Named `.gz` output invokes bundled `pigz`, falling back to `gzip` if needed.

Porechop explicitly rejects bzip2 and zip input. It does not support modern
compression formats such as zstd.

## Technical Details

Release: [v0.2.4-r1](https://github.com/taffish/porechop/tree/v0.2.4-r1) · [Package manifest](https://github.com/taffish/porechop/blob/585148602afb129295efef72d376609cec7493e4/taffish.toml) · Image: `ghcr.io/taffish/porechop:0.2.4-r1`

<details>
<summary>Package overview</summary>

TAFFISH tool app for [Porechop](https://github.com/rrwick/Porechop), an Oxford
Nanopore adapter trimmer that can remove end adapters, split or discard reads
with internal adapters, and perform barcode demultiplexing.

</details>

<details>
<summary>Package Identity</summary>

- App name: `porechop`
- Command: `taf-porechop`
- TAFFISH version: `0.2.4-r1`
- App kind: `tool`
- Container image: `ghcr.io/taffish/porechop:0.2.4-r1`
- Upstream: `rrwick/Porechop` tag `v0.2.4`
- Runtime source: official GitHub tag archive and source-built C++ backend
- Upstream runtime version: `0.2.4`
- Upstream license: `GPL-3.0-or-later`
- TAFFISH wrapper license: `Apache-2.0`

</details>

<details>
<summary>What Is Packaged</summary>

- `porechop`: the upstream `porechop-runner.py` CLI from tag `v0.2.4`.
- The compiled `cpp_functions.so` SeqAn alignment backend required through
  Python `ctypes`.
- The complete upstream Python modules and embedded adapter catalog.
- Python 3, `gzip`, and `pigz`; Porechop invokes `pigz` or `gzip` for named
  compressed output.
- Upstream README, GPL license, build provenance and the vendored SeqAn
  BSD-3-Clause notice.
- Small official fixtures used by offline smoke tests.

The source archive is pinned by SHA256:

```text
44b499157d933be43f702cec198d1d693dcb9276e3c545669be63c2612493299
```

The image uses the upstream-supported source-runner path (`make` followed by
`porechop-runner.py`) instead of the obsolete custom `setup.py install` path.
No Porechop source behavior is patched.

</details>

<details>
<summary>Scope</summary>

The app exposes the complete upstream CLI, including:

- automatic detection of embedded Nanopore adapter sets
- end-adapter trimming
- splitting reads at internal adapters
- `--discard_middle` and `--no_split` alternatives
- barcode demultiplexing with threshold and two-barcode controls
- FASTA and FASTQ input/output
- plain and gzip-compressed input/output
- recursively loaded FASTQ directories and historical Albacore barcode layouts
- adapter, alignment, trimming and splitting threshold controls

</details>

<details>
<summary>Runtime And Resource Boundaries</summary>

Porechop reads the complete input collection into Python objects, so memory use
scales with the full read set rather than only one streaming record. Its
alignment work uses a Python thread pool around a `ctypes` C++ backend; upstream
notes that this architecture limits thread-scaling efficiency. Set `--threads`
explicitly and validate memory/runtime on representative data.

No database, model download, network service, GPU, MPI runtime or license server
is required. Adapter sequences are embedded in `porechop/adapters.py` and are
fixed to the `v0.2.4` source snapshot.

For named gzip output, upstream `v0.2.4` constructs a `gzip`/`pigz` command with
`shell=True` and does not shell-quote the output or barcode path. Avoid spaces,
shell metacharacters and untrusted path strings. Compressed single-file output
also creates a short-lived `TEMP_<pid>.fastq` in the current working directory,
which must be writable.

Use a fresh barcode output directory. Existing same-named compressed bin files
may be removed and replaced by the upstream program.

</details>

<details>
<summary>Known Scientific Boundaries</summary>

- The adapter catalog and kit assumptions are static and may not cover current
  ONT chemistry or basecaller behavior.
- Adapter auto-detection can be slow or biased when adapter/barcode diversity is
  large or reads are non-randomly ordered.
- Base-space trimming cannot address signal-space adapter/basecalling problems.
- Demultiplexing was added as a secondary feature and is not a modern dedicated
  barcode classifier.

The image does not bundle basecallers, FAST5/POD5 tooling, signal-space
trimming, aligners, QC dashboards, Nanopolish, or community Porechop forks.

</details>

<details>
<summary>Platforms</summary>

The C++ backend is built natively and the runtime is validated for:

- `linux/amd64`
- `linux/arm64`

The TAFFISH package publishes Linux container images only.

</details>

<details>
<summary>Testing</summary>

Offline smoke coverage checks:

- source checksum, exact version and help surface
- Python imports and a direct `ctypes` call into `cpp_functions.so`
- dynamic library resolution
- a tiny CLI path without adapters
- official-fixture end trimming and internal-adapter splitting
- named gzip output through bundled `pigz`
- compressed barcode demultiplexing
- historical Albacore directory loading and barcode-call reconciliation
- gzip-compressed FASTA input and output

Smoke validates packaging and representative behavior, not current-kit
scientific suitability.

The unmodified upstream `v0.2.4` suite contains 85 tests: 82 pass against the
final tag on both architectures. Its three exact-list Albacore assertions
predate the upstream RBK004 adapter-selection change and were not updated with
that change. Replacing the final-tag logic with its official parent revision
makes those five Albacore tests pass, confirming that the mismatch is in the
stale test expectations rather than this packaging. This app keeps the final
`v0.2.4` behavior unchanged and tests its directory mode directly. With only
those three stale expected lists corrected, all 85 upstream tests pass on both
`linux/amd64` and `linux/arm64`.

</details>

<details>
<summary>Upstream Resources</summary>

- Homepage: <https://github.com/rrwick/Porechop>
- Packaged tag: <https://github.com/rrwick/Porechop/tree/v0.2.4>
- Upstream manual: <https://github.com/rrwick/Porechop/blob/v0.2.4/README.md>
- Source archive: <https://github.com/rrwick/Porechop/archive/refs/tags/v0.2.4.tar.gz>

</details>

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: GPL-3.0-or-later.

TAFFISH packaging metadata and documentation are distributed under
`Apache-2.0`.

Upstream Porechop source headers permit redistribution under GPL version 3 or
later. The upstream GPL text is preserved in the image. Porechop vendors SeqAn
headers under BSD-3-Clause terms; their notice is preserved separately in
`/opt/porechop/share/licenses/porechop/SEQAN-BSD-3-CLAUSE.txt`.

The upstream README does not provide a dedicated paper or formal citation. Cite
the upstream project when required:

```text
Ryan Wick. Porechop: adapter trimmer for Oxford Nanopore reads.
https://github.com/rrwick/Porechop
```

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
