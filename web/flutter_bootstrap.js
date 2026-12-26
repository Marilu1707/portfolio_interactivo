{{flutter_js}}
{{flutter_build_config}}

// Los archivos de assets/ se piden con la versión en la ruta. Así, al publicar una
// versión nueva, el navegador no reutiliza íconos ni datos viejos de su caché.
_flutter.loader.load({
  config: { assetBase: "/v" + {{flutter_service_worker_version}} + "/" },
});
