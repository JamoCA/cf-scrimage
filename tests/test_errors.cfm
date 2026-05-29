<cfscript>
scrim = new Scrimage();
src = expandPath("./test-images/sample.jpg");

// SourceNotFound
try {
	scrim.resize("does_not_exist_anywhere.jpg", expandPath("./test-output/x.jpg"), 50, 50);
	assert(false, "SourceNotFound expected");
} catch (Scrimage.SourceNotFound e) {
	assert(true, "SourceNotFound thrown");
}

// UnknownFormat
try {
	scrim.of(src).outputFormat("notarealformat");
	assert(false, "UnknownFormat expected");
} catch (Scrimage.UnknownFormat e) {
	assert(true, "UnknownFormat thrown");
}

// UnknownPosition
try {
	scrim.of(src).crop("middle_diagonal");
	assert(false, "UnknownPosition expected");
} catch (Scrimage.UnknownPosition e) {
	assert(true, "UnknownPosition thrown");
}

// UnknownScalingMethod
try {
	scrim.of(src).scaleMethod("turbo");
	assert(false, "UnknownScalingMethod expected");
} catch (Scrimage.UnknownScalingMethod e) {
	assert(true, "UnknownScalingMethod thrown");
}

// InvalidArgument (quality out of range)
try {
	scrim.of(src).outputQuality(2.0);
	assert(false, "InvalidArgument expected");
} catch (Scrimage.InvalidArgument e) {
	assert(true, "InvalidArgument (quality) thrown");
}

// InvalidArgument (opacity out of range)
try {
	scrim.of(src).watermark(expandPath("./test-images/watermark.png"), "center", 1.5);
	assert(false, "InvalidArgument (opacity) expected");
} catch (Scrimage.InvalidArgument e) {
	assert(true, "InvalidArgument (opacity) thrown");
}

// OverwriteBlocked
existing = expandPath("./test-output/existing_for_err.jpg");
scrim.of(src).toFile(existing);
try {
	scrim.of(src).allowOverwrite(false).toFile(existing);
	assert(false, "OverwriteBlocked expected");
} catch (Scrimage.OverwriteBlocked e) {
	assert(true, "OverwriteBlocked thrown");
}

// IOError - write to an invalid drive
try {
	scrim.of(src).toFile("Z:/nonexistent_drive_for_test/foo.jpg");
	assert(false, "IOError expected (invalid drive Z:)");
} catch (Scrimage.IOError e) {
	assert(true, "IOError thrown");
} catch (any e) {
	assert(left(e.type, 9) eq "Scrimage.", "IOError or Scrimage.* expected, got: " & e.type);
}

// MissingDependency - require an unknown capability
caps = new ScrimageCapabilities();
try {
	caps.require("totally_not_a_real_capability");
	assert(false, "MissingDependency expected");
} catch (Scrimage.MissingDependency e) {
	assert(true, "MissingDependency thrown for unknown capability");
}

// UnsupportedImage - inspect a text file as an image
txtPath = expandPath("./test-output/not_an_image.txt");
fileWrite(txtPath, "this is not an image");
try {
	scrim.inspect(txtPath);
	assert(false, "UnsupportedImage expected");
} catch (Scrimage.UnsupportedImage e) {
	assert(true, "UnsupportedImage thrown for non-image file");
} catch (any e) {
	assert(left(e.type, 9) eq "Scrimage.", "UnsupportedImage or Scrimage.* expected, got: " & e.type);
}

// UnknownFilter (only meaningful if filters capability present)
if (scrim.capabilities().details.filters.present) {
	try {
		scrim.of(src).filter("notarealfilter_xyz");
		assert(false, "UnknownFilter expected");
	} catch (Scrimage.UnknownFilter e) {
		assert(true, "UnknownFilter thrown");
	}
}
</cfscript>
