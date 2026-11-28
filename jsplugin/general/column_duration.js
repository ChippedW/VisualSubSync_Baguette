// Duration column.
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").

COLUMN_CONFIGS.push({
  order:         40,
  name:          'Duration',
  title:         'Duration',
  size:          52,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    var durMs = CurrentSub.Stop - CurrentSub.Start;
    return (durMs / 1000).toFixed(3);
  },

  // Computes its own value (may be called before getText).
  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    var durMs = CurrentSub.Stop - CurrentSub.Start;
    if (durMs <   500) return 0xff9999;  // TF color
    if (durMs <   750) return 0xffcc99;  // FA color
    if (durMs <  1000) return 0xffff99;  // ABF color
    if (durMs <  2000) return 0xccff99;  // G color
    if (durMs <= 3000) return 0x99ff99;  // P color
    if (durMs <= 4000) return 0x99ffcc;  // G color
    if (durMs <= 5000) return 0x99ffff;  // ABS color
    if (durMs <= 6000) return 0x99ccff;  // SA color
    return 0x9999ff;                     // TS color
  }
});
