// Reading Speed column.
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").

COLUMN_CONFIGS.push({
  order:         10,
  name:          'RS',
  title:         'RS',
  size:          30,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    return getReadingSpeedAsText(CurrentSub);
  },

  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    return getReadingSpeedAsColor(CurrentSub);
  }
});
