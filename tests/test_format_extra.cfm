<cfscript>
	scrim = new Scrimage();
	src = expandPath("./test-images/sample.jpg");
	dir = expandPath("./test-output/");

	if (!scrim.capabilities().details.formatsExtra.present) {
		// Gated: writing .tiff (etc.) should throw MissingDependency
		try {
			scrim.of(src).toFile(dir & "x.tiff");
			assert(false, "TIFF write without formatsExtra throws");
		} catch (Scrimage.MissingDependency e) {
			assert(true, "TIFF write without formatsExtra throws MissingDependency");
		}
		try {
			scrim.of(src).toFile(dir & "x.pcx");
			assert(false, "PCX write without formatsExtra throws");
		} catch (Scrimage.MissingDependency e) {
			assert(true, "PCX write without formatsExtra throws MissingDependency");
		}
		skip("formatsExtra happy path", "formatsExtra not on classpath - download imageio-tiff/bmp/pcx/pnm/tga/iff/sgi-3.13.1.jar from Maven Central to enable");
		return;
	}

	// Happy path: writes succeed for each format
	for (fmt in ["tiff", "pnm", "pcx", "tga", "sgi", "iff"]) {
		dest = dir & "extra." & fmt;
		if (fileExists(dest)) fileDelete(dest);
		r = scrim.of(src).size(50, 50).toFile(dest);
		assert(r.ok, fmt & " write succeeds");
		assert(fileExists(dest), fmt & " file written");
	}
</cfscript>
