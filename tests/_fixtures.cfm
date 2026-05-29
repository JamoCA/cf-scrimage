<cfscript>
function _ensureFixtures() {
	var dir = expandPath("./test-images/");
	if (!directoryExists(dir)) createObject("java","java.io.File").init(javacast("string", dir)).mkdirs();

	if (!fileExists(dir & "sample.jpg")) _makeFixture(dir & "sample.jpg", 400, 300, "jpg", false);
	if (!fileExists(dir & "sample.png")) _makeFixture(dir & "sample.png", 200, 200, "png", true);
	if (!fileExists(dir & "sample.gif")) _makeFixture(dir & "sample.gif", 100, 100, "gif", false);
	if (!fileExists(dir & "watermark.png")) _makeFixture(dir & "watermark.png", 50, 50, "png", true);
	try {
		if (!fileExists(dir & "animated.gif")) _makeAnimatedGif(dir & "animated.gif", 80, 80, 2);
	} catch (any e) {
		// Animated fixture creation failed - test_animated.cfm will skip via fileExists check
	}
}

function _makeFixture(required string path, required numeric w, required numeric h, required string fmt, required boolean alpha) {
	var bi = createObject("java","java.awt.image.BufferedImage").init(
		javacast("int", arguments.w),
		javacast("int", arguments.h),
		javacast("int", arguments.alpha ? 2 : 1)
	);
	var g = bi.createGraphics();
	var awtColor = createObject("java", "java.awt.Color");
	var rows = arguments.h;
	var cols = arguments.w;
	for (var y = 0; y lt rows; y += 4) {
		for (var x = 0; x lt cols; x += 4) {
			var r = javacast("int", int(255 * x / cols));
			var b = javacast("int", int(255 * y / rows));
			var c = awtColor.init(r, javacast("int", 64), b);
			g.setColor(c);
			g.fillRect(javacast("int", x), javacast("int", y), javacast("int", 4), javacast("int", 4));
		}
	}
	g.dispose();
	createObject("java","javax.imageio.ImageIO").write(bi, javacast("string", arguments.fmt), createObject("java","java.io.File").init(javacast("string", arguments.path)));
}

function _makeAnimatedGif(required string path, required numeric w, required numeric h, required numeric frames) {
	var ios = createObject("java","javax.imageio.stream.FileImageOutputStream").init(createObject("java","java.io.File").init(javacast("string", arguments.path)));
	var writers = createObject("java","javax.imageio.ImageIO").getImageWritersByFormatName(javacast("string","gif"));
	var writer = writers.next();
	writer.setOutput(ios);
	var params = writer.getDefaultWriteParam();
	writer.prepareWriteSequence(javacast("null",""));
	for (var f = 0; f lt arguments.frames; f++) {
		var bi = createObject("java","java.awt.image.BufferedImage").init(javacast("int", arguments.w), javacast("int", arguments.h), javacast("int", 1));
		var g = bi.createGraphics();
		var shade = javacast("int", 64 + f * 80);
		g.setColor(createObject("java","java.awt.Color").init(shade, javacast("int", 32), javacast("int", 128)));
		g.fillRect(javacast("int", 0), javacast("int", 0), javacast("int", arguments.w), javacast("int", arguments.h));
		g.dispose();
		var iioImage = createObject("java","javax.imageio.IIOImage").init(bi, javacast("null",""), javacast("null",""));
		writer.writeToSequence(iioImage, params);
	}
	writer.endWriteSequence();
	ios.close();
}
</cfscript>
