# VisualSubSync_Baguette

**VisualSubSync_Baguette** is a free subtitle editor for Windows, made for translating and timing subtitles, with help from an AI if you want it.

En français : [README_FR.md](README_FR.md).

Each line of the original version (VO) is shown next to the subtitle you are translating, and the AI can suggest a translation, a shorter version or a proofread that follows the rules of your preset. You decide: nothing changes until you apply a suggestion. For timing, the sound of the video is drawn as a curve (the "waveform"): you see where each line starts and ends, select it with the mouse, and the video plays in sync. Then the program checks every subtitle against subtitling norms (reading speed, line length, gaps, scene changes) and fixes what it can by itself. It is made for translators and subtitlers who time their own subtitles, from a single film to a whole series.

## What it can do

- **Translation**: the original version (VO) is shown next to each subtitle, and "Translate" builds a new file from the VO's timings for you to translate. A **translation memory** keeps your terminology, acronyms, names, places and past translations, per series. The VO's hearing-impaired descriptions can be removed in one go.
- **AI help**, in the AI panel, next to the subtitles or in its own window, with your own **Claude** or **ChatGPT** subscription, a **local AI** running on your PC (Ollama, LM Studio...) or an API key: one **Translate / check** tab to translate, shorten, proofread, check the names and terms, tu / vous and the wordplay, on one subtitle (several proposals to choose from), a selection or the whole episode. The AI follows the rules of your preset and can first read the whole episode to learn the story, the characters and who says tu or vous to whom; the VO with its SDH tells it who speaks. Answers are proposals: nothing changes until you apply one, and a proposal only changes the text, never the timing (start, end) or the number of subtitles. The History gives the tokens of each request.
- **Timing to the sound**: the sound of the video is drawn as a curve (the waveform). You create a subtitle by selecting the speech, move its start and end with the mouse or the keyboard, play the selection, and the scene changes show as lines on the curve. The video plays in sync, in its own window or locked next to the subtitle list.
- **Scene changes**: detected from the whole video (with ffmpeg, or to the frame with flashes and light changes left out), and **Find scene change in selection** looks for one missing inside a subtitle. Starts and ends snap to them, and the checks know which subtitles cross a shot change.
- **A VO from the audio**: with no VO, a speech recognition model running on your PC (Cohere Transcribe 2.0, 14 languages, on the processor or a graphics card: NVIDIA, AMD or Intel) writes one from the audio of the video, text and timings, to read again. Downloaded from VSS when you first use it.
- **Quality checks and fixes**: more than twenty checks (reading speed, characters per second, line length, minimum and maximum duration, overlaps and minimum gap, scene changes, French typography and style, tu / vous...), most with a fix. Fix all corrects a whole file in one go, and the error list says for each error whether Fix all corrects it (**AUTO**) or leaves it to you (**MANUAL**).
- **Presets** for the norms you work with: the SW presets (UK / US, English / French), an ITASA preset (Italian) and a Greek preset are built in, and you can make your own in the preset manager.
- **Text tools**: spell check (also as you type), find and replace, typography for each language, styles, karaoke, split and merge.
- **Formats**: works on SRT, SSA / ASS files; a WebVTT, YouTube (SBV) or Netflix Timed Text (DFXP / TTML) file is converted to SRT. Save As writes SRT, SSA, ASS, WebVTT, Netflix Timed Text (DFXP), YouTube (SBV), CUE, CSV or plain text. The audio can be exported to WAV.
- **Extensible**: the checks and tools are JavaScript plugins that you can change or add to.

## Download and install

Get the latest version from the **Releases** page of this repository:

- **Setup** (`VisualSubSync_Baguette-<version>-Setup.exe`): installs for you only (no administrator rights) or for all users. Your settings and presets are kept in `%LOCALAPPDATA%\VisualSubSync_Baguette`.
- **Portable** (`VisualSubSync_Baguette-<version>-Portable.zip`): unzip it anywhere (a USB stick...) and run `VisualSubSync_Baguette.exe`. Settings are then kept next to the program.
- **Updating**: run the Setup of the new version, it installs over the old one and keeps your settings. For the portable version, copy the content of the new zip over your folder: your settings are kept.

Windows 10 / 11. Video playback uses the LAV filters shipped with the program. It installs and runs next to VSS 2, VSS Enhanced or VSS Spirit without sharing anything with them.

