<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg"); // 400x300

outCenter = expandPath("./test-output/crop_center.jpg");
outTL     = expandPath("./test-output/crop_topleft.jpg");
outRegion = expandPath("./test-output/crop_region.jpg");
if (fileExists(outCenter)) fileDelete(outCenter);
if (fileExists(outTL))     fileDelete(outTL);
if (fileExists(outRegion)) fileDelete(outRegion);

rc = scrim.of(src).crop("center").size(100, 100).toFile(outCenter);
assertEquals(100, rc.width,  "crop+size(100,100) width=100");
assertEquals(100, rc.height, "crop+size(100,100) height=100");

rtl = scrim.of(src).crop("top_left").size(100, 100).toFile(outTL);
assertEquals(100, rtl.width,  "crop top_left width=100");
assertEquals(100, rtl.height, "crop top_left height=100");

rsr = scrim.of(src).sourceRegion(0, 0, 200, 150).toFile(outRegion);
assertEquals(200, rsr.width,  "sourceRegion width=200");
assertEquals(150, rsr.height, "sourceRegion height=150");

// Unknown position must throw
try {
	scrim.of(src).crop("middle_diagonal");
	assert(false, "unknown position throws");
} catch (Scrimage.UnknownPosition e) {
	assert(true, "unknown position throws UnknownPosition");
}
</cfscript>
