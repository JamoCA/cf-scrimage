<cfscript>
	scrim = new Scrimage();
	src = expandPath("./test-images/sample.jpg");
	dir = expandPath("./test-output/");

	r1 = scrim.of(src).size(100, 100).brightness(1.5).toFile(dir & "brighter.jpg");
	assert(r1.ok, "brightness(1.5) succeeds");

	r2 = scrim.of(src).size(100, 100).contrast(1.5).toFile(dir & "contrast.jpg");
	assert(r2.ok, "contrast(1.5) succeeds");
</cfscript>
