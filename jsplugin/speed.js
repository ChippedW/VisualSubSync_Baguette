// Speed plugin for VisualSubSync
// Spirit <hiddenspirit (at) gmail.com>
// Nathbot <nathbot (at) gmail.com>
//

LoadScript("common/common.js");

VSSPlugin = {
  // Plugin constants
  Name : "Speed",
  Description : "Detects when the reading speed (RS) " +
    "and/or the characters per second (CPS) is inferior or superior " +
    "to the specified values. Fixes slow subtitles by targeting " +
    "the minimum speed, and fast subtitles by targeting the ideal speed.",
  Color : 0xffc437,
  Message : "Speed",

  // Plugin parameters available from VSS GUI (name must start with "Param")
  ParamMode : { Value : 1, Unit : "(1/2/3)", Description :
    "Speed mode.\n" +
    "1 = RS mode (default)\n" +
    "2 = CPS mode\n" +
    "3 = RS and CPS mode" },
  ParamMinRsLevel : { Value : 1, Unit : "(0/1/2/3/4)", Description :
    "Minimum RS detection level.\n" +
    "0 = Disabled\n" +
    "1 = TOO SLOW (default)\n" +
    "2 = Slow, acceptable\n" +
    "3 = A bit slow\n" +
    "4 = Good" },
  ParamMaxRsLevel : { Value : 1, Unit : "(0/1/2/3/4)", Description :
    "Maximum RS detection level.\n" +
    "0 = Disabled\n" +
    "1 = TOO FAST (default)\n" +
    "2 = Fast, acceptable\n" +
    "3 = A bit fast\n" +
    "4 = Good" },
  ParamMinCps : { Value : 4, Unit : "char/s", Description :
    "Minimum CPS (default: 4)." },
  ParamMaxCps : { Value : 25, Unit : "char/s", Description :
    "Maximum CPS (default: 25)." },
  ParamOptimize : { Value : 0, Unit : "(0/1/2/3)", Description :
    "Optimizable subtitles detection mode.\n" +
    "0 = Off (default)\n" +
    "1 = Detect increasable subtitles\n" +
    "2 = Detect decreasable subtitles\n" +
    "3 = Detect increasable and decreasable subtitles" },
  ParamMaxStartMove : { Value : 0, Unit : "ms", Description :
    "Maximum start movement when fixing fast subtitles (default: 0)." },
  ParamBreakSceneChanges : { Value : 0, Unit : "(0/1)", Description :
    "Break scene changes if it can fix subtitles " +
    "above the strict maximum speed.\n" +
    "0 = Off (default)\n" +
    "1 = On" },
  ParamIgnoreLinesOf : { Value : 0, Unit : "Characters", Description :
    "Ignore lines which have this many characters (default: 0)." },

  // Messages
  TooHighCpsMessage : "> {maxCps} {unit}",
  TooLowCpsMessage : "< {minCps} {unit}",
  OptimizableMessage : "optimizable: {valueSeconds} s",

  // HasError method called for each subtitle during the error checking
  // If there is an error on CurrentSub
  // return a string containing the error description.
  // Otherwise return an empty string.
  // Don't forget that PreviousSub and NextSub can be null.
  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var len = CurrentSub.StrippedText.length;

    if (len <= this.ParamIgnoreLinesOf.Value) {
        return "";
    }

    var targetDuration = 0;
	var start = Common.getStartIfOverlapping(CurrentSub);
    var duration = CurrentSub.Stop - start;
    // Fork: a subtitle that lasts the minimum duration (or less) cannot be
    // shortened, so it is never too slow: "OK" needs 0.9 s for RS 5 but the
    // minimum is 1 s, and the fix and Duration undid each other forever.
    var canBeShorter = duration > VSSCore.MinimumDuration;

    // RS
    if (this.ParamMode.Value != 2) {
        var rs = Common.getRsFromLengthDuration(len, duration);

        if (rs >= Common.getRsFromHighLevel(this.ParamMaxRsLevel.Value) ||
            (canBeShorter && rs < Common.getRsFromLowLevel(this.ParamMinRsLevel.Value)))
        {
            return Common.getReadingSpeedRating(rs);
        } else if (this.ParamOptimize.Value) {
            targetDuration = Common.getTargetDuration(len);
        }
    }

    // CPS
    if (this.ParamMode.Value != 1) {
        var cps = Common.getCpsFromLengthDuration(len, duration);

        if (cps > this.ParamMaxCps.Value) {
            return Common.formatMessage(this.TooHighCpsMessage,
                {maxCps: this.ParamMaxCps.Value, unit: this.ParamMaxCps.Unit});
        } else if (canBeShorter && cps < this.ParamMinCps.Value) {
            return Common.formatMessage(this.TooLowCpsMessage,
                {minCps: this.ParamMinCps.Value, unit: this.ParamMinCps.Unit});
        } else if (this.ParamOptimize.Value) {
            var targetDurationCps = Math.round(
                Common.getDurationFromLengthCps(len, VSSCore.CpsTarget));

            if (targetDurationCps > targetDuration) {
                targetDuration = targetDurationCps;
            }
        }
    }

    // Check for optimizable subtitles.
    if (targetDuration) {
        var newStop = this.GetOptimalStop(targetDuration, CurrentSub, NextSub, start);
        var diff = newStop - CurrentSub.Stop;

        if (diff > 0 && this.ParamOptimize.Value != 2) {
            return Common.formatMessage(this.OptimizableMessage,
                {valueSeconds: "+" + diff / 1000});
        } else if (diff < 0 && this.ParamOptimize.Value != 1 &&
            newStop - start == targetDuration)
        {
            return Common.formatMessage(this.OptimizableMessage,
                {valueSeconds: diff / 1000});
        }
    }

    return "";
  },

  FixError : function(CurrentSub, PreviousSub, NextSub) {
    var len = CurrentSub.StrippedText.length;
    var maxDuration = Infinity;
    var minDuration = 0;
    var targetDuration = 0;
    var start = Common.getStartIfOverlapping(CurrentSub);
    var duration = CurrentSub.Stop - start;

    // RS
    if (this.ParamMode.Value != 2) {
        var rs = Common.getRsFromLengthDuration(len, duration);
        var minRs = Common.getRsFromLowLevel(this.ParamMinRsLevel.Value);

        if (rs < minRs) {
            maxDuration = Math.floor(
                Common.getDurationFromLengthRs(len, minRs));
        } else {
            targetDuration = Common.getTargetDuration(len);
            var maxRs = Common.getRsFromHighLevel(this.ParamMaxRsLevel.Value);

            if (rs >= maxRs) {
                minDuration = Math.ceil(
                    Common.getDurationFromLengthRs(len, maxRs - .05));
            }
        }
    }

    // CPS
    if (this.ParamMode.Value != 1) {
        var cps = Common.getCpsFromLengthDuration(len, duration);

        if (cps < this.ParamMinCps.Value) {
            var maxDurationCps = Math.floor(
                Common.getDurationFromLengthCps(len, this.ParamMinCps.Value));

            if (maxDurationCps < maxDuration) {
                maxDuration = maxDurationCps;
            }
        } else {
            var targetDurationCps = Math.round(
                Common.getDurationFromLengthCps(len, VSSCore.CpsTarget));

            if (targetDurationCps > targetDuration) {
                targetDuration = targetDurationCps;
            }

            if (cps > this.ParamMaxCps.Value) {
                var minDurationCps = Math.ceil(
                    Common.getDurationFromLengthCps(
                    len, this.ParamMaxCps.Value));

                if (minDurationCps > minDuration) {
                    minDuration = minDurationCps;
                }
            }
        }
    }

    // Too low speed. Fork: never shorter than the minimum duration.
    if (isFinite(maxDuration)) {
        maxDuration = Math.max(maxDuration, VSSCore.MinimumDuration);
        if (start + maxDuration < CurrentSub.Stop) {
            CurrentSub.Stop = start + maxDuration;
        }
        return;
    }

    var newStop = this.GetOptimalStop(targetDuration, CurrentSub, NextSub, start);

    if (newStop > CurrentSub.Stop || this.ParamOptimize.Value > 1) {
        CurrentSub.Stop = newStop;
    }

    // If needed, try to move the start timing.
    if (this.ParamMaxStartMove.Value) {
        // Maximum allowed start timing to be below the maximum speed.
        var maxStart = CurrentSub.Stop - minDuration;

        // Exit if the speed is below the maximum.
        if (CurrentSub.Start <= maxStart) {
            return;
        }

        // Fork: Max start move is a limit in total. Before, every Fix all
        // moved the start again (200 ms, 400 ms... before the line). The
        // start before the first move is kept with the subtitle (StartOrigin,
        // in memory only); a start outside [origin - max, origin] was moved
        // by something else (by hand, another fix): it is the new origin.
        // With a VO, the start also stays at most this much before the VO
        // line, which holds after a restart too.
        var maxMove = this.ParamMaxStartMove.Value;
        var origin = CurrentSub.StartOrigin;
        if (!origin || CurrentSub.Start > origin ||
            CurrentSub.Start < origin - maxMove) {
            origin = CurrentSub.Start;
        }
        var minStart = origin - maxMove;
        var voStart = this.GetVOStart(CurrentSub.Start, CurrentSub.Stop);
        if (voStart != null) {
            minStart = Math.max(minStart, voStart - maxMove);
        }

        var newStart = Common.getNonOverlappedStart(
            Math.max(maxStart, minStart),
            PreviousSub, SceneChange.GetPrevious(CurrentSub.Start));

        if (newStart < CurrentSub.Start) {
            CurrentSub.StartOrigin = origin;
            CurrentSub.Start = newStart;
        }
    }

    // If needed, try to break scene changes.
    if (this.ParamBreakSceneChanges.Value) {
        // Minimum allowed stop timing to be below the maximum speed.
        //var minStop = CurrentSub.Start + minDuration;

        // Check against the strict minimum stop timing.
        this.CheckMode();
        var strictMinDuration = StrictMinDuration[this.ParamMode.Value](len);
        var strictMinStop = CurrentSub.Start + strictMinDuration;

        // Exit if the speed is below the strict maximum.
        if (CurrentSub.Stop >= strictMinStop) {
            return;
        }

        // The speed is still above the strict maximum,
        // so we try to break the scene changes.
        //ScriptLog("Try to break the scene changes.");

        newStop = Common.getNonOverlappedStop(CurrentSub.Start +
            Math.min(targetDuration, Common.getMaxDuration()), NextSub);

        // Apply the new stop timing only if it fixes the speed.
        if (newStop >= strictMinStop) {
            CurrentSub.Stop = newStop;
        }
    }
  },

  GetOptimalStop : function(targetDuration, CurrentSub, NextSub, start) {
	if (undefined === start) {
		start = CurrentSub.Start;
	}
    // Fork: never longer than Duration accepts (Common.getMaxDuration),
    // counted from the real start: "start" may be the end of an overlapping
    // previous subtitle, but when Overlapping shortens that one instead,
    // this subtitle keeps its start and was 0.1 s too long for Duration,
    // which cut it again at every Fix all.
    return Common.getNonOverlappedStop(Math.min(start + targetDuration,
        CurrentSub.Start + Common.getMaxDuration()),
        NextSub, SceneChange.GetNext(CurrentSub.Stop));
  },

  // Fork: start of the first VO line the subtitle [start, stop] translates
  // (overlap of 300 ms or half the VO line, as in VO timing), or null.
  GetVOStart : function(start, stop) {
    var n = VSSCore.GetVOCount ? VSSCore.GetVOCount() : 0;
    if (n == 0) {
        return null;
    }
    var lo = 0, hi = n;
    while (lo < hi) {
        var mid = (lo + hi) >> 1;
        if (VSSCore.GetVOAt(mid).Stop <= start) {
            lo = mid + 1;
        } else {
            hi = mid;
        }
    }
    for (var i = lo; i < n; i++) {
        var v = VSSCore.GetVOAt(i);
        var vs = v.Start, ve = v.Stop;
        if (vs >= stop) {
            break;
        }
        var overlap = Math.min(stop, ve) - Math.max(start, vs);
        if (overlap > 0 && (overlap >= 300 || overlap * 2 >= ve - vs)) {
            return vs;
        }
    }
    return null;
  },

  CheckMode : function() {
    // We can't afford an error when indexing the function arrays.
    if (!(this.ParamMode.Value >= 1 && this.ParamMode.Value <= 3)) {
        this.ParamMode.Value = 1;
    }
  },
};

var StrictMinDuration = new Array(
    undefined,

    // RS mode.
    function(len) {
        return Math.ceil(
            Common.getDurationFromLengthRs(len, Common.STRICT_MAX_RS - .05));
    },

    // CPS mode.
    function(len) {
        return Math.ceil(Common.getDurationFromLengthCps(len,
            Math.max(VSSPlugin.ParamMaxCps.Value, Common.STRICT_MAX_CPS)));
    },

    // RS and CPS mode.
    function(len) {
        return Math.max(this[1](len), this[2](len));
    }
);
