# Changelog

Every version of VisualSubSync_Baguette, newest first. Each version lists its changes by subject (such as **AI** or **Checks**) or as **New features** and **Improvements** (something that was there works better), then **Bug fixes**, **Removed** and **Known issues**. The full detail, setting by setting, is in [CHANGES.md](CHANGES.md).

Version française : [CHANGELOG_FR.md](CHANGELOG_FR.md).

## [1.0.2 beta]

### New features

- **Transcribe only some languages**: for a video where several languages are spoken, *Transcribe the audio into a VO* can keep only the languages you want. Open *▸ Keep only some languages (optional)* and tick the languages to keep. Ticking the other languages spoken in the video too gives fewer mistakes. The lines taken out are not deleted: they are saved in a file next to the VO, ending in `.removed.srt`.
  - Where the video changes language, the transcription can get the language wrong. So VSS keeps the subtitle just before and just after each change, and lists them in *Edit → Check the languages of the VO...*: listen to each one, then click **Keep** to keep it or **Take out** to remove it. *Take out* also removes the project's subtitle at the same place.
  - You can also choose *2 subtitles on each side*: VSS then keeps 2 subtitles on each side of the change. Fewer lines are taken out by mistake, but there are twice as many to check.
  - If the project already has subtitles made on an older VO, VSS then offers to delete the ones that fall on a removed line, and to add empty subtitles for the new lines of the VO. *Edit → Undo* cancels this.
  - To find the language of each line, VSS uses the fastText LID-176 model (65.9 MB), downloaded once from the window. It adds about one second for a film.
  - In tests, with the other languages of the video ticked: on 13 videos in two languages (6 h 20 in all, 2,571 lines), 10 lines were taken out by mistake and 179 had to be checked with 1 subtitle on each side. With 2, only 3 were taken out by mistake, but 352 had to be checked. On 8 videos in three languages (1 h 15, 1,127 lines): 7 taken out by mistake and 137 to check with 1, 4 and 270 with 2. On a 1 h 50 film in French and Italian, no line was taken out by mistake.
- **The VO at the top of the video**: a new option, *View → Show the VO on the video (at the top)*. When it is ticked, the VO is shown at the top of the picture and the project's subtitles at the bottom. As long as no subtitle has text, the VO is shown at the bottom, as before, whether the option is ticked or not.

### Improvements

- **The check windows no longer block VSS**: while checking dialogues or languages, you can use the waveform and the subtitle list.
- **Play starts one second before the line** and stops half a second after it, so short words are easier to hear. It also selects the project's subtitle at that place, in the list and on the waveform, without changing the zoom. Clicking a line in the window does the same without playing it.
- **Shorter and clearer texts** in the transcription window and the check windows.

### Bug fixes

- After a VO transcribed from *Project Properties* or *New Project*, VSS did not offer to check the dialogues and the languages. It now does, after *OK*.
- After a new transcription or a removed line, the waveform still showed the old VO until the next zoom or scroll.
- Added or deleted subtitles only showed on the video at the next Play. They now show straight away.
- In a project with only empty subtitles, the video showed the VO only on those subtitles. It now shows the whole VO.

## [1.0.1 beta]

To update: run the new installer over 1.0.0 (your settings are kept), or copy the content of the new portable zip over your folder.

### New features

- **Transcribing a video in several languages**: the list of languages now starts with *Automatic (several languages)*. Each sentence is then written in the language spoken. With one language chosen, passages in another language came out mixed or half translated. Over a French film with half an hour in Italian, about a third of the Italian lines came out mixed with the French chosen; in Automatic, nearly all of them come out right, and the French does not change. The VO is named `<video>.mul.transcribed.srt` ("mul" is the code for files in several languages). For a video in one language, choose that language, as the window says: in Automatic, a hard passage, such as shouting, can come out in another language. For the same reason, Automatic is not kept: the next transcription starts again on the last language chosen.
- **Edit → Make the subtitles from the VO...**: the question that offers to make the subtitles from the VO (*Empty lines*, *Text of the VO* or *No*) can now be asked whenever you want. Before, it came only at some moments, such as after a transcription. The command is greyed when the project has no VO, or already has subtitles, so it never makes any over them.

### Bug fixes

- **A new, empty subtitle file chosen in Project Properties** did not bring the *Subtitles from the VO* question, though the project had a VO. It comes now.
- **A `<video>.srt` file already next to the video**: when a project is created, VSS puts this name in the subtitle file box. The project then took that file, forced subtitles for instance, and saved the work into it without a word. A line under the box now says so, with the advice to type another name for new subtitles.
- **Empty subtitle file box**: the message only said *The subtitle file name is missing or is invalid*. It now says that a project needs a subtitle file, and how to make a new one.

## [1.0.0 beta]

To update: run the new installer over 0.9.6 (your settings are kept), or copy the content of the new portable zip over your folder.

### New features

- **Find who speaks: tell the voices apart during the transcription** (a box to tick, off by default). When two people answer each other quickly, VSS puts their replies in one subtitle with dashes (`- Here you go.` / `- Thanks.`).
  - **When the replies are put together**: only if one of the two would be too short or too fast on its own. The limits come from the preset chosen in the window: the one loaded or, if there is none, SW4 (US or UK, from the frame rate of the video). Otherwise, each reply keeps its own subtitle.
  - **Time**: about 8 seconds for a 45-minute episode on a recent processor. No graphics card is needed.
  - **To download**: the voice pack (33.2 MB), once, in *Engine and model...*. It contains the WeSpeaker ResNet34-LM model (CC BY 4.0) and ONNX Runtime (MIT).
  - If telling the voices apart fails, the VO is still made, without dialogues, and a message gives the reason.
- **Check the dialogues with dashes**: *Edit → Check the dialogues of the VO...*. VSS can be wrong and take one person for two. When the two voices are far apart in pitch (often a man and a woman), the dialogue is considered sure. The others are listed in this window, also offered at the end of the transcription. A double-click goes to the subtitle and plays it. The window shows how it is in the VO: two people (one subtitle with dashes) or one person (two subtitles).
  - *Play* plays the passage in the video.
  - *Two people* keeps the dashes.
  - *One person* splits the dialogue into two subtitles in the VO.
  - *Accept all as they are* accepts all the dialogues left without checking them.
  - The choices are saved next to the VO, so the check can be continued later. Text corrected in the VO in the meantime is kept.
