// Style: French
// VisualSubSync fork, 2026. GPL v2.
// Rules of French subtitling guidelines that can be detected
// automatically. Only lone interjections are fixed (deleted, after a
// confirmation); the rest needs a human (or an AI) to decide.
// Runs on French projects only (file name ending in "_french.js").

// Letters, including accented ones and the oe ligature (JS \w and \b are
// ASCII only, so word boundaries are written by hand). The range is split
// at U+00DE/U+00DF: VSS's JavaScript engine rejects "Ø-ö" with the "i" flag.
var SF_A = "A-Za-z\\u00C0-\\u00D6\\u00D8-\\u00DE\\u00DF-\\u00F6\\u00F8-\\u024F";
var SF_L = SF_A + "0-9";
var SF_B = "(^|[^" + SF_L + "])";      // start boundary (capturing group 1)
var SF_E = "(?![" + SF_L + "])";        // end boundary

function sfWords(list) {
  return new RegExp(SF_B + "(" + list + ")" + SF_E, "i");
}

VSSPlugin = {
  Name : "Style: French",
  Description : "Reports what French subtitling guidelines ask to avoid: " +
    "stutters, hum/euh, lone interjections, verbal tics, written register, " +
    "words repeated 3 times, italics changing in the middle of a sentence. " +
    "Fix: deletes the lone interjections (asks first); the rest is report only.",
  Color : 0xC080FF,
  Message : "Style",

  ParamStutters : { Value : 1, Unit : "(0/1)", Description :
    "Stutters (\"Je-je\", \"D-D'accord\")." },
  ParamInterjections : { Value : 1, Unit : "(0/1)", Description :
    "hum/euh, and subtitles made only of an interjection." },
  ParamTics : { Value : 1, Unit : "(0/1)", Description :
    "Verbal tics (tu vois, tu sais, en fait, genre...)." },
  ParamWrittenRegister : { Value : 1, Unit : "(0/1)", Description :
    "Written or formal wording rarely heard in speech (afin de, " +
    "cependant, veuillez...)." },
  ParamRepetitions : { Value : 1, Unit : "(0/1)", Description :
    "Same word 3 times in a row (2 at most)." },
  ParamQuotes : { Value : 1, Unit : "(0/1)", Description :
    "Elision stuck to a quotation mark (d'\"...\", l'\"...\")." },
  ParamItalics : { Value : 1, Unit : "(0/1)", Description :
    "Italics that change in the middle of a sentence or a quotation " +
    "(all or nothing)." },
  ParamItalicsMaxGap : { Value : 1500, Unit : "ms", Description :
    "Italics check: only when the blank with the previous subtitle is " +
    "shorter than this (default: 1500 ms)." },

  // Onomatopoeia that are words, not stutters.
  StutterExceptions : "|bye|toc|tam|coin|pan|bla|ron|chop|cui|miam|glou|tchou|boum|pom|zou|tut|bip|ding|hop|plic|ploc|",

  ReStutter : new RegExp(SF_B + "([" + SF_A + "]{1,4})-\\2", "i"),
  ReQuote : new RegExp("[" + SF_L + "]{1,5}['’]\\s*[\"«“]"),
  ReLoneInterj : new RegExp("^[^" + SF_L + "]*(?:(?:hm+|hum+|mm+-?h?m*|euh+|heu+|oh+|ah+|eh+|pff+|ouf)[^" + SF_L + "]*)+$", "i"),
  ReHumEuh : sfWords("hm+|hum+|mm+|euh+|heu+"),
  ReTics : new RegExp(
    ",\\s*(tu vois|vous voyez|tu sais|vous savez|genre|quoi)\\s*[,.]" +
    "|^\\W*(tu sais|vous savez|tu vois|écoute|bon|ben|bah|enfin)," +
    "|" + SF_B + "en fait" + SF_E +
    "|^\\W*(tu vois|tu sais)\\s*\\?\\W*$", "i"),
  ReWritten : sfWords(
    "procéd(?:er|ons|ez|é|ait|aient|ent|era)|effectu[" + SF_L + "]*" +
    "|afin d[e']|en vue d[e']|néanmoins|toutefois|cependant" +
    "|lors d[eu']|auprès d[eu']|veuillez|s'avér[" + SF_L + "]*" +
    "|ledit|ladite|lesdits|ci-joint|dès lors|au sein d[eu']|en outre" +
    "|par conséquent|nonobstant|quant à|davantage"),

  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var issues = this.GetIssues(CurrentSub, PreviousSub);
    return issues.length > 0 ? issues.join(" | ") : "";
  },

  // Only lone interjections are fixed (the rest needs rewording):
  // - the subtitle is only interjection(s): it is deleted (VSS asks first,
  //   listing every subtitle to delete, and one undo brings them all back);
  // - one line of a dialogue is an interjection: that line is removed, and
  //   the dash of the line left alone with it.
  FixError : function(CurrentSub, PreviousSub, NextSub) {
    var plan = this.PlanFix(CurrentSub);
    if (!plan) {
      return;
    }
    if (plan.del) {
      CurrentSub.Delete = true;
    } else {
      CurrentSub.Text = plan.text;
    }
  },

  // Fork: tells VSS whether FixError will change this subtitle (a lone
  // interjection it can remove). False: the error list shows a MANUAL badge.
  CanFixError : function(CurrentSub, PreviousSub, NextSub) {
    return this.PlanFix(CurrentSub) != null;
  },

  // What FixError does, without doing it: {del: true}, {text: the new
  // text}, or null when it changes nothing.
  PlanFix : function(CurrentSub) {
    if (this.ParamInterjections.Value != 1) {
      return null;
    }
    var lines = CurrentSub.StrippedText.split(/\r?\n/);
    var raw = CurrentSub.Text.split(/\r?\n/);
    var lone = [], nLone = 0, i;
    var dash = [];
    for (i = 0; i < lines.length; i++) {
      dash[i] = /^\s*[-–—]/.test(lines[i]);
      var p = lines[i].replace(/^\s*[-–—]\s*/, "");
      lone[i] = (p.length > 0 && this.ReLoneInterj.test(p));
      if (lone[i]) nLone++;
    }
    if (nLone == 0) {
      return null;
    }
    if (nLone == lines.length) {
      return { del : true };
    }
    // FIX: only a dialogue line (starting with a dash) is removed. The first
    // line of one sentence cut in two ("Euh... euh," / "quelque part...")
    // was removed too, and the subtitle lost its start and its capital.
    for (i = 0; i < lines.length; i++) {
      if (lone[i] && !dash[i]) {
        return null;
      }
    }
    // Partial: only when the raw text has the same lines and the removed
    // lines do not open or close a tag that the kept lines need.
    if (raw.length != lines.length) {
      return null;
    }
    var kept = [];
    for (i = 0; i < raw.length; i++) {
      if (lone[i]) {
        var opens = (raw[i].match(/<[a-z][^>]*>/gi) || []).length;
        var closes = (raw[i].match(/<\/[^>]+>/g) || []).length;
        if (opens != closes || /\{\\/.test(raw[i])) {
          return null;
        }
      } else {
        kept.push(raw[i]);
      }
    }
    if (kept.length == 1) {
      kept[0] = kept[0].replace(/^((?:<[^>]+>)*)\s*[-–—]\s*/, "$1");
    }
    return { text : kept.join("\r\n") };
  },

  GetIssues : function(CurrentSub, PreviousSub) {
    var issues = [];
    var lines = CurrentSub.StrippedText.split(/\r?\n/);
    var t = lines.join(" ");
    var m, i;

    if (this.ParamStutters.Value == 1) {
      m = this.ReStutter.exec(t);
      if (m && this.StutterExceptions.indexOf("|" + m[2].toLowerCase() + "|") < 0) {
        issues.push("stutter \"" + t.substr(m.index + m[1].length, m[2].length * 2 + 1) +
          "\" (no \"Je-je\", \"D-D'accord\")");
      }
    }

    if (this.ParamQuotes.Value == 1 && this.ReQuote.test(t)) {
      issues.push("elision stuck to a quotation mark: rephrase or drop the quotes");
    }

    if (this.ParamInterjections.Value == 1) {
      // A lone interjection is the whole subtitle, or one line of a dialogue
      // (starting with a dash). "Euh... euh," on the first line of a sentence
      // cut in two is a hum/euh to remove, as the fix does not delete it.
      var lone = this.ReLoneInterj.test(t), loneLine = false;
      for (i = 0; i < lines.length && !lone; i++) {
        var p = lines[i].replace(/^\s*[-–—]\s*/, "");
        if (p.length > 0 && this.ReLoneInterj.test(p)) {
          if (/^\s*[-–—]/.test(lines[i])) {
            lone = true;
          } else {
            loneLine = true;
          }
        }
      }
      if (lone) {
        issues.push("lone interjection (not subtitled, even in a dialogue)");
      } else if (this.ReHumEuh.test(t)) {
        issues.push("hum/euh to remove");
      } else if (loneLine) {
        issues.push("line made only of an interjection: remove it if it carries no meaning");
      }
    }

    if (this.ParamTics.Value == 1 && this.ReTics.test(t)) {
      issues.push("verbal tic (tu vois, tu sais, en fait...): remove it if it carries no meaning");
    }

    if (this.ParamWrittenRegister.Value == 1) {
      m = this.ReWritten.exec(t);
      if (m) {
        issues.push("written/formal register (\"" + m[2] + "\"): would anyone say it?");
      }
    }

    if (this.ParamRepetitions.Value == 1) {
      var rep = this.FindRepetition(t);
      if (rep != "") {
        issues.push("\"" + rep + "\" repeated 3 times or more (2 at most)");
      }
    }

    if (this.ParamItalics.Value == 1 && PreviousSub &&
        CurrentSub.Start - PreviousSub.Stop < this.ParamItalicsMaxGap.Value &&
        this.IsFullItalic(PreviousSub.Text) != this.IsFullItalic(CurrentSub.Text)) {
      var prev = PreviousSub.StrippedText.replace(/\s+$/, "");
      var quotes = prev.split("\"").length - 1;
      if (!/[.?!…]"?$/.test(prev) || (quotes % 2) == 1) {
        issues.push("italics change in the middle of a sentence/quotation: all or nothing " +
          "(off screen in the scene = roman; phone, TV, voice-over = italics)");
      }
    }

    return issues;
  },

  // Same word 3 times in a row ("non, non, non").
  FindRepetition : function(t) {
    var words = t.toLowerCase().match(new RegExp("[" + SF_L + "']+", "g"));
    if (!words) {
      return "";
    }
    var seen = {};
    for (var i = 0; i < words.length; i++) {
      var w = words[i];
      if (w.length < 2 || seen[w]) {
        continue;
      }
      seen[w] = true;
      var e = w.replace(/([.*+?^${}()|\[\]\\'])/g, "\\$1");
      var sep = "[^" + SF_L + "]+";
      var re = new RegExp(SF_B + e + sep + e + sep + e + SF_E, "i");
      if (re.test(t)) {
        return w;
      }
    }
    return "";
  },

  // Whole subtitle in italics: one tag around everything, or every line
  // in italics.
  IsFullItalic : function(text) {
    var s = text.replace(/\{[^}]*\}/g, "").replace(/^\s+|\s+$/g, "");
    if (s.length == 0) {
      return false;
    }
    if (s.indexOf("<i>") == 0 && s.lastIndexOf("</i>") == s.length - 4 &&
        s.split("<i>").length == 2) {
      return true;
    }
    var lines = s.split(/\r?\n/);
    for (var i = 0; i < lines.length; i++) {
      var l = lines[i].replace(/^\s+|\s+$/g, "");
      if (!/^(-\s*)?<i>.*<\/i>$/.test(l)) {
        return false;
      }
    }
    return true;
  }
};
