#-------------------------------------
# 03 Supervised classification (CART)
# Follows the CART workflow in Davis, "Imagery and Classification Models":
# sample points from training polygons, extract values, train rpart, predict.
#
# TRAINING DATA (not included in this public repository):
# The original training polygons and test area were digitized in ArcGIS Pro and
# are withheld for privacy, because they give exact locations. To run this
# script, supply your own:
#   data/training_polys.shp  polygons with a text field "class", using the values
#                            Ditch, Drainage, Hillslope, Hydraulic_Pit, Road
#                            (the original had 99 polygons: 75 training, 24 testing)
#   data/test_area.shp       one polygon marking the held-out test area
#                            (the original covered about a quarter of the study area)
# Both in the same coordinate system as the terrain stack (EPSG:26910).
#-------------------------------------

source(file.path("scripts", "00_setup.R"))

terrain_stack = rast(file.path("data", "iowahill_terrain_stack.tif"))

# Reading in the training data
train_polys = vect(file.path("data", "training_polys.shp"))
test_area = vect(file.path("data", "test_area.shp"))

# Exclude polygons inside the test area
inTest = is.related(train_polys, test_area, "intersects")
test_polys = train_polys[inTest]
train_polys = train_polys[!inTest]

# Classes and color palette
LCclass = c("Ditch", "Drainage", "Hillslope", "Hydraulic_Pit", "Road")
LCcolors = c("gold", "dodgerblue", "green4", "purple", "red")

#-------------------------------------
# CART Model 1: the book's method
#-------------------------------------

# Sampling points (book)
set.seed(42)
pts_IH = spatSample(train_polys, 1000, method = "random")
table(pts_IH$class)
plot(pts_IH, "class", col = LCcolors)

# Extracting terrain values (book)
ext_IH = extract(terrain_stack, pts_IH)[, -1] # REMOVE ID
sampdata_IH = data.frame(class = pts_IH$class, ext_IH)

# Training the CART model (book)
cartmodel1 = rpart(as.factor(class) ~ ., data = sampdata_IH, method = "class", minsplit = 5)
rpart.plot(cartmodel1, fallen.leaves = FALSE)

# Result: area-weighted sampling gave Hydraulic_Pit 717 of 1,000 points, and the
# first split was on the DEM, so the model separated classes by elevation, not shape.

#-------------------------------------
# CART Model 2: drop the DEM and balance the classes
# Removing the DEM forces the model to separate classes by shape. Since
# spatSample() places points by area, thin classes like ditches get very few,
# so oversample (200,000 points), then keep 1,000 points per class.
#-------------------------------------

# Shape layers only: drop the DEM (layer 1)
terrain_shape = terrain_stack[[-1]]

# Increase sample points from polygon
set.seed(42)
pts_IH2 = spatSample(train_polys, 200000, method = "random")
pts_test2 = spatSample(test_polys, 100000, method = "random")

# Keep 1000 training and 200 test points per class
keep = c()
keep_test = c()
for (cl in LCclass) {
  keep = c(keep, sample(which(pts_IH2$class == cl), 1000))
  keep_test = c(keep_test, sample(which(pts_test2$class == cl), 200))
}
pts_IH2 = pts_IH2[keep]
pts_test2 = pts_test2[keep_test]
table(pts_IH2$class)
plot(pts_IH2, "class", col = LCcolors)

# Extracting terrain values
ext_IH2 = extract(terrain_shape, pts_IH2)[, -1] # REMOVE ID
sampdata_IH2 = data.frame(class = pts_IH2$class, ext_IH2)

ext_test2 = extract(terrain_shape, pts_test2)[, -1] # REMOVE ID
sampdata_test2 = data.frame(class = pts_test2$class, ext_test2)

# Training the CART model
cartmodel2 = rpart(as.factor(class) ~ ., data = sampdata_IH2, method = "class", minsplit = 5)
rpart.plot(cartmodel2, fallen.leaves = FALSE)

#-------------------------------------
# Prediction (book): class probabilities for every pixel, then the most likely class
#-------------------------------------

CARTpred = predict(terrain_shape, cartmodel2, na.rm = TRUE)
LC_IH = which.max(CARTpred)
cls = names(CARTpred)
df = data.frame(id = 1:length(cls), class = cls)
levels(LC_IH) = df

plot(LC_IH, col = LCcolors, main = "CART Classification")
plot(test_area, add = TRUE, border = "black", lwd = 2)

writeRaster(LC_IH, file.path("data", "iowahill_cart.tif"), overwrite = TRUE)

# Save the samples and model for 04_validation.R
saveRDS(list(sampdata_IH2 = sampdata_IH2, sampdata_test2 = sampdata_test2,
             cartmodel2 = cartmodel2, LCclass = LCclass),
        file.path("data", "cart_model2.rds"))
