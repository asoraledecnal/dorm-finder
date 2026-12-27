// tool/build_web.py replaces VERSION and FILES in the built copy.
const VERSION = "fbb9bbcbba11";
const FILES = ["./", "assets/AssetManifest.bin", "assets/AssetManifest.bin.json", "assets/FontManifest.json", "assets/NOTICES", "assets/assets/data/companies.tsv", "assets/assets/data/date.txt", "assets/assets/data/dorms.tsv", "assets/assets/data/places.tsv", "assets/assets/fonts/NotoSans-Bold.ttf", "assets/assets/fonts/NotoSans-Regular.ttf", "assets/assets/fonts/OFL.txt", "assets/assets/photos/baguio.jpg", "assets/assets/photos/cebu_city.jpg", "assets/assets/photos/davao_city.jpg", "assets/assets/photos/header.jpg", "assets/assets/photos/iloilo_city.jpg", "assets/assets/photos/los_banos.jpg", "assets/assets/photos/manila.jpg", "assets/assets/photos/quezon_city.jpg", "assets/fonts/MaterialIcons-Regular.otf", "assets/packages/flutter_map/lib/assets/flutter_map_logo.png", "assets/packages/flutter_map/lib/assets/fonts/icons/AttributionLayerInfoIcons.ttf", "assets/packages/material_ui/shaders/ink_sparkle.frag", "assets/shaders/ink_sparkle.frag", "assets/shaders/stretch_effect.frag", "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm", "drift_worker.js", "favicon.png", "flutter.js", "flutter_bootstrap.js", "icons/Icon-192.png", "icons/Icon-512.png", "icons/Icon-maskable-192.png", "icons/Icon-maskable-512.png", "main.dart.js", "manifest.json", "offline.js", "sqlite3.wasm"];

const PREFIX = "dorm-finder-" + self.registration.scope + "-";
const CACHE = PREFIX + VERSION;

self.addEventListener("install", (event) => {
  // If one file fails, the install fails and the old version stays.
  event.waitUntil(
    caches.open(CACHE).then((cache) =>
      cache.addAll(FILES.map((file) => new Request(file, { cache: "reload" })))
    )
  );
});

self.addEventListener("activate", (event) => {
  // A new version waits until all tabs of the old one are closed.
  event.waitUntil(
    caches.keys().then((names) =>
      Promise.all(
        names
          .filter((name) => name.startsWith(PREFIX) && name !== CACHE)
          .map((name) => caches.delete(name))
      )
    ).then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", (event) => {
  const url = new URL(event.request.url);
  if (event.request.method !== "GET" || url.origin !== self.location.origin) return;
  const key = event.request.mode === "navigate" ? "./" : event.request;
  event.respondWith(
    caches.open(CACHE)
      .then((cache) => cache.match(key, { ignoreSearch: true }))
      .then((saved) => saved || fetch(event.request))
  );
});
