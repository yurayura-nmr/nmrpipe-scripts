# HSQC processing

2D processing scripts for 1H-15N and 1H-13C HSQC experiments (Bruker data). Requires NMRPipe and tcsh (or csh).

| Script | Purpose |
|---|---|
| `fidft_nhsqc.com` | Standard 1H-15N HSQC (States / Echo-AntiEcho) |
| `fidft_nhsqc_heavy_water_suppression.com` | Same, with stronger solvent filtering for water-noisy spectra |
| `fidft_nhsqc_lineshapeAnalysis.com` | EM apodization and `.nv` output for lineshape fitting (e.g. TITAN) |
| `fidft_chsqc.com` | Constant-time 1H-13C HSQC |
| `ftfid_ipap_nhsqc.com` | IPAP 1H-15N HSQC (for RDC / J-coupling measurements) |
| `titration/` | Batch processing of titration series |
| `star_file_quick_1H13C_view.py` | Quick view of 1H/13C shifts from a BMRB/NMR-STAR file |

New to NMRPipe? Follow the step-by-step tutorial:

1. [From acquisition to Fourier transform](../docs/tutorial_1_acquisition_to_ft.md)
2. [Phasing with nmrDraw](../docs/tutorial_2_phasing_nmrdraw.md)
