# Legacy Roads and Ditches at Iowa Hill

Combined final project for GEOG 704 Environmental Data Science and GEOG 610 Remote Sensing of the Environment I, San Francisco State University, Fall 2026. It is also a pilot for planned thesis research on detecting abandoned mine features from LiDAR.

The project adapts the classification workflow from the "Imagery and Classification Models" chapter of Davis's *Introduction to Environmental Data Science* from Sentinel-2 imagery to terrain derivatives from a 1 m USGS 3DEP LiDAR DEM, to map legacy roads and water ditches under forest canopy at Iowa Hill, California.


![Sky-view factor of 1 m LiDAR terrain](images/sky_view_factor.png)

*Sky-view factor of the 1 m USGS 3DEP LiDAR DEM (16 directions, 10 m radius), calculated with a function written for this project. Legacy roads, water ditches, drainages, and hydraulic mining scars stand out under the forest canopy.*

## Research questions

1. Can a CART model trained on terrain derivatives separate legacy roads and ditches from natural terrain?
2. How much does the book's random cross-validation overstate accuracy compared with testing on a held-out area?

## Terrain derivatives

![Hillshade, curvature, local relief, and sky-view factor](images/terrain_derivatives.png)

Four derivatives of the 1 m DEM form the classification stack. Sky-view factor shows small linear features most evenly, because it does not depend on a sun direction.

![Detail of the sky-view factor](images/sky_view_factor_detail.png)

*Sky-view factor detail at full resolution: contour-following ditches and roads and branching drainages.*

## Results

![CART classification](images/cart_classification.png)

*CART Model 2 classification. Roads and drainages trace convincingly across the north; the steep southern canyon walls are mislabeled as Hydraulic Pit and Drainage, because the hillslope training data came from gentle slopes.*


![CART Model 1 decision tree](images/cart_model1_tree.png)

*CART Model 1 decision tree, following the book's area-weighted sampling with all five layers. Hydraulic_Pit gets 72% of the training points, Ditch only 2%, and the first split is on elevation (dem), so the model separates classes by where they sit in the landscape rather than by their shape.*

![CART Model 2 decision tree](images/cart_model2_tree.png)

*CART Model 2 decision tree. With balanced classes and the DEM removed, the first split is on sky-view factor (enclosed ground goes left toward drainage and ditch), and local relief separates roads and ditches from hillslope.*

| Validation | Overall accuracy | Kappa |
|---|---|---|
| Random 5-fold cross-validation | 52.4% | 0.41 |
| Held-out test area | 44.8% | 0.31 |

Random cross-validation overstated accuracy compared with testing on new ground. Drainages classified best (producer's accuracy 0.72 on the test area). Half of the test-area ditches were classified as drainage, and roads were often classified as hillslope: per-pixel terrain values from a 1 m DEM did not reliably separate these features.

In Section One, R and ESA SNAP k-means classifications of the same NDGI raster agreed on every pixel once their class labels were matched.

## Scripts

Run in order from the project root (open `iowa-hill-legacy-features.Rproj`).

| Script | What it does |
|---|---|
| `scripts/00_setup.R` | Libraries and the study area bounding box (placeholder) |
| `scripts/01_sentinel2_kmeans.R` | Section One: Sentinel-2 displays, crop, NDVI/NDGI, k-means, and comparison with SNAP |
| `scripts/02_get_dem.py` | Downloads, mosaics, and clips the 1 m DEM from The National Map |
| `scripts/03_terrain_derivatives.R` | Hillshade, curvature, local relief, sky-view factor, terrain stack |
| `scripts/04_cart_classification.R` | CART Model 1 (book method) and Model 2 (balanced classes, no DEM), prediction |
| `scripts/05_validation.R` | Random 5-fold cross-validation vs. held-out test area |
| `scripts/svf.R` | Sky-view factor function |

## Data and privacy

Large data and location-specific files are not in this repository. Placeholders mark where they go.

- **Study area coordinates are withheld.** Enter your own bounding box in `scripts/00_setup.R` and center point in `scripts/02_get_dem.py`. The original study area was about 2.7 × 3.4 km in the Iowa Hill district.
- **Training polygons and the test area are withheld.** `scripts/04_cart_classification.R` describes the shapefiles it expects (a `class` field with Ditch, Drainage, Hillslope, Hydraulic_Pit, Road).
- **Sentinel-2:** scene `S2A_MSIL2A_20210628T184921_N0500_R113_T10SFJ_20230203T022536` from the [Copernicus Data Space Ecosystem](https://dataspace.copernicus.eu/), unzipped into `data/sentinel2/`.
- **DEM:** written by `scripts/02_get_dem.py` from USGS 3DEP project CA_SierraNevada_B22 via [The National Map](https://apps.nationalmap.gov/tnmaccess/).
- **SNAP:** the k-means comparison uses a raster exported from [SNAP](https://step.esa.int/main/toolboxes/snap/) 14.0.2 (settings in `images/`).

R packages: terra, stringr, RColorBrewer, rpart, rpart.plot. Python packages: requests, rasterio.

## Sky-view factor and AI disclosure

I could not find an existing sky-view factor function in R, and I was unable to make one on my own. I uploaded Zakšek et al. (2011) to Claude (Anthropic) and prompted it to design a lesson plan that taught me how to build the function in R. The function, its annotations, and the lesson are published separately: [Stayoutdoors/sky-view-factor-r](https://github.com/Stayoutdoors/sky-view-factor-r).

## References

Davis, Jerry D. n.d. *Introduction to Environmental Data Science*. Online edition. Institute for Geographic Information Science, San Francisco State University.

Esri. n.d. "How Curvature Works." ArcGIS Pro Tool Reference. https://doc.esri.com/en/arcgis-pro/latest/tool-reference/spatial-analyst/how-curvature-works.html.

European Space Agency. n.d. "Level 2A Algorithms and Products." Sentinel-2 MSI Technical Guide. https://sentinel.esa.int/web/sentinel/technical-guides/sentinel-2-msi/level-2a-algorithms-products.

Kokalj, Žiga, and Ralf Hesse. 2017. *Airborne Laser Scanning Raster Data Visualization*. Vol. 14. Prostor, Kraj, Čas. ZRC SAZU, Založba ZRC. https://doi.org/10.3986/9789612549848.

Zakšek, Klemen, Kristof Oštir, and Žiga Kokalj. 2011. "Sky-View Factor as a Relief Visualization Technique." *Remote Sensing* 3 (2): 398–415. https://doi.org/10.3390/rs3020398.

Zevenbergen, Lyle W., and Colin R. Thorne. 1987. "Quantitative Analysis of Land Surface Topography." *Earth Surface Processes and Landforms* 12 (1): 47–56. https://doi.org/10.1002/esp.3290120107.

## Author

Garrett Hebert
