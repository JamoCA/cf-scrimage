<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
dest = expandPath("./test-output/roundtrip.jpg");
if (!directoryExists(getDirectoryFromPath(dest))) createObject("java","java.io.File").init(javacast("string", getDirectoryFromPath(dest))).mkdirs();
if (fileExists(dest)) fileDelete(dest);

result = scrim.of(src).toFile(dest);

assert(structKeyExists(result, "ok") && result.ok, "result.ok is true");
assertEquals(dest, result.destPath, "result.destPath matches");
assert(result.width gt 0, "result.width positive");
assert(result.height gt 0, "result.height positive");
assert(result.sizeBytes gt 0, "result.sizeBytes positive");
assert(result.durationMs gte 0, "result.durationMs non-negative");
assert(fileExists(dest), "dest file exists");
</cfscript>
