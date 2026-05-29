component displayname="Scrimage" hint="CFML wrapper for the Scrimage 4.x Java image library (com.sksamuel.scrimage:scrimage-core:4.5.4)" {

	public any function init() hint="Instantiates Java refs, builds enum/position/filter lookup tables, probes capabilities" {
		variables._capabilities = new ScrimageCapabilities();

		variables.JImmutableImage = createObject("java", "com.sksamuel.scrimage.ImmutableImage");
		variables.JFile           = createObject("java", "java.io.File");
		variables.JImageIO        = createObject("java", "javax.imageio.ImageIO");
		variables.JPosition       = createObject("java", "com.sksamuel.scrimage.Position");
		variables.JScaleMethod    = createObject("java", "com.sksamuel.scrimage.ScaleMethod");
		variables.JImageSource    = createObject("java", "com.sksamuel.scrimage.nio.ImageSource");

		variables._positions = [
			"center":        variables.JPosition.Center,
			"top_left":      variables.JPosition.TopLeft,
			"top_center":    variables.JPosition.TopCenter,
			"top_right":     variables.JPosition.TopRight,
			"left_center":   variables.JPosition.CenterLeft,
			"right_center":  variables.JPosition.CenterRight,
			"bottom_left":   variables.JPosition.BottomLeft,
			"bottom_center": variables.JPosition.BottomCenter,
			"bottom_right":  variables.JPosition.BottomRight
		];

		// ScaleMethod is a Java enum with values: Lanczos3, FastScale, Bicubic, Bilinear, BSpline, Progressive
		variables._scaleMethods = [
			"default":              variables.JScaleMethod.valueOf("Lanczos3"),
			"quality":              variables.JScaleMethod.valueOf("Lanczos3"),
			"speed":                variables.JScaleMethod.valueOf("FastScale"),
			"fast_scale":           variables.JScaleMethod.valueOf("FastScale"),
			"bicubic":              variables.JScaleMethod.valueOf("Bicubic"),
			"bilinear":             variables.JScaleMethod.valueOf("Bilinear"),
			"progressive_bilinear": variables.JScaleMethod.valueOf("Progressive"),
			"bspline":              variables.JScaleMethod.valueOf("BSpline"),
			"lanczos3":             variables.JScaleMethod.valueOf("Lanczos3")
		];

		variables._formats = [
			"jpg":  "jpg",
			"jpeg": "jpg",
			"png":  "png",
			"gif":  "gif",
			"bmp":  "bmp"
		];
		if (variables._capabilities.has("formatsExtra")) {
			variables._formats["tiff"] = "tiff";
			variables._formats["pnm"]  = "pnm";
			variables._formats["pcx"]  = "pcx";
			variables._formats["tga"]  = "tga";
			variables._formats["sgi"]  = "sgi";
			variables._formats["iff"]  = "iff";
		}
		if (variables._capabilities.has("webp")) {
			variables._formats["webp"] = "webp";
		}

		// Collect javax.imageio.ImageReader instances available in the CF classloader.
		// scrimage's ImageIOReader uses an empty reader list by default when loaded via
		// JavaDynamicClassLoader; passing explicit readers from the CF bootstrap classloader
		// is the only reliable way to get JPEG/PNG/GIF decoding to work.
		variables._javaxReaders = _collectJavaxReaders();

		variables._filters = [:];
		if (variables._capabilities.has("filters")) {
			variables._filters = [
				"black_threshold": ["class": "com.sksamuel.scrimage.filter.BlackThresholdFilter", "args": [50.0],   "argTypes": ["double"]],
				"blur":            ["class": "com.sksamuel.scrimage.filter.BlurFilter",            "args": [],       "argTypes": []],
				"border":          ["class": "com.sksamuel.scrimage.filter.BorderFilter",          "args": [5],      "argTypes": ["int"]],
				"bump":            ["class": "com.sksamuel.scrimage.filter.BumpFilter",            "args": [],       "argTypes": []],
				"chrome":          ["class": "com.sksamuel.scrimage.filter.ChromeFilter",          "args": [],       "argTypes": []],
				"color_halftone":  ["class": "com.sksamuel.scrimage.filter.ColorHalftoneFilter",   "args": [],       "argTypes": []],
				"colorize":        ["class": "com.sksamuel.scrimage.filter.ColorizeFilter",        "args": [255, 0, 0], "argTypes": ["int", "int", "int"]],
				"contour":         ["class": "com.sksamuel.scrimage.filter.ContourFilter",         "args": [],       "argTypes": []],
				"crystallize":     ["class": "com.sksamuel.scrimage.filter.CrystallizeFilter",     "args": [],       "argTypes": []],
				"diffuse":         ["class": "com.sksamuel.scrimage.filter.DiffuseFilter",         "args": [],       "argTypes": []],
				"dither":          ["class": "com.sksamuel.scrimage.filter.DitherFilter",          "args": [],       "argTypes": []],
				"edge":            ["class": "com.sksamuel.scrimage.filter.EdgeFilter",            "args": [],       "argTypes": []],
				"emboss":          ["class": "com.sksamuel.scrimage.filter.EmbossFilter",          "args": [],       "argTypes": []],
				"gain_bias":       ["class": "com.sksamuel.scrimage.filter.GainBiasFilter",        "args": [],       "argTypes": []],
				"gaussian":        ["class": "com.sksamuel.scrimage.filter.GaussianBlurFilter",    "args": [3],      "argTypes": ["int"]],
				"glow":            ["class": "com.sksamuel.scrimage.filter.GlowFilter",            "args": [],       "argTypes": []],
				"gotham":          ["class": "com.sksamuel.scrimage.filter.GothamFilter",          "args": [],       "argTypes": []],
				"grayscale":       ["class": "com.sksamuel.scrimage.filter.GrayscaleFilter",       "args": [],       "argTypes": []],
				"hsb":             ["class": "com.sksamuel.scrimage.filter.HSBFilter",             "args": [],       "argTypes": []],
				"invert":          ["class": "com.sksamuel.scrimage.filter.InvertFilter",          "args": [],       "argTypes": []],
				"kaleidoscope":    ["class": "com.sksamuel.scrimage.filter.KaleidoscopeFilter",    "args": [],       "argTypes": []],
				"lens_blur":       ["class": "com.sksamuel.scrimage.filter.LensBlurFilter",        "args": [],       "argTypes": []],
				"lens_flare":      ["class": "com.sksamuel.scrimage.filter.LensFlareFilter",       "args": [],       "argTypes": []],
				"motion_blur":     ["class": "com.sksamuel.scrimage.filter.MotionBlurFilter",      "args": [5.0, 0.0], "argTypes": ["double", "double"]],
				"nashville":       ["class": "com.sksamuel.scrimage.filter.NashvilleFilter",       "args": [],       "argTypes": []],
				"noise":           ["class": "com.sksamuel.scrimage.filter.NoiseFilter",           "args": [25],     "argTypes": ["int"]],
				"oil":             ["class": "com.sksamuel.scrimage.filter.OilFilter",             "args": [4],      "argTypes": ["int"]],
				"pixelate":        ["class": "com.sksamuel.scrimage.filter.PixelateFilter",        "args": [10],     "argTypes": ["int"]],
				"posterize":       ["class": "com.sksamuel.scrimage.filter.PosterizeFilter",       "args": [4],      "argTypes": ["int"]],
				"prewitt":         ["class": "com.sksamuel.scrimage.filter.PrewittFilter",         "args": [],       "argTypes": []],
				"quantize":        ["class": "com.sksamuel.scrimage.filter.QuantizeFilter",        "args": [16],     "argTypes": ["int"]],
				"rgb":             ["class": "com.sksamuel.scrimage.filter.RGBFilter",             "args": [],       "argTypes": []],
					"roberts":         ["class": "com.sksamuel.scrimage.filter.RobertsFilter",         "args": [],       "argTypes": []],
				"rylanders":       ["class": "com.sksamuel.scrimage.filter.RylandersFilter",       "args": [],       "argTypes": []],
				"sepia":           ["class": "com.sksamuel.scrimage.filter.SepiaFilter",           "args": [],       "argTypes": []],
				"sharpen":         ["class": "com.sksamuel.scrimage.filter.SharpenFilter",         "args": [],       "argTypes": []],
				"sobel":           ["class": "com.sksamuel.scrimage.filter.SobelsFilter",          "args": [],       "argTypes": []],
				"solarize":        ["class": "com.sksamuel.scrimage.filter.SolarizeFilter",        "args": [],       "argTypes": []],
				"sparkle":         ["class": "com.sksamuel.scrimage.filter.SparkleFilter",         "args": [],       "argTypes": []],
				"summer":          ["class": "com.sksamuel.scrimage.filter.SummerFilter",          "args": [],       "argTypes": []],
				"swim":            ["class": "com.sksamuel.scrimage.filter.SwimFilter",            "args": [],       "argTypes": []],
				"threshold":       ["class": "com.sksamuel.scrimage.filter.ThresholdFilter",       "args": [127],    "argTypes": ["int"]],
				"twirl":           ["class": "com.sksamuel.scrimage.filter.TwirlFilter",           "args": [1.0],    "argTypes": ["float"]],
				"vintage":         ["class": "com.sksamuel.scrimage.filter.VintageFilter",         "args": [],       "argTypes": []],
				"watermark_cover": ["class": "com.sksamuel.scrimage.filter.WatermarkCoverFilter",  "args": [""],     "argTypes": ["string"]],
				"watermark_stamp": ["class": "com.sksamuel.scrimage.filter.WatermarkStampFilter",  "args": [""],     "argTypes": ["string"]]
			];
		}

		variables._transforms = [
			"background_gradient": ["class": "com.sksamuel.scrimage.transform.BackgroundGradient", "args": []],
			"dominant_gradient":   ["class": "com.sksamuel.scrimage.transform.DominantGradient",   "args": []]
		];

		variables._composites = [
			"average":     ["class": "com.sksamuel.scrimage.composite.AverageComposite",    "argTypes": ["double"]],
			"blue":        ["class": "com.sksamuel.scrimage.composite.BlueComposite",       "argTypes": ["double"]],
			"color":       ["class": "com.sksamuel.scrimage.composite.ColorComposite",      "argTypes": ["double"]],
			"color_burn":  ["class": "com.sksamuel.scrimage.composite.ColorBurnComposite",  "argTypes": ["double"]],
			"color_dodge": ["class": "com.sksamuel.scrimage.composite.ColorDodgeComposite", "argTypes": ["double"]],
			"diff":        ["class": "com.sksamuel.scrimage.composite.DifferenceComposite", "argTypes": ["double"]],
			"glow":        ["class": "com.sksamuel.scrimage.composite.GlowComposite",       "argTypes": ["double"]],
			"green":       ["class": "com.sksamuel.scrimage.composite.GreenComposite",      "argTypes": ["double"]],
			"hard_light":  ["class": "com.sksamuel.scrimage.composite.HardLightComposite",  "argTypes": ["double"]],
			"heat":        ["class": "com.sksamuel.scrimage.composite.HeatComposite",       "argTypes": ["double"]],
			"hue":         ["class": "com.sksamuel.scrimage.composite.HueComposite",        "argTypes": ["double"]],
			"lighten":     ["class": "com.sksamuel.scrimage.composite.LightenComposite",    "argTypes": ["double"]],
			"luminosity":  ["class": "com.sksamuel.scrimage.composite.LuminosityComposite", "argTypes": ["double"]],
			"multiply":    ["class": "com.sksamuel.scrimage.composite.MultiplyComposite",   "argTypes": ["double"]],
			"negation":    ["class": "com.sksamuel.scrimage.composite.NegationComposite",   "argTypes": ["double"]],
			"overlay":     ["class": "com.sksamuel.scrimage.composite.OverlayComposite",    "argTypes": ["double"]],
			"red":         ["class": "com.sksamuel.scrimage.composite.RedComposite",        "argTypes": ["double"]],
			"reflect":     ["class": "com.sksamuel.scrimage.composite.ReflectComposite",    "argTypes": ["double"]],
			"saturation":  ["class": "com.sksamuel.scrimage.composite.SaturationComposite", "argTypes": ["double"]],
			"screen":      ["class": "com.sksamuel.scrimage.composite.ScreenComposite",     "argTypes": ["double"]],
			"subtract":    ["class": "com.sksamuel.scrimage.composite.SubtractComposite",   "argTypes": ["double"]]
		];

		variables._ops = [];
		return this;
	}

	private array function _collectJavaxReaders() {
		var seen = createObject("java","java.util.LinkedHashSet").init();
		var formats = ["JPEG","jpeg","jpg","PNG","png","GIF","gif","BMP","bmp"];
		for (var fmt in formats) {
			var it = variables.JImageIO.getImageReadersByFormatName(javacast("string", fmt));
			while (it.hasNext()) {
				seen.add(it.next());
			}
		}
		// Also gather any TIFF/WEBP readers if capabilities are present
		for (var mime in ["image/tiff","image/webp"]) {
			var it2 = variables.JImageIO.getImageReadersByMIMEType(javacast("string", mime));
			while (it2.hasNext()) {
				seen.add(it2.next());
			}
		}
		return createObject("java","java.util.ArrayList").init(seen);
	}

	public struct function capabilities() hint="Returns the full capability registry" {
		return variables._capabilities.info();
	}

	public any function of(required any source) hint="Set the source path, array of paths, or directory" {
		variables._ops = [];
		arrayAppend(variables._ops, ["op": "of", "args": [arguments.source]]);
		return this;
	}

	public any function size(required numeric width, required numeric height) hint="Resize preserving aspect ratio by default" {
		arrayAppend(variables._ops, ["op": "size", "args": [arguments.width, arguments.height]]);
		return this;
	}

	public any function forceSize(required numeric width, required numeric height) hint="Resize without preserving aspect ratio" {
		arrayAppend(variables._ops, ["op": "forceSize", "args": [arguments.width, arguments.height]]);
		return this;
	}

	public any function keepAspectRatio(required boolean value) hint="When false, size() behaves like forceSize" {
		arrayAppend(variables._ops, ["op": "keepAspectRatio", "args": [arguments.value]]);
		return this;
	}

	public any function width(required numeric value) hint="Set width; height calculated to preserve aspect" {
		arrayAppend(variables._ops, ["op": "width", "args": [arguments.value]]);
		return this;
	}

	public any function height(required numeric value) hint="Set height; width calculated to preserve aspect" {
		arrayAppend(variables._ops, ["op": "height", "args": [arguments.value]]);
		return this;
	}

	public any function scale(required numeric factor) hint="Uniform scale by factor" {
		arrayAppend(variables._ops, ["op": "scale", "args": [arguments.factor]]);
		return this;
	}

	public any function scaleMethod(required string name) hint="Sets the scaling algorithm" {
		_resolveScaleMethod(arguments.name);
		arrayAppend(variables._ops, ["op": "scaleMethod", "args": [arguments.name]]);
		return this;
	}

	public any function rotate(required numeric degrees) hint="Rotate clockwise. 90/180/270 use lossless ops; other angles call rotate() with Degrees wrapper" {
		arrayAppend(variables._ops, ["op": "rotate", "args": [arguments.degrees]]);
		return this;
	}

	public any function flipX() hint="Horizontal mirror" {
		arrayAppend(variables._ops, ["op": "flipX", "args": []]);
		return this;
	}

	public any function flipY() hint="Vertical mirror" {
		arrayAppend(variables._ops, ["op": "flipY", "args": []]);
		return this;
	}

	public any function outputFormat(required string format) hint="Override the output format (overrides destPath extension)" {
		var key = lcase(arguments.format);
		if (!structKeyExists(variables._formats, key)) {
			if (key eq "webp" && !variables._capabilities.has("webp")) variables._capabilities.require("webp");
			if (listFindNoCase("tiff,pnm,pcx,tga,sgi,iff", key) && !variables._capabilities.has("formatsExtra")) variables._capabilities.require("formatsExtra");
			_throw("UnknownFormat", "Unknown outputFormat '" & arguments.format & "'. Valid: " & arrayToList(structKeyArray(variables._formats)), "");
		}
		arrayAppend(variables._ops, ["op": "outputFormat", "args": [variables._formats[key]]]);
		return this;
	}

	public any function outputQuality(required numeric quality) hint="Output quality 0.0..1.0" {
		if (arguments.quality lt 0 || arguments.quality gt 1) {
			_throw("InvalidArgument", "outputQuality must be between 0.0 and 1.0, got " & arguments.quality, "");
		}
		arrayAppend(variables._ops, ["op": "outputQuality", "args": [arguments.quality]]);
		return this;
	}

	public any function outputFormatType(required string formatType) hint="Output format subtype string" {
		arrayAppend(variables._ops, ["op": "outputFormatType", "args": [arguments.formatType]]);
		return this;
	}

	public any function useOriginalFormat() hint="Force output to match source format" {
		arrayAppend(variables._ops, ["op": "useOriginalFormat", "args": []]);
		return this;
	}

	public any function allowOverwrite(required boolean value) hint="Permit overwriting an existing destination file" {
		arrayAppend(variables._ops, ["op": "allowOverwrite", "args": [arguments.value]]);
		return this;
	}

	public any function useExifOrientation(required boolean value) hint="Honor EXIF orientation tag when reading JPEGs" {
		arrayAppend(variables._ops, ["op": "useExifOrientation", "args": [arguments.value]]);
		return this;
	}

	public any function pad(required numeric size, string color = "##000000") hint="Add equal padding on all sides" {
		arrayAppend(variables._ops, ["op": "pad", "args": [arguments.size, arguments.color]]);
		return this;
	}

	public any function bound(required numeric width, required numeric height) hint="Scale down to fit within the bounding box, preserving aspect ratio" {
		arrayAppend(variables._ops, ["op": "bound", "args": [arguments.width, arguments.height]]);
		return this;
	}

	public any function cover(required numeric width, required numeric height, string positionName = "center") hint="Scale and crop to cover the exact dimensions" {
		_resolvePosition(arguments.positionName);
		arrayAppend(variables._ops, ["op": "cover", "args": [arguments.width, arguments.height, arguments.positionName]]);
		return this;
	}

	public any function fill(required numeric width, required numeric height, string color = "##000000") hint="Fit image into box, padding empty space with color" {
		arrayAppend(variables._ops, ["op": "fill", "args": [arguments.width, arguments.height, arguments.color]]);
		return this;
	}

	public any function zoom(required numeric factor) hint="Centered zoom by factor" {
		arrayAppend(variables._ops, ["op": "zoom", "args": [arguments.factor]]);
		return this;
	}

	public any function autocrop(numeric colorTolerance = 0) hint="Remove solid-color borders; tolerance 0 uses transparent, >0 uses black with that tolerance" {
		arrayAppend(variables._ops, ["op": "autocrop", "args": [arguments.colorTolerance]]);
		return this;
	}

	public any function trim(numeric pixels = 0) hint="Trim N pixels from all sides" {
		arrayAppend(variables._ops, ["op": "trim", "args": [arguments.pixels]]);
		return this;
	}

	public any function crop(required string positionName) hint="Crop at the named position; size() determines crop dimensions" {
		_resolvePosition(arguments.positionName);
		arrayAppend(variables._ops, ["op": "crop", "args": [arguments.positionName]]);
		return this;
	}

	public any function sourceRegion(required any arg1, required numeric arg2, required numeric arg3, numeric arg4) hint="Either (x,y,w,h) for rectangle, or (positionName,w,h) for positioned crop" {
		if (structKeyExists(arguments, "arg4")) {
			arrayAppend(variables._ops, ["op": "sourceRegion4", "args": [arguments.arg1, arguments.arg2, arguments.arg3, arguments.arg4]]);
		} else {
			_resolvePosition(arguments.arg1);
			arrayAppend(variables._ops, ["op": "sourceRegionPos", "args": [arguments.arg1, arguments.arg2, arguments.arg3]]);
		}
		return this;
	}

	public any function brightness(required numeric factor) hint="Multiply RGB values by factor; 1.0 = unchanged, >1 brighter, <1 darker" {
		arrayAppend(variables._ops, ["op": "brightness", "args": [arguments.factor]]);
		return this;
	}

	public any function contrast(required numeric factor) hint="Contrast factor; 1.0 = unchanged" {
		arrayAppend(variables._ops, ["op": "contrast", "args": [arguments.factor]]);
		return this;
	}

	public any function watermark(required string wmPath, required string positionName, required numeric opacity, numeric insets) hint="Apply watermark image at the named position with opacity 0..1 and optional pixel insets" {
		if (!fileExists(arguments.wmPath)) _throw("SourceNotFound", "Watermark file not found: " & arguments.wmPath, "");
		_resolvePosition(arguments.positionName);
		if (arguments.opacity lt 0 || arguments.opacity gt 1) _throw("InvalidArgument", "watermark opacity must be 0.0..1.0, got " & arguments.opacity, "");
		if (structKeyExists(arguments, "insets")) {
			arrayAppend(variables._ops, ["op": "watermark", "args": [arguments.wmPath, arguments.positionName, arguments.opacity, arguments.insets]]);
		} else {
			arrayAppend(variables._ops, ["op": "watermark", "args": [arguments.wmPath, arguments.positionName, arguments.opacity]]);
		}
		return this;
	}

	public any function overlay(required string overlayPath, required string positionName) hint="Overlay a second image at the named position (no opacity blending)" {
		if (!fileExists(arguments.overlayPath)) _throw("SourceNotFound", "Overlay file not found: " & arguments.overlayPath, "");
		_resolvePosition(arguments.positionName);
		arrayAppend(variables._ops, ["op": "overlay", "args": [arguments.overlayPath, arguments.positionName]]);
		return this;
	}

	public any function filter(required string name, array args = []) hint="Apply a named filter (requires scrimage-filters). Pass args array to override default constructor arguments." {
		variables._capabilities.require("filters");
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._filters, key)) {
			_throw("UnknownFilter", "Unknown filter '" & arguments.name & "'. Valid: " & arrayToList(structKeyArray(variables._filters)), "");
		}
		arrayAppend(variables._ops, ["op": "filter", "args": [key, arguments.args]]);
		return this;
	}

	public any function transform(required string name, struct args = {}) hint="Apply a named transform (background_gradient or dominant_gradient)" {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._transforms, key)) {
			_throw("UnknownTransform", "Unknown transform '" & arguments.name & "'. Valid: " & arrayToList(structKeyArray(variables._transforms)), "");
		}
		arrayAppend(variables._ops, ["op": "transform", "args": [key, arguments.args]]);
		return this;
	}

	public any function composite(required string name, required string otherImagePath, numeric alpha = 1.0) hint="Apply a blend-mode composite with another image. alpha 0.0..1.0." {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._composites, key)) {
			_throw("UnknownComposite", "Unknown composite '" & arguments.name & "'. Valid: " & arrayToList(structKeyArray(variables._composites)), "");
		}
		if (!fileExists(arguments.otherImagePath)) _throw("SourceNotFound", "Composite other image not found: " & arguments.otherImagePath, "");
		if (arguments.alpha lt 0 || arguments.alpha gt 1) _throw("InvalidArgument", "composite alpha must be 0.0..1.0, got " & arguments.alpha, "");
		arrayAppend(variables._ops, ["op": "composite", "args": [key, arguments.otherImagePath, arguments.alpha]]);
		return this;
	}

	public void function setWebpBinaryDir(required string path) hint="Override the directory Scrimage uses for cwebp/dwebp/gif2webp binaries" {
		variables._capabilities.require("webp");
		var sys = createObject("java", "java.lang.System");
		sys.setProperty(javacast("string", "com.sksamuel.scrimage.webp.binary.dir"), javacast("string", arguments.path));
	}

	public boolean function verifyWebpNative() hint="Runs a tiny ImmutableImage-to-WebP write to confirm the bundled native binaries can execute on this host. Returns true on success; throws Scrimage.WebpBinaryError on failure." {
		variables._capabilities.require("webp");
		var tick = getTickCount();
		var fDst = createObject("java", "java.io.File").init(
			createObject("java", "java.io.File").init(
				createObject("java", "java.lang.System").getProperty("java.io.tmpdir")
			),
			javacast("string", "cf-scrimage-verify-" & tick & ".webp")
		);
		var tmpDst = fDst.getAbsolutePath();
		try {
			// Build a tiny image directly from a BufferedImage - no file I/O read needed
			var bi  = createObject("java", "java.awt.image.BufferedImage").init(javacast("int", 4), javacast("int", 4), javacast("int", 1));
			var img = variables.JImmutableImage.fromAwt(bi);
			var WebpWriterCls = createObject("java", "com.sksamuel.scrimage.webp.WebpWriter");
			var writer = WebpWriterCls["DEFAULT"];
			img.output(writer, fDst);
			if (fileExists(tmpDst)) fileDelete(tmpDst);
			return javacast("boolean", true);
		} catch (any e) {
			_throw("WebpBinaryError", "WebP native binary execution failed: " & e.message, e.detail);
		}
	}

	public struct function gifToWebp(required string srcGif, required string destWebp, struct opts = {}) hint="Convert a GIF (static or animated) to WebP via the bundled gif2webp binary" {
		variables._capabilities.require("webp");
		if (!fileExists(arguments.srcGif)) _throw("SourceNotFound", "Source GIF not found: " & arguments.srcGif, "");
		_ensureParentDir(arguments.destWebp);
		var start = getTickCount();
		var handler = createObject("java", "com.sksamuel.scrimage.webp.Gif2WebpHandler").init();
		var srcPath  = createObject("java", "java.io.File").init(javacast("string", arguments.srcGif)).toPath();
		var dstPath  = createObject("java", "java.io.File").init(javacast("string", arguments.destWebp)).toPath();
		// q=-1 uses the binary default; m=0; lossy=false (lossless animated webp by default)
		var q = structKeyExists(arguments.opts, "quality") ? javacast("int", int(arguments.opts.quality * 100)) : javacast("int", -1);
		handler.convert(srcPath, dstPath, q, javacast("int", 0), javacast("boolean", false));
		var elapsed = getTickCount() - start;
		if (!fileExists(arguments.destWebp)) _throw("IOError", "gif2webp produced no output: " & arguments.destWebp, "");
		var fLen = createObject("java", "java.io.File").init(javacast("string", arguments.destWebp)).length();
		return [
			"ok":         javacast("boolean", true),
			"destPath":   arguments.destWebp,
			"sizeBytes":  javacast("long", fLen),
			"format":     "webp",
			"durationMs": javacast("long", elapsed)
		];
	}

	public struct function applyFilter(required string srcPath, required string destPath, required string filterName, array filterArgs = [], struct opts = {}) {
		of(arguments.srcPath).filter(arguments.filterName, arguments.filterArgs);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function applyTransform(required string srcPath, required string destPath, required string transformName, struct transformArgs = {}, struct opts = {}) {
		of(arguments.srcPath).transform(arguments.transformName, arguments.transformArgs);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function compositeImages(required string srcPath, required string destPath, required string otherImagePath, required string compositeName, numeric alpha = 1.0, struct opts = {}) {
		of(arguments.srcPath).composite(arguments.compositeName, arguments.otherImagePath, arguments.alpha);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function watermarkImage(required string srcPath, required string destPath, required string wmPath, required string positionName, required numeric opacity, numeric insets, struct opts = {}) {
		of(arguments.srcPath);
		if (structKeyExists(arguments, "insets")) {
			watermark(arguments.wmPath, arguments.positionName, arguments.opacity, arguments.insets);
		} else {
			watermark(arguments.wmPath, arguments.positionName, arguments.opacity);
		}
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function toFile(required string destPath) hint="Builds and writes a single image; returns result struct" {
		var start = getTickCount();
		var img = _loadSource();
		img = _applyOps(img);
		var fmt = _formatFor(arguments.destPath);
		_ensureParentDir(arguments.destPath);
		_writeImage(img, arguments.destPath, fmt);
		var elapsed = getTickCount() - start;
		if (!fileExists(arguments.destPath)) _throw("IOError", "Output file was not written: " & arguments.destPath, "");
		var fLen = createObject("java", "java.io.File").init(javacast("string", arguments.destPath)).length();
		return [
			"ok":               javacast("boolean", true),
			"destPath":         arguments.destPath,
			"width":            javacast("int", img.width),
			"height":           javacast("int", img.height),
			"sizeBytes":        javacast("long", fLen),
			"format":           fmt,
			"durationMs":       javacast("long", elapsed),
			"capabilitiesUsed": _opsCapabilities()
		];
	}

	public array function toFiles(required string destDir, string prefix = "thumb-") hint="Batch terminal: apply the current op chain to every file in a directory or array and write results" {
		if (!directoryExists(arguments.destDir)) createObject("java","java.io.File").init(javacast("string", arguments.destDir)).mkdirs();
		if (!arrayLen(variables._ops) || variables._ops[1].op neq "of") {
			_throw("InvalidArgument", "Builder requires of() to be called before toFiles", "");
		}
		var src = variables._ops[1].args[1];
		var sources = [];
		if (isArray(src)) {
			sources = src;
		} else if (directoryExists(src)) {
			sources = directoryList(src, false, "path");
		} else {
			sources = [src];
		}
		var results = [];
		var savedOps = duplicate(variables._ops);
		for (var s in sources) {
			variables._ops = duplicate(savedOps);
			variables._ops[1].args[1] = s;
			var leaf = getFileFromPath(s);
			var ext = listLast(leaf, ".");
			var base = listDeleteAt(leaf, listLen(leaf, "."), ".");
			var dest = arguments.destDir & arguments.prefix & base & "." & ext;
			arrayAppend(results, toFile(dest));
		}
		variables._ops = savedOps;
		return results;
	}

	public any function toBytes(string format = "jpg") hint="Build and return image bytes for the requested format" {
		var img = _loadSource();
		img = _applyOps(img);
		var writer = _writerFor(arguments.format);
		var baos = createObject("java","java.io.ByteArrayOutputStream").init();
		try {
			img.forWriter(writer).write(baos);
		} catch (any e) {
			// forWriter/write not available in this Scrimage build; fall back to temp file
			var tmpDir = createObject("java","java.lang.System").getProperty("java.io.tmpdir");
			var tmpFile = tmpDir & "/cf-scrimage-tobytes-" & getTickCount() & "." & arguments.format;
			try {
				img.output(writer, variables.JFile.init(javacast("string", tmpFile)));
				var fis = createObject("java","java.io.FileInputStream").init(tmpFile);
				try {
					var fLen = createObject("java","java.io.File").init(javacast("string", tmpFile)).length();
					var buf = createObject("java","java.lang.reflect.Array").newInstance(createObject("java","java.lang.Byte").TYPE, javacast("int", fLen));
					fis.read(buf);
					if (fileExists(tmpFile)) fileDelete(tmpFile);
					return buf;
				} finally {
					fis.close();
				}
			} catch (any e2) {
				if (fileExists(tmpFile)) fileDelete(tmpFile);
				_throw("IOError", "toBytes failed: " & e2.message, e2.detail ?: "");
			}
		}
		return baos.toByteArray();
	}

	public any function asBufferedImage() hint="Terminal: return a java.awt.image.BufferedImage" {
		var img = _loadSource();
		img = _applyOps(img);
		return img.awt();
	}

	public any function asImage() hint="Terminal: return a ScrimageImage handle wrapping the result" {
		var img = _loadSource();
		img = _applyOps(img);
		return new ScrimageImage(img, variables._capabilities, _sharedHelpers());
	}

	public any function load(required string srcPath) hint="Load an image and return an immutable ScrimageImage handle" {
		if (!fileExists(arguments.srcPath)) _throw("SourceNotFound", "Source file not found: " & arguments.srcPath, "");
		var imm = variables.JImmutableImage.loader()
			.withJavaxImageReaders(_collectJavaxReaders())
			.fromFile(variables.JFile.init(javacast("string", arguments.srcPath)));
		return new ScrimageImage(imm, variables._capabilities, _sharedHelpers());
	}

	private struct function _sharedHelpers() hint="Returns a struct of shared lookup tables and factory closures for ScrimageImage" {
		return [
			"positions":    variables._positions,
			"scaleMethods": variables._scaleMethods,
			"filters":      variables._filters,
			"formats":      variables._formats,
			"transforms":   variables._transforms,
			"composites":   variables._composites,
			"writerFor":    function(fmt) { return _writerFor(fmt); }
		];
	}

	public struct function resize(required string srcPath, required string destPath, required numeric width, required numeric height, struct opts = {}) {
		of(arguments.srcPath).size(arguments.width, arguments.height);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function scaleImage(required string srcPath, required string destPath, required numeric factor, struct opts = {}) {
		of(arguments.srcPath).scale(arguments.factor);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function rotateImage(required string srcPath, required string destPath, required numeric degrees, struct opts = {}) {
		of(arguments.srcPath).rotate(arguments.degrees);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function cropImage(required string srcPath, required string destPath, required numeric width, required numeric height, string positionName = "center", struct opts = {}) {
		of(arguments.srcPath).crop(arguments.positionName).size(arguments.width, arguments.height);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function convertFormat(required string srcPath, required string destPath, required string formatName, struct opts = {}) {
		of(arguments.srcPath).outputFormat(arguments.formatName);
		_applyOpts(arguments.opts);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, arguments.opts);
		return r;
	}

	public struct function createThumbnail(required string srcPath, required string destPath, required numeric width, required numeric height, struct opts = {}) {
		var eff = duplicate(arguments.opts);
		if (!structKeyExists(eff, "quality"))            eff.quality = 0.85;
		if (!structKeyExists(eff, "scaleMethod"))        eff.scaleMethod = "lanczos3";
		if (!structKeyExists(eff, "useExifOrientation")) eff.useExifOrientation = true;
		if (!structKeyExists(eff, "outputFormat"))       eff.outputFormat = "jpg";
		of(arguments.srcPath).size(arguments.width, arguments.height);
		_applyOpts(eff);
		var r = toFile(arguments.destPath);
		_maybePassthroughExif(arguments.srcPath, arguments.destPath, eff);
		return r;
	}

	public struct function batchResize(required string srcDir, required string destDir, required numeric width, required numeric height, struct opts = {}) {
		if (!directoryExists(arguments.srcDir)) _throw("SourceNotFound", "Source directory not found: " & arguments.srcDir, "");
		if (!directoryExists(arguments.destDir)) createObject("java","java.io.File").init(javacast("string", arguments.destDir)).mkdirs();
		var files = directoryList(arguments.srcDir, false, "path");
		var results = [];
		var totalBytes = 0;
		var totalMs = 0;
		for (var f in files) {
			var leaf = getFileFromPath(f);
			var dest = arguments.destDir & leaf;
			try {
				var r = resize(f, dest, arguments.width, arguments.height, arguments.opts);
				arrayAppend(results, r);
				totalBytes += r.sizeBytes;
				totalMs += r.durationMs;
			} catch (any e) {
				arrayAppend(results, ["ok": javacast("boolean", false), "srcPath": f, "error": e.message]);
			}
		}
		return [
			"results":    results,
			"count":      javacast("int", arrayLen(results)),
			"totalBytes": javacast("long", totalBytes),
			"totalMs":    javacast("long", totalMs)
		];
	}

	public struct function inspect(required string srcPath) hint="Image info: width, height, format, sizeBytes, hasAlpha, exifOrientation. Adds full EXIF/IPTC/XMP when metadata-extractor is present." {
		if (!fileExists(arguments.srcPath)) _throw("SourceNotFound", "Source file not found: " & arguments.srcPath, "");
		var img = variables.JImageIO.read(variables.JFile.init(javacast("string", arguments.srcPath)));
		if (isNull(img)) _throw("UnsupportedImage", "Could not read image: " & arguments.srcPath, "");
		var hasAlpha = img.getColorModel().hasAlpha();
		var fmt = "unknown";
		var stream = variables.JImageIO.createImageInputStream(variables.JFile.init(javacast("string", arguments.srcPath)));
		try {
			var readers = variables.JImageIO.getImageReaders(stream);
			if (readers.hasNext()) fmt = lcase(readers.next().getFormatName());
		} finally {
			stream.close();
		}
		var fLen = createObject("java", "java.io.File").init(javacast("string", arguments.srcPath)).length();
		var result = [
			"width":           javacast("int", img.getWidth()),
			"height":          javacast("int", img.getHeight()),
			"format":          fmt,
			"sizeBytes":       javacast("long", fLen),
			"hasAlpha":        javacast("boolean", hasAlpha),
			"exifOrientation": javacast("int", _readExifOrientation(arguments.srcPath))
		];

		if (variables._capabilities.has("metadataExtractor")) {
			try {
				var mdReader = createObject("java", "com.drew.imaging.ImageMetadataReader");
				var meta = mdReader.readMetadata(variables.JFile.init(javacast("string", arguments.srcPath)));
				var dirs = meta.getDirectories();
				var dIter = dirs.iterator();
				var metaStruct = [:];
				while (dIter.hasNext()) {
					var d = dIter.next();
					var dirName = d.getName();
					var tagsList = [];
					var tIter = d.getTags().iterator();
					while (tIter.hasNext()) {
						var t = tIter.next();
						arrayAppend(tagsList, ["name": t.getTagName(), "value": t.getDescription()]);
					}
					metaStruct[dirName] = tagsList;
				}
				result["metadata"] = metaStruct;
			} catch (any e) {
				// metadata extraction failed for this file; leave 'metadata' absent
			}
		}

		return result;
	}

	private any function _loadSource() {
		if (!arrayLen(variables._ops) || variables._ops[1].op neq "of") {
			_throw("InvalidArgument", "Builder requires of() to be called before any terminal", "");
		}
		var src = variables._ops[1].args[1];
		if (isArray(src) || directoryExists(src)) {
			_throw("InvalidArgument", "toFile() requires a single source path; use toFiles() for arrays/directories", "");
		}
		if (!fileExists(src)) _throw("SourceNotFound", "Source file not found: " & src, "");
		// scrimage's ImageIOReader default constructor uses an empty javax.imageio.ImageReader
		// list because it is loaded in JavaDynamicClassLoader while the actual JPEG/PNG
		// readers live in CF's bootstrap classloader.  Passing the collected readers via
		// withJavaxImageReaders() makes them available to scrimage's load pipeline.
		// Readers are stateful and get disposed after use, so collect a fresh set each call.
		var freshReaders = _collectJavaxReaders();
		return variables.JImmutableImage.loader()
			.withJavaxImageReaders(freshReaders)
			.fromFile(variables.JFile.init(javacast("string", src)));
	}

	private any function _applyOps(required any img) {
		var current = arguments.img;
		for (var i = 2; i lte arrayLen(variables._ops); i++) {
			var step = variables._ops[i];
			// No transform ops yet; future tasks add cases. Metadata-only ops are pulled out at write time.
			switch (step.op) {
				case "outputFormat":
				case "outputQuality":
				case "outputFormatType":
				case "allowOverwrite":
				case "useOriginalFormat":
				case "useExifOrientation":
				case "keepAspectRatio":
				case "scaleMethod":
					break;
				case "size":
					if (structKeyExists(step, "_consumedByCrop")) break;
					var keep = _opMetadata("keepAspectRatio", true);
					var sm = _resolveScaleMethod(_opMetadata("scaleMethod", "default"));
					if (keep) {
						current = current.bound(javacast("int", step.args[1]), javacast("int", step.args[2]));
					} else {
						current = current.scaleTo(javacast("int", step.args[1]), javacast("int", step.args[2]), sm);
					}
					break;
				case "forceSize":
					if (structKeyExists(step, "_consumedByCrop")) break;
					var smF = _resolveScaleMethod(_opMetadata("scaleMethod", "default"));
					current = current.scaleTo(javacast("int", step.args[1]), javacast("int", step.args[2]), smF);
					break;
				case "width":
					var smW = _resolveScaleMethod(_opMetadata("scaleMethod", "default"));
					var newH = int(current.height * step.args[1] / current.width);
					current = current.scaleTo(javacast("int", step.args[1]), javacast("int", newH), smW);
					break;
				case "height":
					var smH = _resolveScaleMethod(_opMetadata("scaleMethod", "default"));
					var newW = int(current.width * step.args[1] / current.height);
					current = current.scaleTo(javacast("int", newW), javacast("int", step.args[1]), smH);
					break;
				case "scale":
					var smS = _resolveScaleMethod(_opMetadata("scaleMethod", "default"));
					var nw = int(current.width * step.args[1]);
					var nh = int(current.height * step.args[1]);
					current = current.scaleTo(javacast("int", nw), javacast("int", nh), smS);
					break;
				case "rotate":
					var deg = step.args[1];
					var norm = ((deg % 360) + 360) % 360;
					if (norm eq 90) {
						current = current.rotateRight();
					} else if (norm eq 180) {
						current = current.rotateLeft().rotateLeft();
					} else if (norm eq 270) {
						current = current.rotateLeft();
					} else if (norm eq 0) {
						// noop
					} else {
						current = current.rotate(createObject("java", "com.sksamuel.scrimage.angles.Degrees").init(javacast("double", deg)));
					}
					break;
				case "flipX":
					current = current.flipX();
					break;
				case "flipY":
					current = current.flipY();
					break;
				case "crop":
					var cropPosName = step.args[1];
					var targetW = 0;
					var targetH = 0;
					for (var j = i + 1; j lte arrayLen(variables._ops); j++) {
						if (variables._ops[j].op eq "size" || variables._ops[j].op eq "forceSize") {
							targetW = variables._ops[j].args[1];
							targetH = variables._ops[j].args[2];
							variables._ops[j]["_consumedByCrop"] = true;
							break;
						}
					}
					if (!targetW || !targetH) _throw("InvalidArgument", "crop() must be followed by size() or forceSize()", "");
					current = current.cover(javacast("int", targetW), javacast("int", targetH), _resolvePosition(cropPosName));
					break;
				case "sourceRegion4":
					current = current.subimage(javacast("int", step.args[1]), javacast("int", step.args[2]), javacast("int", step.args[3]), javacast("int", step.args[4]));
					break;
				case "sourceRegionPos":
					var srW = step.args[2];
					var srH = step.args[3];
					var srPos = _resolvePosition(step.args[1]);
					current = current.cover(javacast("int", srW), javacast("int", srH), srPos);
					break;
				case "pad":
					current = current.pad(javacast("int", step.args[1]), _parseAwtColor(step.args[2]));
					break;
				case "bound":
					current = current.bound(javacast("int", step.args[1]), javacast("int", step.args[2]));
					break;
				case "cover":
					current = current.cover(javacast("int", step.args[1]), javacast("int", step.args[2]), _resolvePosition(step.args[3]));
					break;
				case "fill":
					current = current.fit(javacast("int", step.args[1]), javacast("int", step.args[2]), _parseAwtColor(step.args[3]));
					break;
				case "zoom":
					current = current.zoom(javacast("double", step.args[1]));
					break;
				case "autocrop":
					if (step.args[1] gt 0) {
						current = current.autocrop(_parseAwtColor("##000000"), javacast("int", step.args[1]));
					} else {
						current = current.autocrop();
					}
					break;
				case "trim":
					current = current.trim(javacast("int", step.args[1]));
					break;
				case "brightness":
					current = current.brightness(javacast("double", step.args[1]));
					break;
				case "contrast":
					current = current.contrast(javacast("double", step.args[1]));
					break;
				case "watermark":
					var wmAwtRaw = variables.JImageIO.read(variables.JFile.init(javacast("string", step.args[1])));
					var wmPos = _resolvePosition(step.args[2]);
					var wmAlpha = javacast("double", step.args[3]);
					var wmBlended = _applyAlphaToBufferedImage(wmAwtRaw, wmAlpha);
					var wmBlendedImm = variables.JImmutableImage.fromAwt(wmBlended);
					current = current.overlay(wmBlendedImm, wmPos);
					break;
				case "overlay":
					var ovAwtRaw = variables.JImageIO.read(variables.JFile.init(javacast("string", step.args[1])));
					var ovImm = variables.JImmutableImage.fromAwt(ovAwtRaw);
					current = current.overlay(ovImm, _resolvePosition(step.args[2]));
					break;
				case "filter":
					var fSpec = variables._filters[step.args[1]];
					var fUserArgs = (arrayLen(step.args) gte 2 && isArray(step.args[2]) && arrayLen(step.args[2]) gt 0) ? step.args[2] : fSpec.args;
					var fCtorArgs = [];
					for (var fai = 1; fai lte arrayLen(fSpec.args); fai++) {
						var fArgType = (structKeyExists(fSpec, "argTypes") && fai lte arrayLen(fSpec.argTypes)) ? fSpec.argTypes[fai] : "int";
						var fArgVal = (fai lte arrayLen(fUserArgs)) ? fUserArgs[fai] : fSpec.args[fai];
						arrayAppend(fCtorArgs, javacast(fArgType, fArgVal));
					}
					var fObj = "";
					if (arrayLen(fCtorArgs) eq 0) {
						fObj = createObject("java", fSpec.class).init();
					} else if (arrayLen(fCtorArgs) eq 1) {
						fObj = createObject("java", fSpec.class).init(fCtorArgs[1]);
					} else if (arrayLen(fCtorArgs) eq 2) {
						fObj = createObject("java", fSpec.class).init(fCtorArgs[1], fCtorArgs[2]);
					} else if (arrayLen(fCtorArgs) eq 3) {
						fObj = createObject("java", fSpec.class).init(fCtorArgs[1], fCtorArgs[2], fCtorArgs[3]);
					} else {
						fObj = createObject("java", fSpec.class).init(fCtorArgs[1], fCtorArgs[2], fCtorArgs[3], fCtorArgs[4]);
					}
					current = current.filter(fObj);
					break;
				case "transform":
					var tSpec = variables._transforms[step.args[1]];
					var tArgs = step.args[2];
					if (step.args[1] eq "background_gradient") {
						var tW = structKeyExists(tArgs, "width")  ? javacast("int", tArgs.width)  : javacast("int", current.width);
						var tH = structKeyExists(tArgs, "height") ? javacast("int", tArgs.height) : javacast("int", current.height);
						var tObj = createObject("java", tSpec.class).init(tW, tH);
					} else {
						var tObj = createObject("java", tSpec.class).init();
					}
					current = current.transform(tObj);
					break;
				case "composite":
					var cSpec = variables._composites[step.args[1]];
					var cOtherRaw = variables.JImageIO.read(variables.JFile.init(javacast("string", step.args[2])));
					var cOtherAwt = _normalizeBufferedImage(cOtherRaw);
					var cOtherImm = variables.JImmutableImage.fromAwt(cOtherAwt);
					var cAlpha = javacast("double", step.args[3]);
					var cObj = createObject("java", cSpec.class).init(cAlpha);
					// Ensure current image has int-based pixel storage (TYPE_INT_ARGB) before composite
					var cCurrentNorm = _normalizeBufferedImage(current.awt());
					current = variables.JImmutableImage.fromAwt(cCurrentNorm).composite(cObj, cOtherImm);
					break;
				default:
					_throw("InvalidArgument", "Unknown op: " & step.op, "");
			}
		}
		return current;
	}

	private string function _formatFor(required string destPath) {
		var override = _opMetadata("outputFormat", "");
		if (len(override)) return override;
		var useOrig = false;
		for (var i = 2; i lte arrayLen(variables._ops); i++) {
			if (variables._ops[i].op eq "useOriginalFormat") { useOrig = true; break; }
		}
		if (useOrig) {
			var srcPath = variables._ops[1].args[1];
			var srcExt = lcase(listLast(srcPath, "."));
			if (structKeyExists(variables._formats, srcExt)) return variables._formats[srcExt];
		}
		var ext = lcase(listLast(arguments.destPath, "."));
		if (!structKeyExists(variables._formats, ext)) {
			if (ext eq "webp" && !variables._capabilities.has("webp")) variables._capabilities.require("webp");
			if (listFindNoCase("tiff,pnm,pcx,tga,sgi,iff", ext) && !variables._capabilities.has("formatsExtra")) variables._capabilities.require("formatsExtra");
			_throw("UnknownFormat", "Unknown output format '" & ext & "'. Known: " & arrayToList(structKeyArray(variables._formats)), "");
		}
		return variables._formats[ext];
	}

	private void function _ensureParentDir(required string path) {
		var dir = getDirectoryFromPath(arguments.path);
		if (len(dir) && !directoryExists(dir)) createObject("java","java.io.File").init(javacast("string", dir)).mkdirs();
	}

	private void function _writeImage(required any img, required string destPath, required string format) {
		var allowOverwrite = _opMetadata("allowOverwrite", true);
		if (!allowOverwrite && fileExists(arguments.destPath)) {
			_throw("OverwriteBlocked", "Destination exists and allowOverwrite=false: " & arguments.destPath, "");
		}
		var writer = _writerFor(arguments.format);
		try {
			arguments.img.output(writer, variables.JFile.init(javacast("string", arguments.destPath)));
		} catch (any e) {
			_throw("IOError", "Image write failed: " & e.message, e.detail ?: "");
		}
	}

	private any function _writerFor(required string format) {
		switch (arguments.format) {
			case "jpg":
				var q = _opMetadata("outputQuality", 0.85);
				return createObject("java", "com.sksamuel.scrimage.nio.JpegWriter").init(javacast("int", int(q * 100)), javacast("boolean", true));
			case "png":
				return createObject("java", "com.sksamuel.scrimage.nio.PngWriter").NoCompression;
			case "gif":
				var GifWriterCls = createObject("java", "com.sksamuel.scrimage.nio.GifWriter");
				return GifWriterCls["Default"];
			case "bmp":
				variables._capabilities.require("formatsExtra");
				return createObject("java", "com.sksamuel.scrimage.nio.BmpWriter").init();
			case "webp":
				variables._capabilities.require("webp");
				var WebpWriterCls2 = createObject("java", "com.sksamuel.scrimage.webp.WebpWriter");
				var ww = WebpWriterCls2["DEFAULT"];
				var wq = _opMetadata("outputQuality", -1);
				if (wq neq -1) {
					ww = ww.withQ(javacast("int", int(wq * 100)));
				}
				return ww;
			default:
				variables._capabilities.require("formatsExtra");
				var ext = arguments.format;
				switch (ext) {
					case "tiff": return createObject("java", "com.sksamuel.scrimage.nio.TiffWriter").init();
					case "pnm":  return createObject("java", "com.sksamuel.scrimage.nio.PnmWriter").init();
					case "pcx":  return createObject("java", "com.sksamuel.scrimage.nio.PcxWriter").init();
					case "tga":  return createObject("java", "com.sksamuel.scrimage.nio.TgaWriter").init();
					case "sgi":  return createObject("java", "com.sksamuel.scrimage.nio.SgiWriter").init();
					case "iff":  return createObject("java", "com.sksamuel.scrimage.nio.IffWriter").init();
					default:     _throw("UnknownFormat", "No writer found for format: " & ext, "");
				}
		}
	}

	private any function _opMetadata(required string opName, required any defaultValue) {
		for (var i = arrayLen(variables._ops); i gte 2; i--) {
			if (variables._ops[i].op eq arguments.opName) return variables._ops[i].args[1];
		}
		return arguments.defaultValue;
	}

	private array function _opsCapabilities() {
		var seen = ["core"];
		for (var i = 2; i lte arrayLen(variables._ops); i++) {
			var op = variables._ops[i].op;
			if (op eq "filter" && !arrayFindNoCase(seen, "filters")) arrayAppend(seen, "filters");
			if (op eq "transform" && !arrayFindNoCase(seen, "transforms")) arrayAppend(seen, "transforms");
			if (op eq "composite" && !arrayFindNoCase(seen, "composites")) arrayAppend(seen, "composites");
		}
		return seen;
	}

	private any function _resolveScaleMethod(required string name) {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._scaleMethods, key)) {
			_throw("UnknownScalingMethod", "Unknown scaleMethod '" & arguments.name & "'. Valid: " & arrayToList(structKeyArray(variables._scaleMethods)), "");
		}
		return variables._scaleMethods[key];
	}

	private any function _resolvePosition(required string name) {
		var key = lcase(arguments.name);
		if (!structKeyExists(variables._positions, key)) {
			_throw("UnknownPosition", "Unknown position '" & arguments.name & "'. Valid: " & arrayToList(structKeyArray(variables._positions)), "");
		}
		return variables._positions[key];
	}

	private void function _applyOpts(required struct opts) {
		if (structKeyExists(arguments.opts, "scaleMethod"))        scaleMethod(arguments.opts.scaleMethod);
		if (structKeyExists(arguments.opts, "keepAspectRatio"))    keepAspectRatio(arguments.opts.keepAspectRatio);
		if (structKeyExists(arguments.opts, "useExifOrientation")) useExifOrientation(arguments.opts.useExifOrientation);
		if (structKeyExists(arguments.opts, "allowOverwrite"))     allowOverwrite(arguments.opts.allowOverwrite);
		if (structKeyExists(arguments.opts, "outputFormat"))       outputFormat(arguments.opts.outputFormat);
		if (structKeyExists(arguments.opts, "outputFormatType") && len(arguments.opts.outputFormatType)) outputFormatType(arguments.opts.outputFormatType);
		if (structKeyExists(arguments.opts, "quality"))            outputQuality(arguments.opts.quality);
	}

	/* ---------- EXIF passthrough helpers (ported from cf-Thumbnailator) ---------- */

	private boolean function _isJpegPath(required string path) hint="True if the path ends in .jpg or .jpeg (case-insensitive)" {
		var ext = lcase(listLast(arguments.path, "."));
		return ext eq "jpg" || ext eq "jpeg";
	}

	private void function _maybePassthroughExif(required string srcPath, required string destPath, required struct opts) hint="If opts.exifPassthrough is true and both files are JPEG, copies src EXIF to dest with Orientation reset to 1" {
		if (!structKeyExists(arguments.opts, "exifPassthrough") || !arguments.opts.exifPassthrough) return;
		if (!_isJpegPath(arguments.srcPath) || !_isJpegPath(arguments.destPath)) return;
		var exifSeg = _readExifAppSegment(arguments.srcPath);
		if (isNull(exifSeg)) return;
		var safeSeg = _resetExifOrientation(exifSeg);
		_spliceExifIntoJpeg(arguments.destPath, safeSeg);
	}

	private any function _readExifAppSegment(required string jpegPath) hint="Returns the raw APP1/Exif segment bytes (java byte[]) or null if absent" {
		if (!fileExists(arguments.jpegPath)) return javacast("null", "");
		var fis = createObject("java","java.io.FileInputStream").init(arguments.jpegPath);
		var fLen = createObject("java","java.io.File").init(javacast("string", arguments.jpegPath)).length();
		var bytes = createObject("java","java.lang.reflect.Array").newInstance(createObject("java","java.lang.Byte").TYPE, javacast("int", fLen));
		try {
			fis.read(bytes);
		} finally {
			fis.close();
		}
		if (fLen lt 4) return javacast("null", "");
		var arrCls = createObject("java","java.lang.reflect.Array");
		if (bitAnd(arrCls.getByte(bytes, javacast("int", 0)), 255) neq 255 || bitAnd(arrCls.getByte(bytes, javacast("int", 1)), 255) neq 216) return javacast("null", "");
		var pos = 2;
		while (pos lt fLen - 4) {
			var b0 = bitAnd(arrCls.getByte(bytes, javacast("int", pos)), 255);
			var b1 = bitAnd(arrCls.getByte(bytes, javacast("int", pos + 1)), 255);
			if (b0 neq 255) break;
			if (b1 eq 218 || b1 eq 217) break;
			var segLen = bitOr(bitShln(bitAnd(arrCls.getByte(bytes, javacast("int", pos + 2)), 255), 8), bitAnd(arrCls.getByte(bytes, javacast("int", pos + 3)), 255));
			if (b1 eq 225 && pos + 9 lt fLen
					&& bitAnd(arrCls.getByte(bytes, javacast("int", pos + 4)), 255) eq 69
					&& bitAnd(arrCls.getByte(bytes, javacast("int", pos + 5)), 255) eq 120
					&& bitAnd(arrCls.getByte(bytes, javacast("int", pos + 6)), 255) eq 105
					&& bitAnd(arrCls.getByte(bytes, javacast("int", pos + 7)), 255) eq 102) {
				var totalBytes = 2 + segLen;
				var segArr = arrCls.newInstance(createObject("java","java.lang.Byte").TYPE, javacast("int", totalBytes));
				for (var i = 0; i lt totalBytes; i++) {
					arrCls.setByte(segArr, javacast("int", i), arrCls.getByte(bytes, javacast("int", pos + i)));
				}
				return segArr;
			}
			pos += 2 + segLen;
		}
		return javacast("null", "");
	}

	private void function _spliceExifIntoJpeg(required string jpegPath, required any exifSegment) hint="Inserts the exifSegment bytes after the SOI marker of jpegPath, stripping any existing APP1/Exif segment first" {
		if (isNull(arguments.exifSegment)) return;
		if (!fileExists(arguments.jpegPath)) return;
		var fis = createObject("java","java.io.FileInputStream").init(arguments.jpegPath);
		var fLen = createObject("java","java.io.File").init(javacast("string", arguments.jpegPath)).length();
		var orig = createObject("java","java.lang.reflect.Array").newInstance(createObject("java","java.lang.Byte").TYPE, javacast("int", fLen));
		try {
			fis.read(orig);
		} finally {
			fis.close();
		}
		var arrCls = createObject("java","java.lang.reflect.Array");
		if (fLen lt 2) return;
		if (bitAnd(arrCls.getByte(orig, javacast("int", 0)), 255) neq 255 || bitAnd(arrCls.getByte(orig, javacast("int", 1)), 255) neq 216) return;
		/* Scan existing segments and find where to insert.  Strip any existing APP1/Exif first to avoid duplicates. */
		var stripStart = -1;
		var stripEnd = -1;
		var pos = 2;
		while (pos lt fLen - 4) {
			var b0 = bitAnd(arrCls.getByte(orig, javacast("int", pos)), 255);
			var b1 = bitAnd(arrCls.getByte(orig, javacast("int", pos + 1)), 255);
			if (b0 neq 255) break;
			if (b1 eq 218 || b1 eq 217) break;
			var segLen = bitOr(bitShln(bitAnd(arrCls.getByte(orig, javacast("int", pos + 2)), 255), 8), bitAnd(arrCls.getByte(orig, javacast("int", pos + 3)), 255));
			if (b1 eq 225 && pos + 9 lt fLen
					&& bitAnd(arrCls.getByte(orig, javacast("int", pos + 4)), 255) eq 69
					&& bitAnd(arrCls.getByte(orig, javacast("int", pos + 5)), 255) eq 120
					&& bitAnd(arrCls.getByte(orig, javacast("int", pos + 6)), 255) eq 105
					&& bitAnd(arrCls.getByte(orig, javacast("int", pos + 7)), 255) eq 102) {
				stripStart = pos;
				stripEnd = pos + 2 + segLen;
				break;
			}
			pos += 2 + segLen;
		}
		var segLen2 = arrCls.getLength(arguments.exifSegment);
		var stripLen = (stripStart gte 0) ? (stripEnd - stripStart) : 0;
		var newLen = fLen + segLen2 - stripLen;
		var out = arrCls.newInstance(createObject("java","java.lang.Byte").TYPE, javacast("int", newLen));
		/* SOI */
		arrCls.setByte(out, javacast("int", 0), arrCls.getByte(orig, javacast("int", 0)));
		arrCls.setByte(out, javacast("int", 1), arrCls.getByte(orig, javacast("int", 1)));
		var oi = 2;
		var i = 0;
		/* Insert EXIF segment */
		for (i = 0; i lt segLen2; i++) {
			arrCls.setByte(out, javacast("int", oi), arrCls.getByte(arguments.exifSegment, javacast("int", i)));
			oi++;
		}
		/* Copy bytes 2..stripStart (or to end if nothing to strip) */
		var copyEnd = (stripStart gte 0) ? stripStart : fLen;
		for (i = 2; i lt copyEnd; i++) {
			arrCls.setByte(out, javacast("int", oi), arrCls.getByte(orig, javacast("int", i)));
			oi++;
		}
		/* Copy bytes after stripped APP1, if any */
		if (stripStart gte 0) {
			for (i = stripEnd; i lt fLen; i++) {
				arrCls.setByte(out, javacast("int", oi), arrCls.getByte(orig, javacast("int", i)));
				oi++;
			}
		}
		var fos = createObject("java","java.io.FileOutputStream").init(arguments.jpegPath);
		try {
			fos.write(out);
		} finally {
			fos.close();
		}
	}

	private any function _resetExifOrientation(required any exifBytes) hint="Returns a copy of exifBytes with the EXIF Orientation tag (IFD0 0x0112) forced to 1" {
		var arrCls = createObject("java","java.lang.reflect.Array");
		var slen = arrCls.getLength(arguments.exifBytes);
		var out = arrCls.newInstance(createObject("java","java.lang.Byte").TYPE, javacast("int", slen));
		var i = 0;
		for (i = 0; i lt slen; i++) {
			arrCls.setByte(out, javacast("int", i), arrCls.getByte(arguments.exifBytes, javacast("int", i)));
		}
		if (slen lt 18) return out;
		var tiffStart = 10;
		var be = bitAnd(arrCls.getByte(out, javacast("int", tiffStart)), 255) eq 77;
		var ifd0Offset = _readUint32(out, tiffStart + 4, be);
		var ifd0Start = tiffStart + ifd0Offset;
		if (ifd0Start + 2 gt slen) return out;
		var entryCount = _readUint16(out, ifd0Start, be);
		var e = 0;
		for (e = 0; e lt entryCount; e++) {
			var entryStart = ifd0Start + 2 + (e * 12);
			if (entryStart + 12 gt slen) break;
			var tag = _readUint16(out, entryStart, be);
			if (tag eq 274) {
				if (be) {
					arrCls.setByte(out, javacast("int", entryStart + 8), javacast("byte", javacast("int", 0)));
					arrCls.setByte(out, javacast("int", entryStart + 9), javacast("byte", javacast("int", 1)));
				} else {
					arrCls.setByte(out, javacast("int", entryStart + 8), javacast("byte", javacast("int", 1)));
					arrCls.setByte(out, javacast("int", entryStart + 9), javacast("byte", javacast("int", 0)));
				}
				break;
			}
		}
		return out;
	}

	private numeric function _readExifOrientation(required string srcPath) hint="Returns the EXIF Orientation tag value (1..8) from a JPEG, or 0 if absent or unreadable" {
		if (!_isJpegPath(arguments.srcPath)) return 0;
		var exifBytes = _readExifAppSegment(arguments.srcPath);
		if (isNull(exifBytes)) return 0;
		var arrCls = createObject("java","java.lang.reflect.Array");
		var slen = arrCls.getLength(exifBytes);
		if (slen lt 18) return 0;
		var tiffStart = 10;
		var be = bitAnd(arrCls.getByte(exifBytes, javacast("int", tiffStart)), 255) eq 77;
		var ifd0Offset = _readUint32(exifBytes, tiffStart + 4, be);
		var ifd0Start = tiffStart + ifd0Offset;
		if (ifd0Start + 2 gt slen) return 0;
		var entryCount = _readUint16(exifBytes, ifd0Start, be);
		var e = 0;
		for (e = 0; e lt entryCount; e++) {
			var entryStart = ifd0Start + 2 + (e * 12);
			if (entryStart + 12 gt slen) break;
			var tag = _readUint16(exifBytes, entryStart, be);
			if (tag eq 274) {
				var value = _readUint16(exifBytes, entryStart + 8, be);
				if (value gte 1 && value lte 8) return value;
				return 0;
			}
		}
		return 0;
	}

	private numeric function _readUint16(required any bytes, required numeric pos, required boolean bigEndian) {
		var arrCls = createObject("java","java.lang.reflect.Array");
		var b0 = bitAnd(arrCls.getByte(arguments.bytes, javacast("int", arguments.pos)), 255);
		var b1 = bitAnd(arrCls.getByte(arguments.bytes, javacast("int", arguments.pos + 1)), 255);
		return arguments.bigEndian ? (b0 * 256 + b1) : (b1 * 256 + b0);
	}

	private numeric function _readUint32(required any bytes, required numeric pos, required boolean bigEndian) {
		var arrCls = createObject("java","java.lang.reflect.Array");
		var b0 = bitAnd(arrCls.getByte(arguments.bytes, javacast("int", arguments.pos)), 255);
		var b1 = bitAnd(arrCls.getByte(arguments.bytes, javacast("int", arguments.pos + 1)), 255);
		var b2 = bitAnd(arrCls.getByte(arguments.bytes, javacast("int", arguments.pos + 2)), 255);
		var b3 = bitAnd(arrCls.getByte(arguments.bytes, javacast("int", arguments.pos + 3)), 255);
		return arguments.bigEndian ? (b0 * 16777216 + b1 * 65536 + b2 * 256 + b3) : (b3 * 16777216 + b2 * 65536 + b1 * 256 + b0);
	}

	private any function _parseAwtColor(required string hex) hint="Parse a hex color string (rrggbb or aarrggbb) to java.awt.Color" {
		var h = arguments.hex;
		if (left(h, 1) eq "##") h = mid(h, 2, len(h) - 1);
		if (len(h) eq 6) h = "FF" & h;
		var unsignedVal = inputBaseN(h, 16);
		// Convert unsigned 32-bit int to signed (Java Color needs signed int)
		var signedVal = (unsignedVal gt 2147483647) ? (unsignedVal - 4294967296) : unsignedVal;
		return createObject("java", "java.awt.Color").init(javacast("int", signedVal), javacast("boolean", true));
	}

	private any function _normalizeBufferedImage(required any bi) hint="Convert a BufferedImage to TYPE_INT_ARGB (2) so Scrimage composites can accept it" {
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

	private any function _applyAlphaToBufferedImage(required any bi, required numeric alpha) hint="Returns a new BufferedImage with the given pixel data drawn at the specified alpha opacity" {
		var w = arguments.bi.getWidth();
		var h = arguments.bi.getHeight();
		var out = createObject("java","java.awt.image.BufferedImage").init(javacast("int", w), javacast("int", h), javacast("int", 2));
		var g = out.createGraphics();
		var alphaComp = createObject("java","java.awt.AlphaComposite").getInstance(javacast("int", 3), javacast("float", arguments.alpha));
		g.setComposite(alphaComp);
		g.drawImage(arguments.bi, javacast("int", 0), javacast("int", 0), javacast("null", ""));
		g.dispose();
		return out;
	}

	private void function _throw(required string type, required string message, required string detail) {
		throw(type = "Scrimage." & arguments.type, message = arguments.message, detail = arguments.detail);
	}

}
