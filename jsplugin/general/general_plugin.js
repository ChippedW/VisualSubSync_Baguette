// status bar display
// thyresias <at> gmail.com (www.calorifix.net)
// 20-Jan-2007  first version

LoadScript("../common/tools.js");
LoadScript("../common/itasa.js");
// Fork: Spirit's helpers (pixel width, scene change un-overlap), used by the
// Pixels column and the double-click snapping.
LoadScript("../common/common.js");

// ---------------------------------------------------------------------------
// Column config registry (idea and code: Nathalie)
// ---------------------------------------------------------------------------
// Each extra column of the subtitle list lives in its own column_*.js file,
// in this folder. Each one pushes a config object into COLUMN_CONFIGS:
//   {
//     order:         Number   -- column order (sorted ascending)
//     name:          String   -- internal identifier
//     title:         String   -- column header text. VSS remembers each
//                                column's width/position/visibility by this
//                                title, so don't rename an existing column.
//     size:          Number   -- column width in pixels
//     bgColorized:   Boolean  -- whether the cell background is colored
//     hasCustomText: Boolean  -- whether the column provides its own text
//     getText:       function(col, CurrentSub, PreviousSub, NextSub) -> String
//     getBGColor:    function(col, CurrentSub, PreviousSub, NextSub) -> Number
//   }
// `col` is a per-column state object (with a `cache` property).
// IMPORTANT: getBGColor may be called BEFORE getText for the same cell (the
// list paints the background first), so getBGColor must compute its own
// value from CurrentSub - never rely on something getText left in col.cache.
// A new column = a new column_*.js file; it starts hidden in VSS and can be
// shown from the right-click menu of the list's header.

var COLUMN_CONFIGS = [];

// Load all column definition files (each one pushes into COLUMN_CONFIGS)
LoadScript("column_*.js");

if (COLUMN_CONFIGS.length === 0) {
  ScriptLog("general_plugin.js: no column_*.js file was found next to it - " +
    "the RS/CPS/Duration/... columns are not available.");
}

// Sort columns by their declared order so the column order is
// deterministic regardless of filesystem glob order.
COLUMN_CONFIGS.sort(function(a, b) { return a.order - b.order; });

// Assign VSS column indices sequentially after the last core column.
// Also create a per-column state object.
var _colByIndex = {};   // maps VSS column index -> config
var _colStates  = {};   // maps VSS column index -> { cache: undefined }

for (var _i = 0; _i < COLUMN_CONFIGS.length; _i++) {
  var _cfg = COLUMN_CONFIGS[_i];
  _cfg.colIndex = VSSCore.LAST_CORE_COL_IDX + 1 + _i;
  _colByIndex[_cfg.colIndex] = _cfg;
  _colStates[_cfg.colIndex]  = { cache: undefined };
}

// ---------------------------------------------------------------------------

function statusBarText(Sub) {

    // current length, duration
    var len = Sub.StrippedText.length;
    var durMs = Sub.Stop - Sub.Start;
    var durS = decimal1Round(durMs / 1000);

    // characters per second (same formula as the CPS column - this used to
    // be labelled "DS", display speed, by the original 2007 author)
    var cps = decimal1Round(len * 1000 / durMs);

    // reading speed
    if (durMs < 500) {
      durMs = 500;
    }
    var rs = decimal1Round(len * 1000 / (durMs - 500));

    // rating
    var rating = getReadingSpeedRating(rs);

    // compute Lavie duration
    var rsIdeal = 20;
    var durLavie = 0.5 + len / rsIdeal;
    durLavie = decimal1Round(durLavie);

    // The old ASCII position bars after CPS/RS were removed (2026): the
    // values are right there, the RS/CPS columns show the same thing in
    // color and the rating is at the end of the line.
    return "CPS: " + cps +
      "  |  RS: " + rs +
      "  |  Duration: " + durS + " (ideal: " + durLavie + ")  |  " + rating;

}

// ---------------------------------------------------------------------------

