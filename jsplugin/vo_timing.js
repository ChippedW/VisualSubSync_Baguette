// VO timing (report only)
// VisualSubSync fork, 2026. GPL v2.
// Compares each subtitle's start with the VO line it translates
// (the project's VO file). Usual French timing rules: a start may be
// delayed by 500 ms at most (to get away from a scene change) and
// anticipated by 200 ms at most. Only the subtitle that starts a VO line
// is compared (when a VO line is split over two subtitles, the second one
// starts in the middle of it). Nothing is fixed: moving the start
// back could put it on a scene change. Does nothing without a VO file.
// A start on the edge of a scene change zone (where Sticky blank puts it,
// up to 50 ms earlier) may be early by a little more: see
// ParamMaxAnticipationAtSceneChange.

VSSPlugin = {
  Name : "VO timing",
  Description : "Reports subtitles that start too late or too early compared " +
    "with the VO line they translate (needs the project's VO file). " +
    "Report only: nothing is fixed.",
  Color : 0xFF8040,
  Message : "VO timing",

  ParamMaxDelay : { Value : 500, Unit : "ms", Description :
    "Maximum delay of the start compared with the VO (default: 500 ms)." },
  ParamMaxAnticipation : { Value : 200, Unit : "ms", Description :
    "Maximum anticipation of the start compared with the VO (default: 200 ms)." },
  ParamMaxAnticipationAtSceneChange : { Value : 250, Unit : "ms", Description :
    "Maximum anticipation when the start is on the edge of a scene change " +
    "zone (the scene change plus its safety zone after it), where Sticky " +
    "blank puts a start it finds up to 50 ms after it. Example: scene " +
    "change at 10.000 s, zone of 125 ms, VO line at 10.350 s: a start at " +
    "10.125 s, 225 ms early, is accepted (default: 250 ms)." },
  ParamMinOverlap : { Value : 300, Unit : "ms", Description :
    "A VO line counts as translated by the subtitle when they overlap by " +
    "at least this much, or by half the VO line (default: 300 ms)." },

  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var start = CurrentSub.Start;
    var vo = this.FirstVO(start, CurrentSub.Stop);
    if (vo == null) {
      return "";
    }
    // A VO line split over several subtitles: only the first one starts
    // with the VO line.
    if (PreviousSub && this.Translates(PreviousSub.Start, PreviousSub.Stop, vo)) {
      return "";
    }
    var d = start - vo.start;
    if (d > this.ParamMaxDelay.Value) {
      return "starts " + d + " ms after the VO (" + this.ParamMaxDelay.Value + " max)";
    }
    // Starting during the previous VO line is not anticipating: the
    // subtitle also translates the end of that line.
    if (-d > this.ParamMaxAnticipation.Value && !this.InsideVO(start)) {
      if (!this.OnSceneChangeEdge(start)) {
        return "starts " + (-d) + " ms before the VO (" + this.ParamMaxAnticipation.Value + " max)";
      }
      if (-d > this.ParamMaxAnticipationAtSceneChange.Value) {
        return "starts " + (-d) + " ms before the VO (" +
          this.ParamMaxAnticipationAtSceneChange.Value + " max at a scene change)";
      }
    }
    return "";
  },

  // Report only: no FixError, so the error list marks its errors MANUAL.

  // First VO line (by time) translated by [start, stop], or null.
  // Values are copied at once: VSSCore reuses its subtitle objects.
  FirstVO : function(start, stop) {
    var n = VSSCore.GetVOCount ? VSSCore.GetVOCount() : 0;
    if (n == 0) {
      return null;
    }
    // First VO line ending after start (binary search, VO sorted by time).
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
      var vo = { start : vs, stop : ve };
      if (this.Translates(start, stop, vo)) {
        return vo;
      }
    }
    return null;
  },

  // Is the start on the edge of the zone after a scene change (scene change
  // + its stop offset, 1 ms tolerance as in Sticky blank)?
  OnSceneChangeEdge : function(start) {
    var sc = SceneChange.GetPrevious(start);
    return sc >= 0 && Math.abs(start - (sc + SceneChange.StopOffset)) <= 1;
  },

  // Is the time inside a VO line?
  InsideVO : function(t) {
    var n = VSSCore.GetVOCount();
    var lo = 0, hi = n;
    while (lo < hi) {
      var mid = (lo + hi) >> 1;
      if (VSSCore.GetVOAt(mid).Stop <= t) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo < n && VSSCore.GetVOAt(lo).Start <= t;
  },

  // Does the subtitle [start, stop] translate (part of) the VO line?
  Translates : function(start, stop, vo) {
    var overlap = Math.min(stop, vo.stop) - Math.max(start, vo.start);
    return overlap > 0 && (overlap >= this.ParamMinOverlap.Value ||
      overlap * 2 >= vo.stop - vo.start);
  }
};
