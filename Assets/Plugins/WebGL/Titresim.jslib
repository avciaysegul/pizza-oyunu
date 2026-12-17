// Telefonda dokunuşu parmakta da hissettirir (Godot'daki Input.vibrate_handheld): tarayıcının titreşimi.
mergeInto(LibraryManager.library, {
  Titret: function (ms) {
    if (navigator.vibrate) { try { navigator.vibrate(ms); } catch (e) {} }
  }
});