VSSPlugin = {

  // Called on subtitle modifications (time or text)
  OnSubtitleModification : function(CurrentSub, PreviousSub, NextSub) {
    SetStatusBarText(statusBarText(CurrentSub));
  },

  // Called when the selected subtitle change
  OnSelectedSubtitle : function(CurrentSub, PreviousSub, NextSub) {
    SetStatusBarText(statusBarText(CurrentSub));
  },
  
  // Called when the selection is doubleclicked at start on the WAV display
  OnRangeStartDblClick : function(CurrentSub, PreviousSub, NextSub) {

    // No overlap onto previous subtitle
    // Fork (Spirit): start 2 frames earlier, then no overlap onto the
    // previous subtitle (+ minimum blank) nor, when scene changes are shown,
    // onto a scene change (scene change zone of the settings).
    // No scene change to guess the frame rate from: no shift.
    var frameDuration = Common.getFrameDuration() || 0;
    var start = Common.getNonOverlappedStart(
        Math.round(CurrentSub.Start - 2 * frameDuration), PreviousSub,
        SceneChange.Visible ? undefined : -1);

    if (start != CurrentSub.Start && start < CurrentSub.Stop) {
        CurrentSub.Start = start;
    }
  },
  
  // Called when the selection is doubleclicked at stop on the WAV display
  // Fork: Spirit's code. The duration is the one of the lengthening target
  // (Preferences or preset, see common.js getTargetDuration), within the
  // minimum / maximum duration. Shortening only stops at the next subtitle;
  // lengthening also stops at the next scene change (scene change zone).
  OnRangeStopDblClick : function(CurrentSub, PreviousSub, NextSub) {
    var len = CurrentSub.StrippedText.length;
    var duration = CurrentSub.Stop - CurrentSub.Start;
    var targetDuration = Common.checkMinMaxDuration(
        Common.getTargetDuration(len)
    );
    var stop;

    if (SceneChange.Visible) {
        if (targetDuration < duration) {
            stop = Common.getNonOverlappedStop(CurrentSub.Start +
                targetDuration, NextSub);
        } else {
            stop = Common.getNonOverlappedStop(CurrentSub.Start +
                targetDuration, NextSub, SceneChange.GetNext(CurrentSub.Stop));
            // In case of scene change filter zone.
            stop = Common.getNonOverlappedStop(stop);
        }
    } else {
        stop = Common.getNonOverlappedStop(CurrentSub.Start +
            targetDuration, NextSub, -1);
    }

    if (stop > CurrentSub.Start) {
        CurrentSub.Stop = stop;
    }
  },

  // Called after "Split subtitle" (waveform), CurrentSub being the first
  // part and NextSub the new second part.
  // Fork: the scene change part of Spirit's OnSplitSubtitle. When the split
  // point is in a scene change zone, the cut is put on the scene change
  // (first part stops, second part starts, at the scene change offsets).
  // Spirit also divided the text here; VSS 2 already does it (Preferences >
  // Subtitle, divide the lines), so that part is left to VSS.
  OnSplitSubtitle : function(CurrentSub, PreviousSub, NextSub) {
    if (!NextSub || !SceneChange.Visible) {
        return;
    }

    var pos = VSSCore.GetAudioCursorPosition();

    if (SceneChange.Contains(
        pos - SceneChange.StopOffset, pos + SceneChange.StartOffset)) {
        var prevSC = SceneChange.GetPrevious(pos);
        var nextSC = SceneChange.GetNext(pos);
        var sc = (prevSC < 0 || pos - prevSC > nextSC - pos ?
            nextSC : prevSC);

        // Fork: never makes a part empty or reversed.
        if (sc - SceneChange.StartOffset > CurrentSub.Start &&
            sc + SceneChange.StopOffset < NextSub.Stop) {
            CurrentSub.Stop = sc - SceneChange.StartOffset;
            NextSub.Start = sc + SceneChange.StopOffset;
        }
    }
  },

  // COLUMNS -----------------------------------------------------------------
  //
  // All column definitions are loaded from column_*.js files and registered
  // in the COLUMN_CONFIGS array (see the top of this file). The methods below
  // iterate that array, so adding a new column only requires creating a new
  // column_*.js file.

  // Get the number of extra-columns (called only at VSS startup)
  GetExtraColumnsCount : function() {
    return COLUMN_CONFIGS.length;
  },

  // Get the title of each extra-column (called only at VSS startup)
  GetColumnTitle : function(Index) {
    var cfg = _colByIndex[Index];
    return cfg ? cfg.title : '';
  },

  // Get the size of each extra-column (called only at VSS startup)
  GetColumnSize : function(Index) {
    var cfg = _colByIndex[Index];
    return cfg ? cfg.size : 0;
  },

  // Check if a column background can be colorized (called only at VSS startup)
  IsColumnBGColorized : function(Index) {
    var cfg = _colByIndex[Index];
    return cfg ? !!cfg.bgColorized : false;
  },

  // Check if a column has custom text (called only at VSS startup)
  HasColumnCustomText : function(Index) {
    var cfg = _colByIndex[Index];
    return cfg ? !!cfg.hasCustomText : false;
  },

  // Get the column background color (called on each cell repaint)
  GetColumnBGColor : function(Index, CurrentSub, PreviousSub, NextSub) {
    var cfg = _colByIndex[Index];
    if (cfg && cfg.getBGColor) {
      return cfg.getBGColor(_colStates[Index], CurrentSub, PreviousSub, NextSub);
    }
    return 0xffffff;
  },

  // Get the text of the extra-column (called on each cell repaint)
  GetColumnText : function(Index, CurrentSub, PreviousSub, NextSub) {
    var cfg = _colByIndex[Index];
    if (cfg && cfg.getText) {
      return '' + cfg.getText(_colStates[Index], CurrentSub, PreviousSub, NextSub);
    }
    return '';
  }

};

// ---------------------------------------------------------------------------
// Load javascript actions
// ---------------------------------------------------------------------------

LoadScript('action_*.js');

// ---------------------------------------------------------------------------
