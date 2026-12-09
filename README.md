# nmrpipe-scripts

[NMRPipe](https://www.ibbr.umd.edu/nmrpipe/) processing scripts for common biomolecular NMR experiments (Bruker data), plus a few related tools and notes.
They are maintained as a reference for our own lab, but you are welcome to use and adapt them.

> **Please read before using.** The scripts contain the acquisition parameters of *our* spectrometers and samples
> (spectral widths, carrier frequencies, number of points, Bruker digital-filter settings, phases).
> They will not give correct spectra on your data until you adjust them. See [Adapting a script](#adapting-a-script).

## Contents

| Folder | Contents |
|---|---|
| [`hsqc/`](hsqc) | 1H-15N and 1H-13C HSQC (incl. IPAP, lineshape analysis, titration series) |
| [`ca/`](ca) | 3D experiments with 13C-alpha/beta as third dimension: HNCA, HNCACB, HN(CO)CA, CBCA(CO)NH, CC(CO)NH |
| [`co/`](co) | 3D experiments with carbonyl carbon: HNCO, HN(CA)CO |
| [`ha/`](ha) | 3D experiments with side-chain protons: HBHA(CO)NH, HBHANH, HCC(CO)NH, HCCH-TOCSY |
| [`noe/`](noe) | NOESY and heteronuclear NOE: 15N/13C-edited NOESY, 1H-1H NOESY, 1H-15N NOE |
| [`dss_1d/`](dss_1d) | Chemical-shift referencing with DSS (`dss.py`, with example data) |
| [`pulseprograms/`](pulseprograms) | Bruker pulse programs for quick reference (not validated for other hardware) |
| [`nmr-tools/`](nmr-tools) | Helper scripts and notes: FLYA, MARS, BARASA, CCPN, R2 dispersion, RDC |
| [`docs/`](docs) | Step-by-step tutorial: from raw data to a phased spectrum |

## Requirements

- [NMRPipe](https://www.ibbr.umd.edu/nmrpipe/) on a Linux/macOS machine, with `tcsh` or `csh` installed (the `.com` scripts are csh scripts)
- Bruker TopSpin data (the `ser`/`fid` files)
- For the Python tools: Python 3 with `numpy`, `matplotlib` and `nmrglue` (`pip install -r requirements.txt`)

## Naming convention

| Prefix | Meaning |
|---|---|
| `fid_*.com` | Convert Bruker `ser` to NMRPipe format (`bruk2pipe`) |
| `ft_*.com` | Process the converted data (apodization, Fourier transform, phasing, ...) |
| `fidft_*.com` | Both steps in one script (used for 2D spectra) |

## Quick start (3D example)

```bash
cd my_experiment/            # TopSpin experiment folder containing "ser"
cp /path/to/nmrpipe-scripts/ca/hnca/*.com .
chmod +x *.com
# edit fid_hnca.com first (see below), then:
./fid_hnca.com               # Bruker ser -> fid/hnca001.fid, ...
./ft_hnca.com                # processing -> fid/hnca001.ft3, ... and hnca.nv
```

For 2D spectra, a single `fidft_*.com` does everything. A longer tutorial for first-time users is in [`docs/`](docs/tutorial_1_acquisition_to_ft.md).

## Adapting a script

Open the `fid_*.com` / `fidft_*.com` file and update the `bruk2pipe` block from your own acquisition parameters (`acqus`, `acqu2s`, ...):

- `-xSW/-ySW/-zSW`, `-xOBS/...`, `-xCAR/...`: spectral width (Hz), spectrometer frequency (MHz), carrier (ppm)
- `-xN/-xT` etc.: number of points (real+imaginary) and complex points
- `-decim`, `-dspfvs`, `-grpdly`: Bruker digital filter. Wrong values give a rolling baseline and bad phases.
- `-xMODE/-yMODE/-zMODE` and `-aq2D`: States, Echo-AntiEcho (gradient-selected), TPPI, ...

Then check the `ft_*.com` phases (`PS -p0 -p1`), window functions (`SP`, `EM`) and extraction limits (`EXT`) for your spectrum.
Each script has a short header explaining its input and output.

## Notes on line endings

The `.com`/`.sh` scripts must have Unix (LF) line endings to run under csh. A `.gitattributes` file enforces this on checkout, including on Windows.

## Tutorial and related material

- [NMRPipe tutorial in MedSciLearn](https://github.com/yurayura-nmr/MedSciLearn/tree/main/nmrPipe)
- Notes on the automatic assignment program [FLYA](https://www.bio.uzh.ch/plueckthun/antibody/nmr/flya.html), including its use from CCPNmr Analysis version 2 (`nmr-tools/FLYA`)

## Citation

If these scripts are useful for your work, please cite the repository (see `CITATION.cff`, or use the "Cite this repository" button on GitHub), and cite NMRPipe:

Delaglio, F., Grzesiek, S., Vuister, G. W., Zhu, G., Pfeifer, J., Bax, A. NMRPipe: a multidimensional spectral processing system based on UNIX pipes. *J. Biomol. NMR* **6**, 277-293 (1995).

## Disclaimer

Provided as is, without warranty (see [LICENSE](LICENSE)). Always check the processed spectra against your own data before using them for analysis.
