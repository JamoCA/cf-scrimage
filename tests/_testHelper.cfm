<cfscript>
if (!structKeyExists(request, "test")) {
	request.test = ["pass": 0, "fail": 0, "pending": 0, "lines": []];
}

function _testLine(required string status, required string label, string detail = "") {
	var color = arguments.status eq "PASS" ? "green" : (arguments.status eq "FAIL" ? "red" : "##888");
	arrayAppend(request.test.lines, "<div style=""color:" & color & ";font-family:monospace"">[" & arguments.status & "] " & encodeForHtml(arguments.label) & (len(arguments.detail) ? " (" & encodeForHtml(arguments.detail) & ")" : "") & "</div>");
}

function assert(required boolean condition, required string label, string detail = "") {
	if (arguments.condition) {
		request.test.pass++;
		_testLine("PASS", arguments.label);
	} else {
		request.test.fail++;
		_testLine("FAIL", arguments.label, arguments.detail);
	}
}

function assertEquals(required any expected, required any actual, required string label) {
	var ok = (arguments.expected eq arguments.actual);
	if (ok) {
		request.test.pass++;
		_testLine("PASS", arguments.label);
	} else {
		request.test.fail++;
		_testLine("FAIL", arguments.label, "expected=" & arguments.expected & " actual=" & arguments.actual);
	}
}

function skip(required string label, required string reason) {
	request.test.pending++;
	_testLine("PENDING", arguments.label, arguments.reason);
}

function requireCapability(required any scrim, required string name) {
	if (!arguments.scrim.capabilities().details[arguments.name].present) {
		skip("(capability) " & arguments.name, arguments.name & " jar not on classpath - skipping remaining assertions in this file");
		return false;
	}
	return true;
}
</cfscript>
