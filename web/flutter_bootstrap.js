{{flutter_js}}
{{flutter_build_config}}

// Salli: Flutter's own service worker is not used — salli_sw.js (registered in index.html) keeps the app
// working offline on iPhone.
// The drawing engine is loaded from this site (not Google's CDN), so it is saved for offline use too.
_flutter.loader.load({ config: { canvasKitBaseUrl: 'canvaskit/' } });