- **Make the subtitles from the VO**: when a project gets a VO and has no subtitles yet, VSS offers to make one for each subtitle of the VO, with the same times. One Undo removes them all.
  - *Empty lines* makes empty subtitles, to translate by hand or with the AI.
  - *Text of the VO* copies the text of the VO into them.
  - The same option stays available later in *File → Translate...*, *Missing only*.

### What the transcription needs, and how long it takes

Everything runs on the PC, with or without a graphics card. The transcription uses the Cohere Transcribe 2.0 model. *Find who speaks* is optional and runs after it.

| | Transcription with a graphics card | Transcription with the processor | Find who speaks (with the processor) |
|---|---|---|---|
| Graphics card | 4 GB of video memory (3.4 GB used): NVIDIA GeForce GTX 10 or newer, or another brand that supports Vulkan | None | None |
| Processor | Any | With AVX2 (most PCs since 2013-2015) | Any 64-bit processor |
| Memory used | 2.5 GB | 4.4 GB | 0.3 GB |
| Recommended memory | 8 GB | 8 GB at least, 16 GB preferred | Same as the transcription |
| To download once | 2.31 GB (model) + 38 to 839 MB (engine) | 2.31 GB (model) + 10 MB (engine) | 33.2 MB |

Time for a 45-minute episode (about 2.7 times more for a 2-hour film):

| PC | Transcription | Find who speaks | Total |
|---|---|---|---|
| Recent high-end NVIDIA card (CUDA) | 20 s | 8 s | about 30 s |
| The same card with Vulkan | 1 min | 8 s | about 1 min 10 |
| No graphics card, recent processor, 8 cores | 6 min | 8 s | about 6 min |
| No graphics card, 4 fast cores | 12 to 13 min | 15 s | about 13 min |
| No graphics card, 4 slow cores | 20 min | 1 min 10 | about 21 min |
| No graphics card, 2 slow cores | 40 min | 1 min 30 | about 40 min |
| Recent processor without AVX2 (CPU - Legacy), 8 cores | 1 h 15 | 8 s | about 1 h 15 |

- **Reading the video, to add to these times**: about 7 seconds for a film of 1 h 51 on a disk of the PC, 36 seconds for an episode of 4.1 GB on a network share.
- **Times with 2 and 4 cores**: estimated on a recent processor with fewer cores allowed. A real small PC may be slower.
- **Old processor without AVX2**: the transcription can take several hours (about 4 hours per episode with 4 slow cores, by calculation).
- **Not tested**: AMD and Intel cards, and smaller NVIDIA cards. If the graphics card fails, VSS uses the processor and says so.
- VSS says which version of the engine suits the PC before downloading anything (*Engine and model...*).

### Improvements

- **Transcription, Mr., Mrs., Dr., St., etc.**: these abbreviations are no longer taken for the end of a sentence. The subtitle is no longer cut right after them, and they no longer make wrong dialogues (`- Sorry, Mr.` / `- Smith.`).
- **Transcription, line breaks**: VSS avoids ending a line or a subtitle on a small word such as *the*, *a*, *to*, *of*, *and* or *my*.
- **Transcription, video on the network**: the window shows the progress of the reading.
- **Videos on a network share (MKV, WebM)**: reading is much faster, with an identical result. Measured on an episode of 4.1 GB:
  - reading the audio: 36 seconds instead of 1 min 47;
  - scene changes with ffmpeg: 56 seconds instead of 1 min 46;
  - scene changes with scenecut: no gain, because the analysis of the pictures takes the time.
- **Full speed in the background**: Windows could slow down the transcription, the voices and ffmpeg when VSS was not in front. It no longer does (*Find who speaks*: 7 seconds instead of 1 min 42).
- **VO shown on the video**: as long as the project has no subtitles, the VO is shown on the video. Before, it disappeared as soon as one moved in the video. After that, the VO is still shown in place of the subtitles that are empty. To stop seeing it, hide the VO.
- **Project window, scene changes**: *Extract precise scene change* now asks which method to use (scenecut or ffmpeg), as in the menus. The state of the file is shown next to it:
  - *Ready*: the scene changes are ready;
  - *Not done yet*: they have not been detected yet;
  - *To do*: the file only contains the keyframes of the video;
  - *To check*: the file does not match the length of the video.

### Bug fixes

**Saving and project**

- **File open in another program**: VSS refused to save a file that was open elsewhere, even just for reading ("being used by another process"), for example on a network share. It can now save it if the other program allows it. Otherwise, it tries again for 2 seconds, then shows a message. It never writes to a file that another program is changing.
- **Scene changes with ffmpeg on a network share**: VSS deleted the scene change file before writing it again. If another program or the share still had it open, the file stayed locked and could not be read any more, and VSS showed nothing. It is now written over without being deleted, and a message is shown if that fails.
- **Scene change file that cannot be read**: if the `.scenechange` of a project could not be read, for example because the device that shares the folder still kept it open, VSS showed "Application Error" and the project did not finish opening. The project now opens without the scene changes, a message says why, and VSS leaves the file alone. Opening the project again once the file can be read is enough. A scene change added or deleted by hand that cannot be saved also shows a message instead of "Application Error".
- **Project damaged on a network share**: if the share had a problem during a save, the project could lose the name of its video and of its subtitles. The next time it was opened, VSS showed "Can't open WAV file". The project file is now saved in one go.
- **Project created without a VO**: the column and the box of the VO stayed hidden after the transcription.
- **Waveform of a video on a network share**: making it froze VSS for several minutes. It now takes a few seconds.
- **VSS frozen with a big video on the network**: before an extraction, VSS could read more than 1 GB of the video to know its duration and its tracks, sometimes several times in a row, without showing anything. For an MKV or MP4, it now only reads the start and the index of the file. Measured on an episode of 9.6 GB: 0.24 seconds instead of 23. If the video is still slow to answer before the extraction of the scene changes, a small window says so and offers to cancel.
- **Calculate the MD5 checksum**: VSS did not respond during the whole calculation. A window now shows the progress and offers to cancel.
- **Cancelled remux**: VSS showed "Operation complete" and kept the incomplete video. It is now deleted, and VSS shows "Operation aborted".
- **Project window, waveform**: after changing the audio track, VSS kept the old waveform.
- **New project, something extracted before creating it**: once the scene changes or a subtitle track had been extracted in the project window, *Create new project* opened the old "Extract WAV" window instead of making the waveform by itself.
- **Project window, messages**: VSS said that a file was being created when it was already finished.
- **Project window, VO extracted from an ASS track**: the format of the subtitle file of the project became "ASS" by mistake.
- **Change of theme**: Check errors could stop working until VSS was restarted ("Invalid window handle").

