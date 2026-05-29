component displayname="ScrimageCapabilities" hint="Probes Java classes once at boot to detect which Scrimage capabilities are available on the classpath" {

	public any function init() {
		variables._probes = [
			"core":              ["class": "com.sksamuel.scrimage.ImmutableImage",                                 "jarHint": "scrimage-core-4.5.4.jar"],
			"metadataExtractor": ["class": "com.drew.imaging.ImageMetadataReader",                                 "jarHint": "metadata-extractor-2.20.0.jar + xmpcore"],
			"pngj":              ["class": "ar.com.hjg.pngj.PngReader",                                            "jarHint": "pngj-2.1.0.jar"],
			"commonsIo":         ["class": "org.apache.commons.io.IOUtils",                                        "jarHint": "commons-io-2.22.0.jar"],
			"twelveMonkeysCore": ["class": "com.twelvemonkeys.imageio.AbstractMetadata",                           "jarHint": "imageio-core-3.13.1.jar (TwelveMonkeys)"],
			"twelveMonkeysJpeg": ["class": "com.twelvemonkeys.imageio.plugins.jpeg.JPEGImageReaderSpi",            "jarHint": "imageio-jpeg-3.13.1.jar (TwelveMonkeys)"],
			"filters":           ["class": "com.sksamuel.scrimage.filter.BlurFilter",                              "jarHint": "scrimage-filters-4.5.4.jar"],
			"commonsLang3":      ["class": "org.apache.commons.lang3.SystemUtils",                                 "jarHint": "commons-lang3-3.20.0.jar"],
			"slf4j":             ["class": "org.slf4j.LoggerFactory",                                              "jarHint": "slf4j-api-2.0.18.jar"],
			"webpClass":         ["class": "com.sksamuel.scrimage.webp.WebpWriter",                                "jarHint": "scrimage-webp-4.5.4.jar"],
			"formatsExtraSpi":   ["class": "com.twelvemonkeys.imageio.plugins.tiff.TIFFImageReaderSpi",            "jarHint": "imageio-tiff-3.13.1.jar (TwelveMonkeys)"],
			"formatsExtraGlue":  ["class": "com.twelvemonkeys.imageio.plugins.bmp.BMPImageReaderSpi",              "jarHint": "imageio-bmp-3.13.1.jar (TwelveMonkeys)"]
		];

		variables._details = [:];
		for (var name in variables._probes) {
			variables._details[name] = _probe(variables._probes[name].class, variables._probes[name].jarHint);
		}

		// Rollup: webp requires WebpWriter AND commonsLang3 AND slf4j
		variables._details["webp"] = [
			"present":      javacast("boolean",
								variables._details.webpClass.present
								&& variables._details.commonsLang3.present
								&& variables._details.slf4j.present),
			"classPresent": variables._details.webpClass.present,
			"probedClass":  variables._details.webpClass.probedClass,
			"jarHint":      "scrimage-webp-4.5.4.jar + commons-lang3-3.20.0.jar + slf4j-api-2.0.18.jar"
		];

		// Rollup: formatsExtra requires the SPI class AND at least the BMP glue class to confirm TM codecs are wired
		variables._details["formatsExtra"] = [
			"present":      javacast("boolean", variables._details.formatsExtraSpi.present && variables._details.formatsExtraGlue.present),
			"classPresent": variables._details.formatsExtraSpi.present,
			"probedClass":  variables._details.formatsExtraSpi.probedClass,
			"jarHint":      "scrimage-formats-extra-4.5.4.jar + 7 TwelveMonkeys codec jars (imageio-tiff/bmp/pcx/pnm/tga/iff/sgi-3.13.1.jar)"
		];

		if (!variables._details.core.present) {
			throw(type = "Scrimage.MissingDependency",
				message = "scrimage-core JAR not found on classpath. Probed for class " & variables._details.core.probedClass & ".",
				detail = "Add " & variables._details.core.jarHint & " to lib/ or point SCRIMAGE_JAR_DIR at the JAR directory.");
		}

		return this;
	}

	public boolean function has(required string name) {
		if (!structKeyExists(variables._details, arguments.name)) return false;
		return variables._details[arguments.name].present;
	}

	public void function require(required string name) {
		if (has(arguments.name)) return;
		var hint = structKeyExists(variables._details, arguments.name)
			? variables._details[arguments.name].jarHint
			: "(unknown capability '" & arguments.name & "')";
		throw(type = "Scrimage.MissingDependency",
			message = "Capability '" & arguments.name & "' is not available. Required JAR(s): " & hint,
			detail = "See docs/capabilities.md for download URLs and Maven coordinates.");
	}

	public struct function info() {
		var summary = [];
		var missing = [];
		var publicDetails = [:];
		for (var name in variables._details) {
			// Skip internal sub-probes from summary/missing rollups and from public details
			if (listFindNoCase("webpClass,formatsExtraSpi,formatsExtraGlue", name)) continue;
			if (variables._details[name].present) {
				arrayAppend(summary, name);
			} else {
				arrayAppend(missing, name);
			}
			publicDetails[name] = variables._details[name];
		}
		var sys = createObject("java", "java.lang.System");
		return [
			"summary":     summary,
			"missing":     missing,
			"details":     publicDetails,
			"javaVendor":  sys.getProperty("java.vendor"),
			"javaVersion": sys.getProperty("java.version")
		];
	}

	private struct function _probe(required string className, required string jarHint) {
		try {
			createObject("java", arguments.className);
			return ["present": javacast("boolean", true), "probedClass": arguments.className, "jarHint": arguments.jarHint];
		} catch (any e) {
			return ["present": javacast("boolean", false), "probedClass": arguments.className, "jarHint": arguments.jarHint, "error": e.message];
		}
	}
}
