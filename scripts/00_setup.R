#-------------------------------------
# 00 Setup: libraries and study area
# Run from the project root (open iowa-hill-legacy-features.Rproj).
# Every other R script sources this file first.
#-------------------------------------

library(terra)
library(stringr)
library(RColorBrewer)
library(rpart)
library(rpart.plot)

terraOptions(progress = 0)   # hide terra's progress bar

#-------------------------------------
# Study area bounding box (WGS84 lon/lat)
#
# PLACEHOLDER: the original Iowa Hill study area coordinates are withheld
# from this public repository for privacy. Enter your own bounding box here.
# The original study area was about 2.7 km x 3.4 km (0.03 x 0.03 degrees).
# Use the same values in scripts/02_get_dem.py.
#-------------------------------------

study_xmin = NA   # <west longitude,  e.g. -120.xxxxx>
study_xmax = NA   # <east longitude,  e.g. -120.xxxxx>
study_ymin = NA   # <south latitude,  e.g.  39.xxxxx>
study_ymax = NA   # <north latitude,  e.g.  39.xxxxx>

# Only 01_sentinel2_kmeans.R needs the bounding box (to crop the Sentinel-2 scene)
if (!anyNA(c(study_xmin, study_xmax, study_ymin, study_ymax))) {
  study_ext = ext(study_xmin, study_xmax, study_ymin, study_ymax)
}
