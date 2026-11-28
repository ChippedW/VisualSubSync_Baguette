// Duration plugin for VisualSubSync
// Spirit <hiddenspirit (at) gmail.com>
// Nathbot
// ItaSA customization: zefram cochrane [www.italiansubs.net]
// Translated by rock3r
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026

// LoadScript("common/custom.js"); // Inlined

VSSPlugin = {
  // Plugin constants
  Name : "Duration",
  Description : "Detects if the duration is below the minimum " +
    "or above the maximum thresholds. Fixes the duration without creating overlaps.",
  Color : 0x3787ff,
  Message : "Duration",

  // Plugin parameters available from VSS GUI (name must start with "Param")
  ParamStrictMinDuration : { Value : 1000, Unit : "ms", Description :
    "Minimum mandatory subtitle duration (default: 1000 ms).\n" +
    "Needed for error checking. Subtitle correction is made " +
    "is done using the minimum duration set in the common preferences." },
  ParamStrictMaxDuration : { Value : 5000, Unit : "ms", Description :
    "Maximum mandatory subtitle duration (default:  5000 ms)." },
  ParamMaxStartMove : { Value : 0, Unit : "ms", Description :
    "Maximum shifting for subtitles' starting points (default:  0 ms)." },
  ParamBreakSceneChanges : { Value : 0, Unit : "(0/1)", Description :
    "When a too short subtitle can't reach the minimum duration because of\n" +
    "a scene change, let the correction go past the scene change.\n" +
    "It then ends outside the scene change safety zone (the \"Stop\" offset\n" +
    "in Preferences), never closer to the next subtitle than the blank\n" +
    "between subtitles, and never past a second scene change.\n" +
    "0 = Off: stop before the scene change (default)\n" +
    "1 = On" },

  TooShortMessage : "< {minSeconds} s",
  TooLongMessage : "> {maxSeconds} s",

  // HasError method called for each subtitle during the error checking
  // If there is an error on CurrentSub
  // return a string containing the error description.
  // Otherwise return an empty string.
  // Don't forget that PreviousSub and NextSub can be null.
  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var duration = CurrentSub.Stop - CurrentSub.Start;

    if (duration < this.ParamStrictMinDuration.Value) {
        return Custom.formatMessage(this.TooShortMessage,
            {minSeconds: this.ParamStrictMinDuration.Value / 1000.});
    } else if (duration > this.ParamStrictMaxDuration.Value) {
        return Custom.formatMessage(this.TooLongMessage,
            {maxSeconds: this.ParamStrictMaxDuration.Value / 1000.});
    } else {
        return "";
    }
  },

  FixError : function(CurrentSub, PreviousSub, NextSub) {
    var duration = CurrentSub.Stop - CurrentSub.Start;

    if (duration < this.ParamStrictMinDuration.Value) {
        this.FixShortDuration(CurrentSub, PreviousSub, NextSub);
    } else if (duration > this.ParamStrictMaxDuration.Value) {
        CurrentSub.Stop = CurrentSub.Start + this.ParamStrictMaxDuration.Value;
    }
  },

  FixShortDuration : function(CurrentSub, PreviousSub, NextSub) {
    var newStop = Custom.getNonOverlappedStop(
        CurrentSub.Start + VSSCore.MinimumDuration,
        NextSub, SceneChange.GetNext(CurrentSub.Stop));

    if (newStop > CurrentSub.Stop) {
        CurrentSub.Stop = newStop;
    }

    var maxStart = CurrentSub.Stop - VSSCore.MinimumDuration;

    if (CurrentSub.Start > maxStart && this.ParamMaxStartMove.Value != 0) {
        var newStart = Custom.getNonOverlappedStart(
            Math.max(maxStart, CurrentSub.Start - this.ParamMaxStartMove.Value),
            PreviousSub, SceneChange.GetPrevious(CurrentSub.Start));

        if (newStart < CurrentSub.Start) {
            CurrentSub.Start = newStart;
        }
    }

    // Still too short: optionally go past the scene change.
    if (this.ParamBreakSceneChanges.Value == 1 &&
        CurrentSub.Stop - CurrentSub.Start < VSSCore.MinimumDuration)
    {
        this.BreakSceneChange(CurrentSub, NextSub);
    }
  },

  // ParamBreakSceneChanges = 1: called by FixShortDuration when the
  // subtitle is still too short after the usual correction. If what stopped
  // it is a scene change (not the next subtitle), the subtitle goes past
  // that scene change and gets the full minimum duration. If its new end
  // would fall inside the safety zone right after the scene change, where
  // it would vanish just as the shot changes, it ends at the end of that
  // zone instead (the "Stop" offset in Preferences). Nothing is changed if
  // that end would come too close to the next subtitle or pass a second
  // scene change.
  BreakSceneChange : function(CurrentSub, NextSub) {
    var nextScene = SceneChange.GetNext(CurrentSub.Stop);

    if (nextScene < 0) {
        return; // no scene change ahead: stopped by the next subtitle
    }

    var newStop = CurrentSub.Start + VSSCore.MinimumDuration;

    // The scene change isn't what stops it (e.g. the next subtitle is
    // nearer): nothing to break.
    if (newStop <= nextScene - SceneChange.StartOffset) {
        return;
    }

    // Not inside the safety zone after the scene change.
    if (newStop < nextScene + SceneChange.StopOffset) {
        newStop = nextScene + SceneChange.StopOffset;
    }

    // Never closer to the next subtitle than the minimum blank.
    if (NextSub && newStop > NextSub.Start - VSSCore.MinimumBlank) {
        return;
    }

    // Never past (or into the zone of) a second scene change.
    var secondScene = SceneChange.GetNext(nextScene + 1);

    if (secondScene >= 0 && newStop > secondScene - SceneChange.StartOffset) {
        return;
    }

    if (newStop > CurrentSub.Stop) {
        CurrentSub.Stop = newStop;
    }
  }
};

// Inlined custom.js
var Custom = {

// Get non overlapped start.
getNonOverlappedStart : function(start, previousSub, previousScene) {
    // No overlap on previous subtitle (it can be null or undefined).
    if (previousSub) {
        var afterPreviousSub = previousSub.Stop + VSSCore.MinimumBlank;

        if (start < afterPreviousSub) {
            start = afterPreviousSub;
        }
    }

    // No ovelap on previous scene change (it can be -1 or undefined).
    if (previousScene >= 0) {
        var previousSceneStop = previousScene + SceneChange.StopOffset;

        if (start < previousSceneStop) {
            start = previousSceneStop;
        }
    }

    return start;
},

// Get non overlapped stop.
getNonOverlappedStop : function(stop, nextSub, nextScene) {
    // No overlap on next subtitle (it can be null or undefined).
    if (nextSub) {
        var beforeNextSub = nextSub.Start - VSSCore.MinimumBlank;

        if (stop > beforeNextSub) {
            stop = beforeNextSub;
        }
    }

    // No overlap on next scene change (it can be -1 or undefined).
    if (nextScene >= 0) {
        var nextSceneStart = nextScene - SceneChange.StartOffset;

        if (stop > nextSceneStart) {
            stop = nextSceneStart;
        }
    }

    return stop;
},

// Perform a formatting operation on a message.
formatMessage : function(message, values) {
    return message.replace(/{(\w+)}/g, function(s, p) { return values[p]; });
},

// Custom
};
