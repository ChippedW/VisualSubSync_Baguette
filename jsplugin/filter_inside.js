// Filter inside plugin for VisualSubSync
// Nathbot <nathbot (at) gmail.com>
// Spirit <hiddenspirit (at) gmail.com>
// Start fix limited to the preset's filter offset, fix applied only when it
// removes the error: VisualSubSync_Baguette fork, 2026 (GPL v2).
//

LoadScript("common/common.js");

VSSPlugin = {
  // Plugin constants
  Name : "Filter inside",
  Description :
    "Detect subtitles that are too close " +
    'to a "Filter inside subtitle" zone.',
  Color : 0xff99b3,
  Message : "Filter inside",

  // Plugin parameters available from VSS GUI (name must start with "Param")
  ParamMaxRsLevel : { Value : 1, Unit : "(0/1/2/3/4)", Description :
    "Maximum RS after fixing an error.\n" +
    "0 = Disabled\n" +
    "1 = Fast, acceptable (default)\n" +
    "2 = A bit fast\n" +
    "3 = Good\n" +
    "4 = Perfect" },
  // Fork (VisualSubSync_Baguette): see FixStart below.
  ParamLimitStartDelay : { Value : 1, Unit : "(0/1)", Description :
    "Scene change in the first ms of a subtitle:\n" +
    "1 = the start is not delayed by more than the preset's scene change " +
    "filter (500 ms in the US presets, 480 in the UK ones); otherwise it " +
    "is moved earlier, by at most the value below (default)\n" +
    "0 = Spirit's fix: the start always goes after the scene change" },
  ParamMaxStartAdvance : { Value : 200, Unit : "ms", Description :
    "How much earlier the start may be moved so the scene change falls " +
    "far enough after it (used when the limit above is on)." },

  // Error codes
  OnStartError : 0,
  OnStopError : 1,

  // Messages
  Messages : [
    "on start: {value} ms",
    "on stop: {value} ms",
    "on stop (blink): {value} ms",
  ],

  // HasError method called for each subtitle during the error checking
  // If there is an error on CurrentSub
  // return a string containing the error description.
  // Otherwise return an empty string.
  // Don't forget that PreviousSub and NextSub can be null.
  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var result = this.CheckError(CurrentSub);

    if (!result) {
        return '';
    }

    var msg = Common.formatMessage(this.Messages[result.error], result);
    // Fork: when Fix all will not touch it (see FixError), the reason is
    // given and the error list marks it MANUAL (see CanFixError).
    var plan = this.PlanFix(CurrentSub, PreviousSub, NextSub);
    if (!plan.ok) {
        if (plan.rest && plan.rest.sc != result.sc) {
            msg += ", 2 scene changes too close";
        } else if (plan.rest && plan.rest.error != result.error) {
            msg += ", scene change in the middle";
        }
    }
    return msg;
  },

  // Fork: tells VSS whether FixError will change this subtitle. False: the
  // error list shows a MANUAL badge, the subtitle must be fixed by hand.
  CanFixError : function(CurrentSub, PreviousSub, NextSub) {
    return this.PlanFix(CurrentSub, PreviousSub, NextSub).ok;
  },

  // Fork: in a run of close scene changes (flashes, quick cuts), one fix
  // only got past one of them, and every Fix all moved the subtitle by one
  // more shot. Now the fix is repeated until nothing changes any more (at
  // most 10 times): the same result as Fix all clicked again and again.
  // Fork (decision of 30/11/2026): the fix is tried on a copy first and
  // applied only if it removes the error. Before, with two scene changes
  // close together, the start went after the first one, the second one was
  // still inside (error still there) and the line had lost its beginning
  // (e.g. 1.25 s cut to 0.92 s, shown 333 ms after the voice). Now the
  // subtitle is left as it is and the error list marks it MANUAL.
  FixError : function(CurrentSub, PreviousSub, NextSub) {
    var plan = this.PlanFix(CurrentSub, PreviousSub, NextSub);
    if (!plan.ok) {
      return;
    }
    CurrentSub.Start = plan.cur.Start;
    CurrentSub.Stop = plan.cur.Stop;
    if (PreviousSub && plan.prev.Stop != PreviousSub.Stop) {
      PreviousSub.Stop = plan.prev.Stop;
    }
  },

  // The fix on copies of the subtitles: {ok: the error is gone, rest: the
  // error left after it (another scene change, or the same one now at the
  // other end), cur, prev: the new timings}.
  PlanFix : function(CurrentSub, PreviousSub, NextSub) {
    var cur = { Start : CurrentSub.Start, Stop : CurrentSub.Stop,
      StrippedText : CurrentSub.StrippedText };
    var prev = PreviousSub ? { Start : PreviousSub.Start,
      Stop : PreviousSub.Stop, StrippedText : PreviousSub.StrippedText } : null;
    for (var i = 0; i < 10; i++) {
      var start = cur.Start, stop = cur.Stop;
      this.FixOnce(cur, prev, NextSub);
      if (cur.Start == start && cur.Stop == stop) {
        break;
      }
    }
    var moved = cur.Start != CurrentSub.Start || cur.Stop != CurrentSub.Stop;
    var rest = moved ? this.CheckError(cur) : null;
    return { ok : moved && !rest, rest : rest, cur : cur, prev : prev };
  },

  FixOnce : function(CurrentSub, PreviousSub, NextSub) {
    var result = this.CheckError(CurrentSub);

    if (!result) {
        return;
    }

    var maxRS = Common.getRsFromHighLevel(this.ParamMaxRsLevel.Value);

    switch (result.error) {
        case this.OnStartError:
            if (this.ParamLimitStartDelay.Value == 1) {
                this.FixStart(CurrentSub, PreviousSub, result.sc, maxRS);
                break;
            }
            var timing = result.sc + SceneChange.StopOffset;
            if (Common.getRsFromLengthDuration(CurrentSub.StrippedText.length,
                CurrentSub.Stop - timing) < maxRS) {
                CurrentSub.Start = timing;
            }
            break;
        case this.OnStopError:
            var timing = result.sc - SceneChange.StartOffset;
            if (Common.getRsFromLengthDuration(CurrentSub.StrippedText.length,
                timing - CurrentSub.Start) < maxRS) {
                CurrentSub.Stop = timing;
            } else {
                timing = Common.getNonOverlappedStop(
                    result.sc + SceneChange.FilterOffset + 1, NextSub);

                if (timing > CurrentSub.Stop) {
                    CurrentSub.Stop = timing;
                }
            }
            break;
    }
  },

  // Fork (VisualSubSync_Baguette): a scene change in the first ms of the
  // subtitle. Spirit always moved the start after it, however late that
  // was (on a test video, 7 starts came 525 to 605 ms after the line was
  // spoken). Now, with the values of the active preset:
  // 1. start after the scene change when that delays it by at most the
  //    filter offset (500 ms US, 480 ms UK) and the reading speed is fine;
  // 2. otherwise start earlier, so the scene change falls just after the
  //    filter zone, by at most ParamMaxStartAdvance ms. If the previous
  //    subtitle is then too close, its end is moved earlier to keep the
  //    minimum blank, only if it keeps the minimum duration, a reading
  //    speed under the limit and no scene change problem at its new end;
  // 3. otherwise nothing is changed: the error stays for a human.
  FixStart : function(CurrentSub, PreviousSub, sc, maxRS) {
    var len = CurrentSub.StrippedText.length;
    var after = sc + SceneChange.StopOffset;
    if (after - CurrentSub.Start <= SceneChange.FilterOffset &&
        Common.getRsFromLengthDuration(len, CurrentSub.Stop - after) < maxRS) {
      CurrentSub.Start = after;
      return;
    }
    var newStart = sc - SceneChange.FilterOffset - 1;
    var advance = CurrentSub.Start - newStart;
    if (advance <= 0 || advance > this.ParamMaxStartAdvance.Value) {
      return;
    }
    // no other scene change between just before the new start and this one
    if (SceneChange.Contains(newStart - SceneChange.StopOffset, sc - 1)) {
      return;
    }
    if (PreviousSub && PreviousSub.Stop > newStart - VSSCore.MinimumBlank) {
      var prevStop = newStart - VSSCore.MinimumBlank;
      if (prevStop - PreviousSub.Start < VSSCore.MinimumDuration ||
          Common.getRsFromLengthDuration(PreviousSub.StrippedText.length,
            prevStop - PreviousSub.Start) >= maxRS ||
          SceneChange.Contains(prevStop - SceneChange.FilterOffset,
            prevStop + SceneChange.StartOffset - 1)) {
        return;
      }
      PreviousSub.Stop = prevStop;
    }
    CurrentSub.Start = newStart;
  },

  CheckError : function(CurrentSub) {
    var startSearch = CurrentSub.Start + SceneChange.StartOffset + 1;
    var stopSearch = CurrentSub.Stop - SceneChange.StopOffset - 1;

    if (!SceneChange.Contains(startSearch, stopSearch)) {
        return null;
    }

    // Check for scene change around start time
    // Get the scene change next to the start time
    var scTiming1 = SceneChange.GetNext(startSearch);
    var toFilterZoneStart = scTiming1 - CurrentSub.Start;

    if (toFilterZoneStart <= SceneChange.FilterOffset) {
        return {error: this.OnStartError, value: toFilterZoneStart,
            sc: scTiming1};
    }

    // Check for scene change around stop time
    // Get the scene change previous to the stop time
    var scTiming2 = SceneChange.GetPrevious(stopSearch);
    var toFilterZoneStop = CurrentSub.Stop - scTiming2;

    if (toFilterZoneStop <= SceneChange.FilterOffset) {
        return {error: this.OnStopError, value: toFilterZoneStop,
            sc: scTiming2};
    }

    return null;
  }

};
