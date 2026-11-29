// Duration plugin for VisualSubSync
// Spirit <hiddenspirit (at) gmail.com>
// Nathbot
// ItaSA customization: zefram cochrane [www.italiansubs.net]
// Translated by rock3r
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026

// LoadScript("common/custom.js"); // Inlined
// Fork: for Common.getMaxDuration and Common.isTooSlowForSpeed.
LoadScript("common/common.js");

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
    "in Preferences), and when the Filter inside check is on, after the\n" +
    "filter zone (the \"Filter\" offset). Not done if that would bring it\n" +
    "closer to the next subtitle than the blank between subtitles, past a\n" +
    "second scene change, over the maximum duration, or make it too slow\n" +
    "for the Speed check: it then stays before the scene change.\n" +
    "0 = Off: stop before the scene change (default)\n" +
    "1 = On" },

  // Fork: from Spirit's duration.js (the SW presets set it).
  ParamDetectionLevel : { Value : 0, Unit : "(0/1/2/3)", Description :
    "Detection level.\n" +
    "0 = Only detect strict limits (default)\n" +
    "1 = Also detect acceptable limits when not next to a subtitle or a scene change\n" +
    "2 = Also detect acceptable limits when not next to a scene change\n" +
    "3 = Detect all acceptable limits\n" +
    "Acceptable limits = minimum and maximum duration of the common settings." },
  ParamTolerance : { Value : 1, Unit : "ms", Description :
    "Tolerance for the detection levels 1 and 2 (default: 1)" },

  TooShortMessage : "< {minSeconds} s",
  TooLongMessage : "> {maxSeconds} s",
  ShortAcceptableMessage : "< {minSeconds} s, ACCEPTABLE",
  LongAcceptableMessage : "> {maxSeconds} s, ACCEPTABLE",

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
    } else if (this.ParamDetectionLevel.Value > 0) {
        // Fork (Spirit): acceptable limits = the common settings.
        if (duration < VSSCore.MinimumDuration) {
            var level = this.ParamDetectionLevel.Value;
            if (level == 1 || level == 2) {
                // Only when the subtitle could actually be lengthened.
                var minDuration = Math.max(VSSCore.MinimumDuration,
                    this.ParamStrictMinDuration.Value);
                var newStop = Custom.getNonOverlappedStop(
                    CurrentSub.Start + minDuration,
                    level == 1 ? NextSub : null,
                    SceneChange.GetNext(CurrentSub.Stop));
                if (newStop <= CurrentSub.Stop + this.ParamTolerance.Value) {
                    return "";
                }
            }
            return Custom.formatMessage(this.ShortAcceptableMessage,
                {minSeconds: VSSCore.MinimumDuration / 1000.});
        } else if (duration > VSSCore.MaximumDuration) {
            return Custom.formatMessage(this.LongAcceptableMessage,
                {maxSeconds: VSSCore.MaximumDuration / 1000.});
        }
    }
    return "";
  },

  FixError : function(CurrentSub, PreviousSub, NextSub) {
    var duration = CurrentSub.Stop - CurrentSub.Start;

    if (duration < this.ParamStrictMinDuration.Value) {
        this.FixShortDuration(CurrentSub, PreviousSub, NextSub);
    } else if (duration > this.ParamStrictMaxDuration.Value) {
        CurrentSub.Stop = CurrentSub.Start + this.ParamStrictMaxDuration.Value;
    } else if (this.ParamDetectionLevel.Value > 0) {
        // Fork (Spirit): acceptable limits
        if (duration < VSSCore.MinimumDuration) {
            this.FixShortDuration(CurrentSub, PreviousSub, NextSub);
        } else if (duration > VSSCore.MaximumDuration) {
            CurrentSub.Stop = CurrentSub.Start + VSSCore.MaximumDuration;
        }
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

    // Not inside the safety zone after the scene change. Fork: strictly
    // after it, and after the filter zone when Filter inside is on. Ending
    // at the last ms of the safety zone had Scene change (which counts it
    // as inside) cut the subtitle back before the scene change, and less
    // than the filter zone after it had Filter inside do it; Duration then
    // went past it again, forever.
    var afterScene = SceneChange.StopOffset;

    if (VSSCore.GetPluginParamValue("Filter inside", "Enabled") &&
        SceneChange.FilterOffset > afterScene)
    {
        afterScene = SceneChange.FilterOffset;
    }
    if (newStop <= nextScene + afterScene) {
        newStop = nextScene + afterScene + 1;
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

    // Fork: never too long, nor too slow for Speed, which would shorten it
    // back before the scene change at the next Fix all ("Non." can't stay
    // 0.5 s on the next shot without being too slow).
    if (newStop - CurrentSub.Start > Common.getMaxDuration() ||
        Common.isTooSlowForSpeed(CurrentSub.StrippedText.length,
        newStop - CurrentSub.Start))
    {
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
