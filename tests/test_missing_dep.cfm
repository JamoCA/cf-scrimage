<cfscript>
caps = new ScrimageCapabilities();

try {
	caps.require("never_exists_capability_12345");
	assert(false, "require() throws on unknown capability");
} catch (Scrimage.MissingDependency e) {
	assert(true, "require() throws MissingDependency");
	assert(findNoCase("never_exists_capability_12345", e.message) gt 0, "MissingDependency message names the capability");
}

assert(!caps.has("never_exists_capability_12345"), "has() returns false for unknown capability");

assert(isBoolean(caps.has("core")),                  "has('core') returns boolean");
assert(isBoolean(caps.has("filters")),               "has('filters') returns boolean");
assert(isBoolean(caps.has("webp")),                  "has('webp') returns boolean");
assert(isBoolean(caps.has("formatsExtra")),           "has('formatsExtra') returns boolean");
assert(isBoolean(caps.has("metadataExtractor")),      "has('metadataExtractor') returns boolean");
assert(isBoolean(caps.has("pngj")),                  "has('pngj') returns boolean");
assert(isBoolean(caps.has("commonsIo")),              "has('commonsIo') returns boolean");
assert(isBoolean(caps.has("twelveMonkeysCore")),      "has('twelveMonkeysCore') returns boolean");
assert(isBoolean(caps.has("twelveMonkeysJpeg")),      "has('twelveMonkeysJpeg') returns boolean");
assert(isBoolean(caps.has("commonsLang3")),           "has('commonsLang3') returns boolean");
assert(isBoolean(caps.has("slf4j")),                  "has('slf4j') returns boolean");
</cfscript>
