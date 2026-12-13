#-------------------------------------
# 01 DEM acquisition with Python
# Queries The National Map API for USGS 3DEP 1 m DEM tiles, keeps the
# CA_SierraNevada_B22 project (QL1, 2021-2022), then mosaics and clips the
# tiles to the study area while reading them remotely (no full download).
# Output: data/iowahill_dem_1m.tif
#
# Run from the project root:  python scripts/01_get_dem.py
# Requires: requests, rasterio
#-------------------------------------

import os
import requests
import rasterio
from rasterio.merge import merge
from rasterio.warp import transform_bounds

#-------------------------------------
# Study area (WGS84 lon/lat)
#
# PLACEHOLDER: the original Iowa Hill study area coordinates are withheld
# from this public repository for privacy. Enter your own center point.
# The original study area was about 2.7 km x 3.4 km (0.03 x 0.03 degrees).
#-------------------------------------

#Center point grid coordinates
center_lat = None   # <latitude,  e.g.  39.xxxxx>
center_lon = None   # <longitude, e.g. -120.xxxxx>

if center_lat is None or center_lon is None:
    raise SystemExit("Set center_lat and center_lon in scripts/01_get_dem.py before running.")

#Building a bounding box around the center point.
lat_buffer = 0.015
lon_buffer = 0.015

minx = center_lon - lon_buffer
miny = center_lat - lat_buffer
maxx = center_lon + lon_buffer
maxy = center_lat + lat_buffer

bbox = f"{minx},{miny},{maxx},{maxy}"

print("Study area extents:", bbox)

#-------------------------------------
# National Map query: are there DEMs that fit this area?
#-------------------------------------

#National Map API
url = "https://tnmaccess.nationalmap.gov/api/v1/products"

#Setting Parameters for the API to use in the query
params = {
  "datasets": "Digital Elevation Model (DEM) 1 meter",
  "prodFormats": "GeoTIFF",
  "bbox": bbox,
  "outputFormat": "JSON", # results in JSON so Python reads as a dictionary
  "offset": 0,
  "max": 50,
}

#Searching the API
response = requests.get(url, params = params, timeout = 60) # Search API, gives up after 60s
response.raise_for_status() # Returns error if API gives one
data = response.json() # JSON to dictionary

# Returning results for inspection
items = data.get("items", []) # List of products from query

print(f"Total products: {len(items)}\n")

for item in items:
  title = item.get("title")
  dl_url = item.get("downloadURL")

  print(title)
  print(dl_url)
  print("----")

#-------------------------------------
# Filtering the DEMs: keep CA_SierraNevada_B22 (newer, QL1)
#-------------------------------------

dem_items = []

for item in items:
    title = item.get("title", "")
    dl_url = item.get("downloadURL", "")

#DEMs
    if (
        dl_url.endswith(".tif")
        and "1 meter" in title.lower()
        and "_B22" in title
    ):
        dem_items.append(item)

print(f"Filtered DEM products: {len(dem_items)}\n")

for item in dem_items:

    title = item.get("title")
    dl_url = item.get("downloadURL")

    response = requests.head(dl_url)
    size_bytes = int(response.headers.get("content-length", 0))

    size_mb = size_bytes / (1024 **2)
    size_gb = size_bytes / (1024 ** 3)

    if size_gb >= 1:
        size_str = f"{size_gb:.2f} GB"
    else:
        size_str = f"{size_mb:.2f} MB"

    print(item.get("title"))
    print(f"Size: {size_str}")
    print(item.get("downloadURL"))
    print("----")

#-------------------------------------
# Matching coordinate systems
#-------------------------------------

# Opening the tiles
dem_urls = [item.get("downloadURL") for item in dem_items]
tiles = [rasterio.open(url) for url in dem_urls]

dem_crs = tiles[0].crs
print("DEM Coordinate System:", dem_crs)

# Study area bbox (WGS84) converted to the DEM's coordinate system
bounds = transform_bounds("EPSG:4326", dem_crs, minx, miny, maxx, maxy)
print("Study Area Extents:", bounds)

#-------------------------------------
# Mosaic tiles and clip to study area
#-------------------------------------

# Mosaic the tiles, reading only the area inside the study area
mosaic, transform = merge(tiles, bounds = bounds)
print(f"Clipped mosaic: {mosaic.shape[2]} x {mosaic.shape[1]} cells")

profile = tiles[0].profile.copy()
profile.update(height = mosaic.shape[1], width = mosaic.shape[2],
               transform = transform, compress = "deflate")

os.makedirs("data", exist_ok = True)
out_dem = os.path.join("data", "iowahill_dem_1m.tif")

if os.path.exists(out_dem):
    print("Overwriting existing Study Area DEM")

with rasterio.open(out_dem, "w", **profile) as dst:
    dst.write(mosaic)

for t in tiles:
    t.close()

print(f"Saved Study Area DEM: {out_dem}")
