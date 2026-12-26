// tool/build_web.py replaces VERSION and FILES in the built copy.
const VERSION = "dev";
const FILES = [];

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
