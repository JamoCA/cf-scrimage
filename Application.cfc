component {
	this.name = "cf-scrimage-demo";
	this.sessionManagement = false;

	variables.appDir = getDirectoryFromPath(getCurrentTemplatePath());

	this.mappings = {};

	variables.jarPath = getEnv("SCRIMAGE_JAR_PATH", "");
	variables.jarDir  = getEnv("SCRIMAGE_JAR_DIR", "");

	// On Lucee, JARs must be placed in WEB-INF/lib (servlet classloader) to avoid the
	// classloader split caused by javax.imageio SPI registration in ImmutableImage's
	// static initializer. On BoxLang, JARs are placed in boxlang-home/lib to load
	// via the BoxLang runtime classloader. Both engines must have an empty loadPaths
	// when JARs are pre-loaded via their respective server-level lib directories.
	// When an explicit env override (SCRIMAGE_JAR_PATH or SCRIMAGE_JAR_DIR) is provided,
	// loadPaths is always used regardless of engine.
	// Use structKeyExists() to safely check the server scope on all three engines.
	variables.isLucee = (structKeyExists(server, "lucee") || (structKeyExists(server, "coldfusion") && server.coldfusion.productName contains "Lucee"));
	variables.isBoxLang = structKeyExists(server, "boxlang");
	variables.skipLoadPaths = ((variables.isLucee || variables.isBoxLang) && !len(variables.jarPath) && !len(variables.jarDir));
	variables.paths = variables.skipLoadPaths
		? []
		: resolveJarPaths(variables.jarPath, variables.jarDir, variables.appDir & "lib/");

	this.javaSettings = [
		"loadPaths":               variables.paths,
		"reloadOnChange":          false,
		"loadColdFusionClassPath": true
	];

	private array function resolveJarPaths(required string jarPath, required string jarDir, required string bundledDir)
			hint="Resolve a list of JAR file paths from env override or bundled fallback. Returns explicit file paths so BoxLang's classloader (which does not scan directories) can find them." {
		var paths = [];
		if (len(arguments.jarPath) && fileExists(arguments.jarPath)) {
			arrayAppend(paths, arguments.jarPath);
			return paths;
		}
		var dir = (len(arguments.jarDir) && directoryExists(arguments.jarDir)) ? arguments.jarDir : arguments.bundledDir;
		if (!directoryExists(dir)) return paths;
		var jars = directoryList(dir, false, "path", "*.jar");
		for (var j in jars) arrayAppend(paths, j);
		return paths;
	}

	private string function getEnv(required string name, string defaultValue = "")
			hint="Reads system property then env var with fallback" {
		var sys = createObject("java", "java.lang.System");
		var val = sys.getProperty(javacast("string", arguments.name));
		if (!isnull(val) && len(val)) return val;
		val = sys.getenv(javacast("string", arguments.name));
		if (!isnull(val) && len(val)) return val;
		return arguments.defaultValue;
	}
}
