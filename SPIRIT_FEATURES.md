# Spirit features not found elsewhere

This fork is based on VisualSubSync 2.0.0.0 (fansubbers.gr edition), itself
derived from VisualSubSync Enhanced (Red5goahead) and the original
VisualSubSync (Christophe Paris). The Spirit edition of VisualSubSync
(September 2020) added a few things that neither Enhanced nor VSS 2 provides.
They are being ported into this fork.

Already present in VSS 2, so not ported from Spirit: "Find scene change in
selection", "Insert file", opening and saving WebVTT (.vtt) files.

Dropped on purpose: Spirit's "Scan for scene changes" (Bogus / Missing
window) and "Generate scene change file" (keyframes only), both far less
accurate than "Extract precise scene change"; the "Codecs installation" help
page.

## Core (executable)

| Feature | Description | Status |
|---|---|---|
| Grammar check with Antidote | Sends the subtitle text to Antidote (Druide), then reads the corrections back without touching the timings | On hold |
| `VSSCore.RsTargetIndex` | Reading speed target exposed to plugins (RS table 20 / 26.95 / 30.95 / 34.95), used by `common.js` `getTargetDuration` and `speed.js` | In progress |
| `VSSCore.IsUnicode` | Tells plugins whether the subtitle is Unicode, used by `typography.js` and `action_text_tools.js` | In progress |

## Presets

| Feature | Description | Status |
|---|---|---|
| SW presets | 12 presets: SW2, SW3 and SW4, each in UK (25 fps) and US (23.976 fps), English and French | In progress |

## Error checking plugins

| Plugin | Description | Status |
|---|---|---|
| `anti_blink.js` | Two or three subtitles inside a short interval (blinking effect) | In progress |
| `case.js` | Uppercase versus punctuation | In progress |
| `dialog.js` | Detects and fixes dialogue problems | In progress |
| `filter_inside.js` | Subtitles too close to a "Filter inside subtitle" zone | In progress |
| `line.js` | Too many lines, needless line breaks, lines too long (characters or pixels), bad splits | In progress |
| `scene_change.js` | Detects and fixes subtitles overlapping a scene change | In progress |
| `series_of_fast_subtitles.js` | Two fast subtitles in a row | In progress |
| `series_of_scene_changes.js` | Subtitles spanning more than a given number of scene changes | In progress |
| `spelling_common_errors_french.js` | Common French spelling mistakes | In progress |
| `sticky_blank.js` | Sticky blank between subtitles and scene changes | In progress |
| `tag.js` | Tag formatting | In progress |
| `typography.js` | Text checked against typography rules | In progress |
| `speed.js`, `duration.js`, `overlapping.js` | Spirit versions, with extra settings driven by the SW presets | In progress |

## General plugins and shared code

| Item | Description | Status |
|---|---|---|
| `common/common.js`, `common/difflib.js` | Shared helpers used by the Spirit plugins | In progress |
| `action_extend.js` | Extend a subtitle to a Perfect / Good / A bit fast reading speed | In progress |
| `action_frame_adjustment.js` | Frame-accurate time adjustment | In progress |
| `action_move_to_audio_cursor.js` | Move a subtitle to the audio cursor | In progress |
| `action_resync.js` | Resync actions | In progress |
| `action_split_at_cursor.js` | Split the text at the cursor | In progress |
| `action_text_tools.js` | Mask text, toggle case, toggle dialogue | In progress |
| `general_plugin.js` | Spirit columns (rating, pixels, blank), double-click snapping (start and stop) and scene change snapping on split. Spirit's code (from `jsplugin_enhanced+spirit.zip`): Rating, Pixels and Blank as `column_*.js`, `OnRangeStartDblClick` / `OnRangeStopDblClick` / `OnSplitSubtitle` (scene change part) in the fork's `general_plugin.js` | Done |

## Dictionary

| Item | Description | Status |
|---|---|---|
| `fr-moderne` | Modern French Hunspell dictionary (Spirit ships v5.6). Kept, and **Grammalecte 7.7** (`fr-classique`) added as the default French dictionary: the moderne variant no longer exists | Done |

## Credits

Christophe Paris (VisualSubSync), Red5goahead (Enhanced), fansubbers.gr
(VSS 2), Spirit. Licensed under the GNU GPL v2.
