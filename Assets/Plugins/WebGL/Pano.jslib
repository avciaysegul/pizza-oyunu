mergeInto(LibraryManager.library, {
  // Web'de panoya yazı kopyalar (Unity'nin systemCopyBuffer'ı tarayıcıda çalışmaz).
  PanoyaKopyala: function (metin) {
    var s = UTF8ToString(metin);
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(s).catch(function () {});
    } else {
      var t = document.createElement("textarea");
      t.value = s; document.body.appendChild(t); t.select();
      try { document.execCommand("copy"); } catch (e) {}
      document.body.removeChild(t);
    }
  }
});