## Everything in version 0.9.0 beta

What this first release adds and fixes. From the next version on, the changes are listed in **[CHANGELOG.md](CHANGELOG.md)**.

First public release.

> **Beta.** Everything listed here is done and was tested, but it has not been used on many real projects yet. If something goes wrong, turn on the debug log (Preferences → General), reproduce the problem and attach the `debug.log` file to your bug report.

VisualSubSync_Baguette is **VisualSubSync 2.0.0.0** (fansubbers.gr) with the checks, presets and tools of the **VisualSubSync Spirit edition**, plus features of its own. Changes are described against VSS 2, the base. Where something comes from Spirit, or changes what Spirit did, it says so. The last group says what is new for you depending on where you come from: VSS 2, Spirit or Enhanced.

Tested before the release:
- an automatic campaign of checks and fixes: about 890 runs and 143,000 checks on subtitle files in French, English, Italian and Greek, with and without a video, with every built-in preset, five Fix all in a row each time;
- a test that clicks at random through the program, 2,500 actions;
- a test episode subtitled in French, Italian and Greek: with and without presets, switching presets, a preset of one's own, spelling, the 10 Save As types, and the AI with Claude and ChatGPT, with and without the context sheet.

### New features

#### From Spirit

- **Spirit's 12 checks**, with their settings: overlapping and minimum blank, scene change, filter inside, speed, series of fast subtitles, sticky blank, and more. VSS 2's 4 checks that did the same thing are hidden: Spirit's do the same work and more (unbalanced lines, subtitles that do not need two lines, badly placed tags, one scene change safety zone for every check...).
- **The SW2 / SW3 / SW4 presets** (UK / US × English / French).
- **Spirit's columns**: Rating, Pixels and Blank.
- **Spirit's double-click** on a subtitle's start or end on the waveform, and its scene change handling when splitting.
- **Spirit's Resync actions**: resync to another release of the video, earlier or later by one frame.

#### Greek and Italian in one program

- Enhanced starts with Italian settings (ITASA norms) and VSS 2 with Greek settings (fansubbers.gr). Each was set up for one language. Here both come as presets, next to the SW ones:
  - **`ITASA_IT`**: the settings Enhanced starts with;
  - **`VSS2_EL`**: the settings VSS 2 starts with (Greek check on, Line at 42 characters per line, Typography off, Greek dictionary).
  
  Your shortcuts and mouse settings are not in them.
- The Greek, Italian and French rules only run in their own language (see Improvements).

#### New in this fork

- **Transcribe the audio into a VO** (0.9.6): for a video with no VO, Cohere Transcribe 2.0 writes the VO from its audio, on your PC, in one of its 14 languages or several at once (1.0.1), keeping only some of them if wanted (1.0.2), and it becomes the VO of the project. From the AI panel, the Edit menu or Project Properties.
  - **Find who speaks** (1.0.0, a box to tick): VSS tells the voices apart and puts two short replies of two people in one subtitle with dashes; *Edit → Check the dialogues of the VO...* lists the ones to check.
  - **Subtitles from the VO** (1.0.0): a project with a VO and no subtitles can get them from it in one click, empty lines to translate or the text of the VO.
  - **The VO on the video** (1.0.0): while your subtitles are empty, the video shows the VO. With *View → Show the VO on the video (at the top)* (1.0.2), it stays at the top of the picture once your subtitles have text.
  - The engine (on the processor, or on a graphics card with 4 GB of memory: much faster) and the model (2.31 GB) are downloaded from VSS, after it says what your PC can run; they can be switched or deleted there, and uninstalling removes them.
  - About 20 seconds for a 45-minute episode on a recent high-end NVIDIA card, about 6 minutes on a recent 8-core processor, about 20 minutes on 4 slow cores, plus the time to read the audio from the video (a few seconds on a disk of the PC, longer on a network share). Needed: a graphics card with 4 GB of memory, or a processor with AVX2 and 8 GB of memory (details in [CHANGELOG.md](CHANGELOG.md), 1.0.0). Fewer than 3 words out of 100 wrong on English episodes: a draft to read again.
