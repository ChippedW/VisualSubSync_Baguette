// Common errors plugin for VisualSubSync (VisualSubSync_Baguette, 2026)
//
// What no other check of VSS looks for:
//   - a subtitle with no text (only spaces, tags, dashes or music notes):
//     the fix deletes it (VSS asks first, one Undo brings it back);
//   - ">>" at the start of a line (live captions): removed;
//   - music notes typed as "#" ("# la la #"): the music note (not in
//     Italian, where "#" is how ITASA marks a song);
//   - a "]" with no "[" before it in the subtitle: the "[" added;
//   - an accent typed as a second character ("e" + U+0300): one character;
//   - a full stop after "?" or "!" ("?." "!."), not "?...": removed;
//   - no space after "?" or "!" before an accented, Greek or Cyrillic letter
//     ("?" then an accented capital; Typography looks for A-Z only): the space added.
// The spaces (two spaces, a space before a comma...), quotes and punctuation
// of each language are for Typography, the Greek check and ITASA - Common
// errors (Typography does not run with the last two).
//
// This program is free software; you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation; either version 2 of the License, or
// (at your option) any later version.

VSSPlugin = {
  // ----- Plugin constant -----
  Name : "Common errors",
  Description : "Empty subtitles (deleted), \">>\" at the start of a line, music notes typed as \"#\" " +
    "(not in Italian), a \"]\" with no \"[\", an accent typed as two characters, a full stop after " +
    "\"?\" or \"!\", no space after \"?\" or \"!\" before an accented letter. " +
    "The other spaces are for Typography, the Greek check and ITASA.",
  Color : 0x8080c0,
  Message : "Common error",

  MUSIC : "\u266A",

  // A letter and its accent typed as two characters ("e" + U+0300), as some
  // files have them: the one character used everywhere else, which the
  // checks look for (with "e" + U+0300, ITASA - Common errors fixed nothing
  // in the whole file).
  COMPOSE : {
    "A\u0300" : "\u00C0", "A\u0301" : "\u00C1", "A\u0302" : "\u00C2", "A\u0303" : "\u00C3", "A\u0308" : "\u00C4", "A\u030A" : "\u00C5",
    "A\u030C" : "\u01CD", "C\u0301" : "\u0106", "C\u0302" : "\u0108", "C\u030C" : "\u010C", "C\u0327" : "\u00C7", "D\u030C" : "\u010E",
    "D\u0327" : "\u1E10", "E\u0300" : "\u00C8", "E\u0301" : "\u00C9", "E\u0302" : "\u00CA", "E\u0303" : "\u1EBC", "E\u0308" : "\u00CB",
    "E\u030C" : "\u011A", "E\u0327" : "\u0228", "G\u0301" : "\u01F4", "G\u0302" : "\u011C", "G\u030C" : "\u01E6", "G\u0327" : "\u0122",
    "H\u0302" : "\u0124", "H\u0308" : "\u1E26", "H\u030C" : "\u021E", "H\u0327" : "\u1E28", "I\u0300" : "\u00CC", "I\u0301" : "\u00CD",
    "I\u0302" : "\u00CE", "I\u0303" : "\u0128", "I\u0308" : "\u00CF", "I\u030C" : "\u01CF", "J\u0302" : "\u0134", "K\u0301" : "\u1E30",
    "K\u030C" : "\u01E8", "K\u0327" : "\u0136", "L\u0301" : "\u0139", "L\u030C" : "\u013D", "L\u0327" : "\u013B", "M\u0301" : "\u1E3E",
    "N\u0300" : "\u01F8", "N\u0301" : "\u0143", "N\u0303" : "\u00D1", "N\u030C" : "\u0147", "N\u0327" : "\u0145", "O\u0300" : "\u00D2",
    "O\u0301" : "\u00D3", "O\u0302" : "\u00D4", "O\u0303" : "\u00D5", "O\u0308" : "\u00D6", "O\u030C" : "\u01D1", "P\u0301" : "\u1E54",
    "R\u0301" : "\u0154", "R\u030C" : "\u0158", "R\u0327" : "\u0156", "S\u0301" : "\u015A", "S\u0302" : "\u015C", "S\u030C" : "\u0160",
    "S\u0327" : "\u015E", "T\u030C" : "\u0164", "T\u0327" : "\u0162", "U\u0300" : "\u00D9", "U\u0301" : "\u00DA", "U\u0302" : "\u00DB",
    "U\u0303" : "\u0168", "U\u0308" : "\u00DC", "U\u030A" : "\u016E", "U\u030C" : "\u01D3", "V\u0303" : "\u1E7C", "W\u0300" : "\u1E80",
    "W\u0301" : "\u1E82", "W\u0302" : "\u0174", "W\u0308" : "\u1E84", "X\u0308" : "\u1E8C", "Y\u0300" : "\u1EF2", "Y\u0301" : "\u00DD",
    "Y\u0302" : "\u0176", "Y\u0303" : "\u1EF8", "Y\u0308" : "\u0178", "Z\u0301" : "\u0179", "Z\u0302" : "\u1E90", "Z\u030C" : "\u017D",
    "a\u0300" : "\u00E0", "a\u0301" : "\u00E1", "a\u0302" : "\u00E2", "a\u0303" : "\u00E3", "a\u0308" : "\u00E4", "a\u030A" : "\u00E5",
    "a\u030C" : "\u01CE", "c\u0301" : "\u0107", "c\u0302" : "\u0109", "c\u030C" : "\u010D", "c\u0327" : "\u00E7", "d\u030C" : "\u010F",
    "d\u0327" : "\u1E11", "e\u0300" : "\u00E8", "e\u0301" : "\u00E9", "e\u0302" : "\u00EA", "e\u0303" : "\u1EBD", "e\u0308" : "\u00EB",
    "e\u030C" : "\u011B", "e\u0327" : "\u0229", "g\u0301" : "\u01F5", "g\u0302" : "\u011D", "g\u030C" : "\u01E7", "g\u0327" : "\u0123",
    "h\u0302" : "\u0125", "h\u0308" : "\u1E27", "h\u030C" : "\u021F", "h\u0327" : "\u1E29", "i\u0300" : "\u00EC", "i\u0301" : "\u00ED",
    "i\u0302" : "\u00EE", "i\u0303" : "\u0129", "i\u0308" : "\u00EF", "i\u030C" : "\u01D0", "j\u0302" : "\u0135", "j\u030C" : "\u01F0",
    "k\u0301" : "\u1E31", "k\u030C" : "\u01E9", "k\u0327" : "\u0137", "l\u0301" : "\u013A", "l\u030C" : "\u013E", "l\u0327" : "\u013C",
    "m\u0301" : "\u1E3F", "n\u0300" : "\u01F9", "n\u0301" : "\u0144", "n\u0303" : "\u00F1", "n\u030C" : "\u0148", "n\u0327" : "\u0146",
    "o\u0300" : "\u00F2", "o\u0301" : "\u00F3", "o\u0302" : "\u00F4", "o\u0303" : "\u00F5", "o\u0308" : "\u00F6", "o\u030C" : "\u01D2",
    "p\u0301" : "\u1E55", "r\u0301" : "\u0155", "r\u030C" : "\u0159", "r\u0327" : "\u0157", "s\u0301" : "\u015B", "s\u0302" : "\u015D",
    "s\u030C" : "\u0161", "s\u0327" : "\u015F", "t\u0308" : "\u1E97", "t\u030C" : "\u0165", "t\u0327" : "\u0163", "u\u0300" : "\u00F9",
    "u\u0301" : "\u00FA", "u\u0302" : "\u00FB", "u\u0303" : "\u0169", "u\u0308" : "\u00FC", "u\u030A" : "\u016F", "u\u030C" : "\u01D4",
    "v\u0303" : "\u1E7D", "w\u0300" : "\u1E81", "w\u0301" : "\u1E83", "w\u0302" : "\u0175", "w\u0308" : "\u1E85", "w\u030A" : "\u1E98",
    "x\u0308" : "\u1E8D", "y\u0300" : "\u1EF3", "y\u0301" : "\u00FD", "y\u0302" : "\u0177", "y\u0303" : "\u1EF9", "y\u0308" : "\u00FF",
    "y\u030A" : "\u1E99", "z\u0301" : "\u017A", "z\u0302" : "\u1E91", "z\u030C" : "\u017E", "\u0391\u0300" : "\u1FBA", "\u0391\u0301" : "\u0386",
    "\u0395\u0300" : "\u1FC8", "\u0395\u0301" : "\u0388", "\u0397\u0300" : "\u1FCA", "\u0397\u0301" : "\u0389", "\u0399\u0300" : "\u1FDA", "\u0399\u0301" : "\u038A",
    "\u0399\u0308" : "\u03AA", "\u039F\u0300" : "\u1FF8", "\u039F\u0301" : "\u038C", "\u03A5\u0300" : "\u1FEA", "\u03A5\u0301" : "\u038E", "\u03A5\u0308" : "\u03AB",
    "\u03A9\u0300" : "\u1FFA", "\u03A9\u0301" : "\u038F", "\u03B1\u0300" : "\u1F70", "\u03B1\u0301" : "\u03AC", "\u03B5\u0300" : "\u1F72", "\u03B5\u0301" : "\u03AD",
    "\u03B7\u0300" : "\u1F74", "\u03B7\u0301" : "\u03AE", "\u03B9\u0300" : "\u1F76", "\u03B9\u0301" : "\u03AF", "\u03B9\u0308" : "\u03CA", "\u03BF\u0300" : "\u1F78",
    "\u03BF\u0301" : "\u03CC", "\u03C5\u0300" : "\u1F7A", "\u03C5\u0301" : "\u03CD", "\u03C5\u0308" : "\u03CB", "\u03C9\u0300" : "\u1F7C", "\u03C9\u0301" : "\u03CE"
  },

  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var found = this.Find(CurrentSub.Text);
    var msgs = [];
    for (var i = 0; i < found.length; i++) {
      // no Array.indexOf in the JavaScript of VSS (SpiderMonkey 1.5)
      if (("|" + msgs.join("|") + "|").indexOf("|" + found[i].msg + "|") < 0) {
        msgs.push(found[i].msg);
      }
    }
    return msgs.join(" | ");
  },

  FixError : function(CurrentSub, PreviousSub, NextSub) {
    if (this.IsEmpty(CurrentSub.Text)) {
      CurrentSub.Delete = true;
      return;
    }
    var text = this.Fix(CurrentSub.Text);
    if (text != CurrentSub.Text) {
      CurrentSub.Text = text;
    }
  },

  CanFixError : function(CurrentSub, PreviousSub, NextSub) {
    return this.Find(CurrentSub.Text).length > 0;
  },

  // No text: only spaces, tags, dashes or music notes.
  IsEmpty : function(text) {
    var bare = text.replace(/<[^>]*>|\{[^}]*\}/g, "");
    return bare.replace(/[\s\u00A0\u202F\-\u2013\u2014\u266A\u266B]/g, "") == "";
  },

  // The letters that are not ASCII are written as \u codes: VSS reads a
  // check file with no BOM as ANSI.
  // The rules: each one {test, fix, msg}. The text has its lines separated by
  // CR LF; the tags at the start of a line ({\an8}, <i>) are kept.
  Rules : [
    { msg : "Accent typed as two characters",
      re : /[A-Za-z\u0391-\u03C9][\u0300-\u030C\u0327]/g,
      by : function(s) {
        var c = VSSPlugin.COMPOSE[s];
        return c ? c : s;
      } },
    { msg : "\">>\" at the start of a line",
      re : /^((?:\{[^}]*\})?(?:<i>)?)[ \t]*>>[ \t]*/mg,
      by : "$1" },
    // one line between two "#" (not in Italian: "#" is how ITASA marks a song)
    { msg : "Music notes typed as \"#\"", notIn : "IT",
      re : /^((?:\{[^}]*\})?(?:<i>)?(?:[\-\u2013\u2014][ \t]*)?)#+[ \t]*([^\r\n]*?)[ \t]*#+((?:<\/i>)?)[ \t]*(?=\r?$)/mg,
      by : "$1\u266A $2 \u266A$3" },
    // a song on two lines: "#" at the start of the first, "#" at the end of the last
    { msg : "Music notes typed as \"#\"", notIn : "IT",
      re : /^((?:\{[^}]*\})?(?:<i>)?)#+[ \t]*([\s\S]*?)[ \t]*#+((?:<\/i>)?)\s*$/,
      by : "$1\u266A $2 \u266A$3" },
    { msg : "Full stop after \"?\" or \"!\"",
      re : /([?!])\.(?!\.)/g,
      by : "$1" },
    // Typography looks for A-Z only: accented, Greek and Cyrillic letters
    { msg : "No space after \"?\" or \"!\"",
      re : /([?!])([\u00C0-\u024F\u0370-\u03FF\u0400-\u04FF])/g,
      by : "$1 $2" }
  ],

  // Index of the "]" that has no "[" before it in the subtitle, -1 if none.
  // The text before it on its line: 1 to 40 characters.
  MissingBracket : function(text) {
    var close = text.indexOf("]");
    if (close < 0 || text.lastIndexOf("[", close) >= 0) {
      return -1;
    }
    var lineStart = text.lastIndexOf("\n", close) + 1;
    var before = text.substring(lineStart, close).replace(/<[^>]*>|\{[^}]*\}/g, "").replace(/^\s+|\s+$/g, "");
    if (before.length < 1 || before.length > 40) {
      return -1;
    }
    return lineStart;
  },

  // The language of the project (its preset first), "" if VSS cannot say.
  Lang : function() {
    try {
      return String(VSSCore.GetTargetLanguage()).toUpperCase();
    } catch (e) {
      return "";
    }
  },

  // The rule is for the language of the project
  RuleOn : function(rule, lang) {
    if (rule.onlyIn && rule.onlyIn != lang) {
      return false;
    }
    return !rule.notIn || rule.notIn != lang;
  },

  Find : function(text) {
    var found = [];
    var lang = this.Lang();
    if (this.IsEmpty(text)) {
      found.push({ msg : "No text: the subtitle is deleted" });
      return found;
    }
    for (var i = 0; i < this.Rules.length; i++) {
      if (!this.RuleOn(this.Rules[i], lang)) {
        continue;
      }
      this.Rules[i].re.lastIndex = 0;
      if (text.replace(this.Rules[i].re, this.Rules[i].by) != text) {
        found.push(this.Rules[i]);
      }
    }
    if (this.MissingBracket(text) >= 0) {
      found.push({ msg : "\"]\" with no \"[\"" });
    }
    return found;
  },

  Fix : function(text) {
    var lang = this.Lang();
    for (var i = 0; i < this.Rules.length; i++) {
      if (!this.RuleOn(this.Rules[i], lang)) {
        continue;
      }
      this.Rules[i].re.lastIndex = 0;
      text = text.replace(this.Rules[i].re, this.Rules[i].by);
    }
    var at = this.MissingBracket(text);
    if (at >= 0) {
      var head = text.substring(at).match(/^(?:\{[^}]*\})?(?:<i>)?\s*(?:-\s*)?/)[0];
      text = text.substring(0, at + head.length) + "[" + text.substring(at + head.length);
    }
    return text;
  }
};
