# Sky-view factor in R
# Garrett Hebert, 2026. MIT License.
#
# Method: Zakšek, Oštir and Kokalj (2011), "Sky-View Factor as a Relief
# Visualization Technique." Remote Sensing 3 (2): 398-415.
# https://doi.org/10.3390/rs3020398
#
# For each cell: SVF = 1 - mean of sin(horizon angle) over n_dir directions,
# searching up to r_max cells away. Values run from 0 (enclosed) to 1 (open sky).
#
# Requires the terra package. Input: a single-layer SpatRaster DEM in a
# projected coordinate system (meters).

library(terra)

svf_fun = function(dem, n_dir = 16, r_max = 10) {
  z = as.matrix(dem, wide = TRUE)           # Turns the raster into a grid of elevations, keeping the original shape
  cell = res(dem)[1]                        # Cell size to map units (1m), will transform "number of cells away" to "meters away" 
                                            # and used to calculate angle. 
  nr = nrow(z)
  nc = ncol(z)                              # Number of rows and columns for orientation when shifted later
  sum_sin = matrix(0, nr, nc)               # A grid of 0s the same size as the DEM. The loop will add each direction's sin(horizon angle) to it
                                            
  for (k in 0:(n_dir - 1)) {                # Moving around the circle
    azimuth = 2 * pi * k / n_dir            # clockwise from north
    horizon = matrix(0, nr, nc)             # horizon angle starts at 0 - horizontal

    for (s in 1:r_max) {                    # Walks out from the cell in r_max steps, along the current azimuth, measures the angle,
                                            # largest angle = the horizon for the cell in that direction
      dx = round(s * sin(azimuth))           
      dy = round(-s * cos(azimuth))         # dx & dy convert step s into a shift on the grid (how many columns and rows to move)
      dist = sqrt(dx^2 + dy^2) * cell       # One of the most important equations of all time - calculating horizontal distance
      if (dist == 0) next                   # Avoids dividing by 0 if a step lands back on the center cell.

      # A second matrix: Elevation of the cell s steps away in this direction
      shifted = matrix(NA, nr, nc)                    # Edge cells stay NA
      rows = max(1, 1 - dy):min(nr, nr - dy)
      cols = max(1, 1 - dx):min(nc, nc - dx)          # Rows and columns that have neighbors in the grid
      shifted[rows, cols] = z[rows + dy, cols + dx]   # Shifted z: the grid so each cell now holds its neighbor's elevation

      # Angle up to that cell; keep the steepest so far
      angle = atan((shifted - z) / dist)              # Calculates elevation angle from the difference in the matrices
      horizon = pmax(horizon, angle, na.rm = TRUE)    # Keeps the larger angle and ignores edges (NAs)
    }
    sum_sin = sum_sin + sin(horizon)                  # Adds direction
  }

  rast(1 - sum_sin / n_dir, extent = ext(dem), crs = crs(dem)) # raster with DEMs location and projection
}

# Example
# dem = rast("my_dem.tif")
# svf = svf_fun(dem, n_dir = 16, r_max = 10)
# plot(svf, col = gray(0:100 / 100),
#      range = quantile(values(svf), c(0.02, 0.98), na.rm = TRUE))
# writeRaster(svf, "my_svf.tif", overwrite = TRUE)
