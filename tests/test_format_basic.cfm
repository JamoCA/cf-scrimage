<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");

outPng = expandPath("./test-output/out.png");
outGif = expandPath("./test-output/out.gif");
outBmp = expandPath("./test-output/out.bmp");
if (fileExists(outPng)) fileDelete(outPng);
if (fileExists(outGif)) fileDelete(outGif);
if (fileExists(outBmp)) fileDelete(outBmp);

rp = scrim.of(src).size(100,100).toFile(outPng);
assertEquals("png", rp.format, "PNG output format");
assert(fileExists(outPng), "PNG file written");
assert(rp.sizeBytes gt 0, "PNG has content");

rg = scrim.of(src).size(100,100).toFile(outGif);
assertEquals("gif", rg.format, "GIF output format");
assert(fileExists(outGif), "GIF file written");
assert(rg.sizeBytes gt 0, "GIF has content");

// BMP requires formatsExtra capability (BmpWriter is in scrimage-formats-extra)
if (scrim.capabilities().details.formatsExtra.present) {
	rb = scrim.of(src).size(100,100).toFile(outBmp);
	assertEquals("bmp", rb.format, "BMP output format");
	assert(fileExists(outBmp), "BMP file written");
} else {
	try {
		scrim.of(src).size(100,100).toFile(outBmp);
		assert(false, "BMP write without formatsExtra should throw");
	} catch (Scrimage.MissingDependency e) {
		assert(true, "BMP write without formatsExtra throws MissingDependency");
	}
}
</cfscript>
