#!/bin/tcsh

# --------------------------------------------------------------------
# HN(CO)CA (1H(HN) x 15N x 13C(CA)): Bruker ser -> NMRPipe .fid
# Run in the experiment folder containing "ser".
# Output: fid/${NAME}001.fid, 002, ...   Next: ft_hncoca.com
# EDIT for your data: -xSW/-xOBS/-xCAR (same for y, z), -xN/-xT, -decim/-dspfvs/-grpdly
# (the values here are for our Bruker 600/700 MHz setups).
# Requires NMRPipe and csh/tcsh. https://github.com/yurayura-nmr/nmrpipe-scripts
# --------------------------------------------------------------------

setenv NAME hncoca

bruk2pipe -in ser \
  -bad 0.0 -ext -aswap -AMX -decim 2040 -dspfvs 20 -grpdly 67.9862060546875  \
  -xN              1024  -yN                64  -zN                64  \
  -xT               512  -yT                32  -zT                32  \
  -xMODE            DQD  -yMODE  Echo-AntiEcho  -zMODE        Complex  \
  -xSW         9803.922  -ySW         2554.931  -zSW         4930.966  \
  -xOBS         700.183  -yOBS          70.957  -zOBS         176.070  \
  -xCAR           4.773  -yCAR         117.075  -zCAR          56.234  \
  -xLAB              HN  -yLAB             15N  -zLAB             13C  \
  -ndim               3  -aq2D          States                         \
  -out fid/${NAME}%03d.fid -verb -ov
