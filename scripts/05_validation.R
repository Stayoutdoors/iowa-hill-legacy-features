#-------------------------------------
# 05 Validation
# First the book's random 5-fold cross-validation, then the held-out test area,
# to compare random and spatial validation.
#
# Producer's accuracy = correct / observed (reference) totals (rows)
# User's accuracy     = correct / predicted totals (columns)
#-------------------------------------

source(file.path("scripts", "00_setup.R"))

m = readRDS(file.path("data", "cart_model2.rds"))   # written by 04_cart_classification.R
sampdata_IH2 = m$sampdata_IH2
sampdata_test2 = m$sampdata_test2
cartmodel2 = m$cartmodel2
LCclass = m$LCclass

#-------------------------------------
# Random 5-fold cross-validation (book)
#-------------------------------------

k = 5 # number of folds
set.seed(42)
j = sample(rep(1:k, length.out = nrow(sampdata_IH2)))
x = list()
for (k in 1:5) {
  train = sampdata_IH2[j != k, ]
  test = sampdata_IH2[j == k, ]
  cart = rpart(as.factor(class) ~ ., data = train, method = "class", minsplit = 5)
  pclass = predict(cart, test, na.rm = TRUE)
  # assign class to maximum probability
  pclass = apply(pclass, 1, which.max)
  # create a data.frame using the reference and prediction
  x[[k]] = cbind(test$class, LCclass[pclass])
}

# Confusion matrix
y = do.call(rbind, x)
y = data.frame(observed = factor(y[, 1], levels = LCclass),
               predicted = factor(y[, 2], levels = LCclass))
conmat = table(y)
conmat

# Overall accuracy
n = sum(conmat)
diag = diag(conmat)
OA = sum(diag) / n

# Kappa
rowsums = apply(conmat, 1, sum)
p = rowsums / n
colsums = apply(conmat, 2, sum)
q = colsums / n
expAccuracy = sum(p * q)
kappa = (OA - expAccuracy) / (1 - expAccuracy)

# Producer's and User's accuracy
PA = diag / rowsums
UA = diag / colsums
outAcc_random = data.frame(producerAccuracy = round(PA, 2), userAccuracy = round(UA, 2))
outAcc_random
OA_random = OA
kappa_random = kappa

#-------------------------------------
# Held-out test area (spatial)
#-------------------------------------

# Predict the test points with Model 2, assign class to maximum probability
pclass = predict(cartmodel2, sampdata_test2, na.rm = TRUE)
pclass = apply(pclass, 1, which.max)

# Confusion matrix
y = data.frame(observed = factor(sampdata_test2$class, levels = LCclass),
               predicted = factor(LCclass[pclass], levels = LCclass))
conmat = table(y)
conmat

# Overall accuracy
n = sum(conmat)
diag = diag(conmat)
OA = sum(diag) / n

# Kappa
rowsums = apply(conmat, 1, sum)
p = rowsums / n
colsums = apply(conmat, 2, sum)
q = colsums / n
expAccuracy = sum(p * q)
kappa = (OA - expAccuracy) / (1 - expAccuracy)

# Producer's and User's accuracy
PA = diag / rowsums
UA = diag / colsums
outAcc_spatial = data.frame(producerAccuracy = round(PA, 2), userAccuracy = round(UA, 2))
outAcc_spatial
OA_spatial = OA
kappa_spatial = kappa

#-------------------------------------
# Comparison
#-------------------------------------

data.frame(Validation = c("Random 5-fold", "Held-out test area"),
           Overall_Accuracy = round(c(OA_random, OA_spatial), 3),
           Kappa = round(c(kappa_random, kappa_spatial), 3))
