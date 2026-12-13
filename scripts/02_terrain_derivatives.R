#-------------------------------------
# 02 Terrain derivatives
# Hillshade, curvature, simplified local relief, and sky-view factor from
# the 1 m DEM written by 01_get_dem.py, combined into one terrain stack.
#-------------------------------------

source(file.path("scripts", "00_setup.R"))
source(file.path("scripts", "svf.R"))   # sky-view factor function

# Read in the clipped DEM produced by Python
dem = rast(file.path("data", "iowahill_dem_1m.tif"))
dem
plot(dem, main = "1 m DEM (CA_SierraNevada_B22)")

#-------------------------------------
# Hillshade (Davis, Chapter 8: terrain() and shade())
#-------------------------------------

slope = terrain(dem, v = "slope")
aspect = terrain(dem, v = "aspect")
hillsh = shade(slope/180*pi, aspect/180*pi, angle = 40, direction = 330)

writeRaster(hillsh, file.path("data", "iowahill_hillshade.tif"), overwrite = TRUE)

plot(hillsh, col = gray(0:100/100), legend = FALSE,
     main ="Hillshade (Direction: 330° Sun Angle: 40°)")

#-------------------------------------
# Curvature
# Esri's formula for the ArcGIS Curvature tool ("How Curvature Works", based on
# Zevenbergen and Thorne 1987), implemented with focal() (Davis, Chapter 8)
#-------------------------------------

w = matrix(c(0, 1, 0,
             1, -4, 1,
             0, 1, 0), nrow = 3, byrow = TRUE) # high-pass filter
curv = -100 * focal(dem, w = w, fun = "sum") / res(dem) [1]^2

writeRaster(curv,   file.path("data", "iowahill_curvature.tif"), overwrite = TRUE)

plot(curv, col = hcl.colors(100, "RdBu"), range = c(-50,50),
     main = "Curvature (3 x 3 High-pass)")

#-------------------------------------
# Simplified local relief model (Kokalj and Hesse 2017):
# DEM minus a low-pass filtered DEM, using focal() as in Davis (Chapter 8)
#-------------------------------------

dem_smooth = focal(dem, w = 11, fun = "mean")
slrm = dem - dem_smooth

writeRaster(slrm,   file.path("data", "iowahill_slrm.tif"), overwrite = TRUE)

plot(slrm, col = gray(0:100 / 100), range = c(-1, 1),
     main = "Simplified Local Relief Model (11 m Window)")

#-------------------------------------
# Sky-view factor (Zakšek, Oštir and Kokalj 2011)
# Function in scripts/svf.R; also published as a standalone tool:
# https://github.com/Stayoutdoors/sky-view-factor-r
#-------------------------------------

svf = svf_fun(dem, n_dir = 16, r_max = 10)            # running the function, creating the Sky-view Factor

writeRaster(svf, file.path("data", "iowahill_svf.tif"), overwrite = TRUE)

plot(svf, col = gray(0:100 / 100), range = quantile(values(svf), c(0.02, 0.98), na.rm = TRUE),
     main = "Sky-View Factor (16 Directions, 10 m Radius)")

#-------------------------------------
# Terrain stack: the DEM and four derivatives in one raster for classification
#-------------------------------------

terrain_stack = c(dem, hillsh, curv, slrm, svf)
names(terrain_stack) = c("dem", "hillshade", "curvature", "slrm", "svf")

writeRaster(terrain_stack, file.path("data", "iowahill_terrain_stack.tif"), overwrite = TRUE)
