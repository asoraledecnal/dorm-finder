// Saves the app files for offline use (sw.js) and tells the app when it is done.
(function () {
  const ready = new Promise(function (resolve) {
    if (!("serviceWorker" in navigator)) return;
    navigator.serviceWorker.register("sw.js").catch(function () {});
    navigator.serviceWorker.ready.then(resolve);
  });
  window.dormFinderWhenOffline = function (callback) {
    ready.then(function () { callback(); });
  };
  window.dormFinderKeepData = function () {
    if (navigator.storage && navigator.storage.persist) {
      navigator.storage.persist().catch(function () {});
    }
  };
})();
