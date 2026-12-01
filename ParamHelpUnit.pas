unit ParamHelpUnit;

// Fork: clearer explanations of check settings, kept in the app so the check
// files (*.js) stay as their authors wrote them. Each text replaces the
// setting's description in memory when the check is loaded: its first line is
// the short name shown in the settings list, a blank line, the explanation,
// then the choices ("value = name") with the same values as the check file.
// Only settings whose own description was unclear, wrong or missing are in
// PARAM_HELP; PARAM_LABEL only gives a short name to the long clear ones.

interface

function ClearParamDescription(const PluginName, ParamName : WideString;
  var Description : WideString) : Boolean;

implementation

uses SysUtils;

type
  TParamHelp = record
    Plugin, Param, Text : string;
  end;

const
  NL = #10;
  PARAM_HELP : array[0..47] of TParamHelp = (
    // ----- Anti-Blink -----
    (Plugin: 'Anti-Blink'; Param: 'ParamInterval2Subs'; Text:
      'Two subtitles: shortest span' + NL + NL +
      'Flags a subtitle when it and the next one, from its start to the end of ' +
      'the next one, last less than this in all: two subtitles flashing by that ' +
      'fast look like blinking. Example with 2200 ms: 10.0 s to 11.0 s, then ' +
      '11.1 s to 12.0 s (2 s in all) is flagged.'),
    (Plugin: 'Anti-Blink'; Param: 'ParamInterval3Subs'; Text:
      'Three subtitles: shortest span' + NL + NL +
      'Flags a subtitle when the previous one, it and the next one, from the ' +
      'start of the previous one to the end of the next one, last less than ' +
      'this in all. Example with 5000 ms: three subtitles in 4.5 s are flagged.'),

    // ----- Duration -----
    (Plugin: 'Duration'; Param: 'ParamStrictMinDuration'; Text:
      'Error when shorter than' + NL + NL +
      'A subtitle shown for less than this is an error. The fix lengthens it to ' +
      'the minimum duration of the preset (General tab) or of Preferences, not ' +
      'to this value.'),
    (Plugin: 'Duration'; Param: 'ParamStrictMaxDuration'; Text:
      'Error when longer than' + NL + NL +
      'A subtitle shown for more than this is an error. The fix shortens it to ' +
      'this value. While this check is on, the fixes that lengthen a subtitle ' +
      '(Speed, Sticky blank, double-click on its end) never go past it, nor past ' +
      'the maximum duration of the preset or of Preferences, and Safe merge ' +
      'never suggests a longer merge.'),
    (Plugin: 'Duration'; Param: 'ParamMaxStartMove'; Text:
      'Start may move earlier by up to' + NL + NL +
      'When the fix lengthens a too short subtitle and its end cannot go further ' +
      '(next subtitle, scene change), it may also start it up to this much ' +
      'earlier, never over the previous subtitle or a scene change. 0: the start ' +
      'never moves.'),
    (Plugin: 'Duration'; Param: 'ParamDetectionLevel'; Text:
      'Also flag the acceptable limits' + NL + NL +
      'Besides the errors above, a subtitle can be flagged "ACCEPTABLE" when it ' +
      'is shorter than the minimum duration or longer than the maximum duration ' +
      'of the preset (General tab) or of Preferences. Long ones are flagged at ' +
      'levels 1, 2 and 3. A short one is "stuck" when the next subtitle or a ' +
      'scene change leaves no room to lengthen it.' + NL +
      '0 = Never (default)' + NL +
      '1 = Short ones unless stuck' + NL +
      '2 = Short ones unless stuck against a scene change' + NL +
      '3 = Always'),
    (Plugin: 'Duration'; Param: 'ParamTolerance'; Text:
      'Room needed (levels 1 and 2)' + NL + NL +
      'At detection levels 1 and 2, a short subtitle that can be lengthened by ' +
      'this much or less is not flagged. With 1 ms: only when there is no room ' +
      'at all.'),

    // ----- Line -----
    (Plugin: 'Line'; Param: 'ParamMaxPerLine'; Text:
      'Max characters, one-line subtitle' + NL + NL +
      'A subtitle on one line longer than this is flagged "ACCEPTABLE" up to the ' +
      'strict maximum below, and as an error beyond it. The fix puts it on two ' +
      'lines. On Italian projects with ITASA - Row splitter on, this and the ' +
      'strict maximum are Row splitter''s maximum per line.'),
    (Plugin: 'Line'; Param: 'ParamStrictMaxPerLine'; Text:
      'Max characters per line' + NL + NL +
      'No line of a subtitle on two lines or more may be longer than this. It is ' +
      'also the limit beyond which a one-line subtitle is an error.'),
    (Plugin: 'Line'; Param: 'ParamMaxPixelsPerLine'; Text:
      'Max width, one-line subtitle' + NL + NL +
      'As the maximum characters of a one-line subtitle, measured in pixels with ' +
      'the font below. Used by the pixel modes (2 and 3) only.'),
    (Plugin: 'Line'; Param: 'ParamStrictMaxPixelsPerLine'; Text:
      'Max width per line' + NL + NL +
      'As the maximum characters per line, measured in pixels with the font ' +
      'below. Used by the pixel modes (2 and 3) only.'),
    (Plugin: 'Line'; Param: 'ParamUnbalancedLinesRatio'; Text:
      'Unbalanced lines under' + NL + NL +
      'Flags a subtitle when its shorter line is less than this percentage of its ' +
      'longer line. Example with 12.5 %: "If / you want to come with us tonight, ' +
      'say so." (2 characters against 40). 0: off.'),
    (Plugin: 'Line'; Param: 'ParamNoNeedForTwoLines'; Text:
      'No need for two lines' + NL + NL +
      'Flags a subtitle on two lines (or more) that would fit on one line. ' +
      'Dialogues are never flagged. With 1, "I''m here / and I''m staying" is ' +
      'flagged but "I''m here. / And I''m staying." is not; with 2, both are.' + NL +
      '0 = Off' + NL +
      '1 = When the sentence is cut (default)' + NL +
      '2 = Always'),
    (Plugin: 'Line'; Param: 'ParamTwoLinesException'; Text:
      'Never "no need for two lines" when' + NL + NL +
      'A subtitle containing this text is never flagged "no need for two lines". ' +
      'It is a regular expression: the default one matches the sous-titres.eu ' +
      'credit. Empty: no exception.'),
    (Plugin: 'Line'; Param: 'ParamDetectBadSplits'; Text:
      'Flag bad line breaks' + NL + NL +
      'Flags a subtitle whose first line ends with a word that should not end a ' +
      'line, such as an article, a pronoun or a conjunction: "I think that / you ' +
      'are right", "Je pense que / tu as raison". The word list follows the ' +
      'language below.' + NL +
      '0 = Off (default)' + NL +
      '1 = On'),
    (Plugin: 'Line'; Param: 'ParamSafeSplit'; Text:
      'Careful line breaks only' + NL + NL +
      'How the fix puts a too long line on two lines. It always prefers a ' +
      'punctuation mark (comma, full stop...). With 0, if there is none, it ' +
      'splits at the most balanced place that does not end the first line with ' +
      'a word like "the" or "que". With 1, it then leaves the line for you to ' +
      'split.' + NL +
      '0 = Also without punctuation (default)' + NL +
      '1 = Only at a punctuation mark'),
    (Plugin: 'Line'; Param: 'ParamLanguage'; Text:
      'Language of the word lists' + NL + NL +
      'Which list of words that should not end a line is used to place and to ' +
      'check line breaks (English: that, the, of...; French: que, le, de...).' + NL +
      'auto = From the text of the subtitles (default)' + NL +
      'en = English' + NL +
      'fr = French' + NL +
      'none = No list'),

    // ----- Overlapping & minimum blank -----
    (Plugin: 'Overlapping & minimum blank'; Param: 'ParamFixableOverlap'; Text:
      'Fix overlaps up to' + NL + NL +
      'Fix and Fix all only correct an overlap of this much or less. A bigger ' +
      'one is left for you: one of the two timings is probably wrong. Blanks ' +
      'that are too short are always fixed.'),
    (Plugin: 'Overlapping & minimum blank'; Param: 'ParamMode'; Text:
      'How the fix makes room' + NL + NL +
      'What the fix moves to leave the minimum blank between the two subtitles.' + NL +
      '1 = Both move, half each' + NL +
      '2 = The first subtitle ends earlier (default)' + NL +
      '3 = The next subtitle starts later'),
    (Plugin: 'Overlapping & minimum blank'; Param: 'ParamDetection'; Text:
      'What is flagged' + NL + NL +
      'Overlap: a subtitle still on screen when the next one starts. Blank too ' +
      'short: the gap between them is smaller than the minimum blank of the ' +
      'preset or of Preferences.' + NL +
      'all = Overlaps and blanks too short (default)' + NL +
      'overlaps = Overlaps only' + NL +
      'blanks = Blanks too short only'),

    // ----- Scene change -----
    (Plugin: 'Scene change'; Param: 'ParamToleranceLevel'; Text:
      'When to flag' + NL + NL +
      'Flags a subtitle that starts or ends inside the safety zone of a scene ' +
      'change (the start and stop offsets of the preset or of Preferences). ' +
      'Levels 1 and 2 flag it only if, once moved out of the zone, it stays ' +
      'above the minimum duration and under the reading speed given.' + NL +
      '0 = Always (default)' + NL +
      '1 = If it stays under RS 35 (not TOO FAST)' + NL +
      '2 = If it stays under RS 31'),

    // ----- Series of fast subtitles -----
    (Plugin: 'Series of fast subtitles'; Param: 'ParamMode'; Text:
      'Speed of the two subtitles' + NL + NL +
      'Flags two subtitles in a row that are both fast, with a short blank ' +
      'between them: the viewer has no time to catch up.' + NL +
      '1 = Both TOO FAST (RS 35 and more)' + NL +
      '2 = Both at least Fast, acceptable (RS 31 and more) (default)' + NL +
      '3 = Both at least A bit fast (RS 27 and more)'),
    (Plugin: 'Series of fast subtitles'; Param: 'ParamIntervalMax'; Text:
      'Only when the blank is at most' + NL + NL +
      'Two fast subtitles further apart than this are not flagged.'),

    // ----- Series of scene changes -----
    (Plugin: 'Series of scene changes'; Param: 'ParamMaxSceneChanges'; Text:
      'Max scene changes in a subtitle' + NL + NL +
      'Flags a subtitle that stays on screen across more than this many scene ' +
      'changes.'),

    // ----- Speed -----
    (Plugin: 'Speed'; Param: 'ParamMode'; Text:
      'What is measured' + NL + NL +
      'RS: the reading speed index of the SW presets, from the length and the ' +
      'duration of the subtitle (scale in the Lengthening target tab). CPS: ' +
      'characters per second.' + NL +
      '1 = RS only (default)' + NL +
      '2 = CPS only' + NL +
      '3 = RS and CPS'),
    (Plugin: 'Speed'; Param: 'ParamMinRsLevel'; Text:
      'Minimum RS detection level' + NL + NL +
      'Flags a subtitle that stays on screen too long for its text (reading ' +
      'speed under the level chosen); the fix shortens it. A subtitle that lasts ' +
      'the minimum duration (Preferences or preset) or less is never flagged, ' +
      'since it cannot be shorter: "OK" would need 0.9 s for RS 5, the minimum ' +
      'is 1 s.' + NL +
      '0 = Disabled' + NL +
      '1 = TOO SLOW (default)' + NL +
      '2 = Slow, acceptable' + NL +
      '3 = A bit slow' + NL +
      '4 = Good'),
    (Plugin: 'Speed'; Param: 'ParamMinCps'; Text:
      'Too slow under' + NL + NL +
      'In the CPS modes (2 and 3): a subtitle under this many characters per ' +
      'second is too slow. A subtitle that lasts the minimum duration or less ' +
      'is never flagged.'),
    (Plugin: 'Speed'; Param: 'ParamMaxCps'; Text:
      'Too fast over' + NL + NL +
      'In the CPS modes (2 and 3): a subtitle over this many characters per ' +
      'second is too fast.'),
    (Plugin: 'Speed'; Param: 'ParamOptimize'; Text:
      'Note subtitles that could be timed better' + NL + NL +
      'Flags subtitles that are not errors but whose end could move to reach the ' +
      'lengthening target. "optimizable: +0.5 s": it could stay 0.5 s longer ' +
      'on screen (there is room before the next subtitle and the next scene ' +
      'change). "optimizable: -0.3 s": it stays longer than needed. The fix ' +
      'moves the end.' + NL +
      '0 = Off (default)' + NL +
      '1 = Could stay longer' + NL +
      '2 = Could be shorter' + NL +
      '3 = Both'),
    (Plugin: 'Speed'; Param: 'ParamMaxStartMove'; Text:
      'Start may move earlier by up to' + NL + NL +
      'When the fix lengthens a too fast subtitle and its end cannot go further, ' +
      'it may also start it up to this much earlier, never over the previous ' +
      'subtitle or a scene change. 0: the start never moves.'),
    (Plugin: 'Speed'; Param: 'ParamBreakSceneChanges'; Text:
      'Go past a scene change if still too fast' + NL + NL +
      'The fix lengthens a too fast subtitle up to the next scene change at most. ' +
      'If it is still too fast after that, this lets it go past the scene ' +
      'change, as long as it does not touch the next subtitle and this really ' +
      'fixes it, and never longer than the maximum duration (the one of the ' +
      'Duration check when it is on and stricter). The subtitle then stays on screen when the image changes.' + NL +
      '0 = Off: stop at the scene change (default)' + NL +
      '1 = On'),
    (Plugin: 'Speed'; Param: 'ParamIgnoreLinesOf'; Text:
      'Skip subtitles of at most' + NL + NL +
      'Subtitles of this many characters or fewer (tags not counted) are not ' +
      'checked, e.g. "Oh." or "No" with 3. 0: every subtitle is checked.'),

    // ----- Sticky blank -----
    (Plugin: 'Sticky blank'; Param: 'ParamMode'; Text:
      'What is checked' + NL + NL +
      'Flags a gap so small that it looks like a mistake, and the fix closes it. ' +
      'Next subtitle: the end is a little before the minimum blank with the next ' +
      'subtitle; it is moved so the blank is exactly the minimum. Scene changes: ' +
      'the start is a little after the safety zone of a scene change, or the end ' +
      'a little before it; it is moved onto the zone. It does not lengthen a ' +
      'subtitle past the maximum duration (Preferences or preset, and the one of ' +
      'Duration when that check is on), nor make it too slow for the Speed check: ' +
      'the gap is then left as it is.' + NL +
      '1 = Next subtitle' + NL +
      '2 = Scene changes' + NL +
      '3 = Both (default)'),
    (Plugin: 'Sticky blank'; Param: 'ParamStartRange'; Text:
      'Start: gap up to' + NL + NL +
      'Scene changes: a start less than this after the safety zone of a scene ' +
      'change is moved back onto it.'),
    (Plugin: 'Sticky blank'; Param: 'ParamStopRange'; Text:
      'End: gap up to' + NL + NL +
      'An end less than this before the minimum blank with the next subtitle, or ' +
      'before the safety zone of a scene change, is moved onto it. Example with ' +
      '100 ms and a minimum blank of 120 ms: a blank of 180 ms becomes 120 ms.'),
    (Plugin: 'Sticky blank'; Param: 'ParamTolerance'; Text:
      'Ignore gaps of at most' + NL + NL +
      'Gaps of this size or smaller are not flagged.'),

    // ----- Tag -----
    (Plugin: 'Tag'; Param: 'ParamAsteriskOnMaskedText'; Text:
      'Comments in braces need *' + NL + NL +
      'In SSA/ASS subtitles, text in braces that is not a real tag (a comment) ' +
      'must start with an asterisk so that players hide it: "{\note}" becomes ' +
      '"{\*note}".' + NL +
      '0 = Off' + NL +
      '1 = On (default)'),

    // ----- Typography -----
    (Plugin: 'Typography'; Param: 'ParamUnicodeTypography'; Text:
      'Typographic characters (UTF-8)' + NL + NL +
      'When the subtitle file is saved as UTF-8: asks for the typographic ' +
      'characters (curly apostrophe, one-character ellipsis, curly or French ' +
      'quotes, en dash for dialogues, no-break spaces in French). Off, or in ' +
      'another encoding: the plain ones.' + NL +
      '0 = Off' + NL +
      '1 = On (default)'),
    (Plugin: 'Typography'; Param: 'ParamUseNarrowNoBreakSpace'; Text:
      'Narrow no-break spaces (French)' + NL + NL +
      'French, UTF-8 files: before ? ! ; and inside French quotes, a narrow ' +
      'no-break space; off: a normal no-break space.' + NL +
      '0 = Off' + NL +
      '1 = On (default)'),
    (Plugin: 'Typography'; Param: 'ParamTwoConsecutiveHyphens'; Text:
      'Allow "--" (English)' + NL + NL +
      'Allows two hyphens "--" to mark an interrupted sentence in English, ' +
      'instead of flagging them.' + NL +
      '0 = Off (default)' + NL +
      '1 = On'),

    // ----- ITASA (their files have no description) -----
    (Plugin: 'ITASA - Common errors'; Param: 'ParamDisableCheckAccentedLetter'; Text:
      'Accented letters' + NL + NL +
      'The old ITASA rule writes accented letters as the letter and an ' +
      'apostrophe (E'' instead of the accented E).' + NL +
      '0 = Flag them, fix: the old way' + NL +
      '1 = Leave them (default)' + NL + NL +
      'While this check is on, Typography does not run on Italian projects: ' +
      'it adds characters this check removes or turns into "^".'),
    (Plugin: 'ITASA - Row splitter'; Param: 'ParamMaxPerRiga'; Text:
      'Max characters per line' + NL + NL +
      'No line may be longer than this; a longer one is split. On Italian ' +
      'projects, the Line check takes this maximum too, for one line and for ' +
      'two, so the two checks never undo each other.'),
    (Plugin: 'ITASA - Row splitter'; Param: 'ParamMinPerRiga'; Text:
      'Split one-line subtitles over' + NL + NL +
      'A subtitle on one line with more characters than this is put on two ' +
      'lines, even when it is under the maximum per line. A subtitle on two lines ' +
      '(not a dialogue) with this many characters or fewer is put back on one ' +
      'line.'),
    (Plugin: 'ITASA - Row splitter'; Param: 'ParamMaxSbilancia'; Text:
      'Max difference between the lines' + NL + NL +
      'When a line is split, the two lines may differ in length by this many ' +
      'characters at most.'),

    // ----- Greek (only the settings the fork changed) -----
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamCheckLineLength'; Text:
      'Line length' + NL + NL +
      'Flags a line longer than the maximum below, or more than 2 lines. It ' +
      'cannot fix them. On Greek projects, while this is on, the Line check ' +
      'takes the same maximum, for one line and for two, and fixes them.' + NL +
      '0 = Off' + NL +
      '1 = On (default)'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamMaxCharsPerLine'; Text:
      'Max characters per line' + NL + NL +
      'The maximum of the line length check above (42 by default, the ' +
      'fansubbers.gr rule). On Greek projects, the Line check follows it.'),

    // ----- Case -----
    (Plugin: 'Case'; Param: 'ParamErrorOnAcronymPlural'; Text:
      'Flag acronyms ending in "s"' + NL + NL +
      'Flags an acronym followed by a lowercase "s" as a case error: "PAs" is ' +
      'taken for "Pas".' + NL +
      '0 = Off (default)' + NL +
      '1 = On'),

    // ----- Filter inside -----
    (Plugin: 'Filter inside'; Param: 'ParamMaxRsLevel'; Text:
      'Fastest result allowed' + NL + NL +
      'The fix moves the subtitle off a scene change that falls just inside it. ' +
      'It does so only if the subtitle is not faster than this level afterwards.' + NL +
      '0 = No limit' + NL +
      '1 = Fast, acceptable (default)' + NL +
      '2 = A bit fast' + NL +
      '3 = Good' + NL +
      '4 = Perfect')
  );

