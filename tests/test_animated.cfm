<cfscript>
	scrim = new Scrimage();
	if (!requireCapability(scrim, "webp")) return;

	src = expandPath("./test-images/animated.gif");
	assert(fileExists(src), "animated.gif fixture exists");

	dest = expandPath("./test-output/animated.webp");
	if (fileExists(dest)) fileDelete(dest);

	r = scrim.gifToWebp(src, dest);
	assert(r.ok, "gifToWebp on animated GIF succeeds");
	assert(r.sizeBytes gt 0, "animated webp has content");
</cfscript>
