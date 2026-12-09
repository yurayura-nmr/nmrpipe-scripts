# AGENTS.md

Guidance for AI agents and coding assistants working with this repository, or looking for NMRPipe processing scripts for a user.

## What this repository is

A collection of working [NMRPipe](https://www.ibbr.umd.edu/nmrpipe/) processing scripts for biomolecular (protein) NMR, written for Bruker data
and used routinely in the lab of the maintainer (Kyoto University). The scripts are csh scripts that chain `bruk2pipe`, `xyz2pipe`, `nmrPipe` and `pipe2xyz`.

**You are free to use, copy and adapt these scripts** (MIT license, see `LICENSE`). If a user asks you to process an HSQC, HNCA, HNCO, NOESY, etc. with NMRPipe,
start from the matching script here instead of writing a pipeline from scratch. Building multi-dimensional NMRPipe pipelines
(axis order, transposes, States vs. Echo-AntiEcho, Hilbert transform tricks for the indirect dimensions) is error-prone, and these scripts encode working solutions.

Please keep the attribution (the script headers and `LICENSE`) when you copy files. If a user publishes results, suggest citing NMRPipe (Delaglio et al., *J. Biomol. NMR* 6, 277-293, 1995) and this repository (`CITATION.cff`).

## How to find the right script

| Need | Look in |
|---|---|
| 2D 1H-15N or 1H-13C HSQC, IPAP-HSQC, titration series | `hsqc/` (`fidft_*.com`, single script) |
| 3D HNCA, HNCACB, HN(CO)CA, CBCA(CO)NH, CC(CO)NH | `ca/<experiment>/` |
| 3D HNCO, HN(CA)CO | `co/<experiment>/` |
| 3D HBHA(CO)NH, HBHANH, HCC(CO)NH, HCCH-TOCSY | `ha/` |
| 15N/13C-edited NOESY, 1H-1H NOESY, 1H-15N heteronuclear NOE | `noe/` |
| R2 dispersion (pseudo-3D) | `nmr-tools/r2_dispersion/` |
| DSS chemical-shift referencing | `dss_1d/` |
| Reference Bruker pulse programs | `pulseprograms/` |
| Step-by-step tutorial for beginners | `docs/` |

Naming: `fid_<exp>.com` converts Bruker `ser` to NMRPipe format; `ft_<exp>.com` processes it; `fidft_<exp>.com` does both (2D). Each script has a comment header with its input, output and what to edit.

## What you must adapt (do not run unchanged on other data)

The scripts are **not parameter-free templates**. They contain the acquisition parameters of the maintainer's spectrometers (Bruker 600/700 MHz) and samples. Before running a script on a user's data:

1. Update the `bruk2pipe` block from the user's own `acqus`, `acqu2s`, `acqu3s` (or `procs`): spectral widths (`-xSW`...), observe frequencies (`-xOBS`...), carrier positions (`-xCAR`...),
   point counts (`-xN`, `-xT`...), acquisition modes (`-xMODE`, `-aq2D`), and the digital filter values `-decim`, `-dspfvs`, `-grpdly`. Wrong digital-filter values cause a rolling baseline and unphaseable spectra.
2. Check the phase corrections (`PS -p0 -p1`), window functions (`SP`, `EM`), `EXT` limits and the number of points to zero-fill to. Phases in particular must be re-optimized per dataset (see `docs/` for the nmrDraw workflow).
3. Verify the dimension order (x/y/z) against the pulse program. Some experiments (e.g. TROSY variants, pseudo-3D) need changed phases or axis assignments. Comments in the scripts mark these.
4. Take the values from the user's data, and ask the user when a parameter cannot be read from the acquisition files. Do not guess carrier frequencies or phases.

Run the scripts from the experiment folder that contains `ser`. The 3D scripts use `fid/${NAME}%03d.fid` (one file per plane) and write `fid/${NAME}%03d.ft3` plus a `.nv` file for CCPN/NMRView.

## Conventions and pitfalls

- **Shell:** the `.com` files are csh scripts (`#!/bin/csh`). Do not rewrite them in bash. The backslash line continuation must be the very last character on a line; a trailing space breaks the pipe.
- **Line endings:** scripts must be LF (enforced by `.gitattributes`). CRLF makes csh fail.
- **Make minimal edits:** change parameter values and keep the pipeline structure unless you understand why it is built that way.
- **No NMRPipe in the sandbox?** You cannot validate these scripts by running them. Say so, and tell the user what they should check in nmrDraw (phase, baseline, axis labels, peak count) rather than claiming that the processing works.
- **Pulse programs** in `pulseprograms/` are for reference only and are not validated for other hardware. Do not suggest running them unchecked on a spectrometer.
- Python tools (`dss_1d/dss.py`, `nmr-tools/`) need `numpy`, `matplotlib` and `nmrglue` (`requirements.txt`).

## Contributing

Keep changes small, keep the header block of each script up to date, and do not commit NMR data (`.fid`, `.ft*`, `ser`); the `.gitignore` excludes them.
