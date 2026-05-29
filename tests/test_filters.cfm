<cfscript>
	scrim = new Scrimage();
	src = expandPath("./test-images/sample.jpg");

	if (!requireCapability(scrim, "filters")) {
		try {
			scrim.of(src).filter("blur");
			assert(false, "filter() without capability throws");
		} catch (Scrimage.MissingDependency e) {
			assert(true, "filter() without capability throws MissingDependency");
		}
	} else {
		dir = expandPath("./test-output/");

		r1 = scrim.of(src).size(100, 100).filter("blur").toFile(dir & "blur.jpg");
		assert(r1.ok, "blur filter succeeds");

		r2 = scrim.of(src).size(100, 100).filter("grayscale").toFile(dir & "gray.jpg");
		assert(r2.ok, "grayscale filter succeeds");

		r3 = scrim.of(src).size(100, 100).filter("sepia").toFile(dir & "sepia.jpg");
		assert(r3.ok, "sepia filter succeeds");

		try {
			scrim.of(src).filter("not_a_real_filter");
			assert(false, "unknown filter throws");
		} catch (Scrimage.UnknownFilter e) {
			assert(true, "unknown filter throws UnknownFilter");
		} catch (any e) {
			assert(left(e.type, 9) eq "Scrimage.", "unknown filter throws a Scrimage error: " & e.type);
		}

		out4 = dir & "applied.jpg";
		if (fileExists(out4)) fileDelete(out4);
		r4 = scrim.applyFilter(src, out4, "sepia");
		assert(r4.ok, "applyFilter one-shot succeeds");
	}
</cfscript>
