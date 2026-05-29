# Lucee 5 Deployment Notes

## Status: WORKING (167 PASS, 0 FAIL, 1 PENDING)

## Classloader Issue: javax.imageio SPI Registration

### Problem

When Scrimage JARs are loaded via `this.javaSettings.loadPaths` on Lucee 5, the
`ImmutableImage` static initializer fails with:

```
Provider com.twelvemonkeys.imageio.plugins.jpeg.JPEGImageReaderSpi could not be instantiated
```

This is a Java `ExceptionInInitializerError` that permanently poisons the `ImmutableImage`
class in the JVM cache. All subsequent uses throw `NoClassDefFoundError: Could not initialize
class com.sksamuel.scrimage.ImmutableImage`.

### Root Cause

Lucee loads `this.javaSettings.loadPaths` JARs via `ResourceClassLoader`
(lucee.commons.io.res.util.ResourceClassLoader), a child classloader. When `ImmutableImage`
is loaded from there and its static initializer runs `ImageIO.scanForPlugins()`, the
SPI registry in `javax.imageio` uses `java.util.ServiceLoader` which needs to instantiate
`JPEGImageReaderSpi`. That class's constructor calls into `com.twelvemonkeys.imageio.metadata.jpeg`
and other packages that were not on the classpath (missing transitive deps from
TwelveMonkeys "common" library), causing the instantiation to fail.

### Solution

1. Place all Scrimage JARs (including the full set of TwelveMonkeys transitive deps) in
   the Lucee server's `WEB-INF/lib/` directory. This loads them via `java.net.URLClassLoader`
   (servlet container level), which properly resolves SPI provider dependencies.

2. Set `this.javaSettings.loadPaths = []` when running on Lucee (detected via
   `structKeyExists(server, "lucee")`). This prevents a split-classloader conflict where
   the same classes appear in both `ResourceClassLoader` and `URLClassLoader`.

### JARs Required in WEB-INF/lib

In addition to the main JARs from lib/, Lucee requires these TwelveMonkeys transitive
deps that ACF provides from its own bundled classpath:

- `common-image-3.13.1.jar` (com.twelvemonkeys.image package)
- `common-io-3.13.1.jar` (com.twelvemonkeys.io, com.twelvemonkeys.xml packages)
- `common-lang-3.13.1.jar` (com.twelvemonkeys.lang package)
- `imageio-metadata-3.13.1.jar` (com.twelvemonkeys.imageio.metadata.jpeg/tiff packages)
- `commons-lang3-3.17.0.jar` (org.apache.commons.lang3 - required by scrimage-webp)
- `slf4j-api-2.0.17.jar` (required by scrimage-webp)

### Application.cfc Engine Detection

```cfscript
variables.isLucee = (structKeyExists(server, "lucee") ||
    (structKeyExists(server, "coldfusion") && server.coldfusion.productName contains "Lucee"));
variables.paths = (variables.isLucee && !len(variables.jarPath) && !len(variables.jarDir))
    ? []
    : resolveJarPaths(variables.jarPath, variables.jarDir, variables.appDir & "lib/");
```

### Note on loadColdFusionClassPath

The `loadColdFusionClassPath: true` setting in `this.javaSettings` does NOT fix the issue
by itself. It was kept in Application.cfc for forward-compatibility but the real fix is the
empty `loadPaths` combined with JARs in WEB-INF/lib.