**Transcription**

- **Endless repetitions**: the engine could write the same sentence dozens of times and lose the lines said meanwhile. VSS now finds these passages and transcribes them again. The message at the end says how many there were.
- **Japanese and Chinese**: the text had a space between every character and no punctuation. Both are fixed.
- **Chinese**: the transcription could stop with the error "No mapping for the Unicode character exists in the target multi-byte code page".
- **French**: the signs `?`, `!`, `:`, `;` and `%` disappeared when they came after a space.
- **Arabic**: Arabic question marks and commas were not recognised.
- **Korean**: the lines were too long.
- **Engine installed without VSS**: the question asked before replacing it was badly worded.
- **Clip cut without encoding it again**: *Find who speaks* could offer the UK preset instead of the US one, because the frame rate of the video was read wrongly (over 200 frames per second instead of 23.976).

### Tests of the transcription

The transcription and *Find who speaks* were tested on 29 videos (23 h 29 min) in the 14 languages. All 29 transcriptions were completed, and none has endless repetitions any more.

| Language | Videos | Duration | Subtitles written | Words found | Passages read again | Dialogues with dashes (with very different voices) |
|---|---|---|---|---|---|---|
| English | 11 | 6 h 58 | 6 272 | 94 % | 0 | 337 (106) |
| French | 2 | 2 h 22 | 2 883 | 83 % (1) | 6 | 205 (36) |
| Greek | 3 | 2 h 52 | 2 699 | 87 % (1) | 1 | 148 (59) |
| Chinese | 1 | 1 h 46 | 2 093 | not measured | 7 | 47 (6) |
| Italian | 2 | 1 h 30 | 1 865 | not measured | 0 | 3 (1) |
| Spanish | 1 | 1 h 08 | 1 630 | not measured | 0 | 43 (24) |
| Vietnamese | 2 | 1 h 10 | 1 466 | not measured | 0 | 0 (0) |
| Portuguese | 1 | 1 h 01 | 1 340 | not measured | 0 | 25 (6) |
| Polish | 1 | 1 h 07 | 1 228 | not measured | 0 | 1 (0) |
| Japanese | 1 | 1 h 14 | 1 100 | not measured | 1 | 19 (5) |
| Dutch | 1 | 33 min | 824 | 94 % | 0 | 4 (1) |
| German | 1 | 39 min | 762 | not measured | 0 | 0 (0) |
| Korean | 1 | 43 min | 741 | not measured | 0 | 19 (6) |
| Arabic | 1 | 26 min | 406 | not measured | 0 | 0 (0) |
| **All** | **29** | **23 h 29** | **25 309** | | **15** | **851 (250)** |

- **Words found**: these videos already had subtitles in the language spoken. For 10 of the 11 English videos, they were subtitles for the deaf and hard of hearing, compared without the sounds and the names of the characters. The percentage is the share of their words that the transcription wrote too. A word written another way (*gonna* instead of *going to*) counts as missing, and subtitles often shorten what is said, so it is not an error rate. "Not measured": there were no subtitles to compare with, so the quality is not known for these languages. (1): measured on one film only.
- **Passages read again**: passages where the engine repeated the same thing over and over, transcribed a second time.
- **Dialogues with dashes**: in brackets, those VSS considers sure. In two films, they were compared one by one with the subtitles and the picture, without listening to the sound:
  - **Greek film**: 16 dialogues right out of 16 (1 more impossible to judge);
  - **French film**, with a lot of shouting and people talking at once: about 8 dialogues right out of 10 (140 out of 178, and 23 more impossible to judge). The mistake is always the same: one person taken for two. Of the 36 dialogues considered sure, only 1 is clearly wrong.
- **Weak points**: shouting, proper names, songs and very short replies. In Greek, the question mark is often missing.
- **A transcription is still a draft to read again**: some words and some dialogues with dashes can be wrong.

## [0.9.6 beta]

To update: run the new installer over 0.9.5 (your settings are kept), or copy the content of the new portable zip over your folder.

### New features

- **Transcribe the audio into a VO**, for a video with no VO: a speech recognition model, run on this PC, writes the VO from the audio of the video, and it becomes the VO of the project (`<video>.<language>.transcribed.srt`, next to the video). The model is **Cohere Transcribe 2.0** (2B, Apache-2.0 licence), run by CrispASR 0.8.57. It knows 14 languages, chosen in a list before it starts: Arabic, Chinese, Dutch, English, French, German, Greek, Italian, Japanese, Korean, Polish, Portuguese, Spanish, Vietnamese. On about ten English episodes, fewer than 3 words out of 100 were wrong: it is a draft to read again.
  - Where: *Transcribe* on the VO line of the AI panel (while the project has no VO), *Edit → Transcribe the audio into a VO...*, and *Transcribe* in the VO box of File → Project Properties.
  - **Downloaded from VSS, nothing to install by hand**: *Engine and model...* says what this PC has (processor, AVX2, memory, free space, graphics cards, NVIDIA driver) and which of the 5 builds of the engine can work on it, then downloads the build chosen and the model (2.31 GB), each one checked (size and SHA-256) before it is used. The 5 builds: **CUDA 12** (an NVIDIA card, GeForce GTX 10 or newer, 839 MB), **CUDA 13** (an NVIDIA card, GeForce RTX 20 or newer, and a recent driver, 615 MB), **Vulkan** (a graphics card of any brand, AMD and Intel too, with 4 GB of its own memory, 38 MB), **CPU** (a processor with AVX2, 9.9 MB) and **CPU - Legacy** (an older processor, without AVX2, 9.3 MB). The best one for this PC is chosen and marked *recommended*; a build that cannot work on it is greyed, with why (no card, card too old or with too little memory, driver too old, no AVX2). *Transcribe* stays greyed until the engine and the model are there. The check only reads (Windows, and nvidia-smi for NVIDIA): nothing is installed in Windows. The build can be switched later, and the engine and the model can be deleted in the same window.
  - **Shows how far it is**: a bar, the minutes of audio done and the time left (*31 min of 45 min of audio transcribed (69 %) - about 2 min left*). For that, VSS cuts the audio into pieces of about 2 minutes, each cut at the quietest moment nearby (never in a word), and the engine does them one after the other in a single run.
  - For a 45-minute episode, from the click to the VO: CUDA 12 or 13 about 20 seconds on a recent high-end NVIDIA card (3.4 GB of video memory); Vulkan on the same card about 1 minute; CPU about 6 minutes and 4.4 GB of memory on a recent processor; CPU - Legacy (no AVX2) about 1 h 15 min.
  - **A download that fails says so**: *Download failed*, then why in plain words (no internet connection, site not found or not reached, connection cut, file refused by the site, file not the expected one, not enough space) and what to do. Nothing is left half installed: what was there before stays as it was.
  - The model is loaded only while it transcribes: it runs in a program of its own that ends when the VO is written, when *Cancel* is clicked, or when VSS closes. If the GPU fails, VSS transcribes again on the processor and says so.
  - **One CrispASR for the transcription and the translation**: *Translate with CrispASR...* (MADLAD, right-click in the text) uses the same engine, in the same folder (`CrispASR`, where it already was): a build downloaded in one window is used by both, and the MADLAD model already downloaded stays.

