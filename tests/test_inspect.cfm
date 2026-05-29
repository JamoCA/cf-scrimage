<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
srcPng = expandPath("./test-images/sample.png");

info = scrim.inspect(src);
assert(info.width gt 0, "inspect width positive");
assert(info.height gt 0, "inspect height positive");
assert(len(info.format) gt 0, "inspect format non-empty");
assert(info.sizeBytes gt 0, "inspect sizeBytes positive");
assert(structKeyExists(info, "hasAlpha"), "inspect hasAlpha key present");
assertEquals(false, info.hasAlpha, "JPEG hasAlpha is false");
assert(structKeyExists(info, "exifOrientation"), "inspect exifOrientation key present");
assertEquals(400, info.width, "JPEG width is 400");
assertEquals(300, info.height, "JPEG height is 300");

// PNG inspection
infoPng = scrim.inspect(srcPng);
assertEquals(200, infoPng.width, "PNG width is 200");
assertEquals(200, infoPng.height, "PNG height is 200");
assertEquals(true, infoPng.hasAlpha, "PNG hasAlpha is true");

// Rich metadata path
if (scrim.capabilities().details.metadataExtractor.present) {
	assert(structKeyExists(info, "metadata"), "rich metadata present when extractor available");
	assert(isStruct(info.metadata), "metadata is a struct");
} else {
	skip("inspect rich metadata", "metadata-extractor not on classpath");
}

// SourceNotFound
try {
	scrim.inspect("./does_not_exist.jpg");
	assert(false, "inspect throws on missing source");
} catch (Scrimage.SourceNotFound e) {
	assert(true, "inspect throws SourceNotFound on missing file");
}
</cfscript>
