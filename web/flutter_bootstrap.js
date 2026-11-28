{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load({
  config: {
    // Keep the CanvasKit bundle inside the deployment. This avoids relying on
    // Google's CDN, which is blocked on some networks.
    canvasKitBaseUrl: "canvaskit/",
  },
});
