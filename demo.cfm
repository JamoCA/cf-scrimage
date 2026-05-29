<cfscript>
scrim = new Scrimage();
caps = scrim.capabilities();
demoDir = expandPath("./demo-images/");
outDir  = expandPath("./demo-output/");
if (!directoryExists(outDir)) createObject("java","java.io.File").init(javacast("string", outDir)).mkdirs();

// Bootstrap demo images from the test fixtures if the demo-images dir is empty.
if (!fileExists(demoDir & "sample.jpg")) {
	testImg = expandPath("./tests/test-images/sample.jpg");
	if (fileExists(testImg)) fileCopy(testImg, demoDir & "sample.jpg");
}
wmSrc = demoDir & "watermark.png";
if (!fileExists(wmSrc)) {
	testWm = expandPath("./tests/test-images/watermark.png");
	if (fileExists(testWm)) fileCopy(testWm, wmSrc);
}

// Build the list of selectable source images (any readable image in demo-images).
imageList = [];
dirEntries = directoryList(demoDir, false, "name");
for (entry in dirEntries) {
	if (reFindNoCase("\.(jpe?g|png|gif|bmp|webp)$", entry)) arrayAppend(imageList, entry);
}
arraySort(imageList, "textnocase");

// Resolve the selected source. Only accept a filename that is actually in demo-images.
selected = "sample.jpg";
if (structKeyExists(url, "src") && arrayFindNoCase(imageList, url.src)) selected = url.src;
else if (arrayLen(imageList) && !arrayFindNoCase(imageList, selected)) selected = imageList[1];
src = demoDir & selected;

// Cache-buster so switching source images doesn't show stale browser-cached output.
cacheBust = getTickCount();

// Platform / engine label across Adobe CF, Lucee, and BoxLang.
function platformLabel() {
	if (structKeyExists(server, "boxlang")) return "BoxLang " & server.boxlang.version;
	if (structKeyExists(server, "lucee"))   return "Lucee " & server.lucee.version;
	if (structKeyExists(server, "coldfusion")) return server.coldfusion.productname & " " & server.coldfusion.productversion;
	return "Unknown CFML engine";
}

function fmtBytes(n) {
	if (n lt 1024) return n & " B";
	if (n lt 1048576) return numberFormat(n / 1024, "9.9") & " KB";
	return numberFormat(n / 1048576, "9.9") & " MB";
}

function relUrl(absPath) {
	var fn = getFileFromPath(absPath);
	if (findNoCase("demo-output", absPath)) return "demo-output/" & fn;
	return "demo-images/" & fn;
}

// Lightweight dimensions + size + format. inspect() uses java ImageIO (no WebP
// reader), so fall back to Scrimage's own WebP-aware loader, then to file size only.
function imgMeta(path) {
	var fi = getFileInfo(path);
	try {
		var i = scrim.inspect(path);
		return ["w": i.width, "h": i.height, "size": i.sizeBytes, "format": i.format];
	} catch (any e) {}
	try {
		var h = scrim.load(path);
		return ["w": h.width(), "h": h.height(), "size": fi.size, "format": listLast(path, ".")];
	} catch (any e2) {}
	return ["w": "?", "h": "?", "size": fi.size, "format": listLast(path, ".")];
}

function metaLabel(m) {
	return m.w & "x" & m.h & " - " & fmtBytes(m.size) & " - " & m.format;
}

