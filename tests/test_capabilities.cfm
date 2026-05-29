<cfscript>
scrim = new Scrimage();
caps = scrim.capabilities();
assert(arrayLen(caps.summary) gte 1, "summary contains at least 'core'");
assert(isStruct(caps.details.core), "details.core is a struct");
assert(caps.details.core.present, "details.core.present is true");
assert(len(caps.javaVersion) gt 0, "javaVersion non-empty");

assert(scrim.capabilities().details.core.present eq scrim.capabilities().details.core.present, "details stable across calls");

try {
	localCaps = new ScrimageCapabilities();
	localCaps.require("definitely_not_a_real_capability");
	assert(false, "require() threw on unknown capability");
} catch (Scrimage.MissingDependency e) {
	assert(true, "require() threw Scrimage.MissingDependency on unknown capability");
} catch (any e) {
	assert(false, "require() threw wrong exception type", e.type);
}
</cfscript>
