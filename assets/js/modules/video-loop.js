/* ==========================================================================
   Stille sfeervideo's (video.vs-loop): autoplay muted loop, maar
   - niet bij "minder beweging": dan alleen de poster;
   - niet op smalle schermen (<= 640px): poster, om data te sparen;
   - pauzeert buiten beeld.
   ========================================================================== */
(function () {
  "use strict";
  var vids = document.querySelectorAll("video.vs-loop");
  if (!vids.length) return;
  var still = window.matchMedia("(prefers-reduced-motion: reduce)").matches ||
              window.matchMedia("(max-width: 640px)").matches;

  vids.forEach(function (v) {
    v.muted = true;
    if (still) {
      v.removeAttribute("autoplay");
      v.pause();
      v.preload = "none";
      v.classList.add("is-still");
      return;
    }
    if ("IntersectionObserver" in window) {
      new IntersectionObserver(function (entries) {
        entries.forEach(function (e) {
          if (e.isIntersecting) { var p = v.play(); if (p && p.catch) p.catch(function () {}); }
          else v.pause();
        });
      }, { threshold: 0.15 }).observe(v);
    }
  });
})();
