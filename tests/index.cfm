<cfscript>
include "_testHelper.cfm";
include "_fixtures.cfm";
_ensureFixtures();

testFiles = directoryList(getDirectoryFromPath(getCurrentTemplatePath()), false, "name", "test_*.cfm");
arraySort(testFiles, "textNoCase");

writeOutput("<html><body><h1>cf-scrimage tests</h1>");
for (f in testFiles) {
	writeOutput("<h2>" & encodeForHtml(f) & "</h2>");
	try {
		include "#f#";
	} catch (any e) {
		request.test.fail++;
		arrayAppend(request.test.lines, "<div style=""color:red;font-family:monospace"">[FAIL] " & encodeForHtml(f) & " threw: " & encodeForHtml(e.message) & "</div>");
	}
}

for (line in request.test.lines) writeOutput(line);
writeOutput("<hr><h2>Summary: " & request.test.pass & " PASS, " & request.test.fail & " FAIL, " & request.test.pending & " PENDING</h2>");
writeOutput("</body></html>");

if (request.test.fail gt 0) {
	cfheader(statuscode = "500");
}
</cfscript>
