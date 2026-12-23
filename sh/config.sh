#!/bin/bash

# Gadi
HOST=${HOST:-gadi}
BASE=${BASE:-}
PROJECT=${PROJECT:-}
STORAGE=${STORAGE:-}
QUEUE=${QUEUE:-normal}
WALLTIME=${WALLTIME:-12:00:00}
MEM=${MEM:-16GB}
export MATLAB_MODULE=${MATLAB_MODULE:-matlab/R2023b}
export LICENCE_MODULE=${LICENCE_MODULE:-}

# Input and output files
export DATA=${DATA:-$PWD/data}
export BATHY=${BATHY:-$DATA/GLO-MFC_001_030_mask_bathy.nc}
export MEOW=${MEOW:-$DATA/MEOW-TNC/meow_ecos.shp}
export GLODAP=${GLODAP:-$DATA/GLODAPv3_Merged_Master_File.mat}
export OUT=${OUT:-$PWD/outputs}