### Improvements

- **Subtitle Edit is no longer needed: VSS reads and writes WebVTT, YouTube (SBV) and Netflix Timed Text (DFXP) itself.** Save As in these three formats, a `.vtt`, `.sbv`, `.dfxp` or `.ttml` chosen in New project, and a `.vtt` opened from the Explorer no longer use Subtitle Edit, which is no longer installed (nor the .NET Framework 4 it needed).
  - The files are better than Subtitle Edit's. On 9 subtitle files (4 297 subtitles), its WebVTT files had 552 places that are not valid WebVTT (`&`, `<` and `-->` not escaped, `<font>` left in); VSS's have none. Its DFXP wrote underlining as text and failed on one file; VSS's are all valid.
  - Files from other programs are read better: in WebVTT, colours, speaker names, karaoke times and `&amp;` no longer stay in the text, and a subtitle at the top of the screen stays at the top; in DFXP / TTML, the styles, the positions and the times in frames or ticks are kept, and two words no longer get stuck together.
  - What a format cannot hold is left out: SBV has no position, DFXP only top or bottom, and a colour WebVTT has no name for (orange...) is dropped, the text kept.

- **Translate with CrispASR: CrispASR 0.8.57** (was 0.8.50), with the same translations (15 lines out of 15 the same, on the 5 builds). Its *Download...* window says which builds can work on this PC, recommends one and greys the others, with why. The MADLAD model is now checked (SHA-256) once downloaded, and changing the build deletes the files of the old one first (a file of the old build could be loaded by the new one). An engine 0.8.50 installed by 0.9.5 still translates; the transcription asks to update it (*Update*).

### Other

- *Cancel* during a download (transcription, and *Translate with CrispASR...*) now stops at once when the connection no longer sends anything: before, it could wait a minute.
- **Uninstalling removes what VSS downloaded**: the engines and models of CrispASR, for the transcription and the translation (the `CrispASR` folder of the user data, and the one next to the program). The settings, presets, dictionaries and translation memory are kept, as before.

### Bug fixes

- **New project, a WebVTT or DFXP chosen as the subtitle file**: when a file with the name already in the box existed, the project silently kept the old subtitles; with the box empty, nothing was chosen. The SRT is now made next to the file chosen, an existing one is replaced only if you say so, and it is chosen. With *All files* shown, a `.vtt` was taken as a SRT: it is now converted too.

## [0.9.5 beta]

To update: run the new installer over 0.9.4 (your settings are kept), or copy the content of the new portable zip over your folder.

### AI

- **A VO line in the AI panel**, above the VO SDH line: "✔ VO: <file>" or "⚠ No VO".
- **Make the VO from the VO SDH with a button.** Done by VSS itself, as *Edit → Clean the SDH of the VO*: the AI does nothing. In the AI panel, *Make the VO* on the VO line, shown while the project has no VO, and usable only when it can work (a VO SDH in SRT whose file is there, no AI request running; otherwise greyed, the tooltip says why). In File → Project Properties, the VO SDH box has *From the video* (finds the VO SDH in the video) and *Make the VO* (puts the VO made from it in the VO field; saved with OK). Before, VSS only offered it right after the VO SDH changed, so a project opened with its VO SDH offered nothing.
- With no VO, *Translate the VO* and *Wordplay* say where to make it.
- **Shorten: the list is right under the *Shorten* line** (*Until:*, wider, its text no longer cut), and *Only the preset's Speed errors* is now *No more Speed errors*: it shortens until the Speed check of your preset reports nothing.
- **The AI can get the Translation Memory of the series**: a new box, *AI gets the TM of:*, with the list of the series next to it. The names, terms and places of the TM for that series, only those in the episode, are sent with the glossary. The list is the same as the one at the top right (choosing in one chooses in the other), and the series is now kept with the project and chosen again when it is opened. They win over the context sheet; an entry that looks wrong is still followed, and the AI says why in the *Problem* column (*Translate the VO* too). A warning says so when the box is ticked. Unticked by default; kept when VSS closes.
- **Translate / check says how many proposals**: one subtitle selected, several to choose from (as many as Preferences → AI asks); several subtitles, one per problem. It is so for every line, not only *Translate the VO*.
- **The VO SDH line shows the file name**, without "(adds tokens)" (said in its tooltip).
- **The History is kept with the project** (a file next to it) and comes back when it is opened: the proposals of a check not yet applied can be shown again and applied after VSS was closed, without asking the AI again, so with no tokens. The last 20 requests of each project are kept, and a *Project* column says which project each one was made on (*Show these proposals again* is greyed for another project).
- **The applied texts of the AI follow the typography of the preset**: a French preset gets its narrow no-break spaces (before ? ! ; », after «...) on each applied proposal, in the same Undo, when *Typography* is on. Before, the AI's plain spaces came with Typography errors.
- **A proposal that fixes more than its check says it**, first in the *Problem* column ("Also fixes the meaning: ..."): a shorter wording that also gives back the meaning of the VO, for example.
- **VSS breaks the lines of each proposal of the AI again** when it is applied, with the fix of the *Line* check of the preset (characters, and pixels with SW4: the AI cannot measure them), in the same Undo. A text too long even on two lines is said before, first in the *Problem* column ("Line: too long second line: 48 characters.").
- **tu / vous checks the selection or the whole episode, as chosen.** It still makes the AI read the whole episode, but it no longer forces *Check the whole episode*, which sent every line ticked with it over the whole episode.
- **Translate / check: clearer names.** *Check the selection* / *Check the whole episode* (what is checked), and *AI reads the whole episode each time (better, many tokens)* (what the AI reads with each request), formerly *Whole episode as context*.
- **Claude's quota with one decimal** ("week: 4.5 %"), to compare with the Claude app (before: rounded, 4.5 showed 4).
- **The API keys are in Preferences → AI**, each one with its model (they were in the Dictionary tab, as in VSS 2). *AI alternatives to suggest* too, as *Proposals for one subtitle*. The keys already typed stay.

