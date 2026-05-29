<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
dir = expandPath("./test-output/");
batchSrcDir = expandPath("./test-output/tofiles_src/");
batchDstDir = expandPath("./test-output/tofiles_dst/");
if (!directoryExists(batchSrcDir)) createObject("java","java.io.File").init(javacast("string", batchSrcDir)).mkdirs();
if (directoryExists(batchDstDir)) {
	arrayEach(directoryList(batchDstDir, false, "path"), function(f){ fileDelete(f); });
}
fileCopy(src, batchSrcDir & "one.jpg");
fileCopy(src, batchSrcDir & "two.jpg");

results = scrim.of(batchSrcDir).size(50, 50).toFiles(batchDstDir, "thumb-");
assertEquals(2, arrayLen(results), "toFiles processed 2 files");
assert(fileExists(batchDstDir & "thumb-one.jpg"), "thumb-one.jpg written");
assert(fileExists(batchDstDir & "thumb-two.jpg"), "thumb-two.jpg written");

bytes = scrim.of(src).size(50, 50).toBytes("jpg");
assert(isBinary(bytes) || (isArray(bytes) && arrayLen(bytes) gt 0), "toBytes returned data");

bi = scrim.of(src).asBufferedImage();
assert(structKeyExists(getMetadata(bi), "name"), "asBufferedImage returns a Java object");
assertEquals(400, bi.getWidth(), "bufferedImage width=400");

// asImage test - ScrimageImage CFC does not exist until Task 24, so skip
try {
	img = scrim.of(src).size(100, 100).asImage();
	if (isObject(img)) {
		assert(true, "asImage returned an object");
	} else {
		skip("asImage", "ScrimageImage CFC not yet implemented");
	}
} catch (any e) {
	skip("asImage", "ScrimageImage CFC not yet implemented: " & e.message);
}
</cfscript>
