<cfscript>
	scrim = new Scrimage();
	src = expandPath("./test-images/sample.jpg");

	if (!requireCapability(scrim, "filters")) {
		// skip block already recorded by requireCapability
	} else {
		dir = expandPath("./test-output/");

		// border filter (int arg)
		dest1 = dir & "filter_ext_border.jpg";
		if (fileExists(dest1)) fileDelete(dest1);
		r1 = scrim.of(src).size(120, 80).filter("border").toFile(dest1);
		assert(r1.ok, "border filter succeeds");

		// motion_blur filter (two-double constructor)
		dest2 = dir & "filter_ext_motionblur.jpg";
		if (fileExists(dest2)) fileDelete(dest2);
		r2 = scrim.of(src).size(120, 80).filter("motion_blur").toFile(dest2);
		assert(r2.ok, "motion_blur filter succeeds");

		// sobel filter
		dest3 = dir & "filter_ext_sobel.jpg";
		if (fileExists(dest3)) fileDelete(dest3);
		r3 = scrim.of(src).size(120, 80).filter("sobel").toFile(dest3);
		assert(r3.ok, "sobel filter succeeds");

		// threshold filter with default arg
		dest4 = dir & "filter_ext_threshold.jpg";
		if (fileExists(dest4)) fileDelete(dest4);
		r4 = scrim.of(src).size(120, 80).filter("threshold").toFile(dest4);
		assert(r4.ok, "threshold filter succeeds");

		// threshold filter with override arg
		dest5 = dir & "filter_ext_threshold2.jpg";
		if (fileExists(dest5)) fileDelete(dest5);
		r5 = scrim.of(src).size(120, 80).filter("threshold", [200]).toFile(dest5);
		assert(r5.ok, "threshold filter with custom arg succeeds");

		// quantize filter (int arg)
		dest6 = dir & "filter_ext_quantize.jpg";
		if (fileExists(dest6)) fileDelete(dest6);
		r6 = scrim.of(src).size(120, 80).filter("quantize").toFile(dest6);
		assert(r6.ok, "quantize filter succeeds");

		// glow filter (no-arg)
		dest7 = dir & "filter_ext_glow.jpg";
		if (fileExists(dest7)) fileDelete(dest7);
		r7 = scrim.of(src).size(120, 80).filter("glow").toFile(dest7);
		assert(r7.ok, "glow filter succeeds");

		// applyFilter one-shot with glow
		dest8 = dir & "filter_ext_oneshot.jpg";
		if (fileExists(dest8)) fileDelete(dest8);
		r8 = scrim.applyFilter(src, dest8, "glow");
		assert(r8.ok, "applyFilter one-shot with glow succeeds");

		// watermark_stamp filter with text arg (string constructor)
		dest9 = dir & "filter_ext_wmstamp.jpg";
		if (fileExists(dest9)) fileDelete(dest9);
		r9 = scrim.of(src).size(120, 80).filter("watermark_stamp", ["Test"]).toFile(dest9);
		assert(r9.ok, "watermark_stamp filter with text arg succeeds");

		// twirl filter (float arg)
		dest10 = dir & "filter_ext_twirl.jpg";
		if (fileExists(dest10)) fileDelete(dest10);
		r10 = scrim.of(src).size(120, 80).filter("twirl").toFile(dest10);
		assert(r10.ok, "twirl filter succeeds");

		// twirl filter produces different output than black_threshold; test colorize (3-int ctor)
		dest11 = dir & "filter_ext_colorize.jpg";
		if (fileExists(dest11)) fileDelete(dest11);
		r11 = scrim.of(src).size(120, 80).filter("colorize").toFile(dest11);
		assert(r11.ok, "colorize filter succeeds");

		// black_threshold filter (double arg)
		dest12 = dir & "filter_ext_blackthreshold.jpg";
		if (fileExists(dest12)) fileDelete(dest12);
		r12 = scrim.of(src).size(120, 80).filter("black_threshold").toFile(dest12);
		assert(r12.ok, "black_threshold filter succeeds");
	}
</cfscript>
