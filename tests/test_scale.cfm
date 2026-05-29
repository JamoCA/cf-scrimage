<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
out1 = expandPath("./test-output/scale_width.jpg");
out2 = expandPath("./test-output/scale_factor.jpg");
out3 = expandPath("./test-output/scale_method.jpg");
if (fileExists(out1)) fileDelete(out1);
if (fileExists(out2)) fileDelete(out2);
if (fileExists(out3)) fileDelete(out3);

r1 = scrim.of(src).width(200).toFile(out1);
assertEquals(200, r1.width, "width(200) sets width to 200");
assertEquals(150, r1.height, "width(200) preserves aspect: 300*200/400=150");

r2 = scrim.of(src).scale(0.5).toFile(out2);
assertEquals(200, r2.width, "scale(0.5) halves width");
assertEquals(150, r2.height, "scale(0.5) halves height");

r3 = scrim.of(src).size(100, 100).scaleMethod("bicubic").toFile(out3);
assert(r3.ok, "scaleMethod('bicubic') succeeds");
</cfscript>
