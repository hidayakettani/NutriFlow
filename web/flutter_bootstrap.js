{{flutter_js}}
{{flutter_build_config}}

// Use the engine bundled with this build, even when the CDN is unavailable.
_flutter.loader.load({
  config: {canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href}
});
