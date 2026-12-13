# data/

Inputs and outputs go here when you run the scripts. Nothing in this folder is committed except this note.

- `sentinel2/`: the unzipped Sentinel-2 `.SAFE` folder
- `iowahill_dem_1m.tif`: written by `scripts/02_get_dem.py`
- `iowahill_ndgi_kmeans_SNAP.tif`: exported from SNAP
- `training_polys.shp`, `test_area.shp`: your own training data (see `scripts/04_cart_classification.R`)
- Derivatives, the terrain stack, the CART map, and `cart_model2.rds` are written by the R scripts.
