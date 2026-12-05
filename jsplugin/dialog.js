// Dialog plugin for VisualSubSync
// Spirit <hiddenspirit (at) gmail.com>
//

LoadScript("common/common.js");
LoadScript("common/difflib.js");

VSSPlugin = {
  // Plugin constants
  Name : "Dialog",
  Description : "Detects and fixes dialog problems.",
  Color : 0x37ffff,
  Message : "Dialog",

  Messages : [
    "single-line",
    "multi-line",
    "malformed",
  ],

  // HasError method called for each subtitle during the error checking
  // If there is an error on CurrentSub
  // return a string containing the error description.
  // Otherwise return an empty string.
  // Don't forget that PreviousSub and NextSub can be null.
  HasError : function(CurrentSub, PreviousSub, NextSub) {
    var error = this.CheckDialog(CurrentSub);

    if (error) {
        return this.Messages[error - 1];
    }

    return "";
  },

  // Fork: a dash on one line of two only. One speaker with a dash too many,
  // or two speakers with a dash missing: nothing in the text says which, so
  // it is reported, not fixed (MANUAL badge, Fix all leaves it). On one
  // line the fix is sure: two speakers are put on two lines, one speaker
  // loses the dash.
  CanFixError : function(CurrentSub, PreviousSub, NextSub) {
    return this.CheckDialog(CurrentSub) == 1;
  },

  FixError : function(CurrentSub, PreviousSub, NextSub) {
    var error = this.CheckDialog(CurrentSub);

    // Fork: see CanFixError
    if (error != 1) {
        return;
    }

    switch (error) {
        case 1: // Single-line
            var newText = Common.getSplittedText(CurrentSub.Text);

            if (CurrentSub.Text != newText) {
                CurrentSub.Text = newText;
                break;
            }

        case 2: // Multi-line
            CurrentSub.Text = difflib.updateText(
                CurrentSub.Text,
                CurrentSub.StrippedText,
                CurrentSub.StrippedText.replace(/^\s*[\-–—]\s*/, ""));
            break;

        case 3: // Malformed
            // Fork: Greek writes the dialogue dash with no space ("-Έλα.").
            var lang = "";
            try {
                lang = String(VSSCore.GetTargetLanguage()).toUpperCase();
            } catch (e) {
            }
            CurrentSub.Text = difflib.updateText(
                CurrentSub.Text,
                CurrentSub.StrippedText,
                (lang == "EL" ? "-" : "- ") + CurrentSub.StrippedText);
    }
  },

  CheckDialog : function(CurrentSub) {
    var lines = Common.getLines(CurrentSub.StrippedText);
    var numLines = lines.length;
    var isDialog1 = Common.isDialog(lines[0]);

    if (numLines == 1) {
        if (isDialog1) {
            return 1;       // Single-line
        }
    } else if (numLines == 2) {
        var isDialog2 = Common.isDialog(lines[1]);

        if (isDialog1) {
            if (!isDialog2) {
                return 2;   // Multi-line
            }
        } else if (isDialog2) {
            return 3;       // Malformed
        }
    }

    return 0
  }
}
