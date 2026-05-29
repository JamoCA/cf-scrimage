<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg"); // 400x300
out90    = expandPath("./test-output/rot90.jpg");
out180   = expandPath("./test-output/rot180.jpg");
outFlipX = expandPath("./test-output/flipx.jpg");
outFlipY = expandPath("./test-output/flipy.jpg");
if (fileExists(out90))    fileDelete(out90);
if (fileExists(out180))   fileDelete(out180);
if (fileExists(outFlipX)) fileDelete(outFlipX);
if (fileExists(outFlipY)) fileDelete(outFlipY);

r90 = scrim.of(src).rotate(90).toFile(out90);
assertEquals(300, r90.width,  "rotate(90) swaps dims: width=300");
assertEquals(400, r90.height, "rotate(90) swaps dims: height=400");

r180 = scrim.of(src).rotate(180).toFile(out180);
assertEquals(400, r180.width,  "rotate(180) keeps dims: width=400");
assertEquals(300, r180.height, "rotate(180) keeps dims: height=300");

rfx = scrim.of(src).flipX().toFile(outFlipX);
assertEquals(400, rfx.width,  "flipX preserves width");
assertEquals(300, rfx.height, "flipX preserves height");

rfy = scrim.of(src).flipY().toFile(outFlipY);
assertEquals(400, rfy.width,  "flipY preserves width");
assertEquals(300, rfy.height, "flipY preserves height");
</cfscript>