- **Scene changes to the frame, built in (scenecut)**, to choose in Preferences → WAV display. The ffmpeg method (from Enhanced, kept in VSS 2) stays the default: it is faster, but less precise.
  - Flashes, explosions and light changes are rejected, and nothing extra needs to be installed.
  - On a 43-minute test video, scenecut found the same 858 cuts as a reference OpenCV implementation, with far fewer false detections than the ffmpeg method.
  - The ffmpeg method now has a threshold you choose.
  - **Find scene change in selection** gets a minimum score you choose.
- **4 new checks**:
  - French style: stutters, hum/euh, lone interjections, verbal tics, written register...
  - tu / vous consistency;
  - VO timing;
  - safe merge: two subtitles of the same speaker that can be merged.
- **The Style fix can delete lone interjections** ("Hm.", "Euh..."), from the error list or with Fix errors on the selected subtitles. VSS lists them and asks first, and one undo brings them all back.
- **Preset manager**: create, duplicate, edit, import, export and delete presets.
  - The built-in presets are protected, and every preset declares its language.
  - The editor explains each setting in full, with an example where the check's own text was unclear.
  - What this version added to presets is under **Show advanced settings**, so by default the editor shows what a preset held before.
- **Lengthening target** for the Speed fix: any reading speed, or "at least a level". It is saved in the preset. Spirit only had 4 choices.
- **First start: your habits.** Spirit, VSS 2 and Enhanced set 4 settings differently: the lengthening target, the mouse wheel on the waveform, scene changes shown or not, and the Speed check.
  - VSS asks which edition you are used to, and one button sets all 4. Spirit's is marked as recommended if you do not know.
  - They are your own settings: a preset can override them while it is active.
  - To change them later: the "Spirit / VSS 2 / Enhanced..." button in Preferences.
- **Zoom as in a modern app**: Alt + mouse wheel over the list or the text boxes changes the size of the text, Shift + mouse wheel over the band above the list changes its size; a double-click on the line between two column titles, or right-click on the titles → *Size all columns to fit*: the columns at the size of their content, with no scroll bar.
- **Clean the SDH of the VO**: removes sound descriptions, speaker names, song lyrics and hearing-impaired dashes, and keeps a copy of the original.
- **AI with your own subscription**, in the AI panel:
  - **off by default**: nothing happens until you tick *Enable AI* and the AI to use in Preferences → AI (Claude, ChatGPT, API keys, server, each on its own). VSS never starts the program of an AI that is not ticked, not even to check the account;
  - the **AI** menu shows the panel, in its own window or anchored on the right of the main window, and opens the AI settings. The panel has 3 tabs: *Translate / check*, *Context* (the context sheet, with where its file is) and *History* (the requests to the AI, with their tokens, kept with the project); at its top, the state of the context sheet and of the VO SDH (*Load...*, or *From the video*); in its own window, the context sheet and the History can also be shown beside the tabs; the status bar says where the AI is ("AI: off", "AI: Claude ready", "AI: checking 41-80 of 885...");
  - use your **Claude** subscription (through Claude Code) or your **ChatGPT** subscription (through Codex), at no extra cost. You sign in and choose the model and the effort in Preferences → AI;
  - or use any **OpenAI-compatible server** (Ollama, LM Studio, OpenRouter...);
  - VSS 2's API keys (Claude, ChatGPT, Gemini) are still there, and now do all of this too. An API key is paid separately, per use, and is not included in the Claude or ChatGPT subscriptions;
  - VSS 2's **AI website** tab (a general chat that does not see the project) is off by default (Preferences → AI);
  - the Translate / check tab: 6 lines to tick (translate the VO, shorten, proofread, names and terms, tu / vous, wordplay), on one subtitle (several proposals), the selection or the whole episode, with an optional instruction ("more familiar", "he says vous to her"). tu / vous needs the VO SDH, and the AI then reads the whole episode. VSS asks before a request with no context sheet, and before a request that sends the whole episode (it uses a lot of tokens). There is no general chat: the AI only works on the subtitles;
  - **Get context** writes a context sheet for what you are translating:
    - the AI works out what it is, from the file names and the dialogue, or from what you tell it;
    - it reads the whole VO, the original VO with its speaker names, and the translation so far, and it searches the web;
    - the sheet, in plain text, covers the story, the characters, who says tu or vous to whom, and the names and terms;
    - it is saved with the project and used for every question after that;
  - the AI gets the rules of the loaded preset (line length and line break, reading speed, dialogue dashes, italics, typography), and the speaker names of the original VO around the subtitle;
  - answers come as proposals that you apply yourself, and nothing is sent unless you ask;
  - the AI never touches the timing: applying a proposal only changes the text of the subtitle, not its start or end, and adds, merges or removes no subtitle.
