<cfscript>
	scrim = new Scrimage();
	src = expandPath("./test-images/sample.jpg");
	other = expandPath("./test-images/sample.png");
	dir = expandPath("./test-output/");

	// --- builder: multiply composite ---
	dest1 = dir & "composite_multiply.jpg";
	if (fileExists(dest1)) fileDelete(dest1);
	r1 = scrim.of(src).size(120, 80).composite("multiply", other, 1.0).toFile(dest1);
	assert(r1.ok, "multiply composite via builder succeeds");
	assert(fileExists(dest1), "multiply composite output file exists");
	assert(r1.width gt 0 && r1.height gt 0, "multiply composite has valid dimensions");

	// --- builder: screen composite ---
	dest2 = dir & "composite_screen.jpg";
	if (fileExists(dest2)) fileDelete(dest2);
	r2 = scrim.of(src).size(120, 80).composite("screen", other, 0.8).toFile(dest2);
	assert(r2.ok, "screen composite via builder succeeds");

	// --- builder: diff composite ---
	dest3 = dir & "composite_diff.jpg";
	if (fileExists(dest3)) fileDelete(dest3);
	r3 = scrim.of(src).size(120, 80).composite("diff", other, 1.0).toFile(dest3);
	assert(r3.ok, "diff composite via builder succeeds");

	// --- one-shot: compositeImages ---
	dest4 = dir & "composite_oneshot.jpg";
	if (fileExists(dest4)) fileDelete(dest4);
	r4 = scrim.compositeImages(src, dest4, other, "overlay", 1.0);
	assert(r4.ok, "compositeImages one-shot succeeds");
	assert(fileExists(dest4), "compositeImages one-shot output file exists");

	// --- ScrimageImage handle: multiply composite ---
	dest5 = dir & "composite_handle.jpg";
	if (fileExists(dest5)) fileDelete(dest5);
	r5 = scrim.load(src).bound(120, 80).composite("multiply", other, 1.0).output(dest5);
	assert(r5.ok, "composite() on ScrimageImage handle succeeds");

	// --- error: unknown composite name ---
	try {
		scrim.of(src).composite("not_a_composite", other, 1.0);
		assert(false, "unknown composite throws");
	} catch (Scrimage.UnknownComposite e) {
		assert(true, "unknown composite throws UnknownComposite");
	}
</cfscript>
