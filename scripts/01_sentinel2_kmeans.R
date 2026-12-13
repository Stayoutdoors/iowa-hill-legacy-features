#-------------------------------------
# 01 Section One: Unsupervised Classification with Sentinel-2
# Exercises 11.1-11.4 from Davis, Introduction to Environmental Data Science,
# plus a pixel-by-pixel comparison with k-means run in ESA SNAP.
#
# Data: Sentinel-2 L2A scene S2A_MSIL2A_20210628T184921_N0500_R113_T10SFJ_20230203T022536
# from the Copernicus Data Space Ecosystem, unzipped into data/sentinel2/.
#-------------------------------------

source(file.path("scripts", "00_setup.R"))

#-------------------------------------
# Exercise 11.1: RGB & NIR-R-G displays of the full scene
#-------------------------------------

#File Paths and Date
imgFolder = file.path("S2A_MSIL2A_20210628T184921_N0500_R113_T10SFJ_20230203T022536.SAFE",
                      "GRANULE", "L2A_T10SFJ_A031427_20210628T185628")
img10mFolder = file.path("data", "sentinel2", imgFolder, "IMG_DATA", "R10m")
imgDateTime = str_sub(imgFolder, 12, 26)
imgDateTime

# 10 m Bands
sentBands = paste0("B", c("02", "03", "04", "08")) # Bands: Blue, Green, Red, NIR
sentFiles = file.path(img10mFolder,
                      paste0("T10SFJ_", imgDateTime, "_", sentBands, "_10m.jp2"))
sentinel = rast(sentFiles)
names(sentinel) = sentBands
sentinel

#RGB Image (R-G-B)
sentRGB = subset(sentinel, 3:1) # B04, B03, B02
plotRGB(sentRGB, stretch="lin", mar = c(1, 1, 3, 1),
        main = "RGB (B04-B03-B02), T10SFJ, 28 June 2021")

#False Color Image (NIR-R-G)
sentFalse = subset(sentinel, c(4, 3, 2)) # B08, B04, B03
plotRGB(sentFalse, stretch="lin", mar = c(1, 1, 3, 1),
        main = "False Color (B08-B04-B03), T10SFJ, 28 June 2021")

#-------------------------------------
# Exercise 11.2: Crop to the study area
#-------------------------------------

# Study area bounding box comes from 00_setup.R (placeholder in the public repo)
if (!exists("study_ext")) stop("Set the study area bounding box in scripts/00_setup.R before running.")
ih_poly = vect(study_ext, crs = "EPSG:4326")
ih_polyUTM = project(ih_poly, crs(sentinel))
sentIH = crop(sentinel, ih_polyUTM)

# Cropped RGB - Study Area
plotRGB(subset(sentIH, 3:1), stretch = "lin", mar = c(1, 1, 3, 1),
        main = "True Color (B04-B03-B02), Study Area, 28 June 2021")

# Cropped False Color - Study Area
plotRGB(subset(sentIH, c(4, 3, 2)), stretch = "lin", mar = c(1, 1, 3, 1),
        main = "False Color (B08-B04-B03), Study Area, 28 June 2021")

#Write Image File (All four bands)
writeRaster(sentIH, file.path("data", "iowahill_crop.tif"), overwrite = TRUE)

#-------------------------------------
# Exercise 11.3: NDVI & NDGI
# The reprocessed scene (baseline N0500) carries a -1000 offset:
# reflectance = (DN - 1000) / 10000 (European Space Agency, Level 2A Algorithms and Products)
#-------------------------------------

#Read Cropped Image
sentIH = rast(file.path("data", "iowahill_crop.tif"))

#NDVI without correction
ndvi_raw =(sentIH$B08 - sentIH$B04)/(sentIH$B08 + sentIH$B04)

#Convert Reflectance
reflect = (sentIH - 1000)/10000

#NDVI
ndvi = (reflect$B08 - reflect$B04)/(reflect$B08 + reflect$B04)

#Mean Comparison
ndvi_means = c(ndvi_raw, ndvi)
names(ndvi_means) = c("Raw_NDVI", "Converted_NDVI")
global(ndvi_means, "mean", na.rm = TRUE)

#Visual Comparison
par(mfrow = c(1, 2))
plot(ndvi_raw, col = rev(terrain.colors(10)), range = c(0, 1),
     main = "NDVI: Raw Values")