- **Debug log**, off by default (Preferences → General): it lists the actions, windows and error messages, with the code address of each error. Nothing is sent anywhere.

### Improvements

- **A preset no longer changes your own settings.** The settings you chose in Preferences are the base. A preset only changes what it sets, and only while it is active. With no preset ("Disable the preset (use the Preferences settings)", or a project without a preset), your own settings apply again, not those of the last preset loaded.
- **The language follows the preset.**
  - It comes from the preset, else from the project, else from the app.
  - The Greek, Italian and French rules only run for their own language. In VSS 2, the Italian ones already did, but the Greek one ran on every language.
  - The language also chooses:
    - the spelling dictionary;
    - the dictionary sites (WordReference, Glosbe);
    - the language the AI writes in;
    - the code page used to read a subtitle file that is not Unicode (Greek: 1253). A project opened with a Greek preset reads an old Greek ANSI file right, even when the project itself has no language.
- **Spelling dictionaries**:
  - the dictionary follows the language: a project, a new project or the app at startup that would use a dictionary of another language loads the language's one instead. That is the preset's if it is for that language; otherwise fr-classique for French, en_US for English, el_GR for Greek and it_IT for Italian;
  - a project's own choice for the right language is kept (fr_FR or fr-moderne instead of fr-classique, for example);
  - choosing a preset loads its dictionary, as in Spirit;
  - for French, **Grammalecte 7.7** (fr-classique) is the default. fr-moderne 5.6 (Spirit's) and fr_FR (VSS 2's) are still there;
  - VSS 2's dictionaries are installed with the program: Greek, Italian, French, German and English (UK, US, Australia, Canada).
- **The Italian checks and Spirit's no longer contradict each other.** On an Italian project:
  - Typography does not run (it runs only on French and English projects): ITASA - Common errors does the typography;
  - Line takes the line length of ITASA - Row splitter while that check is on;
  - the preset editor and Preferences show them greyed, with the reason, under an Italian heading.
- **Neither do the Greek check and Spirit's.** On a Greek project:
  - Typography does not run (it runs only on French and English projects): the Greek check does the typography;
  - Line follows the Greek line length (42 by default), and fixes what the Greek check only flags;
  - a Greek dialogue (`-Έλα.`, with no space after the dash) keeps one line per speaker, and Dialog adds the dash without a space.
- **Your VSS 2 / Enhanced presets**: importing one converts VSS 2's 4 hidden checks to the Spirit checks that replace them, with the same limits:
  - Too long line and Too many lines become Line;
  - Un-closed tags becomes Tag;
  - Flashing becomes Scene change;
  - Speed's ideal reading speed and its limit become the preset's lengthening target and maximum duration.
  
  The import shows what changes and why, and nothing is dropped without a word. **Export → For VSS 2 / Enhanced** gives you a file for VSS 2 and Enhanced again.
- **No more diagnostic file at every action:** VSS 2 always wrote one in `%TEMP%`. It is now the optional debug log.
- **Scripts that fail no longer break the others.** When a script gave VSS a value it could not take, the JavaScript engine broke (from VSS 2): every check and JS Tool after it gave access violations until VSS was restarted. The error now stops only that script, and is written in the log.

#### Spirit's checks and tools

- **SW presets**: the same values, each now with its language. Filter inside now flags errors from the same reading speed as the Speed check.
- **Filter inside fix**: it no longer delays a start by more than the preset's scene change filter (500 ms in the US presets, 480 ms in the UK ones). Otherwise it moves the start earlier, by up to 200 ms. Since 0.9.2 the fix is applied only when it removes the error (two scene changes close together: left as it is and marked MANUAL).
  - On a test video, this removed the 7 starts that came more than half a second after the line was spoken.
  - Setting `ParamLimitStartDelay` to 0 gives back Spirit's fix.
- **Duration check**: VSS 2's version, with Spirit's detection level and tolerance added. The SW presets use Spirit's level.
- **French common errors** only runs on French projects.
- **Scene change commands**: both are more accurate than the Spirit commands they replace (see Removed).
  - **Detect scene changes...** (Checks menu) works on the whole video, with ffmpeg and the threshold of your choice, or with the built-in scenecut.
  - **Find scene change in selection** (right-click on the waveform) finds a scene change missing inside a subtitle.

