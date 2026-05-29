<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
out1 = expandPath("./test-output/resize_bound.jpg");
out2 = expandPath("./test-output/resize_force.jpg");
out3 = expandPath("./test-output/resize_kar_false.jpg");

for (p in [out1, out2, out3]) {
	if (fileExists(p)) fileDelete(p);
}

// bound (preserve aspect, fit within 100x100)
r1 = scrim.of(src).size(100, 100).toFile(out1);
assert(r1.width lte 100 && r1.height lte 100, "bound width/height within 100x100");
assert(r1.width eq 100 || r1.height eq 100, "bound hits exactly one dim at 100");

// force (stretch to exactly 100x100)
r2 = scrim.of(src).forceSize(100, 100).toFile(out2);
assertEquals(100, r2.width, "force width=100");
assertEquals(100, r2.height, "force height=100");

// keepAspectRatio(false) should equal forceSize behavior
r3 = scrim.of(src).size(150, 80).keepAspectRatio(false).toFile(out3);
assertEquals(150, r3.width, "keepAspectRatio(false) width=150");
assertEquals(80, r3.height, "keepAspectRatio(false) height=80");
</cfscript>
