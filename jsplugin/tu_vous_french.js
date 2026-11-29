// Tu / vous: French (report only)
// VisualSubSync fork, 2026. GPL v2.
// A scene (subtitles not separated by a long pause) that mixes "tu" and
// "vous" is reported, to be checked by hand: plural "vous"? someone else?
// A service scene (reception, appointment, monsieur/madame...) that uses
// "tu" is reported even without "vous": staff normally say "vous".
// Nothing is fixed. Runs on French projects only.

// Letters (JS \w is ASCII only). Split at U+00DE/U+00DF: VSS's JavaScript
// engine rejects the range "Ø-ö" with the "i" flag.
var TV_L = "A-Za-z0-9\\u00C0-\\u00D6\\u00D8-\\u00DE\\u00DF-\\u00F6\\u00F8-\\u024F";
var TV_B = "(^|[^" + TV_L + "])";
var TV_E = "(?![" + TV_L + "])";

VSSPlugin = {
  Name : "Tu / vous: French",
  Description : "Reports scenes that mix \"tu\" and \"vous\", and service " +
    "scenes (reception, appointment, monsieur/madame...) that use \"tu\". " +
    "A scene ends at a pause longer than the setting below. One report " +
    "per scene, on its first subtitle with tu or vous. " +
    "Report only: nothing is fixed.",
  Color : 0x40C0C0,
  Message : "Tu/vous",

  ParamScenePause : { Value : 4000, Unit : "ms", Description :
    "A pause longer than this between two subtitles starts a new scene " +
    "(default: 4000 ms)." },
  ParamServiceScenes : { Value : 1, Unit : "(0/1)", Description :
    "Also report \"tu\" in service scenes (reception, appointment, " +
    "monsieur/madame, l'addition...) even without \"vous\"." },

  ReTu : new RegExp(
    TV_B + "(tu|te|toi|ton|ta|tes)" + TV_E +
    "|" + TV_B + "t['’](?=[aeiouyhàâéèêëîïôû])" +
    "|[" + TV_L + "]-(tu|toi|te)" + TV_E, "i"),
  ReVous : new RegExp(TV_B + "(vous|votre|vos|vôtre|vôtres)" + TV_E, "i"),
  ReRendezVous : /rendez-vous/gi,
  ReService : new RegExp(TV_B + "(rendez-vous|accueil|réception|monsieur|madame|" +
    "mademoiselle|je peux vous aider|l'addition|votre commande)" + TV_E, "i"),

  // Scene of the last subtitle checked (1-based indexes).
  Scene : null,
  LastIndex : -1,

  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var idx = CurrentSub.Index;
    var text = this.Plain(CurrentSub.StrippedText);
    var hasTu = this.ReTu.test(text);
    var hasVous = this.ReVous.test(text.replace(this.ReRendezVous, ""));

    if (!hasTu && !hasVous) {
      this.LastIndex = idx;
      return "";
    }

    // A new check run starts again from the top: forget the cached scene.
    if (idx <= this.LastIndex) {
      this.Scene = null;
    }
    this.LastIndex = idx;

    if (this.Scene == null || idx < this.Scene.first || idx > this.Scene.last) {
      this.Scene = this.ReadScene(idx);
    }
    var sc = this.Scene;

    // One report per scene, on its first subtitle with tu or vous.
    if (idx != sc.firstHit) {
      return "";
    }
    if (sc.tu.length > 0 && sc.vous.length > 0) {
      return "scene #" + sc.first + "-#" + sc.last + " mixes tu (" +
        this.List(sc.tu) + ") and vous (" + this.List(sc.vous) +
        "): plural vous? someone else?";
    }
    if (sc.tu.length > 0 && sc.service && this.ParamServiceScenes.Value == 1) {
      return "service scene #" + sc.first + "-#" + sc.last + " uses tu (" +
        this.List(sc.tu) + "): staff normally say vous";
    }
    return "";
  },

  // "#12, #15, #18 +3"
  List : function(a) {
    var max = 6;
    var s = "";
    for (var i = 0; i < a.length && i < max; i++) {
      s += (i > 0 ? ", " : "") + "#" + a[i];
    }
    if (a.length > max) {
      s += " +" + (a.length - max);
    }
    return s;
  },

  // Report only.
  FixError : function(CurrentSub, PreviousSub, NextSub) {
  },

  Plain : function(s) {
    return s.replace(/\s+/g, " ");
  },

  // Subtitles around idx not separated by a pause longer than
  // ParamScenePause. VSSCore.GetSubAt is 0-based, Index is 1-based.
  // Values are copied at once: VSSCore reuses its subtitle objects.
  ReadScene : function(idx) {
    var pause = this.ParamScenePause.Value;
    var count = VSSCore.GetSubCount();
    var i0 = idx - 1;
    var first = i0, last = i0;
    var sub, start, stop;

    sub = VSSCore.GetSubAt(first);
    start = sub.Start;
    while (first > 0) {
      sub = VSSCore.GetSubAt(first - 1);
      stop = sub.Stop;
      if (start - stop > pause) {
        break;
      }
      first--;
      start = sub.Start;
    }

    sub = VSSCore.GetSubAt(last);
    stop = sub.Stop;
    while (last < count - 1) {
      sub = VSSCore.GetSubAt(last + 1);
      start = sub.Start;
      if (start - stop > pause) {
        break;
      }
      last++;
      stop = sub.Stop;
    }

    var sc = { first : first + 1, last : last + 1, tu : [], vous : [],
      service : false, firstHit : -1 };
    for (var i = first; i <= last; i++) {
      var t = this.Plain(VSSCore.GetSubAt(i).StrippedText);
      var tu = this.ReTu.test(t);
      var vous = this.ReVous.test(t.replace(this.ReRendezVous, ""));
      if (tu) {
        sc.tu.push(i + 1);
      }
      if (vous) {
        sc.vous.push(i + 1);
      }
      if ((tu || vous) && sc.firstHit < 0) {
        sc.firstHit = i + 1;
      }
      if (this.ReService.test(t)) {
        sc.service = true;
      }
    }
    return sc;
  }
};
