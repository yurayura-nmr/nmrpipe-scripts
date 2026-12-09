#!/bin/tcsh

# --------------------------------------------------------------------
# 13C-edited NOESY-HSQC (1H x 13C x 1H): Bruker ser -> NMRPipe .fid
# Run in the experiment folder containing "ser".
# Output: fid/${NAME}001.fid, 002, ...   Next: ft_cnoesy.com
# EDIT for your data: -xSW/-xOBS/-xCAR (same for y, z), -xN/-xT, -decim/-dspfvs/-grpdly
# (the values here are for our Bruker 600/700 MHz setups).
# Requires NMRPipe and csh/tcsh. https://github.com/yurayura-nmr/nmrpipe-scripts
# --------------------------------------------------------------------

setenv NAME cnoesy

bruk2pipe -verb -in ./ser \
  -bad 0.0 -ext -aswap -AMX -decim 2040 -dspfvs 20 -grpdly 67.9862060546875  \
  -xN              1024  -yN                64  -zN               128  \
  -xT               512  -yT                32  -zT                64  \
  -xMODE            DQD  -yMODE  Echo-AntiEcho  -zMODE        Complex  \
  -xSW         9803.922  -ySW        12315.271  -zSW         9803.922  \
  -xOBS         700.183  -yOBS         176.065  -zOBS         700.183  \
  -xCAR           4.776  -yCAR         27.7404  -zCAR           4.776  \
  -xLAB              1H  -yLAB             13C  -zLAB              HC  \
  -ndim               3  -aq2D          States                         \
  -out fid/${NAME}%03d.fid -verb -ov