### Bug fixes

#### From VSS 2

- **Speed's Max start move came back at every Fix all.** With `ITASA_IT` (200 ms, as in Enhanced), a subtitle too fast to read started 200 ms earlier at each Fix all: after five, 1 s before the line. The limit now counts from the start before the first move. With a VO, the start also stays at most that much before the VO line, even after a restart.
- **The Greek check put a dialogue line in lowercase after an ellipsis** (`Εεε...` then `-Τα λέμε` gave `-τα λέμε`). A dialogue line is a new speaker, so it keeps its capital. A line without a dash still follows the rule.
- **Overlapping could make a subtitle end before it starts**, when the next subtitle started less than the minimum blank after it. The fix is now done only if both subtitles stay valid and in order. Otherwise the overlap stays, to be fixed by hand.
- **Set subtitle start time** (at the cursor) could make the previous subtitle end before it starts, when the cursor was before that subtitle's start.
- **Flashing** could set a start to -1 at the end of the video, or put a start after the end. Its fix now has the same conditions as its check.
- **ITASA - Common errors turned every letter that is not Italian into `^`** (`Vous ^tes`, `M^ller`).
  - The curly quotation marks, « », long dashes and no-break spaces are now turned into their plain version.
  - Other letters are reported, to be corrected by hand, and are no longer replaced.
- **Subtitles out of order after a script**: "Move current and next subtitles to audio cursor" with the cursor before the previous subtitle left the list out of order. The list is now sorted again, and Undo gives back the subtitles as they were.
- **Earlier sync and Later sync** (JS Tools) broke the JavaScript engine on a project without scene changes. They now move by one frame at 23.976 fps there.
- **An access violation when playing** right after the project properties were changed, while the video was not open again.
- **Scene changes**: an error message when the progress line said `time=N/A`, after which the progress window could not be closed.
- **Two subtitles with the same start and end times**: an edit could change the wrong one of the two.
- **Clear karaoke**: "Range check error".
- **Synch to cursor and the "move earlier" commands** could make a subtitle end before it starts.
- **File → Close**: Add subtitle and Save still worked after it ("Unable to write to").
- **Saving right after typing** (Ctrl+S just after a word) left the project marked as modified.
- **A project opened with "/" in its path** saved the paths of its files wrong. The next open could not find the waveform, the video or the subtitles.
- **Translation memory**: a term saved without a category in Terminology was never saved ("Something went wrong while saving").
- **Save As**:
  - WebVTT was saved with the `.sbv` extension;
  - Netflix (DFXP), YouTube (SBV) and WebVTT left out the changes not saved yet;
  - a name typed without an extension replaced an existing file without asking;
  - a Save As to another file marked the project as saved, so closing it lost the changes;
  - CUE turned the characters ANSI does not have (♪...) into "?".
- **External tools**: SubtitleEdit, ffmpeg and mkvmerge could fail to start when the program folder has a space in its path.
- **Choosing a preset with no project open** made the next project ask whether to save a file with no name.
- **Translate** to a new file whose name does not end with .srt, .ssa or .ass: the file was not written, but the project was switched to it.
- **Split subtitle** (into N files): its window and messages were in Greek.
- **The Greek typography plugin** ran on every language and broke French punctuation (`?` became `;`, `l'homme` became `l 'homme`).
- **Broken by the Unicode port**: the MP4 keyframes, the subtitle diff, the web pages and the web server.

#### From Spirit

- **Fixes that undid each other** at every Fix all:
  - Duration, Speed and Sticky blank. For example, a subtitle of 5.06 s was cut to 5 s, then lengthened again;
  - Speed no longer calls a subtitle of the minimum duration too slow;
  - Sticky blank no longer lengthens a subtitle past the maximum duration, or until it is too slow;
  - with some settings, Duration's "Go past a scene change" option and the Scene change and Filter inside checks;
  - no fix lengthens a subtitle past the maximum of the Duration check, when that is stricter than the general maximum duration.
