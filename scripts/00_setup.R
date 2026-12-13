#-------------------------------------
# 00 Setup: libraries
# Run from the project root (open iowa-hill-legacy-features.Rproj).
# Every other R script sources this file first.
#
# The study area location is set in scripts/01_get_dem.py (placeholder).
#-------------------------------------

library(terra)
library(rpart)
library(rpart.plot)

terraOptions(progress = 0)   # hide terra's progress bar
