<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
dir = expandPath("./test-output/");

r1 = scrim.resize(src, dir & "os_resize.jpg", 200, 150);
assertEquals(200, r1.width, "one-shot resize width");

r2 = scrim.scaleImage(src, dir & "os_scale.jpg", 0.25);
assertEquals(100, r2.width, "one-shot scaleImage 0.25 of 400 is 100");

r3 = scrim.rotateImage(src, dir & "os_rotate.jpg", 90);
assertEquals(300, r3.width, "one-shot rotateImage 90 makes width=300");

r4 = scrim.cropImage(src, dir & "os_crop.jpg", 80, 80);
assertEquals(80, r4.width, "one-shot cropImage 80x80");

r5 = scrim.convertFormat(src, dir & "os_convert.png", "png");
assertEquals("png", r5.format, "one-shot convertFormat png");

r6 = scrim.createThumbnail(src, dir & "os_thumb.jpg", 100, 100);
assert(r6.width lte 100 && r6.height lte 100, "createThumbnail fits within 100x100");

srcDir = expandPath("./test-output/batch_src/");
if (!directoryExists(srcDir)) createObject("java","java.io.File").init(javacast("string", srcDir)).mkdirs();
fileCopy(src, srcDir & "a.jpg");
fileCopy(src, srcDir & "b.jpg");
dstDir = expandPath("./test-output/batch_dst/");
if (directoryExists(dstDir)) {
	arrayEach(directoryList(dstDir, false, "path"), function(f){ fileDelete(f); });
}
r7 = scrim.batchResize(srcDir, dstDir, 50, 50);
assertEquals(2, r7.count, "batchResize processes 2 files");
assert(r7.totalMs gte 0, "batchResize records totalMs");
</cfscript>