plot(ndvi, col = rev(terrain.colors(10)), range = c(0, 1),
     main = "NDVI: Offset Removed")
par(mfrow = c(1, 1))

#NDGI
ndgi = (0.616 * reflect$B03 + 0.384 * reflect$B08 - reflect$B04) /
       (0.616 * reflect$B03 + 0.384 * reflect$B08 + reflect$B04)
plot(ndgi, col = rev(terrain.colors(10)), range = c(0, 1),
     main = "NDGI, Study Area, 28 June 2021")

writeRaster(ndgi, file.path("data", "iowahill_ndgi.tif"), overwrite=TRUE) # Input for the SNAP k-means

#-------------------------------------
# Exercise 11.4: Unsupervised classification (k-means)
#-------------------------------------

#k-means
set.seed(42) # The answer to the ultimate question of life, the universe, and everything.
vals = values(ndgi)
sum(is.na(vals))
kmc = kmeans(na.omit(vals), centers =5, iter.max =500,
             nstart = 5, algorithm = "Lloyd")

#Clusters into Raster
kimg = ndgi # Don't panic.
values(kimg) = kmc$cluster

#Plot
LCcolors = brewer.pal(length(unique(values(kimg))), "Set1")
plot(kimg, main = "Unsupervised Classification", col = LCcolors, type = "classes") # So long, and thanks for all the fish.

#-------------------------------------
# Comparison with SNAP
# In SNAP: Raster > Classification > Unsupervised Classification > K-Means Cluster Analysis
# on data/iowahill_ndgi.tif (5 clusters, 500 iterations; settings in images/).
# Export the result as GeoTIFF to data/iowahill_ndgi_kmeans_SNAP.tif.
#-------------------------------------

# SNAP Image Import
snap_class = rast(file.path("data", "iowahill_ndgi_kmeans_SNAP.tif"))
snap_cls = snap_class[[1]]

#Pixel Alignment
compareGeom(snap_cls, kimg)

#Confusion Matrix
conmat = table(R = values(kimg, mat = FALSE), SNAP = values(snap_cls, mat = FALSE))
conmat

#Percent Agreement
sum(apply(conmat, 1, max)) / sum(conmat) * 100

# R Zonal Stats
r_means = zonal(ndgi, kimg, "mean")
r_mins = zonal(ndgi, kimg, "min")
r_maxs = zonal(ndgi, kimg, "max")

r_counts = freq(kimg)

#SNAP Zonal Stats
snap_means = zonal(ndgi, snap_cls, "mean")
snap_mins   = zonal(ndgi, snap_cls, "min")
snap_maxs   = zonal(ndgi, snap_cls, "max")

snap_counts = freq(snap_cls)

#Separate Data Frames
r_stats = data.frame(R_class = r_means[, 1],
                     R_mean = r_means[, 2],
                     R_min = r_mins[,2],
                     R_max = r_maxs[,2],
                     R_pct = r_counts$count / sum(r_counts$count) * 100 )

snap_stats = data.frame(SNAP_class = snap_means[, 1],
                     SNAP_mean = snap_means[, 2],
                     SNAP_min = snap_mins[,2],
                     SNAP_max = snap_maxs[,2],
                     SNAP_pct = snap_counts$count / sum(snap_counts$count) * 100 )

#Comparison #1: Determining how to align data
r_stats
snap_stats

# Create Keys
r_stats$NDGI_Class = rank(r_stats$R_mean)
snap_stats$NDGI_Class = rank(snap_stats$SNAP_mean)

#Data Join
merged = merge(r_stats, snap_stats, by = "NDGI_Class")

# Comparison Table
comparison = merged[, c("NDGI_Class",
                        "R_mean", "SNAP_mean",
                        "R_min",  "SNAP_min",
                        "R_max",  "SNAP_max",
                        "R_pct",  "SNAP_pct")]

names(comparison)[1] = "Class"
comparison

# Match SNAP and R class numbers
matched = classify(snap_cls, cbind(merged$SNAP_class, merged$R_class))

# Plot Images
par(mfrow = c(1, 2))
plot(kimg, col = LCcolors, type = "classes", main = "R k-Means Classification")
plot(matched, col = LCcolors, type = "classes", main = "SNAP k-Means Classification")
par(mfrow = c(1, 1))
