component displayname="ScrimageImage" hint="Immutable handle around a com.sksamuel.scrimage.ImmutableImage. Operations return a new ScrimageImage; terminals return data." {

	public any function init(required any immutableImage, required any capabilities, required struct helpers) {
		variables._img          = arguments.immutableImage;
		variables._capabilities = arguments.capabilities;
		variables._helpers      = arguments.helpers;
		variables.JFile           = createObject("java", "java.io.File");
		variables.JImmutableImage = createObject("java", "com.sksamuel.scrimage.ImmutableImage");
		return this;
	}

	public numeric function width()  { return variables._img.width; }
	public numeric function height() { return variables._img.height; }
	public boolean function hasAlpha() { return variables._img.awt().getColorModel().hasAlpha(); }
	public any function bufferedImage() { return variables._img.awt(); }

	public any function resize(required numeric width, required numeric height, string scaleMethod = "default") {
		var sm = _resolveScaleMethod(arguments.scaleMethod);
		return new ScrimageImage(variables._img.scaleTo(javacast("int", arguments.width), javacast("int", arguments.height), sm), variables._capabilities, variables._helpers);
	}

	public any function bound(required numeric width, required numeric height) {
		return new ScrimageImage(variables._img.bound(javacast("int", arguments.width), javacast("int", arguments.height)), variables._capabilities, variables._helpers);
	}

	public any function scaleTo(required numeric width, required numeric height, string scaleMethod = "default") {
		return resize(arguments.width, arguments.height, arguments.scaleMethod);
	}

	public any function fit(required numeric width, required numeric height, string color = "##000000") {
		return new ScrimageImage(variables._img.fit(javacast("int", arguments.width), javacast("int", arguments.height), _parseAwtColor(arguments.color)), variables._capabilities, variables._helpers);
	}

	public any function cover(required numeric width, required numeric height, string positionName = "center") {
		return new ScrimageImage(variables._img.cover(javacast("int", arguments.width), javacast("int", arguments.height), _resolvePosition(arguments.positionName)), variables._capabilities, variables._helpers);
	}

	public any function crop(required numeric x, required numeric y, required numeric width, required numeric height) {
		return new ScrimageImage(variables._img.subimage(javacast("int", arguments.x), javacast("int", arguments.y), javacast("int", arguments.width), javacast("int", arguments.height)), variables._capabilities, variables._helpers);
	}

	public any function rotate(required numeric degrees) {
		var norm = ((arguments.degrees % 360) + 360) % 360;
		var next = variables._img;
		if (norm eq 90) next = next.rotateRight();
		else if (norm eq 180) next = next.rotateLeft().rotateLeft();
		else if (norm eq 270) next = next.rotateLeft();
		else if (norm neq 0) next = next.rotate(createObject("java","com.sksamuel.scrimage.angles.Degrees").init(javacast("double", arguments.degrees)));
		return new ScrimageImage(next, variables._capabilities, variables._helpers);
	}

	public any function flipX() { return new ScrimageImage(variables._img.flipX(), variables._capabilities, variables._helpers); }
	public any function flipY() { return new ScrimageImage(variables._img.flipY(), variables._capabilities, variables._helpers); }

	public any function pad(required numeric size, string color = "##000000") {
		return new ScrimageImage(variables._img.pad(javacast("int", arguments.size), _parseAwtColor(arguments.color)), variables._capabilities, variables._helpers);
	}

	public any function autocrop(numeric tolerance = 0) {
		var next = (arguments.tolerance gt 0) ? variables._img.autocrop(createObject("java","java.awt.Color").BLACK, javacast("int", arguments.tolerance)) : variables._img.autocrop();
		return new ScrimageImage(next, variables._capabilities, variables._helpers);
	}

	public any function trim(numeric pixels = 0) {
		return new ScrimageImage(variables._img.trim(javacast("int", arguments.pixels)), variables._capabilities, variables._helpers);
	}

	public any function zoom(required numeric factor) {
		return new ScrimageImage(variables._img.zoom(javacast("double", arguments.factor)), variables._capabilities, variables._helpers);
	}

	public any function brightness(required numeric factor) {
		return new ScrimageImage(variables._img.brightness(javacast("double", arguments.factor)), variables._capabilities, variables._helpers);
	}

	public any function contrast(required numeric factor) {
		return new ScrimageImage(variables._img.contrast(javacast("double", arguments.factor)), variables._capabilities, variables._helpers);
	}

	public any function overlay(required string overlayPath, string positionName = "center") {
		if (!fileExists(arguments.overlayPath)) _throw("SourceNotFound", "Overlay file not found: " & arguments.overlayPath, "");
		var bi = createObject("java","javax.imageio.ImageIO").read(variables.JFile.init(javacast("string", arguments.overlayPath)));
		if (isNull(bi)) _throw("UnsupportedImage", "Could not read overlay: " & arguments.overlayPath, "");
		var ov = variables.JImmutableImage.fromAwt(bi);
		return new ScrimageImage(variables._img.overlay(ov, _resolvePosition(arguments.positionName)), variables._capabilities, variables._helpers);
	}

	public any function filter(required string filterName, array args = []) {
		variables._capabilities.require("filters");
		var key = lcase(arguments.filterName);
		if (!structKeyExists(variables._helpers.filters, key)) {
			_throw("UnknownFilter", "Unknown filter '" & arguments.filterName & "'. Valid: " & arrayToList(structKeyArray(variables._helpers.filters)), "");
		}
		var spec = variables._helpers.filters[key];
		var userArgs = (arrayLen(arguments.args) gt 0) ? arguments.args : spec.args;
		var ctorArgs = [];
		for (var ai = 1; ai lte arrayLen(spec.args); ai++) {
			var argType = (structKeyExists(spec, "argTypes") && ai lte arrayLen(spec.argTypes)) ? spec.argTypes[ai] : "int";
			var argVal = (ai lte arrayLen(userArgs)) ? userArgs[ai] : spec.args[ai];
			arrayAppend(ctorArgs, javacast(argType, argVal));
		}
		var fObj = "";
		if (arrayLen(ctorArgs) eq 0) {
			fObj = createObject("java", spec.class).init();
		} else if (arrayLen(ctorArgs) eq 1) {
			fObj = createObject("java", spec.class).init(ctorArgs[1]);
		} else if (arrayLen(ctorArgs) eq 2) {
			fObj = createObject("java", spec.class).init(ctorArgs[1], ctorArgs[2]);
		} else if (arrayLen(ctorArgs) eq 3) {
			fObj = createObject("java", spec.class).init(ctorArgs[1], ctorArgs[2], ctorArgs[3]);
		} else {
			fObj = createObject("java", spec.class).init(ctorArgs[1], ctorArgs[2], ctorArgs[3], ctorArgs[4]);
		}
		return new ScrimageImage(variables._img.filter(fObj), variables._capabilities, variables._helpers);
	}

	public any function transform(required string name, struct args = {}) {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._helpers.transforms, key)) {
			_throw("UnknownTransform", "Unknown transform '" & arguments.name & "'. Valid: " & arrayToList(structKeyArray(variables._helpers.transforms)), "");
		}
		var tSpec = variables._helpers.transforms[key];
		var tObj = "";
		if (key eq "background_gradient") {
			var tW = structKeyExists(arguments.args, "width")  ? javacast("int", arguments.args.width)  : javacast("int", variables._img.width);
			var tH = structKeyExists(arguments.args, "height") ? javacast("int", arguments.args.height) : javacast("int", variables._img.height);
			tObj = createObject("java", tSpec.class).init(tW, tH);
		} else {
			tObj = createObject("java", tSpec.class).init();
		}
		return new ScrimageImage(variables._img.transform(tObj), variables._capabilities, variables._helpers);
	}

	public any function composite(required string name, required string otherImagePath, numeric alpha = 1.0) {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._helpers.composites, key)) {
			_throw("UnknownComposite", "Unknown composite '" & arguments.name & "'. Valid: " & arrayToList(structKeyArray(variables._helpers.composites)), "");
		}
		if (!fileExists(arguments.otherImagePath)) _throw("SourceNotFound", "Composite other image not found: " & arguments.otherImagePath, "");
		if (arguments.alpha lt 0 || arguments.alpha gt 1) _throw("InvalidArgument", "composite alpha must be 0.0..1.0, got " & arguments.alpha, "");
		var cSpec = variables._helpers.composites[key];
		var cOtherRaw = createObject("java","javax.imageio.ImageIO").read(variables.JFile.init(javacast("string", arguments.otherImagePath)));
		var cOtherAwt = _normalizeBufferedImage(cOtherRaw);
		var cOtherImm = variables.JImmutableImage.fromAwt(cOtherAwt);
		var cObj = createObject("java", cSpec.class).init(javacast("double", arguments.alpha));
		// Ensure current image has int-based pixel storage before composite
		var cSelfNorm = _normalizeBufferedImage(variables._img.awt());
		var cSelfImm = variables.JImmutableImage.fromAwt(cSelfNorm);
		return new ScrimageImage(cSelfImm.composite(cObj, cOtherImm), variables._capabilities, variables._helpers);
	}

	public struct function output(required string destPath, struct opts = {}) hint="Terminal: write to file, return result struct" {
		var start = getTickCount();
		var ext = lcase(listLast(arguments.destPath, "."));
		if (!structKeyExists(variables._helpers.formats, ext)) {
			_throw("UnknownFormat", "Unknown format '" & ext & "'.", "");
		}
		var fmt = variables._helpers.formats[ext];
		var writer = variables._helpers.writerFor(fmt);
		// Allow quality override via opts
		if (fmt eq "jpg" && structKeyExists(arguments.opts, "quality")) {
			writer = createObject("java","com.sksamuel.scrimage.nio.JpegWriter").init(javacast("int", int(arguments.opts.quality * 100)), javacast("boolean", true));
		}
		if (fmt eq "webp" && structKeyExists(arguments.opts, "quality")) {
			writer = writer.withQ(javacast("int", int(arguments.opts.quality * 100)));
		}
		var dir = getDirectoryFromPath(arguments.destPath);
		if (len(dir) && !directoryExists(dir)) createObject("java","java.io.File").init(javacast("string", dir)).mkdirs();
		try {
			variables._img.output(writer, variables.JFile.init(javacast("string", arguments.destPath)));
		} catch (any e) {
			_throw("IOError", "Image write failed: " & e.message, e.detail);
		}
		var elapsed = getTickCount() - start;
		if (!fileExists(arguments.destPath)) _throw("IOError", "Output file was not written: " & arguments.destPath, "");
		var fLen = createObject("java","java.io.File").init(javacast("string", arguments.destPath)).length();
		return [
			"ok":         javacast("boolean", true),
			"destPath":   arguments.destPath,
			"width":      javacast("int", variables._img.width),
			"height":     javacast("int", variables._img.height),
			"sizeBytes":  javacast("long", fLen),
			"format":     fmt,
			"durationMs": javacast("long", elapsed)
		];
	}

	private any function _resolveScaleMethod(required string name) {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._helpers.scaleMethods, key)) {
			_throw("UnknownScalingMethod", "Unknown scaleMethod '" & arguments.name & "'.", "");
		}
		return variables._helpers.scaleMethods[key];
	}

	private any function _resolvePosition(required string name) {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._helpers.positions, key)) {
			_throw("UnknownPosition", "Unknown position '" & arguments.name & "'.", "");
		}
		return variables._helpers.positions[key];
	}

	private any function _normalizeBufferedImage(required any bi) hint="Convert a BufferedImage to TYPE_INT_ARGB so Scrimage composites can accept it" {
		var TYPE_INT_ARGB = javacast("int", 2);
		if (arguments.bi.getType() eq 2 || arguments.bi.getType() eq 1) return arguments.bi;
		var w = arguments.bi.getWidth();
		var h = arguments.bi.getHeight();
		var out = createObject("java","java.awt.image.BufferedImage").init(javacast("int", w), javacast("int", h), TYPE_INT_ARGB);
		var g = out.createGraphics();
		g.drawImage(arguments.bi, javacast("int", 0), javacast("int", 0), javacast("null", ""));
		g.dispose();
		return out;
	}

	private any function _parseAwtColor(required string hex) {
		var h = arguments.hex;
		if (left(h, 1) eq "##") h = mid(h, 2, len(h) - 1);
		if (len(h) eq 6) h = "FF" & h;
		var intVal = inputBaseN(h, 16);
		if (intVal gt 2147483647) intVal = intVal - 4294967296;
		return createObject("java","java.awt.Color").init(javacast("int", intVal), javacast("boolean", true));
	}

	private void function _throw(required string type, required string message, required string detail) {
		throw(type = "Scrimage." & arguments.type, message = arguments.message, detail = arguments.detail);
	}
}
