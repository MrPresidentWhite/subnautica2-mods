// Depth gauge: scrolling the page reads as a dive from 0 m to MAX m.
(function () {
  var MAX = 1200;
  var mark = document.querySelector('.gauge-mark');
  var read = document.querySelector('.gauge-num');
  if (!mark || !read) return;
  function update() {
    var room = document.documentElement.scrollHeight - innerHeight;
    var f = room > 0 ? Math.min(1, Math.max(0, scrollY / room)) : 0;
    read.textContent = Math.round(f * MAX);
    mark.style.setProperty('--y', (40 + f * (innerHeight - 80)) + 'px');
  }
  addEventListener('scroll', update, { passive: true });
  addEventListener('resize', update);
  update();
})();
