/* ==========================================================================
   Stille sfeervideo's (video.vs-loop): speelt altijd automatisch af
   (muted, loop, ook op mobiel en bij "minder beweging", op verzoek),
   en pauzeert alleen als de video buiten beeld is.
   ========================================================================== */
(function () {
  "use strict";
  var vids = document.querySelectorAll("video.vs-loop");
  if (!vids.length) return;

  function play(v) { var p = v.play(); if (p && p.catch) p.catch(function () {}); }

  vids.forEach(function (v) {
    v.muted = true;
    v.setAttribute("muted", "");
    v.setAttribute("playsinline", "");
    if ("IntersectionObserver" in window) {
      new IntersectionObserver(function (entries) {
        entries.forEach(function (e) { if (e.isIntersecting) play(v); else v.pause(); });
      }, { threshold: 0.15 }).observe(v);
    } else {
      play(v);
    }
  });
})();
