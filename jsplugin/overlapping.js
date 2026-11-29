// Overlapping & minimum blank
// (christophe.paris <at> free.fr)
// ParamMode by Nathbot

VSSPlugin = {
  // ----- Plugin constant -----
  Name : 'Overlapping & minimum blank',
  Description : 'An error is detected when the subtitle overlap on next subtitle, or when the minimum blank (see global subtitle preferences) is not respected.',
  Color : 0xFF3737,
  Message : 'Overlap on next subtitle',

  // ----- Plugin parameters available from VSS GUI (name must start with "Param") -----
  ParamFixableOverlap : { Value : 100, Unit : 'ms', Description : 'The overlap must be inferior to this to be fixed automatically.'},
  ParamMode : { Value : 2, Unit : '(1/2/3)', Description : 'Mode 1: Split the overlap zone in two.\nMode 2: Change the current subtitle stop time.\nMode 3: Change the next subtitle start time.'},
  ParamDetection : { Value : "all", Unit : '(all/overlaps/blanks)', Description : 'Detection 1: detects overlaps and minimum blanks.\n2: detects only overlaps.\n3: detects only minimum blanks.'},

  // ----- HasError method called for each subtitle during the error checking -----
  // If there is an error on CurrentSub return a string containing the error description.
  // Otherwise return an empty string.
  // Don't forget that PreviousSub and NextSub can be null
  HasError : function(CurrentSub, PreviousSub, NextSub) {
    if (NextSub === null) {
      return '';
    }
    var OverlapInMs = NextSub.Start - CurrentSub.Stop;

    switch(this.ParamDetection.Value){
        case "overlaps": // only overlaps
            if (OverlapInMs >= 0) {
                return '';
            } else {
                return (-OverlapInMs) + 'ms overlap';
            }
        break;
        case "blanks":
            if (OverlapInMs >= VSSCore.MinimumBlank) {
                return '';
            } else if(OverlapInMs >= 0) {
                return 'blank is only ' + OverlapInMs + 'ms';
            }
        break;
        default: //normal mode
            if ((OverlapInMs >= 0) && (OverlapInMs >= VSSCore.MinimumBlank)) {
                return '';
            }
            if (OverlapInMs < 0) {
                return (-OverlapInMs) + 'ms overlap';
            }
            return 'blank is only ' + OverlapInMs + 'ms';
        break;
    }
    return '';
  },

  FixError : function(CurrentSub, PreviousSub, NextSub) {
    if (NextSub === null) {
      return '';
    }

    var OverlapInMs = NextSub.Start - CurrentSub.Stop;

    if (((OverlapInMs > 0) && (OverlapInMs > VSSCore.MinimumBlank)) ||
        (-OverlapInMs > this.ParamFixableOverlap.Value)) {
      return '';
    }

    // Fork: the new times are checked before they are set. Before, when the
    // next subtitle started less than the minimum blank after the start of
    // this one, mode 2 put this one's end before its start (mode 3 or 1 did
    // the same to the next one) and the file had a subtitle backwards. Now
    // such a fix is not done: the overlap stays, to be fixed by hand (moving
    // the other subtitle instead could put it after the one that follows).
    // Mode 1 may still shorten this subtitle alone, which cannot do that.
    // The next subtitle's start is not moved past the one after it either.
    var Blank = VSSCore.MinimumBlank;
    var Required = Blank - OverlapInMs;
    var StopFits = function(stop) { return stop > CurrentSub.Start; };
    var AfterNext = VSSCore.GetNext(NextSub);
    var StartFits = function(start) {
      return start < NextSub.Stop && (!AfterNext || start <= AfterNext.Start);
    };

    switch(this.ParamMode.Value){
        case 1:
            // Fix the overlap by dividing it by 2
            var MiddlePoint = (CurrentSub.Stop + (OverlapInMs / 2));
            var NewStop = MiddlePoint - (Blank / 2);
            if (StopFits(NewStop) && StartFits(NewStop + Blank)) {
                CurrentSub.Stop = NewStop;
                NextSub.Start = NewStop + Blank;
            } else if (StopFits(NextSub.Start - Blank)) {
                CurrentSub.Stop = NextSub.Start - Blank;
            }
            break;

        case 2:
            // Fix the overlap by changing the stop time of the current subtitle
            if (StopFits(CurrentSub.Stop - Required)) {
                CurrentSub.Stop -= Required;
            }
            break;

        case 3:
            // Fix the overlap by changing the start time of the next subtitle
            if (StartFits(NextSub.Start + Required)) {
                NextSub.Start += Required;
            }
            break;

        default:
            ScriptLog('ParamMode = ' + this.ParamMode.Value + ' is not supported');
            break;
    }

    // Special case when OverlapInMs == 0
    // if (NextSub.Start == CurrentSub.Stop) {
            // NextSub.Start += 1;
    // }
  }
};
