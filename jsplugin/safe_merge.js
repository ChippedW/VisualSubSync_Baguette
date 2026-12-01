// Safe merge (report only)
// VisualSubSync fork, 2026. GPL v2.
// Two subtitles in a row said by the same person (known from the VO) that
// can be merged: one of them is too fast or too short and the merge fixes
// it, or both are one line long and the merge forms one or two whole
// sentences (French subtitling "regroupement"). Never across a scene change,
// never two people (the speaker is only known when the VO sentence goes on
// from one line to the next, or when both subtitles translate the same VO
// line). Does nothing without the project's VO file.
// Report only: select both subtitles and use Merge.

VSSPlugin = {
  Name : "Safe merge",
  Description : "Reports two subtitles in a row, said by the same person " +
    "(according to the VO), that can be merged: one is too fast or too " +
    "short and the merge fixes it, or both are one line long and together " +
    "form whole sentences. Never across a scene change. Needs the " +
    "project's VO file. Report only: select both and use Merge.",
  Color : 0x80A0FF,
  Message : "Merge",

  ParamMaxGap : { Value : 500, Unit : "ms", Description :
    "Maximum blank between the two subtitles (default: 500 ms)." },
  ParamMaxRs : { Value : 31, Unit : "RS", Description :
    "A subtitle is too fast from this reading speed on, and the merged " +
    "subtitle must stay below it (default: 31)." },
  ParamMinDuration : { Value : 792, Unit : "ms", Description :
    "A subtitle is too short below this duration (default: 792 ms)." },
  ParamMaxPerLine : { Value : 36, Unit : "characters", Description :
    "Maximum characters per line of the merged subtitle (default: 36)." },
  ParamRegroup : { Value : 1, Unit : "(0/1)", Description :
    "Also report two one-line subtitles of the same person that together " +
    "form one or two whole sentences, even when neither is too fast." },

  ReEndPunct : /[.?!…"»)]\s*$/,

  HasError : function(CurrentSub, PreviousSub, NextSub) {
    if (!NextSub) {
      return "";
    }
    var a = { start : CurrentSub.Start, stop : CurrentSub.Stop,
      text : CurrentSub.Text, plain : CurrentSub.StrippedText };
    var b = { start : NextSub.Start, stop : NextSub.Stop,
      text : NextSub.Text, plain : NextSub.StrippedText };
    var maxDuration = VSSCore.MaximumDuration > 0 ? VSSCore.MaximumDuration : 5005;
    // Fork: never a merge that Duration would then cut (its maximum, when
    // that check is on and stricter than the common setting).
    if (VSSCore.GetPluginParamValue("Duration", "Enabled")) {
      var strictMax = VSSCore.GetPluginParamValue("Duration", "ParamStrictMaxDuration");
      if (strictMax > 0 && strictMax < maxDuration) {
        maxDuration = strictMax;
      }
    }

    if (a.plain.indexOf("♪") >= 0 || b.plain.indexOf("♪") >= 0 ||
        this.IsDialog(a.plain) || this.IsDialog(b.plain) ||
        b.start - a.stop > this.ParamMaxGap.Value ||
        b.stop - a.start > maxDuration ||
        this.Position(a.text) != this.Position(b.text) ||
        this.IsFullItalic(a.text) != this.IsFullItalic(b.text) ||
        this.SceneChangeInside(a, b)) {
      return "";
    }

    if (!this.SameSpeaker(a, b)) {
      return "";
    }

    var lines = this.Join(a.plain, b.plain);
    if (lines == null) {
      return "";
    }

    var newRs = this.Rs(lines.join("\r\n").length, b.stop - a.start);
    var rsA = this.Rs(a.plain.length, a.stop - a.start);
    var rsB = this.Rs(b.plain.length, b.stop - b.start);
    var worst = Math.max(rsA, rsB);
    var maxRs = this.ParamMaxRs.Value;
    var bad = rsA >= maxRs || rsB >= maxRs ||
      a.stop - a.start < this.ParamMinDuration.Value ||
      b.stop - b.start < this.ParamMinDuration.Value;
    var proposal = " \"" + lines.join(" / ") + "\"";

    if (bad && newRs < maxRs && newRs < worst) {
      var fa = this.Trim(a.plain), fb = this.Trim(b.plain);
      var mix = this.EndsSentence(fa) && !this.EndsSentence(fb);
      return "same person (VO): merge with the next one, RS " +
        this.R1(worst) + " -> " + this.R1(newRs) + proposal +
        (mix ? " (ends a sentence and starts another: rephrase if possible)" : "");
    }
    if (this.ParamRegroup.Value == 1 && this.Regroup(a, b, newRs)) {
      return "same person (VO), one line each: can be merged with the next one" + proposal;
    }
    return "";
  },

  // Report only: no FixError, so the error list marks its errors MANUAL.

  // "Regroupement": two one-line subtitles of the same person
  // that together form one or two whole sentences.
  Regroup : function(a, b, newRs) {
    if (a.plain.indexOf("\n") >= 0 || b.plain.indexOf("\n") >= 0 ||
        newRs >= this.ParamMaxRs.Value) {
      return false;
    }
    var fa = this.Trim(a.plain), fb = this.Trim(b.plain);
    // The marks that end a sentence in the language of the subtitles
    // (Greek: ";" is its question mark) and a capital of any alphabet.
    var m = this.EndMarks();
    var reEnd = new RegExp("[" + m + "]" + this.CLOSERS + "$");
    if (!this.StartsUpper(fa) ||
        !new RegExp("[^.][" + m + "]" + this.CLOSERS + "$").test(fb) || /(\.\.\.|…)$/.test(fb) ||
        !(reEnd.test(fa) || this.StartsLower(fb))) {
      return false;
    }
    // Two sentences at most, not counting one-word sentences.
    var parts = (fa + " " + fb).split(new RegExp("[" + m + "…]+\\s+"));
    var count = 0;
    for (var i = 0; i < parts.length; i++) {
      if (this.Trim(parts[i]).split(/\s+/).length >= 2) {
        count++;
      }
    }
    if (count > 2) {
      return false;
    }
    // No scene change around the join.
    var c = SceneChange.GetNext(a.stop - 125);
    return !(c >= 0 && c <= b.start + 125);
  },

  // Merged text: each part on its own line (the join is the natural break),
  // or a single line when it fits. null when it does not fit.
  Join : function(pa, pb) {
    var a = this.Trim(pa.replace(/\s*\r?\n\s*/g, " "));
    var b = this.Trim(pb.replace(/\s*\r?\n\s*/g, " "));
    if (/^(\.\.\.|…)/.test(b)) {
      a = a.replace(/\s*(\.\.\.|…)$/, "");
      b = this.Trim(b.replace(/^(\.\.\.|…)/, ""));
    }
    var max = this.ParamMaxPerLine.Value;
    var one = a + " " + b;
    if (one.length <= max) {
      return [one];
    }
    if (a.length <= max && b.length <= max) {
      return [a, b];
    }
    return null;
  },

  // Same speaker according to the VO.
  SameSpeaker : function(a, b) {
    var va = this.VOLines(a.start, a.stop);
    var vb = this.VOLines(b.start, b.stop);
    if (va.length == 0 || vb.length == 0) {
      return false;
    }
    var i;
    for (i = 0; i < va.length; i++) {
      if (this.IsDialog(va[i].text)) {
        return false;
      }
    }
    for (i = 0; i < vb.length; i++) {
      if (this.IsDialog(vb[i].text)) {
        return false;
      }
    }
    // Both translate the same VO line.
    if (va[va.length - 1].index == vb[0].index) {
      return true;
    }
    var ta = this.Trim(this.Plain(va[va.length - 1].text));
    var tb = this.Trim(this.Plain(vb[0].text)).replace(/^[.… ]+/, "");
    if (ta == "" || tb == "") {
      return false;
    }
    var suspended = /(\.\.\.|…|--|—)$/.test(ta);
    if (!this.ReEndPunct.test(ta) || suspended) {
      // The sentence goes on ("..., / I will...").
      if (this.StartsLower(tb) || (/,$/.test(ta) && /^I(\b|')/.test(tb))) {
        return true;
      }
      // Repeated word: "Now this... / This is..."
      if (suspended) {
        var wa = ta.toLowerCase().match(/[\w']+/g);
        var wb = tb.toLowerCase().match(/[\w']+/g);
        if (wa && wb && wa[wa.length - 1] == wb[0]) {
          return true;
        }
      }
    }
    return false;
  },

  // VO lines translated by [start, stop] (copied: VSSCore reuses its objects).
  VOLines : function(start, stop) {
    var res = [];
    var n = VSSCore.GetVOCount ? VSSCore.GetVOCount() : 0;
    if (n == 0) {
      return res;
    }
    var lo = 0, hi = n;
    while (lo < hi) {
      var mid = (lo + hi) >> 1;
      if (VSSCore.GetVOAt(mid).Stop <= start) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    for (var i = lo; i < n; i++) {
      var v = VSSCore.GetVOAt(i);
      var vs = v.Start, ve = v.Stop;
      if (vs >= stop) {
        break;
      }
      var overlap = Math.min(stop, ve) - Math.max(start, vs);
      if (overlap >= 300 || overlap * 2 >= ve - vs) {
        res.push({ index : i, text : v.StrippedText });
      }
    }
    return res;
  },

  // A scene change that forbids the merge: inside the merged subtitle,
  // except in its last 500 ms after the start of the second one (the end
  // of the merged subtitle can be set on it).
  SceneChangeInside : function(a, b) {
    var c = SceneChange.GetNext(a.start + 126);
    while (c >= 0 && c < b.stop - 125) {
      if (!(c > b.start && b.stop - c <= 500)) {
        return true;
      }
      c = SceneChange.GetNext(c + 1);
    }
    return false;
  },

  Rs : function(len, duration) {
    return duration <= 500 ? 999 : len * 1000 / (duration - 500);
  },

  R1 : function(v) {
    return v >= 999 ? "inf" : (Math.round(v * 10) / 10).toString();
  },

  Plain : function(s) {
    return s.replace(/<[^>]*>|\{[^}]*\}/g, "").replace(/\s+/g, " ");
  },

  Trim : function(s) {
    return s.replace(/^\s+|\s+$/g, "");
  },

  IsDialog : function(s) {
    return /^\s*[\-–—]/m.test(s);
  },

  StartsLower : function(s) {
    var c = s.charAt(0);
    return c != c.toUpperCase() && c == c.toLowerCase();
  },

  // A capital letter (of any alphabet: Latin, Greek...) or a digit, after
  // an opening quote.
  StartsUpper : function(s) {
    var c = s.replace(/^["«“„]+/, "").charAt(0);
    return /[0-9]/.test(c) || (c != c.toLowerCase() && c == c.toUpperCase());
  },

  // What may follow the final mark: quotes, brackets, spaces (not \W,
  // which in this JavaScript also matches every non-Latin letter).
  CLOSERS : "[\\s\"»”’')\\]]*",

  // The marks that end a sentence: Greek writes its question mark ";"
  // (or U+037E); in the other languages ";" is inside a sentence.
  EndMarks : function() {
    var lang = "";
    try {
      lang = String(VSSCore.GetTargetLanguage()).replace(/^\s+|\s+$/g, "").toUpperCase();
    } catch (e) {
      lang = "";
    }
    return lang == "EL" ? ".?!;\u037E" : ".?!";
  },

  EndsSentence : function(s) {
    s = s.replace(/["»”’)\s]+$/, "");
    return new RegExp("[" + this.EndMarks() + "]$").test(s) && !/(\.\.\.|…)$/.test(s);
  },

  // {\an8} and the like: subtitles at different positions are never merged.
  Position : function(text) {
    var m = /^\s*(\{\\an?\d+\})/.exec(text);
    return m ? m[1] : "";
  },

  IsFullItalic : function(text) {
    var s = this.Trim(text.replace(/\{[^}]*\}/g, ""));
    return s.indexOf("<i>") == 0 && s.lastIndexOf("</i>") == s.length - 4;
  }
};
