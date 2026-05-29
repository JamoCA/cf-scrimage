<cfscript>
scrim = new Scrimage();
src   = expandPath("./test-images/sample.jpg"); // 400x300
dir   = expandPath("./test-output/");

// pad(10) adds 10px on each side: 400+20=420, 300+20=320
outPad = dir & "geom_pad.jpg";
if (fileExists(outPad)) fileDelete(outPad);
r1 = scrim.of(src).pad(10).toFile(outPad);
assertEquals(420, r1.width,  "pad(10) adds 20 to width");
assertEquals(320, r1.height, "pad(10) adds 20 to height");

// bound(150,150): scale down to fit; 400x300 -> 150x112 (approx)
outBound = dir & "geom_bound.jpg";
if (fileExists(outBound)) fileDelete(outBound);
r2 = scrim.of(src).bound(150, 150).toFile(outBound);
assert(r2.width lte 150 && r2.height lte 150, "bound fits within 150x150");

// cover(150,150): exact 150x150 crop
outCover = dir & "geom_cover.jpg";
if (fileExists(outCover)) fileDelete(outCover);
r3 = scrim.of(src).cover(150, 150).toFile(outCover);
assertEquals(150, r3.width,  "cover width=150");
assertEquals(150, r3.height, "cover height=150");

// fill(500,500): fit 400x300 into 500x500 box, letterbox with black
outFill = dir & "geom_fill.jpg";
if (fileExists(outFill)) fileDelete(outFill);
r4 = scrim.of(src).fill(500, 500).toFile(outFill);
assertEquals(500, r4.width,  "fill width=500");
assertEquals(500, r4.height, "fill height=500");

// zoom(0.5): Scrimage zoom scales content to factor then pads back to original dims
// Result dimensions are unchanged; zoom controls content scale, not output size
outZoom = dir & "geom_zoom.jpg";
if (fileExists(outZoom)) fileDelete(outZoom);
r5 = scrim.of(src).zoom(0.5).toFile(outZoom);
assert(r5.ok, "zoom(0.5) succeeds");
assertEquals(400, r5.width,  "zoom(0.5) preserves original width");
assertEquals(300, r5.height, "zoom(0.5) preserves original height");

// autocrop: should succeed even on a non-bordered image (idempotent)
outAutocrop = dir & "geom_autocrop.jpg";
if (fileExists(outAutocrop)) fileDelete(outAutocrop);
r6 = scrim.of(src).autocrop().toFile(outAutocrop);
assert(r6.ok, "autocrop succeeds on non-bordered image (idempotent)");

// trim(5): trim 5 pixels from all sides -> 390x290
outTrim = dir & "geom_trim.jpg";
if (fileExists(outTrim)) fileDelete(outTrim);
r7 = scrim.of(src).trim(5).toFile(outTrim);
assert(r7.ok, "trim with 5 pixels succeeds");
assertEquals(390, r7.width,  "trim(5) removes 10 from width");
assertEquals(290, r7.height, "trim(5) removes 10 from height");
</cfscript>
