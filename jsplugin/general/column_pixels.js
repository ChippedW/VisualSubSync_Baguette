// Pixels column (Spirit): width of the longest line, in pixels, in Spirit's
// reference font (common.js default font).
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").
// Fork: code of Spirit's general_plugin.js (PIXELS_COL_IDX), moved into the
// column registry, with Spirit's colors.

function getMaxLinePixelWidth(Sub) {
  var lines = Common.getLines(Sub.StrippedText);
  var maxWidth = 0;
  for (var i = 0; i < lines.length; ++i) {
    var width = Common.getPixelWidth(lines[i], undefined);
    if (width > maxWidth) maxWidth = width;
  }
  return maxWidth;
}

COLUMN_CONFIGS.push({
  order:         55,
  name:          'Pixels',
  title:         'Pixels',
  size:          40,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    return '' + getMaxLinePixelWidth(CurrentSub);
  },

  // Computes its own value (may be called before getText).
  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    var width = getMaxLinePixelWidth(CurrentSub);
    if (width <=  25) return 0x9999ff;  // TS color
    if (width <=  61) return 0x99ccff;  // SA color
    if (width <= 123) return 0x99ffff;  // ABS color
    if (width <= 245) return 0x99ffcc;  // G color
    if (width <= 368) return 0x99ff99;  // P color
    if (width <= 429) return 0xccff99;  // G color
    if (width <= 454) return 0xffff99;  // ABF color
    if (width <= 500) return 0xffcc99;  // FA color
    return 0xff9999;                    // TF color
  }
});
