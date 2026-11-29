// Rating column (Spirit): the reading speed level in words ("Good",
// "A bit fast"...), colored by that level.
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").
// Fork: code of Spirit's general_plugin.js (RATING_COL_IDX), moved into the
// column registry. Same RS and colors as Spirit (common.js).

COLUMN_CONFIGS.push({
  order:         15,
  name:          'Rating',
  title:         'Rating',
  size:          45,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    return Common.getReadingSpeedRating(Common.getReadingSpeed(CurrentSub));
  },

  // Computes its own value (may be called before getText).
  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    var index = Common.getReadingSpeedIndex(Common.getReadingSpeed(CurrentSub));
    return Common.READING_SPEED_DEF[index].color;
  }
});