### Checks

- **The Checks menu no longer uses Subtitle Edit.** It had three tools of Subtitle Edit (since Enhanced); each one is replaced by something of VSS that follows the language and the preset:
  - *Fix common errors* is removed. Subtitle Edit had its own rules, not those of the language: in French it took away the space before ? ! :, `...et` became `Et`; it joined and broke lines and changed times whatever the preset. Everything it fixed is in the checks of Check errors, which show each error before Fix all: Common errors (new, written for this fork, below), Case, Typography and Tag (from Spirit), the Greek check and ITASA - Common errors (from VSS 2). On 19 subtitle files (French, English, Italian, Greek) with 1 002 errors put in on purpose, these checks fix 997 (Subtitle Edit: 937), without changing a time (Subtitle Edit: 2 423).
  - *Remove text for hearing impaired* and *All fix options above* are removed: *Clean the SDH of the VO* (written for this fork) does it better. Both tried on 13 official SDH files (10 672 subtitles):
    - Subtitle Edit left 1 564 subtitles with no text at all (their times still there) and 71 music descriptions (`♪ tense music ♪`, `♪♪♪`), took away text that is said (`rule 27(3)` became `rule 27`), put a dash in the middle of a sentence cut over two lines, left `-  -` where a speaker name was taken away, and changed the dash style of the file (`-Yes.` became `- Yes.`).
    - *Clean the SDH of the VO*: none of that. The subtitles left with no text are removed, the dash style of the file is kept, the subtitles placed at the top of the screen stay there, the songs are kept or removed as you choose.
    - It works on the VO and makes a new VO file, the original kept (Subtitle Edit changed the subtitles of the list).
- **New check: Common errors**, written for this fork to do what Subtitle Edit fixed and no check of VSS did, every language, ticked in every built-in preset (a preset of your own leaves it as it is): subtitles with no text (deleted, VSS asks first), `>>` at the start of a line, music notes typed as `#` (not in Italian, where `#` marks a song), a closing bracket with no opening one, `?.` / `!.`, no space after ? or ! before an accented letter, accents typed as two characters (`e` + accent → `è`). The other spaces are for Typography, the Greek check and ITASA.
- **Dialog no longer guesses on a dash on one line of two** (`- Are you coming?` / `Yes.`: one speaker with a dash too many, or two speakers with a dash missing?). It is reported MANUAL and left as it is, also by Fix all. A dialogue on one line is still fixed.
- **Case no longer puts a capital after an abbreviation** (`10 a.m. tomorrow`, `etc. and`, `p. ex. des`): a.m., p.m., e.g., i.e., etc., vs., cf., approx., ecc., env., p. ex. are known; before, only Mr, Mrs, Ms and Dr were.
- **Typography: the extra line break error reads "Saut de ligne superflu"** (it read "Sauf").
- **Typography runs only on French and English projects.** Its rules are French and English ones, and its "auto" took Italian for French: on an Italian or Greek project with the check of the language unticked, it applied its French rules. ITASA and the Greek check do the typography of Italian and Greek. Typography is greyed in Preferences and in the preset editor for another language, with the reason, and *File → Current settings* says it.

### Other

- **Clean the SDH of the VO is in the Edit menu**, under *Spell check* (it was in Checks: it is not a check).
- **Re-check after a fix is in the Checks menu** (under *Preferences...*, it was in File), and says its state: *Re-check after a fix: ON* / *OFF*.
- **Zoom of the texts: Alt + mouse wheel**, over the list of the subtitles or over the text boxes under it (fewer, bigger lines), kept when VSS closes.
- **Zoom of the band under the waveform (buttons, times, delays): Shift + mouse wheel over it**: its size, 80 to 200 %. Shift + wheel elsewhere and Ctrl + wheel do what they did.
- **Columns sized to their content**: double-click on the line at the right of a column title (or on the title), or right-click on the titles → *Size column to fit* / *Size all columns to fit*. Never a horizontal scroll bar: the short columns keep their content, the texts (Text, VO, Override) share the rest.
- **The mouse wheel scrolls the pages with a scroll bar** (Preferences → AI, the AI panel in a short window), and never changes a setting under the mouse while scrolling.

### Bug fixes

#### In 0.9.4

- **After the VO was made or given, *Translate the VO* and *Wordplay* stayed greyed** ("needs the VO"). They are usable at once now.
- **AI panel: a double-click on a proposal (or *Go to*) did not select its subtitle on the waveform**: Play started at the old place. It does now, as in the list of errors.
- **AI panel: *Subtitles per request* went back to 40 at each start.** It is kept now.
- **AI panel: a column of *History* or *Translate / check* dragged down to nothing disappeared** for good. It now stops at a small width.
- **Preferences → Dictionary: "Link to additional dictionaries" did nothing** (the menu that could use it is greyed, and it opened a fixed address), and it was over "Include Merriam-Webster". It is hidden now.
- **The AI norm "one line when it fits" lacked the exception of the *Line* check**: two lines are fine when the first one ends a sentence, or for a dialogue. The AI put "Non, John ? / Je dois y aller." on one line.
- **A fix that deletes a subtitle seemed to freeze VSS**: its "delete?" question was hidden behind the error list. It now shows above it, the rest of VSS waits for the answer, and it says why: the text of each subtitle, or `(no text)`, and the check that asks.
- **Clean the SDH of the VO / Make the VO, songs kept: the music descriptions stayed** (`♪ tense music ♪`, a song title in parentheses; `♪ (MUSIC PLAYING) ♪` became `♪ ♪`). They are removed now, the lyrics are kept. A subtitle at the top (`{\an8}`) no longer goes to the bottom when its tag was on a removed line, and `-text` dashes keep their style.

#### From VSS 2

