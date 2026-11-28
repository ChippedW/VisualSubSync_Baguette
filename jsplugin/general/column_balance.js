// Line Balance column: ratio of the shortest to the longest line.
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").

// Shortest line length / longest line length, from 0 to 1 (tags stripped).
// One line, or no text at all, counts as perfectly balanced (1).
function getLineBalance(Sub) {
  var lines = getLines(Sub.StrippedText);
  var minLen = Infinity;
  var maxLen = 0;
  for (var i = 0; i < lines.length; ++i) {
    var len = lines[i].length;
    if (len > maxLen) maxLen = len;
    if (len < minLen) minLen = len;
  }
  if (maxLen === 0) return 1;
  return minLen / maxLen || 1;
}

COLUMN_CONFIGS.push({
  order:         70,
  name:          'Balance',
  title:         'Balance',
  size:          52,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    var pct = Math.round(getLineBalance(CurrentSub) * 100);
    // Right-align: 2 spaces per missing digit (1 or 2 digits => 2 or 1).
    // FIX: pct can round to 0 (e.g. a 1-character line next to a very long
    // one), and Math.log(0) = -Infinity used to give an endless loop here.
    var digits = String(pct).length;
    var blanks = '';
    for (var i = digits; i < 3; ++i) blanks += '  ';
    return blanks + pct + '%';
  },

  // Computes its own value (may be called before getText).
  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    var balance = getLineBalance(CurrentSub);
    if (balance >= 0.750) return 0x99ff99;  // P   color
    if (balance >= 0.500) return 0xccff99;  // G   color
    if (balance >= 0.250) return 0xffff99;  // ABF color
    if (balance >= 0.125) return 0xffcc99;  // FA  color
    return 0xff9999;                        // TF  color
  }
});
