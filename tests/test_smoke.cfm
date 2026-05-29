<cfscript>
scrim = new Scrimage();
assert(isObject(scrim), "Scrimage instantiates");
assert(structKeyExists(scrim.capabilities(), "details"), "capabilities() returns a struct with details");
assertEquals("YES", yesNoFormat(scrim.capabilities().details.core.present), "core capability present");
</cfscript>
