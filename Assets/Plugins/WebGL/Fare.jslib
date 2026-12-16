mergeInto(LibraryManager.library, {
  // Unity'nin Input'u aynı karede basılıp bırakılan tıklamayı (hızlı dokunuş) kaçırabiliyor.
  // Bu yüzden tarayıcının basma/bırakma olayları sırayla bir kuyruğa yazılır, oyun her karede okur.
  // Biçim: "b,x,y;" (b: 1 bas, 0 bırak). x, y: Unity'nin piksel koordinatı (sol alt köşe 0,0).
  FareKuyrugunuKur: function () {
    if (window.tasFirinFare) return;
    var kuyruk = [];
    window.tasFirinFare = kuyruk;
    var tuval = Module.canvas;
    function ekle(b, olay) {
      var r = tuval.getBoundingClientRect();
      var ox = tuval.width / Math.max(r.width, 1), oy = tuval.height / Math.max(r.height, 1);
      var x = (olay.clientX - r.left) * ox, y = tuval.height - (olay.clientY - r.top) * oy;
      kuyruk.push(b + "," + x.toFixed(1) + "," + y.toFixed(1));
    }
    var basili = false;
    tuval.addEventListener("pointerdown", function (o) {
      if (o.button !== 0) return;
      basili = true;
      ekle(1, o);
    }, true);
    window.addEventListener("pointerup", function (o) {
      if (!basili || o.button !== 0) return;
      basili = false;
      ekle(0, o);
    }, true);
    window.addEventListener("pointercancel", function (o) {
      if (!basili) return;
      basili = false;
      ekle(0, o);
    }, true);
  },
  FareKuyrugunuAl: function () {
    var k = window.tasFirinFare;
    var s = k && k.length ? k.join(";") : "";
    if (k) k.length = 0;
    var boy = lengthBytesUTF8(s) + 1;
    var tampon = _malloc(boy);
    stringToUTF8(s, tampon, boy);
    return tampon;
  }
});
