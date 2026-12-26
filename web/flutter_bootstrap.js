{{flutter_js}}
{{flutter_build_config}}

// One renderer for all browsers, so sw.js knows which files to save.
_flutter.loader.load({ config: { canvasKitVariant: "full" } });
