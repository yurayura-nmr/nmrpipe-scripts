#!/bin/tcsh

# --------------------------------------------------------------------
# 1H-1H NOESY: conversion + processing
# EDIT for your data: -xSW/-xOBS/-xCAR (same for y, z), -xN/-xT, -decim/-dspfvs/-grpdly
# (the values here are for our Bruker 600/700 MHz setups).
# Also check for your data: phases (PS -p0/-p1), apodization (SP), EXT limits.
# Requires NMRPipe and csh/tcsh. https://github.com/yurayura-nmr/nmrpipe-scripts
# --------------------------------------------------------------------

# 1H-1H NOESY

# Optional lines (commented out here) for tricky (low S/N) data
# -size : to specify size of window to optimize signal-to-noise versus resolution
# -fn LP: low quality data might be better without LP

bruk2pipe -verb -in ./ser \
  -bad 0.0 -ext -noaswap -AMX -decim 16 -dspfvs 12 -grpdly -1  \
  -xN              1024  -yN               256  \
  -xT               512  -yT               128  \
  -xMODE            DQD  -yMODE    States-TPPI  \
  -xSW         8389.262  -ySW         8389.257  \
  -xOBS         600.133  -yOBS         600.133  \
  -xCAR           4.700  -yCAR           4.700  \
  -xLAB             1Hx  -yLAB             1Hy  \
  -ndim               2  -aq2D         Complex  \
  -out ./hh_noesy.fid -verb -ov

nmrPipe -in hh_noesy.fid \
| nmrPipe -fn SOL                                            \
| nmrPipe -fn SP -c 0.5 -off 0.4 -end 0.95 -pow 1            \
#| nmrPipe -fn SP -c 0.5 -off 0.4 -end 0.95 -pow 1 -size 512 \
| nmrPipe -fn ZF -size 4096                                  \
| nmrPipe -fn FT -verb                                       \
| nmrPipe -fn PS -p0 83.3 -p1 -29 -di                        \
| nmrPipe -fn TP                                             \
| nmrPipe -fn LP -auto                                       \
| nmrPipe -fn SP -c 0.5 -off 0.5 -end 1 -pow 1               \
#| nmrPipe -fn SP -c 0.5 -off 0.5 -end 1 -pow 1 -size 64     \
| nmrPipe -fn ZF -size 2048                                  \
| nmrPipe -fn FT -alt -verb                                  \
| nmrPipe -fn PS -p0 -90 -p1 180 -di                         \
| nmrPipe -fn POLY -auto -ord 0                              \
| nmrPipe -fn TP                                             \
| nmrPipe -fn POLY -auto -ord 0                              \
#| nmrPipe -fn EXT -left -sw                                 \
#| nmrPipe -fn EXT -x1 11.0ppm -xn 6.0ppm -sw                \
| nmrPipe -out hh_noesy.ft2 -ov
