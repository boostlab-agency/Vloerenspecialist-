/* ==========================================================================
   Video's met data-inview-autoplay spelen vanzelf (zonder geluid) zodra ze
   in beeld komen en pauzeren als je verder scrolt. Browsers staan automatisch
   afspelen alleen zonder geluid toe; met de knoppen zet de bezoeker het geluid aan.
   Bij "minder beweging" (prefers-reduced-motion) speelt niets vanzelf af.
   ========================================================================== */
(function () {
  "use strict";
  var vids = Array.prototype.slice.call(document.querySelectorAll("video[data-inview-autoplay]"));
  if (!vids.length) return;
  if (window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  vids.forEach(function (v) { v.muted = true; v.setAttribute("muted", ""); v.preload = "metadata"; });
  if (!("IntersectionObserver" in window)) {
    vids.forEach(function (v) { var p = v.play(); if (p && p.catch) p.catch(function () {}); });
    return;
  }
  var io = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      var v = e.target;
      if (e.isIntersecting && e.intersectionRatio >= 0.5) {
        if (v.paused && !v.dataset.userPaused) { var p = v.play(); if (p && p.catch) p.catch(function () {}); }
      } else if (!v.paused) {
        v.dataset.autoPausing = "1"; v.pause();
      }
    });
  }, { threshold: [0, 0.5] });
  vids.forEach(function (v) {
    /* Zet de bezoeker de video zelf op pauze, dan niet opnieuw automatisch starten. */
    v.addEventListener("pause", function () {
      if (v.dataset.autoPausing) { delete v.dataset.autoPausing; return; }
      if (!v.ended) v.dataset.userPaused = "1";
    });
    v.addEventListener("play", function () { delete v.dataset.userPaused; });
    io.observe(v);
  });
})();