// Settings whose own description is clear but too long to be their name in
// the settings list: a short name, then their own description.
type
  TParamLabel = record
    Plugin, Param, Lbl : string;
  end;

const
  PARAM_LABEL : array[0..28] of TParamLabel = (
    (Plugin: 'Duration'; Param: 'ParamBreakSceneChanges'; Lbl: 'Go past a scene change if needed'),
    (Plugin: 'Filter inside'; Param: 'ParamLimitStartDelay'; Lbl: 'Scene change just after the start'),
    (Plugin: 'Filter inside'; Param: 'ParamMaxStartAdvance'; Lbl: 'Start may move earlier by up to'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamCheckLastCharComma'; Lbl: 'Comma at the end'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamCheckSpaceAfterDash'; Lbl: 'Space after the dialogue dash'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamCheckBlancEnd'; Lbl: 'Punctuation mark at the end'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamCheckStartWithCapital'; Lbl: 'Capital letter at the start'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamCheckLineLength'; Lbl: 'Line length'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamCheckQuoteBalance'; Lbl: 'Unbalanced quotation marks'),
    (Plugin: 'Fansubbers.gr Greek typography'; Param: 'ParamMaxCharsPerLine'; Lbl: 'Max characters per line'),
    (Plugin: 'Safe merge'; Param: 'ParamMaxGap'; Lbl: 'Max blank between the two'),
    (Plugin: 'Safe merge'; Param: 'ParamMaxRs'; Lbl: 'Too fast from'),
    (Plugin: 'Safe merge'; Param: 'ParamMinDuration'; Lbl: 'Too short under'),
    (Plugin: 'Safe merge'; Param: 'ParamMaxPerLine'; Lbl: 'Max characters per line'),
    (Plugin: 'Safe merge'; Param: 'ParamRegroup'; Lbl: 'Also whole sentences'),
    (Plugin: 'Style: French'; Param: 'ParamStutters'; Lbl: 'Stutters'),
    (Plugin: 'Style: French'; Param: 'ParamInterjections'; Lbl: 'Interjections (hum, euh)'),
    (Plugin: 'Style: French'; Param: 'ParamTics'; Lbl: 'Verbal tics'),
    (Plugin: 'Style: French'; Param: 'ParamWrittenRegister'; Lbl: 'Written wording'),
    (Plugin: 'Style: French'; Param: 'ParamRepetitions'; Lbl: 'Same word 3 times'),
    (Plugin: 'Style: French'; Param: 'ParamQuotes'; Lbl: 'Elision before a quotation mark'),
    (Plugin: 'Style: French'; Param: 'ParamItalics'; Lbl: 'Italics changing mid-sentence'),
    (Plugin: 'Style: French'; Param: 'ParamItalicsMaxGap'; Lbl: 'Italics: only with a blank under'),
    (Plugin: 'Tu / vous: French'; Param: 'ParamScenePause'; Lbl: 'New scene after a pause of'),
    (Plugin: 'Tu / vous: French'; Param: 'ParamServiceScenes'; Lbl: 'Also in service scenes'),
    (Plugin: 'VO timing'; Param: 'ParamMaxDelay'; Lbl: 'Start late by at most'),
    (Plugin: 'VO timing'; Param: 'ParamMaxAnticipation'; Lbl: 'Start early by at most'),
    (Plugin: 'VO timing'; Param: 'ParamMaxAnticipationAtSceneChange'; Lbl: 'Start early at a scene change'),
    (Plugin: 'VO timing'; Param: 'ParamMinOverlap'; Lbl: 'Min overlap with the VO line')
  );

function ClearParamDescription(const PluginName, ParamName : WideString;
  var Description : WideString) : Boolean;
var i : Integer;
begin
  for i := Low(PARAM_HELP) to High(PARAM_HELP) do
    if SameText(PARAM_HELP[i].Plugin, PluginName) and
      SameText(PARAM_HELP[i].Param, ParamName) then
    begin
      Description := PARAM_HELP[i].Text;
      Exit(True);
    end;
  for i := Low(PARAM_LABEL) to High(PARAM_LABEL) do
    if SameText(PARAM_LABEL[i].Plugin, PluginName) and
      SameText(PARAM_LABEL[i].Param, ParamName) then
    begin
      Description := PARAM_LABEL[i].Lbl + NL + NL + Description;
      Exit(True);
    end;
  Result := False;
end;

end.
