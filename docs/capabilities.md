# cf-scrimage Capability Buckets

This file lists the JARs required for each capability bucket. Install only the buckets you need. Buckets are additive - each one builds on the previous.

Maven Central URL pattern:
`https://repo1.maven.org/maven2/<groupId-with-slashes>/<artifactId>/<version>/<artifactId>-<version>.jar`

---

## Bucket 1: Minimum (~2 MB)

**Unlocks:** Resize, crop, rotate, scale, watermark. JPEG, PNG, GIF read/write. Basic `inspect()` (width, height, format, sizeBytes, hasAlpha, exifOrientation). No rich EXIF/IPTC/XMP metadata.

| JAR filename | Maven coordinate | Download |
|---|---|---|
| `scrimage-core-4.5.4.jar` | `com.sksamuel.scrimage:scrimage-core:4.5.4` | [download](https://repo1.maven.org/maven2/com/sksamuel/scrimage/scrimage-core/4.5.4/scrimage-core-4.5.4.jar) |
| `commons-io-2.22.0.jar` | `commons-io:commons-io:2.22.0` | [download](https://repo1.maven.org/maven2/commons-io/commons-io/2.22.0/commons-io-2.22.0.jar) |
| `pngj-2.1.0.jar` | `ar.com.hjg:pngj:2.1.0` | [download](https://repo1.maven.org/maven2/ar/com/hjg/pngj/2.1.0/pngj-2.1.0.jar) |

---

## Bucket 2: Rich metadata (+~1 MB)

**Unlocks:** Full EXIF, IPTC, and XMP metadata in `inspect()`. The result struct gains a `metadata` key containing a struct keyed by directory name (e.g. `"Exif IFD0"`, `"IPTC"`, `"XMP"`), each holding an array of tag name/value pairs.

Requires Bucket 1.

| JAR filename | Maven coordinate | Download |
|---|---|---|
| `metadata-extractor-2.20.0.jar` | `com.drewnoakes:metadata-extractor:2.20.0` | [download](https://repo1.maven.org/maven2/com/drewnoakes/metadata-extractor/2.20.0/metadata-extractor-2.20.0.jar) |
| `xmpcore-6.1.11.jar` | `com.adobe.xmp:xmpcore:6.1.11` | [download](https://repo1.maven.org/maven2/com/adobe/xmp/xmpcore/6.1.11/xmpcore-6.1.11.jar) |

---

## Bucket 3: Robust JPEG/PNG (+~1.5 MB)

**Unlocks:** CMYK JPEGs, Adobe JPEG variants, EXIF-rotated JPEGs decoded correctly. TwelveMonkeys ImageIO plugs into `javax.imageio` at the JVM level and is picked up automatically once the JARs are on the classpath.

Requires Bucket 1.

| JAR filename | Maven coordinate | Download |
|---|---|---|
| `imageio-core-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-core:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-core/3.13.1/imageio-core-3.13.1.jar) |
| `imageio-jpeg-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-jpeg:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-jpeg/3.13.1/imageio-jpeg-3.13.1.jar) |
| `imageio-metadata-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-metadata:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-metadata/3.13.1/imageio-metadata-3.13.1.jar) |
| `common-lang-3.13.1.jar` | `com.twelvemonkeys.common:common-lang:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/common/common-lang/3.13.1/common-lang-3.13.1.jar) |
| `common-io-3.13.1.jar` | `com.twelvemonkeys.common:common-io:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/common/common-io/3.13.1/common-io-3.13.1.jar) |
| `common-image-3.13.1.jar` | `com.twelvemonkeys.common:common-image:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/common/common-image/3.13.1/common-image-3.13.1.jar) |

---

## Bucket 4: Extra formats (+~2 MB)

**Unlocks:** TIFF, PCX, PNM, TGA, IFF, SGI read/write. Enhanced BMP. Also enables `bmp` write via `BmpWriter` (which lives in `scrimage-formats-extra`).

Requires Bucket 1. Bucket 3 is recommended alongside this one because the TwelveMonkeys common JARs are shared.

| JAR filename | Maven coordinate | Download |
|---|---|---|
| `scrimage-formats-extra-4.5.4.jar` | `com.sksamuel.scrimage:scrimage-formats-extra:4.5.4` | [download](https://repo1.maven.org/maven2/com/sksamuel/scrimage/scrimage-formats-extra/4.5.4/scrimage-formats-extra-4.5.4.jar) |
| `imageio-tiff-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-tiff:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-tiff/3.13.1/imageio-tiff-3.13.1.jar) |
| `imageio-bmp-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-bmp:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-bmp/3.13.1/imageio-bmp-3.13.1.jar) |
| `imageio-pcx-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-pcx:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-pcx/3.13.1/imageio-pcx-3.13.1.jar) |
| `imageio-pnm-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-pnm:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-pnm/3.13.1/imageio-pnm-3.13.1.jar) |
| `imageio-tga-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-tga:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-tga/3.13.1/imageio-tga-3.13.1.jar) |
| `imageio-iff-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-iff:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-iff/3.13.1/imageio-iff-3.13.1.jar) |
| `imageio-sgi-3.13.1.jar` | `com.twelvemonkeys.imageio:imageio-sgi:3.13.1` | [download](https://repo1.maven.org/maven2/com/twelvemonkeys/imageio/imageio-sgi/3.13.1/imageio-sgi-3.13.1.jar) |

---

## Bucket 5: Filters (+~1.3 MB)

**Unlocks:** The `filter()` builder op, `applyFilter()` one-shot, and the 17-entry filter name table.

Requires Bucket 1.

Available filter names after installing this bucket:

```
blur          edge          emboss        gaussian      gotham
grayscale     invert        nashville     noise         oil
pixelate      posterize     sepia         sharpen       solarize
summer        vintage
```

| JAR filename | Maven coordinate | Download |
|---|---|---|
| `scrimage-filters-4.5.4.jar` | `com.sksamuel.scrimage:scrimage-filters:4.5.4` | [download](https://repo1.maven.org/maven2/com/sksamuel/scrimage/scrimage-filters/4.5.4/scrimage-filters-4.5.4.jar) |

---

## Bucket 6: WebP / animated (+~21 MB)

**Unlocks:** WebP read/write, animated WebP output, `gifToWebp()` one-shot, `verifyWebpNative()`.

The large size is almost entirely bundled native binaries (`cwebp`, `dwebp`, `gif2webp`) for linux-x64, linux-aarch64, mac-x64, mac-arm64, and windows-x64.

Requires Bucket 1.

| JAR filename | Maven coordinate | Download |
|---|---|---|
| `scrimage-webp-4.5.4.jar` | `com.sksamuel.scrimage:scrimage-webp:4.5.4` | [download](https://repo1.maven.org/maven2/com/sksamuel/scrimage/scrimage-webp/4.5.4/scrimage-webp-4.5.4.jar) |
| `commons-lang3-3.20.0.jar` | `org.apache.commons:commons-lang3:3.20.0` | [download](https://repo1.maven.org/maven2/org/apache/commons/commons-lang3/3.20.0/commons-lang3-3.20.0.jar) |
| `slf4j-api-2.0.18.jar` | `org.slf4j:slf4j-api:2.0.18` | [download](https://repo1.maven.org/maven2/org/slf4j/slf4j-api/2.0.18/slf4j-api-2.0.18.jar) |

The `webp` capability probe requires all three JARs. If `scrimage-webp` is present but either `commons-lang3` or `slf4j-api` is missing, `capabilities().details.webp.present` will be `false` and `capabilities().details.webp.classPresent` will tell you whether the WebpWriter class itself loaded. The `MissingDependency` error message names all three JARs so you can see exactly what is absent.

---

## Capability probe summary

The wrapper probes these classes at `init()` time. You can inspect the result via `scrim.capabilities()`.

| Capability name | Probe class | Required by |
|---|---|---|
| `core` | `com.sksamuel.scrimage.ImmutableImage` | Bucket 1 (fatal if absent) |
| `pngj` | `ar.com.hjg.pngj.PngReader` | Bucket 1 |
| `commonsIo` | `org.apache.commons.io.IOUtils` | Bucket 1 |
| `metadataExtractor` | `com.drew.imaging.ImageMetadataReader` | Bucket 2 |
| `twelveMonkeysCore` | `com.twelvemonkeys.imageio.AbstractMetadata` | Bucket 3 |
| `twelveMonkeysJpeg` | `com.twelvemonkeys.imageio.plugins.jpeg.JPEGImageReaderSpi` | Bucket 3 |
| `formatsExtra` | TIFFImageReaderSpi + BMPImageReaderSpi (rollup) | Bucket 4 |
| `filters` | `com.sksamuel.scrimage.filter.BlurFilter` | Bucket 5 |
| `commonsLang3` | `org.apache.commons.lang3.SystemUtils` | Bucket 6 |
| `slf4j` | `org.slf4j.LoggerFactory` | Bucket 6 |
| `webp` | WebpWriter + commonsLang3 + slf4j (rollup) | Bucket 6 |