- **View → Vertical scaling: the slider changed nothing on screen.** The waveform now changes at once.
- **Shift + wheel over the waveform (vertical zoom) went down to 0 %** (a flat line) **and got stuck above 400 %.** Now 50 to 800 %, as the *Vertical scaling* window: 5 % a notch up to 200 %, then 25 %.
- **The *Vertical scaling* window did not follow the wheel, and opening it marked the project as modified.** It now follows, without modifying anything; a zoom with the wheel is saved with the project.
- **The timing keys (Set subtitle start / stop time) could not be undone**: Ctrl+Z undid the change made before instead. Each one is a step of Undo now.
- **A subtitle made while playing (Start / Stop current subtitle, Stop and start) could not be undone.** One Undo removes it now.
- **Shift wave form forward / backward (Wave form correction) changed nothing on screen.** The shifted waveform shows at once now.
- **File → New project, then Cancel, closed the project that was open.** It stays open now.
- **Next error did nothing right after *Check errors*** (no error chosen yet in the list). It goes to the first error now.
- **Choosing a preset marked the subtitles as modified** (a \* in the title, "save changes?" at close) though they had not changed. The project file keeps the preset at once, without asking.
- **Playback Rate: nothing said which rate was in use.** It is ticked in the menu now (it goes back to 100 % when a project is opened).
- **The action of the desynch tool had no name** (an empty line in Preferences → Hotkeys).
- **List of the subtitles, right-click → Other styles → Capitalize every word took two Undo**: the first one only took the capitals off and left the text in lower case. One Undo gives the text back now.
- **After File → Reload, VSS could crash again and again** (access violation) as soon as the list of errors was drawn again, after a merge for example: the list was still on the old subtitles. It is emptied now when the subtitles are loaded again, also the points of the desynch tool.
- **The ITASA action *Add sharp* had no shortcut**: VSS 2 turned Enhanced's `Ctrl+à` (Italian keyboard) into `Ctrl+ΰ` when it converted the file. `Ctrl+à` is back for a new install (a shortcut already saved is kept: Preferences → Hotkeys).

#### From Enhanced

- **Move forward / backward to closest silent zone did nothing** until the silent zones had been looked for. They are looked for first now.

### Known issues

- ***Translate the VO* works on one subtitle at a time** (on purpose: several proposals to choose from). The other lines of *Translate / check* work on the selection or the whole episode (in 0.9.0, the AI worked on one subtitle at a time).
- **Antidote**: Spirit's grammar check with Antidote is not ported yet.

## [0.9.4 beta] - 2026-12-01

To update: run the new installer over 0.9.3 (your settings are kept), or copy the content of the new portable zip over your folder. In 0.9.3, ? → Check for updates offers this version.

### AI

- **Translate / check: the speed named as in VSS.** The *Check* column gives the name of the *Rating* column: **TOO FAST** (RS 35 and more), **FAST, ACCEPTABLE** (31 to 35), **A BIT FAST**, **GOOD**; **SHORTER** for a subtitle shortened because you asked. The problem is written by VSS, short and always the same way: "RS 33, Speed error from RS 31: max 30 characters". The AI removes only what is needed, as close to the maximum as possible (before, it cut too much: RS 16 to 19, sometimes 13, for a target of 20).
- **Translate / check: it now says that the AI never touches the timing.** A proposal only changes the text, never the start or end of a subtitle, nor the number of subtitles. It was already so; it is now said at the top of the tab and in the tooltips of *Ask* and *Apply the ticked*.
- **Shorten: choose which subtitles read too fast to shorten** (*Shorten:* list under *Subtitles per request*), with the names of VSS:
  - *Only the preset's Speed errors* (default): what the Speed check of your preset reports (SW4: from Fast, acceptable; SW2, SW3: TOO FAST!; Italian, Greek: TOO FAST! or more than 30 characters per second);
  - *No more TOO FAST!*, *No more Fast, acceptable*, *No more A bit fast*, *No more Good*: everything in that level or above, just back under it.
  - One subtitle asked alone follows the choice too.
- **Shorten keeps the meaning.** The AI condenses as a subtitler does (drops repetitions, fillers, details already said or clear from the scene) but never loses the meaning or makes the subtitle less clear; otherwise it proposes the shortest version that keeps it, or nothing, and VSS says so ("shortest that keeps the meaning: RS 28").
- **Shorten no longer aims at a speed still in error.** It aimed at the lengthening target of Preferences, which could be above the preset's errors ("Fast, acceptable", 34.95, with SW4); it now aims at the limit chosen in its list.
- **Proofread with no VO**: the line says it only checks spelling and grammar, instead of speaking of the VO.
- **Translate / check: the list in an easier order**, the current subtitle, the proposal, then the problem. The columns can be moved by dragging their title, and their order is kept.
- **List of the AIs in order**: the subscriptions first (Claude, ChatGPT), then the API keys, then the server.
- **Translate / check: *Stop now***, next to *Stop after this request*: stops the request in progress at once (Claude Code and Codex are ended, with all they started). Its answer is lost, the proposals already received stay, and a new request can be made right away. With an API key or a server, VSS stops waiting and throws its answer away when it comes.
- **Project Properties: a VO SDH field**, under the VO. It shows the VO SDH the AI uses and lets you change it. Old projects stay the same as long as you do not touch the field. Emptied, the AI uses no VO SDH, not even the `x.srt` it finds next to a VO `x.nosdh.srt`, also when the project is opened again.
- **Clean the SDH of the VO works with no VO**, from the VO SDH: it makes the VO (`<VO SDH>.nosdh.srt`) and keeps the VO SDH as it is for the AI. After a VO SDH is loaded or extracted with no VO in the project, VSS offers to make the VO.
- **VO SDH from the video**: the report window is wider and can be resized.

### Bug fixes

#### In 0.9.2

- **Translate / check: the list jumped at each new answer of the AI** during a run (the selected row lost, back to the top). It now stays where you were.
- **Clean the SDH of the VO said "Load a VO first"** while a VO SDH was loaded in the AI panel.
- **Small AI window**: the list of proposals was squeezed and the tip "Each request sends the norms..." cut; the tab now scrolls. In History, the 2nd line of the note is no longer hidden by the buttons.
- **The AI chosen in Preferences** only showed in the panel when Preferences had been opened from AI → AI settings.

#### From VSS 2

- **Project Properties wrote the language in an old project** that had none, at the first OK even without a change: the project no longer followed the Preferences language. It is no longer changed as long as you do not change the language.
- **The zone of the selected subtitle on the waveform did not follow it** after *Set subtitle start / stop time*, or after a fix that moved one end of it: Play, Loop, Zoom selection and Find scene change in selection used the old times, and the zone could even end before its start. It now always takes the times of the subtitle.
- **A Greek subtitle file in ANSI** (not Unicode) showed gibberish (`Ðïý ðÞãå;`) in a project with no Greek language and no Greek preset. VSS now recognises Greek from the file itself, reads it in Greek and saves it back in Greek ANSI. Other ANSI files are read as before.

## [0.9.3 beta] - 2026-12-01

To update: run the new installer over 0.9.2 (your settings are kept), or copy the content of the new portable zip over your folder. In 0.9.2, ? → Check for updates offers this version.

