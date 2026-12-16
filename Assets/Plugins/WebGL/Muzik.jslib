// Tarayıcıda müzik: Unity'nin web ses katmanı uzun müzik dosyasını çözmeden bırakıyor (kısa sesler çalıyor),
// bu yüzden müzik sayfanın kendi <audio> oynatıcısıyla çalınır. Tarayıcılar sesi ancak bir dokunuş ya da
// tuştan sonra açtığı için çalmazsa ilk tıklamada, dokunuşta ya da tuşta yeniden denenir.
mergeInto(LibraryManager.library, {
  MuzikCal: function (adresPtr, ses) {
    var adres = UTF8ToString(adresPtr);
    var a = window.tasFirinMuzik;
    if (!a) {
      a = window.tasFirinMuzik = new Audio(adres);
      a.loop = true;
      var olaylar = ["pointerdown", "touchend", "keydown"];
      var dene = function () {
        var p = a.play();
        if (p && p.then) p.then(function () {
          olaylar.forEach(function (o) { document.removeEventListener(o, dene, true); });
        }).catch(function () {});
      };
      olaylar.forEach(function (o) { document.addEventListener(o, dene, true); });
      dene();
    }
    a.volume = Math.max(0, Math.min(1, ses));
    a.muted = ses <= 0;
  },

  MuzikSesi: function (ses) {
    var a = window.tasFirinMuzik;
    if (!a) return;
    a.volume = Math.max(0, Math.min(1, ses));
    a.muted = ses <= 0;
  }
});