- **Close scene changes (flashes, quick cuts)**: Scene change and Filter inside moved a subtitle past only one of them at each Fix all, so every Fix all moved it by one more shot (278.740, 278.875, 279.208 s...). One Fix all now goes all the way, and Speed (with "Break scene changes") agrees with them.
- **Scene change could make a subtitle end before it starts**, when one scene change was near its start and another near its end (1.000–1.300 s became 1.180–1.120 s). It is now left as it was, to be fixed by hand.
- **SW presets**: a setting of Line that Spirit's presets misspelled (so it was ignored) is now spelled right, with the same value.
- **Line fix**: a dialogue whose second line starts with italics (`<i>- You sure?</i>`) is no longer put on one line.
- **Typography fix**: one Fix now applies all the rules (dashes, apostrophes, spaces...), not only the first one found.

### Removed

- **Check for updates**: it offered VSS 2 releases as updates. This build has no online update check.
- **Spirit's "Scan for scene changes" and "Generate scene change file"**: replaced by the scene change commands above.

### Known issues

- ***Translate the VO* works on one subtitle at a time** (on purpose: several proposals to choose from). The other lines of *Translate / check* work on the selection or the whole episode.
- **Antidote**: Spirit's Antidote grammar check is not ported yet.

### Depending on where you come from

#### Coming from VSS 2

Everything above is new for you.

#### Coming from Spirit

Your checks, presets, columns and tools are all still there. What is new for you:

- **The VSS 2 base**: Unicode throughout, themes and a modern interface for Windows 10 / 11, the AI panel, the translation memory, local translation with CrispASR, Split subtitle, the VO tools ("No VO", Align VO to the cursor, Shift all VO) and the other additions listed for Enhanced below.
- **What Enhanced added and VSS 2 kept**, such as scene change detection with ffmpeg over the whole video. Spirit used the video's keyframes, or ran its separate generate_scenechange_file tool (AviSynth + MVTools2).
- **Greek and Italian**: their checks, their presets and their dictionaries.
- **Everything under "New in this fork"** and the **Improvements** above.
- **What changes in your own checks**: "Spirit's checks and tools" under Improvements, "From Spirit" under Bug fixes, and Removed.

#### Coming from VSS Enhanced

You get everything above, plus everything VSS 2 added to Enhanced:

- Unicode throughout, themes, and a modern interface for Windows 10 / 11.
- **The AI panel**: a suggested translation of the VO, one subtitle at a time, with a Claude, ChatGPT or Gemini API key.
- **Translation memory**: series, terminology, acronyms, nomenclature, toponyms, history, import / export.
- **CrispASR**: local translation of a subtitle (MADLAD-400 model) and, since 0.9.6, the transcription of the audio into a VO, with the same engine.
- **Split subtitle** (into N files) and "Split at cursor".
- The video window locked next to the columns.
- "No VO (sign/caption)", Align VO to the cursor, and Shift all VO.
- **Find scene change in selection**.
- "Create new VSS project" when you right-click a video in the Explorer.
- More dictionary sites.
- The RS, CPS, Duration, Line and Balance columns.

## Where it comes from

VisualSubSync_Baguette brings together the three VisualSubSync editions it is based on, and adds features of its own:

- **VisualSubSync 2.0.0.0** (fansubbers.gr): the base program. Unicode, modern interface, AI panel, translation memory, CrispASR.
- **VisualSubSync Enhanced** (Red5goahead): the edition VSS 2 was ported from.
- **VisualSubSync Spirit edition**: its checks, presets, columns and tools.

Already using one of them? The list above says what you get and what changes. The full list of differences, change by change, is in **[CHANGES.md](CHANGES.md)**.

## Build from source

Delphi 13 (RAD Studio 13), with `build.ps1`. See `Readme_Sources.txt` for the components used.

## License and credits

GPL v2 (see `Copying.txt`). VisualSubSync by Christophe Paris ([original project](https://sourceforge.net/projects/visualsubsync/)), Enhanced by Red5goahead ([VisualSubSync-Enhanced](https://github.com/Red5goahead/VisualSubSync-Enhanced)), VSS 2 by fansubbers.gr, Spirit edition and its plugins by Spirit, with thyresias and Nathbot for some of them. The transcription uses CrispASR (MIT) and the Cohere Transcribe 2.0 model (Apache-2.0), downloaded when it is first used; *Keep only some languages* uses fastText LID-176 (Facebook, CC BY-SA 3.0), downloaded the same way. Third-party components and their licenses: `ATTRIBUTIONS.txt`.