### Improvements

- **Presets menu: "No active preset" is renamed "Disable the preset (use the Preferences settings)"**, to say what it does: no preset is active any more, and the settings of Preferences apply again.

### Bug fixes

#### In 0.9.2

- **AI panel: the VO SDH line was hidden.** In its own window, *Context beside* and *History beside* were drawn over it; anchored on the right, it was cut off. The two boxes are now on their own row, under the VO SDH line.

## [0.9.2 beta] - 2026-12-01

To update: run the new installer over 0.9.1 (your settings are kept), or copy the content of the new portable zip over your folder.

### AI

- **The AI is off by default, and each AI is turned on on its own.**
  - Preferences → AI → *Use of AI*: *Enable AI*, then one box per AI (Claude, ChatGPT, API keys, server).
  - As long as an AI is not ticked, VSS never starts it and sends it nothing.
  - **After the update, the AI is off**: your settings are kept, one click turns it back on.
  - At the bottom right, the status bar says where the AI is ("AI: off", "AI: Claude ready", "AI: checking 41-80 of 885..."); a click opens the AI panel.

- **One AI panel, with 3 tabs: Translate / check, Context and History.**
  - In its own window by default, or anchored to the right of the main window (*Anchor right* / *Float*).
  - At its top: the context sheet (green when ready, orange when not) and the VO SDH.
  - In its own window, Context and History can be shown beside the tabs instead (*Context beside*, *History beside*).

- **Translate / check: everything you ask the AI about the subtitles, in one place.**
  - 6 lines to tick: *Translate the VO*, *Shorten*, *Proofread* (meaning, spelling, grammar), *Names and terms*, *tu / vous* and *Wordplay*.
  - **On one subtitle**: several proposals to choose from. *Shorten* shortens it even when it is within the norms, since you ask for it.
  - **On several subtitles or the whole episode**: a list of proposals. Tick the ones to keep, then *Apply the ticked* (one Undo for all).
  - An optional instruction goes with the request ("more familiar", "he says vous to her").
  - Also from the right-click menu of the list: *Ask the AI about the selected subtitles*.
  - Replaces the 4 tasks of the former panel; *Explain the problems* is gone.

- **tu / vous: on the whole episode, with the VO SDH.**
  - The VO SDH (with the names of the characters) tells the AI who speaks to whom; without it, VSS says what to do.
  - The VO SDH is set at the top of the panel: *Load...* (VSS checks that it is the SDH of this episode, without the AI), *From the video* (VSS looks for it in the tracks of the video), or *Clean the SDH of the VO*, which keeps the original as the VO SDH.

- **What it costs you: tokens and quota.**
  - Each request gives its tokens, and the History gives the total since VSS was started.
  - With Claude Code or Codex: the quota of your account at the start and at the end.
  - With a Claude API key: an estimate of the price.
  - Before a request that sends the whole episode, VSS warns that it uses a lot of tokens.
  - Tip: ask for several subtitles at once rather than one request per subtitle (each request sends the norms, the sheet and the glossary again).

- **The context sheet, easier to find.**
  - Without a sheet, VSS offers to make it before the first request (once per project).
  - The Context tab gives the path of the file (next to the project file, not always next to the video) and *Show in its folder*.

- **History: every request to the AI since VSS was started**, with the time, the result, the model, the tokens and the quota. The proposals of an earlier request can be shown again to apply them.

### Checks

- **AUTO / MANUAL on each error**: you know before clicking whether *Fix all* fixes it (AUTO) or leaves it to you (MANUAL).
- **Re-check after a fix** (File menu, or right-click on the error list): after *Fix all*, the list only shows what is left. Off by default.
- **New look for the error list**, in the colours of each theme.
- **Filter inside with two scene changes close together**: the subtitle is no longer damaged (before, it lost its start). It is left as it is and marked MANUAL.
- **Timing VO and Sticky blank no longer contradict each other.**

### Other

- **Check for updates** (? → Check for updates, and at start): offers the download page of a new version. Nothing is downloaded by itself.
- **Version of the dictionary** shown in File → Current settings and in Edit → Spell check.

### Bug fixes

#### From VSS 2

- **Windows Snap Assist** did not offer VSS.
- **A word added to the dictionary (Edit → Spell check → Add)** was lost if VSS crashed before being closed.
- **Save configuration** showed an error when there was no personal dictionary.
- **Changing the theme** marked the project as modified, and squashed the lines of the error list.

#### In 0.9.1

- **Presets → Browse...** with a preset from another folder: its dictionary was not loaded, and the preset was forgotten at the next start.
- **Restore configuration** of a zip without a personal dictionary: an error was shown, yet the settings were replaced at the next start anyway.

### Known issues

The issues of 0.9.0 below are still there.

## [0.9.1 beta] - 2026-11-29

Fixes found while testing 0.9.0, and a few additions. To update, run the new Setup over 0.9.0 (your settings are kept), or copy the content of the new Portable zip over your folder.

### New features

- **Current settings window** (File → Current settings...): every setting in use, its value and where it comes from: the active preset, the project, the app (Preferences) or a rule built into the program (a check that only runs for one language, for example). Depending on the version (VSS 2, Enhanced, Spirit), these settings came from the Preferences, the project or the preset, or were fixed in the program, with no way to know which one applied. This window shows what applies, and where it comes from. **Copy as text** puts the list in the clipboard.
- **AI panel: the exact model that answered** is written under the answer ("Answered by: claude-opus-5-5 (Claude Code)"), with Claude Code, Codex, the API keys and the servers. An alias such as `opus` does not say which version it was.

### Improvements

