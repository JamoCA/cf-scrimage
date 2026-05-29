# BoxLang 1 Deployment Notes

## Status: WORKING (167 PASS, 0 FAIL, 1 PENDING)

## Java Version Requirement

BoxLang 1.13.x requires Java 21 or higher. The server-boxlang.json was updated from
`openjdk17_jre` to `openjdk21_jre`.

## Classloader: JAR Loading via boxlang-home/lib

BoxLang does not use the servlet classloader approach that Lucee uses. JARs loaded via
`this.javaSettings.loadPaths` in BoxLang's compat mode are loaded differently from ACF.

### Solution

Place all Scrimage JARs in BoxLang's runtime lib directory:
`WEB-INF/boxlang/lib/`

This corresponds to the `${boxlang-home}/lib` path referenced in `boxlang.json` under
`javaLibraryPaths`. BoxLang scans this directory at startup and loads all JARs into the
BoxLang runtime classloader.

Set `this.javaSettings.loadPaths = []` when running on BoxLang (detected via
`structKeyExists(server, "boxlang")`). This avoids a potential split-classloader conflict
analogous to the Lucee issue.

### JARs Required in boxlang-home/lib

All JARs from the project lib/ directory, including the TwelveMonkeys transitive deps:

- `common-image-3.13.1.jar`
- `common-io-3.13.1.jar`
- `common-lang-3.13.1.jar`
- `imageio-metadata-3.13.1.jar`
- `commons-lang3-3.17.0.jar`
- `slf4j-api-2.0.17.jar`
- (plus all original scrimage and imageio JARs)

### server scope Difference

BoxLang's `server` scope does not have a `coldfusion` key. The `server.coldfusion.productName`
check that works on ACF and Lucee throws a key-not-found error on BoxLang. Use
`structKeyExists(server, "boxlang")` to detect BoxLang before accessing its scope keys.

### Smoke Test Warmup

Per cf-Thumbnailator README notes, BoxLang has a classloader quirk on first request.
When running tests via index.cfm (which includes all test files sequentially), this is
handled automatically since the first included file warms up the classloader. The
standalone smoke test (`/tests/test_smoke.cfm`) will show "Function [assert] not found"
because it doesn't include `_testHelper.cfm` - this is expected and is an artifact of
how the tests are structured, not a BoxLang bug.