// Inspect the selected source once; reused by the source panel and the inspect dump.
srcInfo = scrim.inspect(src);
</cfscript>
<!DOCTYPE html>
<html>
<head>
<title>cf-scrimage demo</title>
<style>
body { font-family: sans-serif; max-width: 1100px; margin: 2em auto; padding: 0 1em; }
h1, h2, h3 { font-family: monospace; }
h3 { margin-bottom: 0.2em; }
.env { color: ##555; font-family: monospace; font-size: 13px; margin: 0 0 1.5em; }
.op { margin: 2em 0; }
.syntax { background: ##f4f4f4; padding: 0.5em 0.8em; font-family: monospace; font-size: 13px; white-space: pre-wrap; margin: 0 0 0.8em; border-left: 3px solid ##88a; }
.images { display: flex; gap: 1em; align-items: flex-start; }
.images figure { margin: 0; text-align: center; font-family: monospace; font-size: 11px; }
.images img { display: block; max-width: 250px; border: 1px solid ##ccc; }
.images figcaption { margin-top: 4px; color: ##333; }
.arrow { align-self: center; font-family: monospace; font-size: 20px; color: ##888; }
.cap { display: inline-block; padding: 2px 8px; border-radius: 4px; font-family: monospace; font-size: 12px; margin: 2px; }
.cap-yes { background: ##cfc; color: ##060; }
.cap-no { background: ##fcc; color: ##600; }
.gallery { display: flex; flex-wrap: wrap; gap: 0.8em; margin: 1em 0 2em; }
.gallery-item { text-align: center; font-family: monospace; font-size: 11px; }
.gallery-item img { display: block; max-width: 200px; max-height: 150px; border: 1px solid ##ccc; }
.side-by-side { display: flex; gap: 1em; align-items: flex-start; margin: 1em 0 2em; }
.side-by-side .col { text-align: center; font-family: monospace; font-size: 12px; }
.side-by-side .col img { display: block; max-width: 130px; border: 1px solid ##ccc; }
.source-panel { display: flex; gap: 1em; align-items: center; background: ##fafafa; border: 1px solid ##eee; padding: 1em; margin: 1em 0 2em; }
.source-panel img { max-width: 180px; border: 1px solid ##ccc; }
.source-panel .meta { font-family: monospace; font-size: 13px; }
form.picker { font-family: monospace; margin: 0 0 1em; }
details { margin: 1em 0; }
summary { cursor: pointer; font-family: monospace; }
details pre { background: ##f4f4f4; padding: 1em; font-size: 12px; overflow: auto; }
</style>
</head>
<body>
<h1>cf-scrimage demo</h1>

<cfoutput>
<p class="env">
<strong>Platform:</strong> #encodeForHtml(platformLabel())#
&nbsp;|&nbsp; <strong>Java:</strong> #encodeForHtml(caps.javaVendor & " " & caps.javaVersion)#
&nbsp;|&nbsp; <strong>Generated:</strong> #dateTimeFormat(now(), "iso")#
</p>
</cfoutput>

<h2>Capabilities</h2>
<p>
<cfoutput>
<cfloop array="#caps.summary#" index="c">
<span class="cap cap-yes">#c#</span></cfloop>
<cfloop array="#caps.missing#" index="c">
<span class="cap cap-no">#c#</span></cfloop>
</cfoutput>
</p>

<h2>Source image</h2>
<form method="get" class="picker">
	<label>Select an image from demo-images:
	<select name="src" onchange="this.form.submit()">
		<cfoutput>
		<cfloop array="#imageList#" index="img">
		<option value="#encodeForHtmlAttribute(img)#"<cfif img eq selected> selected</cfif>>#encodeForHtml(img)#</option>
		</cfloop>
		</cfoutput>
	</select>
	</label>
	<noscript><button type="submit">Show</button></noscript>
</form>

<cfoutput>
<div class="source-panel">
	<img src="#relUrl(src)#?v=#cacheBust#" alt="selected source">
	<div class="meta">
		<strong>#encodeForHtml(selected)#</strong><br>
		dimensions: #srcInfo.width#x#srcInfo.height#<br>
		file size: #fmtBytes(srcInfo.sizeBytes)#<br>
		format: #srcInfo.format#
	</div>
</div>
</cfoutput>

<cfscript>
// Runs op, times it, and renders sub-header + syntax line + source/target panels.
// opFn is a closure that performs the scrim operation against `src` and writes `outPath`.
function showOp(label, code, outPath, opFn) {
	var t0 = getTickCount();
	opFn();
	var ms = getTickCount() - t0;

	var sMeta = imgMeta(src);
	var oMeta = imgMeta(outPath);

	writeOutput('<div class="op">');
	writeOutput('<h3>' & encodeForHtml(label) & '</h3>');
	writeOutput('<div class="syntax">' & encodeForHtml(code) & '</div>');
	writeOutput('<div class="images">');
	writeOutput('<figure><img src="' & relUrl(src) & '?v=' & cacheBust & '" alt="source">'
		& '<figcaption>source: ' & metaLabel(sMeta) & '</figcaption></figure>');
	writeOutput('<div class="arrow">-&gt;</div>');
	writeOutput('<figure><img src="' & relUrl(outPath) & '?v=' & cacheBust & '" alt="result">'
		& '<figcaption>result: ' & metaLabel(oMeta) & ' - ' & ms & 'ms</figcaption></figure>');
	writeOutput('</div>');
	writeOutput('</div>');
}

writeOutput('<h2>Core operations</h2>');

showOp("resize 200x150", "scrim.resize(src, dest, 200, 150)", outDir & "demo_resize.jpg",
	function() { scrim.resize(src, outDir & "demo_resize.jpg", 200, 150); });

showOp("cropImage 100x100 center", 'scrim.cropImage(src, dest, 100, 100, "center")', outDir & "demo_crop.jpg",
	function() { scrim.cropImage(src, outDir & "demo_crop.jpg", 100, 100, "center"); });

showOp("rotateImage 90 CW", "scrim.rotateImage(src, dest, 90)", outDir & "demo_rotate.jpg",
	function() { scrim.rotateImage(src, outDir & "demo_rotate.jpg", 90); });

showOp("convertFormat png", 'scrim.convertFormat(src, dest, "png")', outDir & "demo_convert.png",
	function() { scrim.convertFormat(src, outDir & "demo_convert.png", "png"); });

if (caps.details.webp.present) {
	showOp("WebP output", 'scrim.of(src).size(200, 150).toFile("out.webp")', outDir & "demo_webp.webp",
		function() { scrim.of(src).size(200, 150).toFile(outDir & "demo_webp.webp"); });
}

if (caps.details.filters.present) {
	showOp("filter sepia", 'scrim.applyFilter(src, dest, "sepia")', outDir & "demo_sepia.jpg",
		function() { scrim.applyFilter(src, outDir & "demo_sepia.jpg", "sepia"); });
}
</cfscript>

<h2>inspect</h2>
<p>Output of <code>scrim.inspect(src)</code> round-tripped through JSON into a CFML object.</p>
<cfscript>
rawJson = serializeJSON(srcInfo, true);
infoObj = deserializeJSON(rawJson);
writeDump(var = infoObj, label = "scrim.inspect('" & selected & "')", expand = true);
</cfscript>
<cfoutput>
<details>
	<summary>Show raw JSON</summary>
	<pre>#encodeForHtml(rawJson)#</pre>
</details>
</cfoutput>

<h2>Immutable handle</h2>
<cfscript>
img = scrim.load(src).bound(200, 200).flipX();
writeOutput('<div class="syntax">img = scrim.load(src).bound(200, 200).flipX(); // ' & img.width() & 'x' & img.height() & '</div>');
</cfscript>

<cfif caps.details.filters.present>

<h2>New filters (representative)</h2>
<cfscript>
showOp("filter motion_blur", 'scrim.applyFilter(src, dest, "motion_blur")', outDir & "demo_motion_blur.jpg",
	function() { scrim.applyFilter(src, outDir & "demo_motion_blur.jpg", "motion_blur"); });

showOp("filter sobel (edge detection)", 'scrim.applyFilter(src, dest, "sobel")', outDir & "demo_sobel.jpg",
	function() { scrim.applyFilter(src, outDir & "demo_sobel.jpg", "sobel"); });

showOp("filter twirl (swirl distortion)", 'scrim.applyFilter(src, dest, "twirl")', outDir & "demo_twirl.jpg",
	function() { scrim.applyFilter(src, outDir & "demo_twirl.jpg", "twirl"); });

showOp("filter threshold (binary)", 'scrim.applyFilter(src, dest, "threshold")', outDir & "demo_threshold.jpg",
	function() { scrim.applyFilter(src, outDir & "demo_threshold.jpg", "threshold"); });

showOp("filter colorize (red, defaults)", 'scrim.applyFilter(src, dest, "colorize")', outDir & "demo_colorize.jpg",
	function() { scrim.applyFilter(src, outDir & "demo_colorize.jpg", "colorize"); });
</cfscript>

<h2>Composites</h2>
<p>Composites blend two images together. The watermark.png is used as the overlay image.</p>
<cfscript>
showOp("composite multiply", 'scrim.compositeImages(src, dest, wmSrc, "multiply")', outDir & "demo_composite_multiply.jpg",
	function() { scrim.compositeImages(src, outDir & "demo_composite_multiply.jpg", wmSrc, "multiply"); });

showOp("composite screen", 'scrim.compositeImages(src, dest, wmSrc, "screen")', outDir & "demo_composite_screen.jpg",
	function() { scrim.compositeImages(src, outDir & "demo_composite_screen.jpg", wmSrc, "screen"); });

showOp("composite color_burn", 'scrim.compositeImages(src, dest, wmSrc, "color_burn")', outDir & "demo_composite_color_burn.jpg",
	function() { scrim.compositeImages(src, outDir & "demo_composite_color_burn.jpg", wmSrc, "color_burn"); });
</cfscript>

<h2>More filters gallery</h2>
<p>Each filter rendered at 200x150 max from the same source image.</p>
<div class="syntax">scrim.of(src).size(200, 150).filter(name).toFile(dest)</div>
<div class="gallery">
<cfscript>
galleryFilters = ["blur","edge","emboss","gotham","grayscale","invert","nashville","kaleidoscope","crystallize","posterize","quantize","dither"];
for (gf in galleryFilters) {
	gfOut = outDir & "demo_gallery_" & gf & ".jpg";
	gfT0 = getTickCount();
	scrim.of(src).size(200, 150).filter(gf).toFile(gfOut);
	gfMs = getTickCount() - gfT0;
	gfMeta = imgMeta(gfOut);
	writeOutput('<div class="gallery-item">');
	writeOutput('<img src="demo-output/demo_gallery_' & gf & '.jpg?v=' & cacheBust & '" alt="' & encodeForHTMLAttribute(gf) & '">');
	writeOutput('<span>' & encodeForHTML(gf) & '<br>' & gfMeta.w & 'x' & gfMeta.h & ' - ' & fmtBytes(gfMeta.size) & ' - ' & gfMs & 'ms</span>');
	writeOutput('</div>');
}
</cfscript>
</div>

</cfif>

<h2>Transforms</h2>
<cfscript>
showOp("transform background_gradient", 'scrim.applyTransform(src, dest, "background_gradient")', outDir & "demo_background_gradient.jpg",
	function() { scrim.applyTransform(src, outDir & "demo_background_gradient.jpg", "background_gradient"); });

showOp("transform dominant_gradient", 'scrim.applyTransform(src, dest, "dominant_gradient")', outDir & "demo_dominant_gradient.jpg",
	function() { scrim.applyTransform(src, outDir & "demo_dominant_gradient.jpg", "dominant_gradient"); });
</cfscript>

<h2>scaleMethod showcase</h2>
<p>Same source scaled to 100x100 using four different scale methods.</p>
<div class="syntax">scrim.of(src).size(100, 100).scaleMethod(name).toFile(dest)</div>
<div class="side-by-side">
<cfscript>
scaleMethods = ["fast_scale", "bilinear", "bicubic", "lanczos3"];
for (sm in scaleMethods) {
	smOut = outDir & "demo_scale_" & sm & ".jpg";
	smT0 = getTickCount();
	scrim.of(src).size(100, 100).scaleMethod(sm).toFile(smOut);
	smMs = getTickCount() - smT0;
	smMeta = imgMeta(smOut);
	writeOutput('<div class="col">');
	writeOutput('<img src="demo-output/demo_scale_' & sm & '.jpg?v=' & cacheBust & '" alt="' & encodeForHTMLAttribute(sm) & '">');
	writeOutput('<span>' & encodeForHTML(sm) & '<br>' & smMeta.w & 'x' & smMeta.h & ' - ' & fmtBytes(smMeta.size) & ' - ' & smMs & 'ms</span>');
	writeOutput('</div>');
}
</cfscript>
</div>

</body>
</html>