- **An old `.scenechange` file is checked.** A scene change file left next to the video by an older VSS (VSS 2, Enhanced, Spirit or 0.9.0) is often made from the video's keyframes: with keyframes every 2 seconds, it puts a mark every 2 seconds, and the checks then find errors that are not there. When (almost) all its marks are evenly spaced, VSS asks once per video whether to make it again, and with which method: **scenecut** (precise), **ffmpeg** (fast) or **No**. The method chosen in Preferences is the default button, and "No" is remembered in the project. The keyframes question and *Extract precise scene changes...* offer the same choice of method.
- **Claude Code models** (Preferences → AI): listed as "opus (latest)", "sonnet (latest)"...: the latest model of that family. A full model ID, such as `claude-opus-5-5`, can be typed in to keep one version.
- **About window**: named VisualSubSync_Baguette, with a link to this repository, and "Based on VisualSubSync 2". Every contributor is kept and the missing ones are added: Antonis (VSS 2), the Spirit edition and the authors of the check plugins. The donate button (it was for VSS 2's maintainers) is gone, and no line is cut off on the right any more.
- **Changelog**: it now says why VSS 2's 4 checks are hidden, and that the SW presets set no lengthening target, as in Spirit: the one of Preferences is used (RS 20 if you chose "Spirit" at the first start, RS 23 if you chose "VSS 2 / Enhanced").

### Bug fixes

#### From VSS 2

- **An SSA file (v4.00) did not open** ("Range check error") when a style colour was written as a negative number, as many old SSA files do (a `BackColour` of `-2147483640`). The colour is now read on its 32 bits; saved again, it is written back the same.
- **The `Comment:` lines of an `.ass` / `.ssa` file were lost on saving** (notes, lines commented out in Aegisub). They are now kept, written back at the top of `[Events]`, and converted when saving to the other format.

#### From Spirit

- **Typography: a closing quote followed by a comma became an opening one** (`apprécié",` gave `apprécié« ,`). A quote is now opening only at the start of the text or after a space, and before a word; closing only after a word, and before punctuation, a space or the end. A quote that cannot be decided (`a"b`) is reported, not changed.

#### In 0.9.0

- **The spelling dictionary did not follow a language change** in Project Properties or in Preferences: the project had to be opened again. It now changes at once.
- **Translate with CrispASR dropped the second speaker of a dialogue** (`- We have to go now.` / `- Wait for me!` gave `- On doit y aller.`), in French, Italian and Greek, and in Greek it also dropped the italics. Each speaker is now translated on its own, and the dash, the tags and `{\an8}` are put back around the translation.

### Known issues

Unchanged since 0.9.0: see the list of 0.9.0 below.

## [0.9.0 beta] - 2026-11-29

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
- **Clean the SDH of the VO**: removes sound descriptions, speaker names, song lyrics and hearing-impaired dashes, and keeps a copy of the original.
- **AI with your own subscription**, in a panel next to the subtitle list:
  - the **AI** menu shows the panel (on the right of the list, resizable) and opens the AI settings;
  - use your **Claude** subscription (through Claude Code) or your **ChatGPT** subscription (through Codex), at no extra cost. You sign in and choose the model and the effort in Preferences → AI;
  - or use any **OpenAI-compatible server** (Ollama, LM Studio, OpenRouter...);
  - VSS 2's API keys (Claude, ChatGPT, Gemini) are still there, and now do all of this too. An API key is paid separately, per use, and is not included in the Claude or ChatGPT subscriptions;
  - VSS 2's **AI website** tab (a general chat that does not see the project) is off by default (Preferences → AI);
  - 4 tasks on the selected subtitle: translate, shorten, proofread, explain the problems. You can add an instruction about it ("shorter", "he says vous to her"). There is no general chat: the AI only works on the subtitles;
  - **Get context** writes a context sheet for what you are translating:
    - the AI works out what it is, from the file names and the dialogue, or from what you tell it;
    - it reads the whole VO, the original VO with its speaker names, and the translation so far, and it searches the web;
    - the sheet, in plain text, covers the story, the characters, who says tu or vous to whom, and the names and terms;
    - it is saved with the project and used for every question after that;
  - the AI gets the rules of the loaded preset (line length and line break, reading speed, dialogue dashes, italics, typography), and the speaker names of the original VO around the subtitle;
  - answers come as proposals that you apply yourself, and nothing is sent unless you ask.
- **Debug log**, off by default (Preferences → General): it lists the actions, windows and error messages, with the code address of each error. Nothing is sent anywhere.

### Improvements

- **A preset no longer changes your own settings.** The settings you chose in Preferences are the base. A preset only changes what it sets, and only while it is active. With no preset ("No active preset", or a project without a preset), your own settings apply again, not those of the last preset loaded.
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
  - Typography does not run while ITASA - Common errors is on;
  - Line takes the line length of ITASA - Row splitter while that check is on;
  - the preset editor and Preferences show them greyed, with the reason, under an Italian heading.
- **Neither do the Greek check and Spirit's.** On a Greek project:
  - Typography does not run while the Greek check is on;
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
- **Filter inside fix**: it no longer delays a start by more than the preset's scene change filter (500 ms in the US presets, 480 ms in the UK ones). Otherwise it moves the start earlier, by up to 200 ms.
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

- **Typography on Italian and Greek projects**: when the language's own check is unticked, Typography still applies its French rules.
- **Line lengths in a preset**: unticking the Italian or Greek check leaves Line at the lengths it had taken from it. Change them by hand.
- **The AI works on one subtitle at a time**: with several subtitles selected, only the one with the focus (the last one clicked) is translated, shortened, proofread or explained, and the others are left as they are. VSS 2 did the same.
- **Antidote**: Spirit's Antidote grammar check is not ported yet.

### Depending on where you come from

#### Coming from VSS 2

Everything above is new for you.

#### Coming from Spirit

Your checks, presets, columns and tools are all still there. What is new for you:

- **The VSS 2 base**: Unicode throughout, themes and a modern interface for Windows 10 / 11, the AI panel, the translation memory, CrispASR speech recognition, Split subtitle, the VO tools ("No VO", Align VO to the cursor, Shift all VO) and the other additions listed for Enhanced below.
- **What Enhanced added and VSS 2 kept**, such as scene change detection with ffmpeg over the whole video. Spirit used the video's keyframes, or ran its separate generate_scenechange_file tool (AviSynth + MVTools2).
- **Greek and Italian**: their checks, their presets and their dictionaries.
- **Everything under "New in this fork"** and the **Improvements** above.
- **What changes in your own checks**: "Spirit's checks and tools" under Improvements, "From Spirit" under Bug fixes, and Removed.

#### Coming from VSS Enhanced

You get everything above, plus everything VSS 2 added to Enhanced:

- Unicode throughout, themes, and a modern interface for Windows 10 / 11.
- **The AI panel**: a suggested translation of the VO, one subtitle at a time, with a Claude, ChatGPT or Gemini API key.
- **Translation memory**: series, terminology, acronyms, nomenclature, toponyms, history, import / export.
- **CrispASR**: speech recognition and translation of the audio.
- **Split subtitle** (into N files) and "Split at cursor".
- The video window locked next to the columns.
- "No VO (sign/caption)", Align VO to the cursor, and Shift all VO.
- **Find scene change in selection**.
- "Create new VSS project" when you right-click a video in the Explorer.
- More dictionary sites.
- The RS, CPS, Duration, Line and Balance columns.
