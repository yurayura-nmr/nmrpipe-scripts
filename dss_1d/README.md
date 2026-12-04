# DSS chemical shift referencing

## DSS addition to the sample

Add DSS to 0.2 mM in the sample (stock solution: 100 mM).
For example, 0.7 µl of DSS stock solution for 350 µl of sample.

## 1D NMR processing for chemical shift referencing (DSS proton shift)

This folder contains 1D NMR processing scripts for a 1D proton NMR experiment.

Requirements: NMRPipe, tcsh (or csh) and python3.

1. Process the DSS 1D spectrum (`fidft_dss.com`) and measure the proton shift of the DSS methyl line, e.g. by peak picking in nmrDraw.
2. Run `dss.py` inside the Bruker experiment directory of the spectrum to be referenced. The script needs the `acqus` etc. files and `pulseprogram`.
3. Enter the measured DSS shift when asked.

The script then calculates the referenced carrier positions for 1H, 15N and 13C, for use in your NMRPipe `fid.com`.
This works for multidimensional experiments such as HBHA(CO)NH or 15N-edited NOESY, **subject to the carrier check below**.

The script assumes that 13C is on channel 2 (`O2`, f2) and 15N on channel 3 (`O3`, f3).

## Warning: an indirect carrier is not always O2 or O3

Some pulse programs move a carrier during the sequence, for example:

```
d11 fq=cnst23(bf ppm):f2
```

If the carrier is moved before an indirect evolution period, that dimension is centred at the new position, **not** at `O2`.
A `-yCAR` or `-zCAR` calculated from `O2` is then wrong, and the whole axis is shifted by the difference.
Nothing fails during processing, so this is easy to miss.

### Example

A CBCA(CO)NH recorded at 700 MHz had `O2` = 38 ppm (nominal), but the pulse program jumped to `cnst23` = 41 ppm for the CA/CB evolution period.

| 13C centre | DSS-referenced value |
|---|---|
| From `O2` (wrong for this dimension) | 40.666 ppm |
| From `cnst23` (correct) | 43.666 ppm |

Processing with 40.666 put every CA and CB shift 3.0 ppm too low.
It was noticed because an alanine CB fell outside the expected range for that residue type.
Setting the 13C reference to 43.666 ppm fixed it.

### What `dss.py` checks

After printing the usual centres, the script:

- searches `pulseprogram` for `fq=` carrier jumps and `fq1:f2`-style frequency lists;
- prints a warning if it finds any;
- for the `cnstNN(bf ppm)` form, calculates the DSS-referenced centre of each jump from `cnst` and `BF2`/`BF3`;
- warns if `pulseprogram` is missing.

Output for the example above (DSS measured at -0.0016 ppm):

```
  f2: fq=cnst23(bf ppm)  nominal 41 ppm  ->  DSS-referenced center 43.6661 ppm
  f2: fq=cnst21(bf ppm)  nominal 174.5 ppm  ->  DSS-referenced center 177.1664 ppm
```

**The script does not decide which value belongs to which dimension.**
Read the pulse program and find which carrier position is active during each indirect evolution period.
Here, `cnst23` applies to the CA/CB evolution; `cnst21` is a later jump to the carbonyl region.

A warning means "check this", not "this is wrong". If the `cnst` value equals the `O2` position, the usual centre is already correct.

### Fixing an affected spectrum

Either:

- set the correct `-yCAR` or `-zCAR` in `fid.com` and reprocess, or
- change the reference of that dimension in the analysis software by the difference. Peaks already picked then move with the axis.

### Sanity check after processing

Before picking peaks, compare a few easily recognised shifts (e.g. Gly CA, Thr CB, Ala CB) with typical values.
An offset of several ppm suggests a wrong carrier.

### Testing status

Tested with HNCO and CBCA(CO)NH datasets and a 1D DSS spectrum.
The handling of frequency lists and of a missing `pulseprogram` file has not been tested.
