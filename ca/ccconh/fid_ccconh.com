#!/bin/csh

# --------------------------------------------------------------------
# CC(CO)NH (1H(HN) x 15N x 13C): Bruker ser -> NMRPipe .fid
# Run in the experiment folder containing "ser".
# Output: fid/${NAME}001.fid, 002, ...   Next: ft_ccconh.com
# EDIT for your data: -xSW/-xOBS/-xCAR (same for y, z), -xN/-xT, -decim/-dspfvs/-grpdly
# (the values here are for our Bruker 600/700 MHz setups).
# Requires NMRPipe and csh/tcsh. https://github.com/yurayura-nmr/nmrpipe-scripts
# --------------------------------------------------------------------

setenv NAME ccconh

bruk2pipe -verb -in ./ser \
  -bad 0.0 -ext -aswap -AMX -decim 2040 -dspfvs 20 -grpdly 67.9862060546875  \
  -xN              1024  -yN                48  -zN                80  \
  -xT               512  -yT                24  -zT                40  \
  -xMODE            DQD  -yMODE  Echo-AntiEcho  -zMODE        Complex  \
  -xSW         9803.922  -ySW         2483.855  -zSW        11261.261  \
  -xOBS         600.133  -yOBS          60.818  -zOBS         150.909  \
  -xCAR           4.778  -yCAR         119.101  -zCAR          40.746  \
  -xLAB              HN  -yLAB               N  -zLAB               C  \
  -ndim               3  -aq2D          States                         \
  -out fid/${NAME}%03d.fid -verb -ov
