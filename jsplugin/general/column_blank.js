// Blank column (Spirit): the gap after the subtitle, in milliseconds.
// With the scene changes shown, it shows instead how far the subtitle is
// from a scene change when one is close:
//  - negative / blue: the start is in a scene change's zone (too close
//    after it, or a scene change a few ms after the start);
//  - a scene change just before the stop, or the gap to the next scene
//    change when it comes before the next subtitle: green when it is the
//    scene change offset of the settings, orange when shorter, yellow
//    under 250 ms;
//  - otherwise the gap to the next subtitle: green at the minimum blank,
//    red under it, yellow under 250 ms.
// Loaded automatically by general_plugin.js via LoadScript("column_*.js").
// Fork: code of Spirit's general_plugin.js (BLANK_COL_IDX), moved into the
// column registry. The value is computed in one function used by both the
// text and the color (the list may ask for the color first).

function getBlankInfo(CurrentSub, NextSub) {
  var info = {
    text: '',
    blank: NextSub ? NextSub.Start - CurrentSub.Stop : undefined,
    toSceneChangeStart: undefined,
    toSceneChangeStop: undefined
  };
  var nextSceneChange;

  if (SceneChange.Visible && info.blank >= VSSCore.MinimumBlank) {
    // Around start
    var previousSceneChange = SceneChange.GetPrevious(CurrentSub.Start);

    if (previousSceneChange >= 0) {
      var toStart = CurrentSub.Start - previousSceneChange;

      if (toStart < SceneChange.StopOffset) {
        info.toSceneChangeStart = toStart;
        info.text = '' + toStart;
        return info;
      }
    }

    nextSceneChange = SceneChange.GetNext(CurrentSub.Start + 1);

    if (nextSceneChange >= 0 &&
        nextSceneChange - CurrentSub.Start <= SceneChange.FilterOffset) {
      info.toSceneChangeStart = CurrentSub.Start - nextSceneChange;
      info.text = '' + info.toSceneChangeStart;
      return info;
    }

    // Around stop
    previousSceneChange = SceneChange.GetPrevious(CurrentSub.Stop - 1);

    if (previousSceneChange >= 0 &&
        CurrentSub.Stop - previousSceneChange <= SceneChange.FilterOffset) {
      info.toSceneChangeStop = previousSceneChange - CurrentSub.Stop;
      info.text = '' + info.toSceneChangeStop;
      return info;
    }

    nextSceneChange = SceneChange.GetNext(CurrentSub.Stop);
  } else {
    nextSceneChange = -1;
  }

  if (nextSceneChange < 0) {
    if (info.blank) {
      info.text = '' + info.blank;
    }
  } else {
    if (info.blank && NextSub.Start < nextSceneChange) {
      info.text = '' + info.blank;
    } else {
      info.toSceneChangeStop = nextSceneChange - CurrentSub.Stop;
      info.text = '' + info.toSceneChangeStop;
    }
  }
  return info;
}

COLUMN_CONFIGS.push({
  order:         80,
  name:          'Blank',
  title:         'Blank',
  size:          40,
  bgColorized:   true,
  hasCustomText: true,

  getText: function(col, CurrentSub, PreviousSub, NextSub) {
    return getBlankInfo(CurrentSub, NextSub).text;
  },

  getBGColor: function(col, CurrentSub, PreviousSub, NextSub) {
    var info = getBlankInfo(CurrentSub, NextSub);

    if (undefined != info.toSceneChangeStart) {
      return 0x9999ff;        // TS color
    } else if (undefined !== info.toSceneChangeStop) {
      return Math.abs(info.toSceneChangeStop - SceneChange.StartOffset) <= 1 ?
        0xccff99 :            // G color
        info.toSceneChangeStop < SceneChange.StartOffset ?
        0xffcc99 :            // FA color
        info.toSceneChangeStop < 250 ?
          0xffff99 :          // ABF color
          0xffffff;           // White
    } else if (undefined !== info.blank) {
      return Math.abs(info.blank - VSSCore.MinimumBlank) <= 1 ?
          0x99ff99 :          // P color
        info.blank < VSSCore.MinimumBlank ?
          0xff9999 :          // TF color
          info.blank < 250 ?
            0xffff99 :        // ABF color
            0xffffff;         // White
    }
    return 0xffffff;          // White
  }
});
