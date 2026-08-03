# AGENTS.md

## Project overview

This repository is the **CMS Long-Term Care Hospital (LTCH) Prospective Payment
System (PPS) Pricer, version 2021.2** — a set of IBM mainframe COBOL programs
that calculate the Medicare payment for an LTCH inpatient claim.

- `Original/cobol/` — COBOL programs.
  - `LTMGR212` — batch test manager (reads a bill file, calls the pricer, writes a report). `STOP RUN` entry.
  - `LTOPN212` — production entry subroutine (loads the PSF + wage-index files, then calls the driver).
  - `LTDRV212` — driver: resolves wage indexes and dispatches to the correct fiscal-year calculator by discharge date.
  - `LTCAL032` … `LTCAL212` — fiscal-year payment calculators. `LTCAL212` is the current FY2021 calculator (discharges on/after 2020-10-01).
- `Original/copybooks/` — DRG tables (`LTDRG*`, `IPDRG*`), wage-index / budget-neutrality tables, etc., `COPY`-ed into the calculators.
- `Original/data/` — human-readable CMS wage-index reference exports (not byte-aligned FD records).
- `COBOL-CODING-STANDARDS.md`, `bobz/naming-conventions.json` — coding standards and the variable/acronym glossary.

Call graph: `LTMGR212` → `LTOPN212` → `LTDRV212` → `LTCAL2xx`. Modules are called
dynamically by program name, so each is compiled to its own loadable module.

## Cursor Cloud specific instructions

### Toolchain
- There is **no build system** in the repo; the codebase is compiled with **GnuCOBOL (`cobc`)**, which the startup/update script installs (`apt-get install gnucobol`, currently 3.1.2). No package-manager manifest exists.
- Compile with dialect **`-std=ibm`** and always pass the copybook path **`-I Original/copybooks`** (the `COPY` members live there and use the `.cpy` extension).
- Programs are **fixed-format** COBOL (do NOT pass `-free`). They target `IBM-370`; treat them as subprograms compiled to modules (`cobc -m`), except `LTMGR212` which is the only main (`cobc -x`).
- Dynamic `CALL`s resolve modules at runtime via `COB_LIBRARY_PATH`, so run with `COB_LIBRARY_PATH=build` (or wherever the `.so` modules were built).

### Build / lint / run
- `harness/build.sh` compiles every module + the test harness and runs one sample FY2021 claim end to end.
- `harness/build.sh --lint` runs `cobc -fsyntax-only` over every program (this is the closest thing to a lint step).
- Build artifacts go to `build/` (gitignored). Nothing is installed system-wide by the build.

### Running the pricer end to end
- `harness/RUNPRICE.cbl` is a **development-only** test harness (not part of the CMS deliverable). It builds one in-memory LTCH claim, calls the FY2021 calculator `LTCAL212` directly (bypassing file I/O), and prints the return code + payment breakdown. This is the quickest way to prove the pricer runs. A clean run returns `PPS-RTC = 00` and a DRG-adjusted/final payment of `$121,517.33` for the sample DRG 004 claim.
- The production `LTMGR212` batch path is harder to exercise: it reads a 422-byte bill file (`UT-S-SYSUT1`) plus a Provider-Specific File and three wage-index files that `LTOPN212` opens (`UT-S-PPSPROV`, `UT-S-PPSCBSAX`, `UT-S-IPCBSAX`, `UT-S-PPSMSAX`). No sample PSF is checked in, and the `Original/data/*.txt` wage files are human-readable exports, not the fixed-80-byte FD records the code reads — they need conversion before `LTMGR212` can consume them.

### Known gotcha (do not "fix" unless asked)
- **`LTMGR212.cbl` does not compile under GnuCOBOL**: its `PROGRAM-ID` line is missing the trailing period (`PROGRAM-ID.  LTMGR212` with no `.`), which IBM Enterprise COBOL tolerated but GnuCOBOL rejects (`syntax error, unexpected ENVIRONMENT`). All 30 other programs compile cleanly. This is a source-level IBM-vs-GnuCOBOL compatibility difference, not an environment problem; leave the shipped source unchanged unless a task explicitly asks you to modify it.
