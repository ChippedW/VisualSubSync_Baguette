// Characters Per Second column.
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").

COLUMN_CONFIGS.push({
  order:         30,
  name:          'CPS',
  title:         'CPS',
  size:          30,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    return getCPSAsText(CurrentSub);
  },

  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    return getCPSAsColor(CurrentSub);
  }
});
