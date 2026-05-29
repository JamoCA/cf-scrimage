<cfscript>
	scrim = new Scrimage();

	if (!requireCapability(scrim, "webp")) {
		try {
			scrim.of(expandPath("./test-images/sample.jpg")).toFile(expandPath("./test-output/x.webp"));
			assert(false, "webp write without capability throws");
		} catch (Scrimage.MissingDependency e) {
			assert(true, "webp write without capability throws MissingDependency");
		}
		return;
	}

	src  = expandPath("./test-images/sample.jpg");
	dest = expandPath("./test-output/sample.webp");
	if (fileExists(dest)) fileDelete(dest);

	r = scrim.of(src).size(100, 100).toFile(dest);
	assert(r.ok, "JPEG to WebP write succeeds");
	assertEquals("webp", r.format, "format=webp");
	assert(r.sizeBytes gt 0, "webp file has content");

	// Quality knob
	dest2 = expandPath("./test-output/sample_q.webp");
	if (fileExists(dest2)) fileDelete(dest2);
	r2 = scrim.of(src).size(100, 100).outputQuality(0.5).toFile(dest2);
	assert(r2.ok, "webp with quality 0.5 succeeds");

	// verifyWebpNative
	ok = scrim.verifyWebpNative();
	assert(ok, "verifyWebpNative returns true");

	// setWebpBinaryDir to a valid temp dir (just verify it does not throw)
	scrim.setWebpBinaryDir(expandPath("./test-output/"));
	assert(true, "setWebpBinaryDir to existing dir does not throw");

	// gifToWebp one-shot
	srcGif  = expandPath("./test-images/sample.gif");
	destWebp = expandPath("./test-output/sample.gif.webp");
	if (fileExists(destWebp)) fileDelete(destWebp);
	rg = scrim.gifToWebp(srcGif, destWebp);
	assert(rg.ok, "gifToWebp succeeds");
	assertEquals("webp", rg.format, "gifToWebp format=webp");
	assert(rg.sizeBytes gt 0, "gifToWebp output has content");
</cfscript>
