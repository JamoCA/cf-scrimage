<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");
dest = expandPath("./test-output/immutable_resize.jpg");
if (fileExists(dest)) fileDelete(dest);

img = scrim.load(src);
assertEquals(400, img.width(), "load() width=400");
assertEquals(300, img.height(), "load() height=300");
assert(isObject(img), "load() returns CFC");

img2 = img.resize(200, 150);
assertEquals(200, img2.width(), "resize() returns new handle with width=200");
assertEquals(400, img.width(), "original handle unchanged (immutable)");

r = img2.output(dest);
assert(r.ok, "output() writes file");
assertEquals(200, r.width, "output result.width=200");

// Chained ops
dest2 = expandPath("./test-output/immutable_chain.jpg");
if (fileExists(dest2)) fileDelete(dest2);
r2 = scrim.load(src).bound(100, 100).rotate(90).output(dest2);
assert(r2.ok, "chained ops succeed");
assert(r2.width gt 0 && r2.height gt 0, "chained ops produce valid dims");

// asImage from builder side
img3 = scrim.of(src).size(50, 50).asImage();
assert(isObject(img3), "asImage returns ScrimageImage");
assertEquals(50, img3.width(), "asImage width matches builder ops");

// Filter via handle
if (scrim.capabilities().details.filters.present) {
	dest3 = expandPath("./test-output/immutable_filter.jpg");
	if (fileExists(dest3)) fileDelete(dest3);
	r3 = scrim.load(src).bound(100, 100).filter("sepia").output(dest3);
	assert(r3.ok, "filter via handle succeeds");
}
</cfscript>
