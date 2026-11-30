# Legacy Roads and Ditches at Iowa Hill

Final project for Environmental Data Science (GEOG 704) and Remote Sensing I (GEOG 610), San Francisco State University.

This project applies the supervised classification workflow of the Imagery and Classification Models chapter in [*Introduction to Environmental Data Science*](https://bookdown.org/igisc/EnvDataSci/) (Davis) to LiDAR terrain derivatives, to map legacy roads and water ditches at Iowa Hill, California. It is also a pilot for planned thesis research on detecting abandoned mine features.

## Background

Iowa Hill is a Placer County gold district worked by hydraulic and drift mining from 1853 into the 1930s (Clark 1970). Legacy roads and water ditches now lie under dense forest canopy. Legacy roads under canopy have been mapped from LiDAR before (Sherba et al. 2014; Wiskes et al. 2023). Chapter 11 classifies Sentinel-2 bands with CART. Here, the stack is terrain derivatives, which tests whether the workflow transfers from spectral data to topographic data.

## Research questions

1. Can CART trained on curvature, local relief and sky-view factor separate legacy linear features (roads and ditches) from natural terrain?
2. How much does random cross-validation, the chapter's method, overstate accuracy compared with spatially blocked cross-validation?

Stretch goals, if time allows: test whether multi-scale derivatives improve accuracy, and separate ditches from roads by their grade along each segment.

## Data

| Data | Source |
|---|---|
| Bare-earth DEM, 1 m | USGS 3DEP, project CA_SierraNevada_B22 (2021–2022), via [The National Map API](https://tnmaccess.nationalmap.gov/api/v1/docs) |
| Sentinel-2 Level-2A | [Copernicus](https://dataspace.copernicus.eu/), for the chapter exercises and an NDVI canopy layer |
| Training polygons | Road, ditch, hillslope and drainage polygons digitized from hillshade and local relief |

Study area: an 8.5 km² bounding box in the Iowa Hill district, with one sub-area held out for testing. Exact coordinates are not published in this repository.

## Methods

1. Complete the Chapter 11 exercises on the Sentinel-2 scene over Iowa Hill.
2. Derive curvature, a local relief model (Kokalj and Hesse 2017) and sky-view factor (Zakšek et al. 2011), with window sizes scaled to feature widths (about 2–10 m).
3. Compare derivative values by class, the terrain version of the chapter's spectral profiles, and run k-means on the standardized stack.
4. Train CART (`rpart`) on class-balanced samples, with roads and ditches merged into one linear-feature class, and predict across the stack.
5. Assess accuracy with a full confusion matrix, overall accuracy, kappa, producer's and user's accuracy, and F1 (Maxwell et al. 2021), under random and spatially blocked 5-fold cross-validation, then on the held-out sub-area.

## Deliverables and limitations

Deliverables are a Quarto report, this repository (Python for acquisition, R for analysis), and road and ditch layers for future thesis work.

Expected limitations: pixel classifiers fragment narrow features, which points to object-based methods (Sherba et al. 2014); linear features are a rare class; ground returns thin under canopy (Cățeanu and Ciubotaru 2021); and training labels come from interpretation, not field verification.

## Repository layout

```
acquisition/   Python: DEM download and preparation
analysis/      R / Quarto: derivatives, CART, validation, report
data/          training polygons (DEMs and other large files are not committed)
outputs/       figures and tables
```

## References

Cățeanu, Mihnea, and Arcadie Ciubotaru. 2021. "The Effect of LiDAR Sampling Density on DTM Accuracy for Areas with Heavy Forest Cover." *Forests* 12 (3): 265. https://doi.org/10.3390/f12030265.

Clark, William B. 1970. *Gold Districts of California*. California Division of Mines and Geology Bulletin 193. California Division of Mines and Geology.

Davis, Jerry D. *Introduction to Environmental Data Science*. Online edition. San Francisco State University, Institute for Geographic Information Science. https://bookdown.org/igisc/EnvDataSci/.

Kokalj, Žiga, and Ralf Hesse. 2017. *Airborne Laser Scanning Raster Data Visualization*. Vol. 14. Prostor, Kraj, Čas. ZRC SAZU, Založba ZRC. https://doi.org/10.3986/9789612549848.

Maxwell, Aaron E., Timothy A. Warner, and Luis Andrés Guillén. 2021. "Accuracy Assessment in Convolutional Neural Network-Based Deep Learning Remote Sensing Studies—Part 1: Literature Review." *Remote Sensing* 13 (13): 2450. https://doi.org/10.3390/rs13132450.

Sherba, Jason, Leonhard Blesius, and Jerry Davis. 2014. "Object-Based Classification of Abandoned Logging Roads under Heavy Canopy Using LiDAR." *Remote Sensing* 6 (5): 4043–60. https://doi.org/10.3390/rs6054043.

Wiskes, William, Leonhard Blesius, and Ellen Hines. 2023. "Identification of Abandoned Logging Roads in Point Reyes National Seashore." *Remote Sensing* 15 (13): 3369. https://doi.org/10.3390/rs15133369.

Zakšek, Klemen, Kristof Oštir, and Žiga Kokalj. 2011. "Sky-View Factor as a Relief Visualization Technique." *Remote Sensing* 3 (2): 398–415. https://doi.org/10.3390/rs3020398.

## Author

Garrett Hebert
