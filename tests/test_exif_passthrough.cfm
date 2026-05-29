<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
dest1 = expandPath("./test-output/exif_strip.jpg");
dest2 = expandPath("./test-output/exif_keep.jpg");
if (fileExists(dest1)) fileDelete(dest1);
if (fileExists(dest2)) fileDelete(dest2);

// Default behaviour: no passthrough opt, EXIF stripped by Scrimage
scrim.resize(src, dest1, 200, 200);
assert(fileExists(dest1), "resize without exifPassthrough writes file");

// With passthrough opt: file still written
scrim.resize(src, dest2, 200, 200, ["exifPassthrough": true]);
assert(fileExists(dest2), "resize with exifPassthrough writes file");

// Non-JPEG dest (PNG): passthrough silently skipped, file still written
dest3 = expandPath("./test-output/exif_png_skip.png");
if (fileExists(dest3)) fileDelete(dest3);
scrim.resize(src, dest3, 100, 100, ["exifPassthrough": true]);
assert(fileExists(dest3), "exifPassthrough with PNG dest: silently skipped, file still written");

// Non-JPEG dest (GIF): silently skipped
dest4 = expandPath("./test-output/exif_gif_dest.gif");
if (fileExists(dest4)) fileDelete(dest4);
scrim.resize(src, dest4, 100, 100, ["exifPassthrough": true]);
assert(fileExists(dest4), "exifPassthrough with GIF dest: silently skipped, file still written");
</cfscript>
