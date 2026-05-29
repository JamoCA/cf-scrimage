<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");

// outputFormat overrides extension
outAsJpg = expandPath("./test-output/format_override.png");
if (fileExists(outAsJpg)) fileDelete(outAsJpg);
r1 = scrim.of(src).outputFormat("jpg").toFile(outAsJpg);
assertEquals("jpg", r1.format, "outputFormat('jpg') wins over .png extension");

// outputQuality changes file size
out2 = expandPath("./test-output/q_low.jpg");
out3 = expandPath("./test-output/q_high.jpg");
if (fileExists(out2)) fileDelete(out2);
if (fileExists(out3)) fileDelete(out3);
r2 = scrim.of(src).outputQuality(0.5).toFile(out2);
r3 = scrim.of(src).outputQuality(0.95).toFile(out3);
assert(r3.sizeBytes gt r2.sizeBytes, "higher quality produces larger file");

// outputQuality out of range throws
try {
	scrim.of(src).outputQuality(1.5);
	assert(false, "outputQuality(1.5) throws");
} catch (Scrimage.InvalidArgument e) {
	assert(true, "outputQuality(1.5) throws InvalidArgument");
}

// allowOverwrite false on existing file
existing = expandPath("./test-output/existing.jpg");
scrim.of(src).toFile(existing);
try {
	scrim.of(src).allowOverwrite(false).toFile(existing);
	assert(false, "allowOverwrite(false) throws when dest exists");
} catch (Scrimage.OverwriteBlocked e) {
	assert(true, "allowOverwrite(false) throws OverwriteBlocked");
}

// useOriginalFormat: a .png dest should write JPEG because source is .jpg
outOrig = expandPath("./test-output/orig.png");
if (fileExists(outOrig)) fileDelete(outOrig);
r4 = scrim.of(src).useOriginalFormat().toFile(outOrig);
assertEquals("jpg", r4.format, "useOriginalFormat keeps source format");

// useExifOrientation is a passthrough boolean - just verify chain doesn't break
r5 = scrim.of(src).useExifOrientation(true).size(100,100).toFile(expandPath("./test-output/exif.jpg"));
assert(r5.ok, "useExifOrientation(true) chain succeeds");
</cfscript>
