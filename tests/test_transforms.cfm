<cfscript>
	scrim = new Scrimage();
	src = expandPath("./test-images/sample.jpg");
	dir = expandPath("./test-output/");

	// --- builder: dominant_gradient ---
	dest1 = dir & "transform_dominant.jpg";
	if (fileExists(dest1)) fileDelete(dest1);
	r1 = scrim.of(src).size(120, 80).transform("dominant_gradient").toFile(dest1);
	assert(r1.ok, "dominant_gradient via builder succeeds");
	assert(fileExists(dest1), "dominant_gradient output file exists");
	assert(r1.width gt 0 && r1.height gt 0, "dominant_gradient output has valid dimensions");

	// --- builder: background_gradient ---
	dest2 = dir & "transform_bg.jpg";
	if (fileExists(dest2)) fileDelete(dest2);
	r2 = scrim.of(src).size(120, 80).transform("background_gradient").toFile(dest2);
	assert(r2.ok, "background_gradient via builder succeeds");
	assert(fileExists(dest2), "background_gradient output file exists");

	// --- one-shot: applyTransform dominant_gradient ---
	dest3 = dir & "transform_oneshot.jpg";
	if (fileExists(dest3)) fileDelete(dest3);
	r3 = scrim.applyTransform(src, dest3, "dominant_gradient");
	assert(r3.ok, "applyTransform one-shot succeeds");
	assert(fileExists(dest3), "applyTransform one-shot output file exists");

	// --- ScrimageImage handle: dominant_gradient ---
	dest4 = dir & "transform_handle.jpg";
	if (fileExists(dest4)) fileDelete(dest4);
	r4 = scrim.load(src).bound(120, 80).transform("dominant_gradient").output(dest4);
	assert(r4.ok, "transform() on ScrimageImage handle succeeds");

	// --- error: unknown transform name ---
	try {
		scrim.of(src).transform("not_a_transform");
		assert(false, "unknown transform throws");
	} catch (Scrimage.UnknownTransform e) {
		assert(true, "unknown transform throws UnknownTransform");
	}
</cfscript>
