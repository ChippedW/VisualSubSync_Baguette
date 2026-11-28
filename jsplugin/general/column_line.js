// Maximum Line Length column (characters of the longest line).
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").

// Length of the longest line of a subtitle (tags stripped).
function getMaxLineLength(Sub) {
  var lines = getLines(Sub.StrippedText);
  var maxLen = 0;
  for (var i = 0; i < lines.length; ++i) {
    if (lines[i].length > maxLen) maxLen = lines[i].length;
  }
  return maxLen;
}

COLUMN_CONFIGS.push({
  order:         50,
  name:          'Line',
  title:         'Line',
  size:          32,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    return '' + getMaxLineLength(CurrentSub);
  },

  // Computes its own value (may be called before getText).
  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    var len = getMaxLineLength(CurrentSub);
    if (len <=  2) return 0x9999ff;  // TS color
    if (len <=  5) return 0x99ccff;  // SA color
    if (len <= 10) return 0x99ffff;  // ABS color
    if (len <= 20) return 0x99ffcc;  // G color
    if (len <= 30) return 0x99ff99;  // P color
    if (len <= 35) return 0xccff99;  // G color
    if (len <= 37) return 0xffff99;  // ABF color
    if (len <= 40) return 0xffcc99;  // FA color
    return 0xff9999;                 // TF color
  }
});
