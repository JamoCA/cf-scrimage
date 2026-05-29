<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
wm = expandPath("./test-images/watermark.png");

dest = expandPath("./test-output/watermarked.jpg");
if (fileExists(dest)) fileDelete(dest);

r = scrim.of(src).watermark(wm, "bottom_right", 0.5, 10).toFile(dest);
assert(r.ok, "watermark succeeds");
assertEquals(400, r.width, "watermark preserves source width");

// One-shot
dest2 = expandPath("./test-output/watermarked2.jpg");
if (fileExists(dest2)) fileDelete(dest2);
r2 = scrim.watermarkImage(src, dest2, wm, "top_left", 0.7);
assert(r2.ok, "watermarkImage one-shot succeeds");

// Missing watermark file
try {
	scrim.of(src).watermark("nonexistent.png", "center", 0.5);
	assert(false, "missing watermark throws");
} catch (Scrimage.SourceNotFound e) {
	assert(true, "missing watermark throws SourceNotFound");
}

// Opacity out of range
try {
	scrim.of(src).watermark(wm, "center", 1.5);
	assert(false, "opacity 1.5 throws");
} catch (Scrimage.InvalidArgument e) {
	assert(true, "opacity 1.5 throws InvalidArgument");
}

// Overlay (no opacity)
dest3 = expandPath("./test-output/overlaid.jpg");
if (fileExists(dest3)) fileDelete(dest3);
r3 = scrim.of(src).overlay(wm, "center").toFile(dest3);
assert(r3.ok, "overlay succeeds");
</cfscript>
