// -----------------------------------------------------------------------------
//  VisualSubSync
// -----------------------------------------------------------------------------
//  Copyright (C) 2003 Christophe Paris
// -----------------------------------------------------------------------------
//  This Program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation; either version 2, or (at your option)
//  any later version.
//
//  This Program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with GNU Make; see the file COPYING.  If not, write to
//  the Free Software Foundation, 675 Mass Ave, Cambridge, MA 02139, USA.
//  http://www.gnu.org/copyleft/gpl.html
// -----------------------------------------------------------------------------
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
// -----------------------------------------------------------------------------

unit PreferencesFormUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ComCtrls, CheckLst, IniFiles, ExtCtrls, TntCompatUnit, Menus,
  WAVDisplayerUnit, VirtualTrees, VirtualTrees.Types, JavaScriptPluginUnit,
  Buttons;

const
  WM_ENDEDITING = WM_USER + 736;

type
  PParamData = ^TParamData;
  // FIX: the tree's raw node-data block must NOT contain a managed type
  // (WideString) directly - VirtualTrees can raw-byte-copy node data
  // internally (e.g. during resize/validation/reordering) without knowing
  // about Delphi's string reference counting, which corrupts the string's
  // internal state and eventually the process heap. Instead, the node data
  // block holds only a plain Pointer (PParamData) to a separately,
  // properly Delphi-managed record (allocated via New/Dispose). PPParamData
  // is a pointer to that pointer, i.e. what GetNodeData actually returns.
  PPParamData = ^PParamData;
  TParamData = record
    Param : PJSPluginParam;
    ValueAsString : WideString;
    Changed: Boolean;
  end;

  TJSPluginInfo = class
    Enabled : Boolean;
    Name : WideString;
    // FIX: plugin file name, needed to recognise Italian-only (ITASA)
    // plugins - see IsItalianOnlyPlugin in main.pas
    Filename : WideString;
    Description : WideString;
    Msg: WideString;
    Color : TColor;
    ParamList : TList;

    constructor Create;
    destructor Destroy; override;
    procedure Assign(Value : TJSPluginInfo);
    procedure ClearParam;
    function GetParamByName(Name : WideString) : PParamData;
  end;

type
  TDefaultActionShortcut = record
    ActionName : string;
    ShortCut : string;
  end;

type
  // Describes a subtitle target language: the code used to store the
  // preference, the English name used inside AI prompts (Claude/ChatGPT/
  // Gemini need to be told "translate into <language>" in English, since
  // that's the working language of the prompt itself, regardless of what
  // the target language actually is), the name shown in the Preferences
  // dropdown, and the Windows codepage used to correctly decode an ANSI
  // subtitle file written in that language.
  TLanguageInfo = record
    Code : String;         // 'EL', 'DE', ... -- stored in the ini
    NameEnglish : String;  // 'Greek', 'German', ... -- used in AI prompts
    NameDisplay : String;  // 'Ελληνικά (Greek)', ... -- shown in the UI
    ANSICodepage : Integer; // Windows codepage for correct ANSI decoding
  end;

const
  // This list covers the language pairs most likely to come up for a
  // European fansubbing community. It's deliberately not exhaustive --
  // adding a language later is a one-line addition here, nothing else
  // needs to change structurally.
  //
  // NameDisplay uses #$XXXX Unicode codepoint escapes instead of literal
  // accented/Greek/Cyrillic characters. This source file has no UTF-8 BOM,
  // so Delphi reads it using the system ANSI codepage rather than UTF-8;
  // a literal non-ASCII character typed here would be whatever byte(s)
  // that codepage happens to produce, which garbles on any machine with a
  // different codepage than the one the file was last saved under (this
  // is exactly what happened the first time around). #$XXXX escapes are
  // plain ASCII in the source and always resolve to the same Unicode
  // codepoint regardless of the file's own encoding.
  SUPPORTED_LANGUAGES_COUNT = 12;
  SUPPORTED_LANGUAGES : array[0..SUPPORTED_LANGUAGES_COUNT-1] of TLanguageInfo = (
    (Code:'EL'; NameEnglish:'Greek';      NameDisplay:#$0395#$03BB#$03BB#$03B7#$03BD#$03B9#$03BA#$03AC+' (Greek)';      ANSICodepage:1253),
    (Code:'EN'; NameEnglish:'English';    NameDisplay:'English';                                                       ANSICodepage:1252),
    (Code:'DE'; NameEnglish:'German';     NameDisplay:'Deutsch (German)';                                              ANSICodepage:1252),
    (Code:'IT'; NameEnglish:'Italian';    NameDisplay:'Italiano (Italian)';                                            ANSICodepage:1252),
    (Code:'ES'; NameEnglish:'Spanish';    NameDisplay:'Espa'+#$00F1+'ol (Spanish)';                                    ANSICodepage:1252),
    (Code:'FR'; NameEnglish:'French';     NameDisplay:'Fran'+#$00E7+'ais (French)';                                    ANSICodepage:1252),
    (Code:'PT'; NameEnglish:'Portuguese'; NameDisplay:'Portugu'+#$00EA+'s (Portuguese)';                               ANSICodepage:1252),
    (Code:'NL'; NameEnglish:'Dutch';      NameDisplay:'Nederlands (Dutch)';                                            ANSICodepage:1252),
    (Code:'TR'; NameEnglish:'Turkish';    NameDisplay:'T'+#$00FC+'rk'+#$00E7+'e (Turkish)';                            ANSICodepage:1254),
    (Code:'RO'; NameEnglish:'Romanian';   NameDisplay:'Rom'+#$00E2+'n'+#$0103+' (Romanian)';                           ANSICodepage:1250),
    (Code:'PL'; NameEnglish:'Polish';     NameDisplay:'Polski (Polish)';                                               ANSICodepage:1250),
    (Code:'RU'; NameEnglish:'Russian';    NameDisplay:#$0420#$0443#$0441#$0441#$043A#$0438#$0439+' (Russian)';        ANSICodepage:1251)
  );

// Looks up a language by its stored code. Falls back to Greek (the
// community's own default) if the code is empty, unrecognized, or was
// read from an older ini file that predates this setting -- this keeps
// existing fansubbers.gr projects behaving exactly as before.
function GetLanguageInfoByCode(const Code : String) : TLanguageInfo;
// Fork: "0.1" or "0,1" between Min and Max, else Default.
function ParseFloatRange(const Text : string; Default, Min, Max : Double) : Double;
// Fork: lengthening target and language keys of a preset / the app ini
// (also used by the preset manager, PresetManagerUnit).
function ReadRsTargetKeys(IniFile : TCustomIniFile; const Section : String;
  var Mode : Integer; var Value : Double; var Level : Integer) : Boolean;
procedure WriteRsTargetKeys(IniFile : TCustomIniFile; const Section : String;
  Mode : Integer; Value : Double; Level : Integer);
function RsTargetOf(Mode : Integer; Value : Double; Level : Integer) : Double;
function ReadLanguageCode(IniFile : TCustomIniFile; const Section : String) : String;

// Fork: the 4 settings that the Spirit edition, VSS 2 and VSS Enhanced set
// differently. Asked at first start (main.pas); the "Spirit / VSS 2 /
// Enhanced..." button of Preferences sets them again later. Way 0 = Spirit,
// 1 = VSS 2, 2 = Enhanced; a row with 2 ways has one for VSS 2 and Enhanced.
const
  HABIT_ROWS = 4;
type
  THabitChoices = array[0..HABIT_ROWS-1] of Integer; // -1: no answer
function HabitWays(Row : Integer) : Integer;
procedure WriteHabitKeys(Ini : TCustomIniFile; Row, Way : Integer);
function AskHabits(var C : THabitChoices; FirstRun : Boolean; const Note : String) : Boolean;

type
  TConfigObject = class
  private
    procedure ClearJSPluginInfoList;
  public
    // Web server
    ServerPort : Integer;
    EnableCompression : Boolean;
    // Misc
    SwapSubtitlesList : Boolean;
    DisableSubtitleEdition : Boolean;
    EnableToggleCreation : Boolean;
    // Fork: check the errors again after a fix (File menu, error list menu)
    RecheckAfterFix : Boolean;
    // FEATURE (0.9.5): the size of the band above the list (Shift + wheel), in %
    BandZoom : Integer;
    EnableMouseAntiOverlapping : Boolean;
    EnableMouseSnapping : Boolean;
    SpaceKeyModifyTiming : Boolean;
    SpaceKeyCPSTarget : Integer;
    // Fork: reading speed target used when a plugin lengthens a subtitle
    // that is too fast. RsTargetMode 0 = one RS value (RsTargetValue),
    // 1 = aim for at least a level (RsTargetLevel 0..3 = Perfect, Good,
    // A bit fast, Fast acceptable), i.e. just under the top of that level.
    // Stored in [Misc] RsTargetMode / RsTargetValue / RsTargetLevel; old
    // Spirit presets only have [Misc] SpaceKeyRSTargetIndex (0..3), read
    // as a value (20 / 26.95 / 30.95 / 34.95).
    RsTargetMode : Integer;
    RsTargetValue : Double;
    RsTargetLevel : Integer;
    // Fork: the active preset (the last one loaded). The language and the
    // lengthening target it sets take priority over the app settings
    // ('' / False = the preset does not set them). Remembered in the app
    // ini, section [ActivePreset].
    PresetFile : String;
    // Fork: the app's own value of every setting the active preset
    // changed ([Section] Key = value as SaveIni writes it), nil when no
    // preset is active. Used to go back to the app settings (no preset, or
    // another preset) and to save the app settings, never the preset's.
    PresetBase : TMemIniFile;
    // Fork: what the active preset file sets (copied when it is applied).
    PresetKeys : TMemIniFile;
    PresetLanguage : String;
    // Fork: the active preset's spelling dictionary ([General] Dictionary,
    // as in Spirit's presets), '' = none.
    PresetDictionary : String;
    PresetHasRsTarget : Boolean;
    PresetRsTargetMode : Integer;
    PresetRsTargetValue : Double;
    PresetRsTargetLevel : Integer;
    SpaceKeyMinimalDuration : Integer;
    SpaceKeyBlankBetweenSubtitles : Integer;
    MaximumSubtitleDuration : Integer;
    LoadMostRecentProjectOnStartup : Boolean;
    DictionaryOnLineEnabled : Boolean;
    DictionaryOnLineExcludeTextPipe : Boolean;
    QuickSmartSilentZonePanels : Boolean;
    UseInternalFilters : Boolean;
    DoNotUseInternalFiltersOnCreateProject : Boolean;
    UseDefaultCodecOnCreateProject : Boolean;
    UseAlternativeCodecOnCreateProject : Boolean;
    ForceStopOnPausing : Boolean;
    ForceWavDisplayPlayback : Boolean;
    DoubledSubResolution : Boolean;
    ForceNoDesktopComposition : Boolean;
    PreferVmr7VideoRenderer : Boolean;
    PreferVmr9VideoRenderer : Boolean;
    UseReclockAudioRenderer : Boolean;
    SpaceKeyMoveAfterSmartButtonIsUsed : Integer;
    SubtitlePreviewDelay : Integer;
    AutoPlaySmartButtonIsUsed : Boolean;
    AutoScrollWavDisplay : Boolean;
    AutoScrollSubtitles : Boolean;
    SilentZoneThreshold : Integer;
    SilentZoneDuration: Integer;
    SilentZoneMinimunBetweenZones: Integer;
    UseDefaultInternalCodec : boolean;
    UseAlternativeInternalCodec : boolean;
    LavVHwNone : Boolean;
    LavVQuickSync : Boolean;
    LavVCuda : Boolean;
    LavVDxva2 : Boolean;
    EnableLavAudioMixing : boolean;
    LavPreferredLanguages : String;
    ForceRegisteredCodecs : boolean;
    CheckUpdates : Boolean;
    // Fork: write debug.log in the settings folder (see DebugLogUnit)
    DebugLog : Boolean;
    OnLineSearchDict1 : Boolean;
    WordReferenceLanguage : String;
    OnLineSearchDict3 : Boolean;
    OnLineSearchDict5 : Boolean;
    OnLineSearchDict6 : Boolean;
    GlosbeLanguage : String;
    // FEATURE: Merriam-Webster dictionary tab (off by default).
    OnLineSearchDictMerriamWebster : Boolean;
    TextColorCustomColors : WideString;
    TranslationAlternativesCount : Integer;
    TargetLanguage : String;
    LinkDictionaries : WideString;
    ClaudeAPIKey : String;
    ChatGPTAPIKey : String;
    GeminiAPIKey : String;
    // Fork: AI tab, Claude Code (the user's own sign-in) and
    // OpenAI-compatible servers (Ollama, LM Studio, OpenRouter...).
    // [AI] section of the ini. See AIAgentUnit.pas.
    AIClaudeCodePath : String;   // '' = found automatically
    AIClaudeCodeModel : String;  // '' = Claude Code's default
    AIClaudeCodeEffort : String; // '' = Claude Code's default
    AICodexPath : String;        // '' = found automatically
    AICodexModel : String;       // '' = Codex's default
    AICodexEffort : String;      // '' = Codex's default
    AIServerURL : String;
    AIServerModel : String;
    AIServerKey : String;
    AIProvider : Integer;        // index in the AI panel's list (3 = Claude Code)
    AIPanelVisible : Boolean;
    // FEATURE (0.9.2): AI off by default, and each AI enabled on its own.
    // Off: VSS never starts Claude Code or Codex, nor sends anything to an
    // AI (AIAgentUnit's AIAllow... switches, set from these).
    AIEnabled : Boolean;
    AIUseClaudeCode, AIUseCodex, AIUseAPIKeys, AIUseServer : Boolean;
    AIPanelWidth : Integer;      // 0 = default
    AIPanelDocked : Boolean;     // FEATURE: anchored on the right of the main window (else its own window)
    AIPanelTab : Integer;        // FEATURE: the tab of the AI panel shown last
    // FEATURE (0.9.2): in the AI panel's own window, Context and History
    // beside the tabs (their width, 0 = default).
    AIBesideContext, AIBesideHistory : Boolean;
    AIBesideContextWidth, AIBesideHistoryWidth : Integer;
    // FEATURE (0.9.4): the order of the columns of the Translate / check
    // list ('' = as made), see AIChecksColumnOrder
    AIChecksColumns : string;
    // FEATURE (0.9.4): the Shorten choice, see AIChecksShortenMode
    AIChecksShorten : Integer;
    // FIX (0.9.5): "Subtitles per request" of the AI panel, kept (it went
    // back to 40 at each start)
    AIChecksPerRequest : Integer;
    // FEATURE (0.9.5): "AI gets the TM of the series" of the AI panel, kept
    AIChecksTM : Boolean;
    // The "AI website" tab (the AI's own site, a general chat that does
    // not see the project): hidden unless asked for.
    AIWebsiteTab : Boolean;
    // Model used with each API key ('' = the default of AIAgentUnit).
    AIClaudeAPIModel, AIChatGPTAPIModel, AIGeminiAPIModel : string;
    FlippedPicture : Boolean;
    FlippedSubtitles : Boolean;
    AccentsAssistant : Boolean;
    UTF8AsDefault : Boolean;
    KeepDurationIntact : Boolean;

    CustomText : WideString;
    // Split at cursor: divide the text lines between the two new
    // subtitles instead of copying the whole text into both.
    SplitDivideLines : Boolean;

    WavColors : TWavColors;
    WavColorsTemp : TWavColors;

    // desynch tools
    DesynchToolsAutoReset : boolean;
    DesynchUseColorsForSubtitles : boolean;
    DesynchUseIconsForSubtitles : boolean;
    DesynchAssumeFirstSubtitleSynched : boolean;
    DesynchLog : boolean;

    // Hotkeys
    ListHotkeys : TList;
    ListDefaultHotkeys : TList;
    // Mouse
    MouseWheelTimeScrollModifier : TMouseWheelModifier;
    MouseWheelVZoomModifier : TMouseWheelModifier;
    MouseWheelHZoomModifier : TMouseWheelModifier;
    MouseEnableSSATimingMode : Boolean;
    // Backup
    EnableBackup : Boolean;
    AutoBackupEvery : Integer;
    AutoSaveWhenPlaying : Boolean;
    // Plugins
    ListJSPlugin : TList;
    // Fonts
    SubListFont : string;
    SubTextFont : string;
    SubVideoFont : string;
    TransparencySubVideoFont : Integer;
    OutlineSubVideoFont : Integer;
    OutlineSubVideoColorFont : TColor;
    TransparencyOutlineSubVideoFont : Integer;
    ShadowSubVideoFont : Integer;
    ShadowSubVideoColorFont : TColor;
    TransparencyShadowSubVideoFont : Integer;
    // WAV Display
    ShowSceneChange : Boolean;
    SceneChangeStartOffset : Integer;
    SceneChangeStopOffset : Integer;
    SceneChangeFilterOffset : Integer;
    // Fork: scene change detection. Method 0 = ffmpeg (built in, VSS 2's),
    // 1 = scenecut (built in). FfmpegThreshold: ffmpeg's scene score for
    // the whole video (VSS 2: 0.10). FindMinScore: "Find scene change in
    // selection" gives up below this score (0 = always the best frame).
    SceneDetectMethod : Integer;
    SceneFfmpegThreshold : Double;
    SceneFindMinScore : Double;
    ShowTextInWAVDisplay : Boolean;
    ShowSpecialTagSubs : Boolean;
    SwapSubVO : Boolean;
    DisableVOShowTextInWAVDisplay : Boolean;
    EnableShowVideoForNewProject : Boolean;
    EnableDetachedVideoForNewProject : Boolean;
    VideoAlwaysOnTop : Boolean;
    ImproveReadabilityTag : Boolean;
    ImproveVisibilitySC : Boolean;
    ApplicationTheme : WideString;
    //Default Path
    DefaultPath: WideString;
    ForceDefaultPath:Boolean;
    // Mod string
    ModString : WideString;

    constructor Create;
    destructor Destroy; override;
    procedure SetDefault;
    procedure SaveIni(IniFile : TCustomIniFile);
    procedure LoadIni(IniFile : TCustomIniFile; IsPresets : Boolean);
    procedure ApplyPresetFile(const Path : WideString);
    procedure RestoreAppSettings;
    procedure SaveAppSettings(IniFile : TCustomIniFile);
    function Snapshot : TMemIniFile;
    procedure KeepChangesAsAppSettings(Before : TMemIniFile);
    procedure SetDefaultHotKeys(ActionList : TTntActionList);
    procedure UpdatePluginList;
    function GetJSPluginInfoByName(Name : WideString) : TJSPluginInfo;
    function EffectiveRsTarget : Double;
    function PresetRsTarget : Double;
    procedure ClearActivePreset;
    function NearestSpiritRsTargetIndex : Integer;
    function PresetChangesSetting(const Section, Key : String) : Boolean;
    function PresetSetsSetting(const Section, Key : String) : Boolean;
    procedure SetAppValues(Ini : TCustomIniFile);
    procedure ApplyParam(JSPlugin : TJavaScriptPlugin);
  end;

  THotkeyListItemData = class
    Action : TTntAction;
    NormalShortCut : TShortCut;
    TimingShortCut : TShortCut;
    procedure Assign(Source : THotkeyListItemData);
  end;

  TPreferencesForm = class(TForm)
    PageControlPreferences: TTntPageControl;
    tsGeneral: TTntTabSheet;
    tsErrorChecking: TTntTabSheet;
    GroupBoxWebServer: TTntGroupBox;
    EditServerPort: TTntEdit;
    TntLabel1: TTntLabel;
    ListErrorChecking: TTntCheckListBox;
    UpDownServerPort: TTntUpDown;
    GroupBoxMisc: TGroupBox;
    chkAssociateExtVSSPRJ: TCheckBox;
    chkSwapSubList: TCheckBox;
    tsHotKeys: TTntTabSheet;
    ListHotkeys: TTntListView;
    tsMouse: TTntTabSheet;
    GroupBox2: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    ComboWheelTimeScrollModifier: TComboBox;
    ComboWheelVZoomModifier: TComboBox;
    ComboWheelHZoomModifier: TComboBox;
    GroupBox3: TGroupBox;
    chkEnableSSATimingMode: TCheckBox;
    GroupBoxBackup: TGroupBox;
    chkCreateBackup: TCheckBox;
    bttOpenBackupDir: TButton;
    EditBackupTime: TEdit;
    Label6: TLabel;
    UpDownBackupTime: TUpDown;
    Panel1: TPanel;
    Panel2: TPanel;
    TntLabel3: TTntLabel;
    lbErrorDescription: TTntLabel;
    TntLabel4: TTntLabel;
    ShapeErrorColor: TShape;
    Bevel1: TBevel;
    ListPluginParam: TVirtualStringTree;
    tsFonts: TTntTabSheet;
    FontDialog1: TFontDialog;
    TntGroupBox2: TTntGroupBox;
    EditSubListFont: TTntEdit;
    bttSubListFont: TTntButton;
    TntGroupBox3: TTntGroupBox;
    EditSubTextFont: TTntEdit;
    bttSubTextFont: TTntButton;
    chkAutoSaveWhenPlaying: TCheckBox;
    chkEnableMouseAntiOverlapping: TCheckBox;
    chkEnableMouseSnapping: TCheckBox;
    tsTimingMode: TTntTabSheet;
    TntGroupBox4: TTntGroupBox;
    chkEnableSubCreationWithSpaceKey: TCheckBox;
    chkSpaceKeyModifyTiming: TCheckBox;
    chkDisableSubEditionInTimingMode: TCheckBox;
    bttOpenBackupTempDir: TButton;
    tsWAVDisplay: TTntTabSheet;
    TntGroupBox5: TTntGroupBox;
    chkSceneChange: TCheckBox;
    EditSCStartOffset: TEdit;
    UpDownSCStart: TTntUpDown;
    EditSCStopOffset: TEdit;
    UpDownSCStop: TTntUpDown;
    TntGroupBox6: TTntGroupBox;
    chkShowTextInWAVDisplay: TCheckBox;
    TntLabel9: TTntLabel;
    TntLabel10: TTntLabel;
    TntLabel11: TTntLabel;
    TntLabel12: TTntLabel;
    EditSCFilterOffset: TEdit;
    UpDownSCFilter: TTntUpDown;
    lblSCDetect: TTntLabel;
    rbSCFfmpeg: TRadioButton;
    lblSCThreshold: TTntLabel;
    edSCThreshold: TEdit;
    rbSCScenecut: TRadioButton;
    lblSCFindMinScore: TTntLabel;
    edSCFindMinScore: TEdit;
    Bevel2: TBevel;
    Bevel3: TBevel;
    Bevel4: TBevel;
    Bevel5: TBevel;
    Bevel6: TBevel;
    Bevel7: TBevel;
    Bevel8: TBevel;
    tsSubtitle: TTntTabSheet;
    TntGroupBox1: TTntGroupBox;
    TntLabel8: TTntLabel;
    EditBlankBetweenSub: TTntEdit;
    UpDownBlankBetweenSub: TTntUpDown;
    TntLabel13: TTntLabel;
    TntLabel2: TTntLabel;
    EditCPSTarget: TTntEdit;
    UpDownCPSTarget: TTntUpDown;
    TntLabel7: TTntLabel;
    EditMinimalDuration: TTntEdit;
    UpDownMinimalDuration: TTntUpDown;
    pmErrorChecking: TPopupMenu;
    pmiSelectAll: TMenuItem;
    pmiUnselectAll: TMenuItem;
    PanelHotKey: TPanel;
    TntLabel5: TTntLabel;
    ComboHotkeyMode: TTntComboBox;
    HotKey1: THotKey;
    TntLabel6: TTntLabel;
    Bevel9: TBevel;
    TntPanel1: TTntPanel;
    bttOk: TTntButton;
    bttCancel: TTntButton;
    EditMaximalDuration: TTntEdit;
    UpDownMaximumDuration: TTntUpDown;
    TntLabel14: TTntLabel;
    chkAssociateExtSRT: TCheckBox;
    chkAssociateExtSSA: TCheckBox;
    chkAssociateExtASS: TCheckBox;
    chkLoadMostRecentProjectOnStartup: TCheckBox;
    ChkQuickSmartSilentZonePanels: TCheckBox;
    chkDisableVOShowTextInWAVDisplay: TCheckBox;
    TntLabelMoveAfterSmartButtonIsUsed: TTntLabel;
    EditMoveAfterSmartButtonIsUsed: TTntEdit;
    UpDownMoveAfterSmartButtonIsUsed: TTntUpDown;
    ChkMoveAfterSmartButtonIsUsed: TCheckBox;
    tsDesynchTools: TTntTabSheet;
    TntGroupBox7: TTntGroupBox;
    ChkDesynchToolsAutoReset: TCheckBox;
    ChkDesynchUseColorsForSubtitles: TCheckBox;
    ChkDesynchUseIconsForSubtitles: TCheckBox;
    ChkDesynchAssumeFirstSubtitleSynched: TCheckBox;
    ChkDesynchLog: TCheckBox;
    chkEnableCompression: TCheckBox;
    chkShowSpecialTagSubs: TCheckBox;
    ChkCustomText: TTntCheckBox;
    EditCustomText: TTntEdit;
    chkSplitDivideLines: TTntCheckBox;
    lblRsTarget: TTntLabel;
    rbRsVss2: TTntRadioButton;
    rbRsSpirit: TTntRadioButton;
    rbRsCustom: TTntRadioButton;
    edRsCustom: TTntEdit;
    rbRsLevel: TTntRadioButton;
    cbRsLevel: TTntComboBox;
    lblRsTargetHint: TTntLabel;
    lblRsPresetNote: TTntLabel;
    lblTargetLanguageNote: TTntLabel;
    Bevel10: TBevel;
    TntGroupBox9: TTntGroupBox;
    TntLabel19: TTntLabel;
    ColorDialog1: TColorDialog;
    ShapeWC: TTntShape;
    TntLabel20: TTntLabel;
    ShapeWBC: TTntShape;
    TntLabel21: TTntLabel;
    ShapeCC: TTntShape;
    TntLabel22: TTntLabel;
    ShapeRC1: TTntShape;
    TntLabel23: TTntLabel;
    ShapeRC2: TTntShape;
    TntLabel24: TTntLabel;
    ShapeRCNE: TTntShape;
    ButtonDefaultWavColours: TTntButton;
    chkSwapSubVO: TCheckBox;
    TsPlayback: TTntTabSheet;
    TntGroupBoxPlaybackOptions: TTntGroupBox;
    ChkUseInternalFilters: TCheckBox;
    ChkDefaultInternalCodec: TRadioButton;
    ChkAlternativeInternalCodec: TRadioButton;
    GroupBoxLavVideoHwModes: TGroupBox;
    ChkLavVQuickSync: TRadioButton;
    ChkLavVCuda: TRadioButton;
    ChkLavVDxva2: TRadioButton;
    ChkLavVHwNone: TRadioButton;
    ChkDoubledSubResolution: TCheckBox;
    ChkDisableDesktopComposition: TCheckBox;
    ChkForceStopOnPausing: TCheckBox;
    ChkUseReclockAudioRenderer: TCheckBox;
    labelMessagePlaybackAvailable: TLabel;
    GroupBoxCreateProject: TGroupBox;
    ChkDoNotUseInternalFiltersOnCreateProject: TCheckBox;
    ChkUseDefaultCodecOnCreateProject: TCheckBox;
    ChkUseAlternativeCodecOnCreateProject: TCheckBox;
    ChkEnableLavAudioMixing: TCheckBox;
    ChkDefaultPath: TTntCheckBox;
    LblDefaultPath: TTntLabel;
    ChkForceDefaultPath: TTntCheckBox;
    ChkForceRegisteredCodecs: TCheckBox;
    EditLavPreferredLanguages: TLabeledEdit;
    chkEnableShowVideoForNewProject: TCheckBox;
    chkEnableDetachedVideoForNewProject: TCheckBox;
    chkVideoAlwaysOnTop: TCheckBox;
    TntGroupBox10: TTntGroupBox;
    EditSubVideoFont: TTntEdit;
    bttSubVideoFont: TTntButton;
    TntLabel25: TTntLabel;
    EditOutlineSubVideoFont: TEdit;
    UpDownSubVideoOutline: TTntUpDown;
    TntLabel26: TTntLabel;
    EditShadowSubVideoFont: TEdit;
    UpDownSubVideoShadow: TTntUpDown;
    ShapeSubVideoOutline: TTntShape;
    ShapeSubVideoShadow: TTntShape;
    ButtonDefaultSubtitlesVideo: TTntButton;
    TntLabel27: TTntLabel;
    TrackBarTransparencySubVideo: TTntTrackBar;
    TrackBarTransparencyOutline: TTntTrackBar;
    TrackBarTransparencyShadow: TTntTrackBar;
    tsDictionary: TTntTabSheet;
    TntGroupBoxOnlineDictSearch: TTntGroupBox;
    chkOnLineSearchDict1: TCheckBox;
    chkOnLineSearchDict3: TCheckBox;
    chkDictionaryOnLineEnabled: TCheckBox;
    chkDictionaryOnLineExcludeTextPipe: TCheckBox;
    chkOnLineSearchDict5: TCheckBox;
    chkOnLineSearchDict6: TCheckBox;
    cbbGlosbeLanguage: TComboBox;
    chkFlippedPicture: TCheckBox;
    chkFlippedSubtitles: TCheckBox;
    lbledtLinkDictionaries: TLabeledEdit;
    GroupBoxRenderer: TGroupBox;
    ChkPreferVmr9VideoRenderer: TRadioButton;
    ChkPreferVmr7VideoRenderer: TRadioButton;
    cbbWordReferenceLanguage: TComboBox;
    LabelClaudeAPIKey: TTntLabel;
    editClaudeAPIKey: TTntEdit;
    LabelChatGPTAPIKey: TTntLabel;
    editChatGPTAPIKey: TTntEdit;
    LabelGeminiAPIKey: TTntLabel;
    editGeminiAPIKey: TTntEdit;
    LabelTranslationAlternativesCount: TTntLabel;
    cbbTranslationAlternativesCount: TComboBox;
    GroupBoxTargetLanguage: TTntGroupBox;
    LabelTargetLanguage: TTntLabel;
    cbbTargetLanguage: TComboBox;
    chkUTF8AsDefault: TCheckBox;
    TimerCheckCodec: TTimer;
    bttSetHotkey: TButton;
    bttClearHotkey: TButton;
    bttResetAllHotkeys: TButton;
    ChkUpdates: TCheckBox;
    chkDebugLog: TCheckBox;
    bttOpenDebugLog: TButton;
    chkAccentsAssistant: TCheckBox;
    bttBackupConfiguration: TButton;
    bttRestoreConfiguration: TButton;
    TntRestoreConfigurationOpenDialog: TTntOpenDialog;
    TntBackupConfigurationSaveDialog: TTntSaveDialog;
    ChkForceWavDisplayPlayback: TCheckBox;
    EditSubtitlePreviewDelay: TTntEdit;
    TntLabelDelayPreviewVideo: TTntLabel;
    UpDownSubtitlePreviewDelay: TTntUpDown;
    TntLabelSC: TTntLabel;
    ShapeSC: TTntShape;
    chkImpoveReadabilityTag: TCheckBox;
    chkImproveVisibilitySC: TCheckBox;
    procedure bttOkClick(Sender: TObject);
    procedure bttCancelClick(Sender: TObject);
    procedure ListErrorCheckingClick(Sender: TObject);
    procedure chkAssociateExtVSSPRJClick(Sender: TObject);
    procedure ListHotkeysSelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
    procedure ComboHotkeyModeSelect(Sender: TObject);
    procedure rbRsTargetClick(Sender: TObject);
    procedure edRsCustomChange(Sender: TObject);
    procedure cbRsLevelSelect(Sender: TObject);
    procedure ListHotkeysDeletion(Sender: TObject; Item: TListItem);
    procedure bttOpenBackupDirClick(Sender: TObject);
    procedure bttOpenDebugLogClick(Sender: TObject);
    procedure ListPluginParamGetText(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
      var CellText: string);
    procedure ListPluginParamFreeNode(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure ListPluginParamEditing(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; var Allowed: Boolean);
    procedure ListPluginParamCreateEditor(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; out EditLink: IVTEditLink);
    procedure ListPluginParamFocusChanged(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex);
    procedure ListErrorCheckingClickCheck(Sender: TObject);
    procedure bttSubListFontClick(Sender: TObject);
    procedure bttSubTextFontClick(Sender: TObject);
    procedure bttOpenBackupTempDirClick(Sender: TObject);
    procedure ListPluginParamGetHint(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex;
      var LineBreakStyle: TVTTooltipLineBreakStyle;
      var HintText: string);
    procedure pmiSelectAllClick(Sender: TObject);
    procedure pmiUnselectAllClick(Sender: TObject);
    procedure chkAssociateExtSRTClick(Sender: TObject);
    procedure chkAssociateExtSSAClick(Sender: TObject);
    procedure chkAssociateExtASSClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ChkQuickSmartSilentZonePanelsClick(Sender: TObject);
    procedure chkDictionaryOnLineEnabledClick(Sender: TObject);
    procedure ChkUseInternalFiltersClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure ChkDefaultInternalCodecClick(Sender: TObject);
    procedure ChkAlternativeInternalCodecClick(Sender: TObject);
    procedure ChkCustomTextClick(Sender: TObject);
    procedure ShapeWCMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ButtonDefaultWavColoursClick(Sender: TObject);
    procedure ChkDoNotUseInternalFiltersOnCreateProjectClick(
      Sender: TObject);
    procedure ChkUseDefaultCodecOnCreateProjectClick(Sender: TObject);
    procedure ChkUseAlternativeCodecOnCreateProjectClick(Sender: TObject);
    procedure bttResetAllHotkeysClick(Sender: TObject);
    procedure bttSetHotkeyClick(Sender: TObject);
    procedure bttClearHotkeyClick(Sender: TObject);
    procedure ChkDefaultPathClick(Sender: TObject);
    procedure LblDefaultPathClick(Sender: TObject);
    procedure bttSubVideoFontClick(Sender: TObject);
    procedure ShapeSubVideoOutlineMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ShapeSubVideoShadowMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ButtonDefaultSubtitlesVideoClick(Sender: TObject);
    procedure chkOnLineSearchDict1Click(Sender: TObject);
    procedure chkOnLineSearchDict6Click(Sender: TObject);
    procedure TimerCheckCodecTimer(Sender: TObject);
    procedure bttBackupConfigurationClick(Sender: TObject);
    procedure bttRestoreConfigurationClick(Sender: TObject);
  private
    { Private declarations }
    ListDefaultHotkeys : TList;

    LavVideoQuickSyncModeAvaiable : Boolean;
    LavVideoCudaAvaiable : Boolean;
    LavVideoDxva2Avaiable : Boolean;
    // FEATURE: "Include Merriam-Webster" - created in code, see FormCreate.
    chkOnLineSearchDictMerriamWebster : TCheckBox;
    // Fork: the AI tab, created in code (see CreateAIControls).
    edAIClaudePath, edAICodexPath, edAIServerURL, edAIServerModel,
      edAIServerKey : TEdit;
    cbAIProvider, cbAIClaudeModel, cbAIClaudeEffort, cbAICodexModel,
      cbAICodexEffort : TComboBox;
    lblAIClaudeStatus, lblAICodexStatus : TLabel;
    chkAIWebsiteTab : TCheckBox;
    // FEATURE (0.9.2): AI off by default, each AI enabled on its own.
    chkAIEnabled, chkAIUseClaudeCode, chkAIUseCodex, chkAIUseAPIKeys,
      chkAIUseServer : TCheckBox;
    btnAIClaudeSignIn, btnAIClaudeCheck, btnAICodexSignIn, btnAICodexCheck : TButton;
    FAILoading : Boolean;
    cbAIClaudeAPIModel, cbAIChatGPTAPIModel, cbAIGeminiAPIModel : TComboBox;
    sbAI : TScrollBox;

    function GetCurrentModeShortCut(HLID : THotkeyListItemData) : TShortCut;
    function GetCurrentModeShortCutFromList : TShortCut;
    procedure SetCurrentModeShortCut(HLID : THotkeyListItemData; ShortCut : TShortCut);
    procedure SetCurrentModeShortCutFromList(ShortCut : TShortCut);
    procedure WMEndEditing(var Message: TMessage); message WM_ENDEDITING;
    procedure ClearErrorList;
    procedure CreateAIControls;
    procedure tsAIShow(Sender : TObject);
    procedure SetModelCombo(CB : TComboBox; const Model : string);
    function ModelOfCombo(CB : TComboBox) : string;
    procedure btnAICheckClick(Sender : TObject);
    procedure btnAIClaudeSignInClick(Sender : TObject);
    procedure btnAICodexSignInClick(Sender : TObject);
    procedure AISignIn(IsCodex : Boolean);
    procedure chkAIUseClick(Sender : TObject);
    procedure UpdateAIUseControls;
    procedure UpdateAssociationCheckBoxes;
    function CheckRegistryAccess : Boolean;
    procedure UpdateLavVideoCodecHwModeSupported;
    function ExecuteFontDialog : Boolean;
    procedure chkVideoContextMenuClick(Sender : TObject);
    // Fork: the checks of the language and the checks they change (Italian
    // and Greek projects).
    function ListInfo(const Name : string) : TJSPluginInfo;
    function PrefsTypoBlocked : Boolean;
    function PrefsLineRiga : Integer;
    function ParamLockedValue(ParamData : PParamData; out Value : WideString) : Boolean;
    procedure GroupLanguageChecks;
    procedure UpdateLanguageLocks;
    procedure ListPluginParamPaintText(Sender: TBaseVirtualTree; const TargetCanvas: TCanvas;
      Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType);
  private
    // Fork: the "Spirit / VSS 2 / Enhanced..." button (created in code).
    FConfig : TConfigObject;
    bttHabits : TButton;
    procedure bttHabitsClick(Sender : TObject);
    function FormValue(const Section, Key : String) : String;
    function HabitAppValue(const Section, Key : String) : String;
    function CurrentHabit(Row : Integer) : Integer;
    procedure SetHabitValue(const Section, Key, Value : String);
  public
    // Fork: the AI tab (AI > AI settings in the main window opens it).
    tsAI : TTntTabSheet;
    { Public declarations }
    // FEATURE: "Create new VSS project" in the right-click menu of video
    // files - created in code, see FormCreate. Public: main.pas disables
    // it in the Store version, like the other file associations.
    chkVideoContextMenu : TCheckBox;
    // Fork: app values the button set for settings the active preset sets;
    // main.pas hands them to TConfigObject.SetAppValues after OK.
    HabitAppValues : TMemIniFile;
    procedure LoadConfig(Config : TConfigObject);
    procedure SaveConfig(Config : TConfigObject);
    procedure TempSaveWavColors(Config : TConfigObject);
  end;

  TPropertyEditLink = class(TInterfacedObject, IVTEditLink)
  private
    FEditControl: TWinControl; // One of the property editor classes.
    FTree: TVirtualStringTree; // A back reference to the tree calling.
    FNode: PVirtualNode;       // The node being edited.
    FColumn: Integer;          // The column of the node being edited.
  protected
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditIntegerKeyPress(Sender: TObject; var Key: Char);
    procedure EditFloatKeyPress(Sender: TObject; var Key: Char);
  public
    destructor Destroy; override;

    function BeginEdit: Boolean; stdcall;
    function CancelEdit: Boolean; stdcall;
    function EndEdit: Boolean; stdcall;
    function GetBounds: TRect; stdcall;
    function PrepareEdit(Tree: TBaseVirtualTree; Node: PVirtualNode; Column: TColumnIndex): Boolean; stdcall;
    procedure ProcessMessage(var Message: TMessage); stdcall;
    procedure SetBounds(R: TRect); stdcall;
  end;

  function PreferencesFormInstance : TPreferencesForm;

const
  // Fork: Spirit's reading speed targets (its "Perfect / Good / A bit fast /
  // Fast, acceptable" choice, [Misc] SpaceKeyRSTargetIndex 0..3).
  SPIRIT_RS_TARGETS : array[0..3] of Double = (20, 26.95, 30.95, 34.95);
  // Fork: "aim for at least a level": just under the top of each RS level
  // (Perfect < 23, Good < 27, A bit fast < 31, Fast acceptable < 35).
  RS_LEVEL_TARGETS : array[0..3] of Double = (22.95, 26.95, 30.95, 34.95);
  RS_LEVEL_NAMES : array[0..3] of string = ('Perfect', 'Good', 'A bit fast', 'Fast, acceptable');

implementation

uses Vcl.Themes, AIAgentUnit, Math, MiscToolsUnit, GlobalUnit, ActnList, Mask, LogWindowFormUnit, FileCtrl,
  main, Renderer, HTTPSend, DsiWin32, Md5, System.Zip, ShellAPI, DebugLogUnit;

{$R *.dfm}

// Fork: the settings that the Spirit edition, VSS 2 and VSS Enhanced set
// differently (see HABIT_ROWS). Way 2 is what Enhanced 1.2.33 starts with
// (its deploy\VisualSubSync.ini).
const
  HABIT_TITLE : array[0..HABIT_ROWS-1] of string = (
    'Lengthening target: the reading speed (RS) a fix aims at when it lengthens a too fast subtitle',
    'Mouse wheel on the waveform',
    'Scene changes on the waveform',
    'Speed check, when no preset sets it');
  HABIT_COUNT : array[0..HABIT_ROWS-1] of Integer = (2, 3, 2, 3);
  HABIT_OPTION : array[0..HABIT_ROWS-1, 0..2] of string = (
    ('RS 20, as in the Spirit edition ("Perfect")',
     'RS 23, as in VSS 2 and VSS Enhanced', ''),
    ('Wheel scrolls, Ctrl + wheel zooms (Spirit)',
     'Wheel zooms, Ctrl + wheel scrolls (VSS 2)',
     'Wheel scrolls, Alt + wheel zooms (Enhanced)'),
    ('Shown (Spirit)',
     'Hidden, shown with the toolbar button (VSS 2 / Enhanced)', ''),
    ('Checks the reading speed only (in characters/s mode: 25 at most). Says nothing ' +
     'when a subtitle could stay longer on screen. Its fix never goes past a scene ' +
     'change. Even very short subtitles ("Oh.", "No") are checked (Spirit)',
     'Checks the reading speed and the characters/s (30 at most). Adds a note when a ' +
     'subtitle could stay longer on screen. Its fix may go past a scene change if the ' +
     'subtitle is still too fast. Subtitles of 3 characters or fewer ("Oh.", "No") are ' +
     'not checked (VSS 2)',
     'As in VSS 2, and its fix may also start a subtitle up to 200 ms earlier (Enhanced)'));
  // Height of each choice (the long ones take three lines).
  HABIT_HEIGHT : array[0..HABIT_ROWS-1, 0..2] of Integer = (
    (20, 20, 0), (20, 20, 20), (20, 20, 0), (48, 48, 20));

function HabitWays(Row : Integer) : Integer;
begin
  Result := HABIT_COUNT[Row];
end;

// The keys of one way of one row (Way: 0 .. HabitWays(Row)-1).
procedure WriteHabitKeys(Ini : TCustomIniFile; Row, Way : Integer);
var Spirit : Boolean;
begin
  case Row of
    0 : if Way = 0 then
          WriteRsTargetKeys(Ini, 'Misc', 0, 20, 0)
        else
          WriteRsTargetKeys(Ini, 'Misc', 0, 23, 0);
    1 : case Way of
          0 : begin
                Ini.WriteInteger('Mouse', 'WheelTimeScrollModifier', Ord(mwmNone));
                Ini.WriteInteger('Mouse', 'WheelHZoomModifier', Ord(mwmCtrl));
              end;
          2 : begin
                Ini.WriteInteger('Mouse', 'WheelTimeScrollModifier', Ord(mwmNone));
                Ini.WriteInteger('Mouse', 'WheelHZoomModifier', Ord(mwmAlt));
              end;
        else
          Ini.WriteInteger('Mouse', 'WheelTimeScrollModifier', Ord(mwmCtrl));
          Ini.WriteInteger('Mouse', 'WheelHZoomModifier', Ord(mwmNone));
        end;
    2 : Ini.WriteBool('WAVDisplay', 'ShowSceneChange', Way = 0);
    3 : begin
          // speed.js: its own defaults are Spirit's
          Spirit := Way = 0;
          Ini.WriteInteger('Speed', 'ParamMode', Math.IfThen(Spirit, 1, 3));
          Ini.WriteInteger('Speed', 'ParamMaxCps', Math.IfThen(Spirit, 25, 30));
          Ini.WriteInteger('Speed', 'ParamOptimize', Math.IfThen(Spirit, 0, 1));
          Ini.WriteInteger('Speed', 'ParamBreakSceneChanges', Math.IfThen(Spirit, 0, 1));
          Ini.WriteInteger('Speed', 'ParamIgnoreLinesOf', Math.IfThen(Spirit, 0, 3));
          Ini.WriteInteger('Speed', 'ParamMaxStartMove', Math.IfThen(Way = 2, 200, 0));
        end;
  end;
end;

type
  THabitForm = class(TForm)
  public
    FirstRun : Boolean;
    Radio : array[0..HABIT_ROWS-1, 0..2] of TRadioButton;
    OkButton : TButton;
    procedure RadioClick(Sender : TObject);
    procedure AllClick(Sender : TObject);
    function Choice(Row : Integer) : Integer;
  end;

function THabitForm.Choice(Row : Integer) : Integer;
var i : Integer;
begin
  Result := -1;
  for i := 0 to HABIT_COUNT[Row]-1 do
    if Radio[Row, i].Checked then
      Result := i;
end;

// First start: OK once every row has an answer. From Preferences a row left
// without one is not changed.
procedure THabitForm.RadioClick(Sender : TObject);
var Row : Integer;
    AllSet : Boolean;
begin
  AllSet := True;
  for Row := 0 to HABIT_ROWS-1 do
    AllSet := AllSet and (Choice(Row) >= 0);
  OkButton.Enabled := AllSet or not FirstRun;
end;

// "All as in Spirit" (Tag 0) / "... VSS 2" (Tag 1) / "... Enhanced" (Tag 2).
procedure THabitForm.AllClick(Sender : TObject);
var Row : Integer;
begin
  for Row := 0 to HABIT_ROWS-1 do
    Radio[Row, Min(TComponent(Sender).Tag, HABIT_COUNT[Row]-1)].Checked := True;
  RadioClick(nil);
end;

// C: the current way of each row (-1: none), the chosen ones on return.
// False: closed without OK (C unchanged, except at first start).
function AskHabits(var C : THabitChoices; FirstRun : Boolean; const Note : String) : Boolean;
var F : THabitForm;
    L : TLabel;
    G : TGroupBox;
    B : TButton;
    Row, i, Y, H, RY : Integer;
const
  // Spirit's is the recommended one, for whoever does not know which to pick.
  ALL_CAPTION : array[0..2] of string = ('All as in Spirit (recommended)',
    'All as in VSS 2', 'All as in Enhanced');
begin
  F := THabitForm.CreateNew(nil);
  try
    F.FirstRun := FirstRun;
    F.BorderStyle := bsDialog;
    F.Position := poScreenCenter;
    F.ClientWidth := 640;
    L := TLabel.Create(F);
    L.Parent := F;
    L.AutoSize := False;
    L.WordWrap := True;
    if FirstRun then
    begin
      F.Caption := 'First start';
      F.BorderIcons := [];
      L.Caption := 'Spirit, VSS 2 and VSS Enhanced each behave differently on these ' +
        'settings. What you choose becomes the app''s setting (you can change it later in ' +
        'Preferences). A preset always takes precedence: one that sets other values ' +
        'replaces them while it is active.';
    end
    else
    begin
      F.Caption := 'Spirit, VSS 2 or Enhanced';
      L.Caption := 'Sets these app settings the way Spirit, VSS 2 or VSS Enhanced does; ' +
        'you can still change each one afterwards. A row left empty is not changed. A ' +
        'preset always takes precedence: one that sets other values replaces them while ' +
        'it is active.' + Note;
    end;
    H := 48;
    if Note <> '' then
      H := 62;
    L.SetBounds(16, 12, 608, H);
    Y := 12 + H + 6;
    for Row := 0 to HABIT_ROWS-1 do
    begin
      H := 26;
      for i := 0 to HABIT_COUNT[Row]-1 do
        Inc(H, HABIT_HEIGHT[Row, i] + 2);
      G := TGroupBox.Create(F);
      G.Parent := F;
      G.SetBounds(16, Y, 608, H);
      G.Caption := ' ' + HABIT_TITLE[Row] + ' ';
      RY := 20;
      for i := 0 to HABIT_COUNT[Row]-1 do
      begin
        F.Radio[Row, i] := TRadioButton.Create(F);
        F.Radio[Row, i].Parent := G;
        F.Radio[Row, i].WordWrap := True;
        F.Radio[Row, i].SetBounds(12, RY, 584, HABIT_HEIGHT[Row, i]);
        F.Radio[Row, i].Caption := HABIT_OPTION[Row, i];
        F.Radio[Row, i].Checked := (not FirstRun) and (C[Row] = i);
        F.Radio[Row, i].OnClick := F.RadioClick;
        Inc(RY, HABIT_HEIGHT[Row, i] + 2);
      end;
      Inc(Y, H + 8);
    end;
    for i := 0 to 2 do
    begin
      B := TButton.Create(F);
      B.Parent := F;
      B.SetBounds(16 + i * 138, Y + 4, 130, 40);
      B.WordWrap := True;
      B.Caption := ALL_CAPTION[i];
      B.Tag := i;
      B.OnClick := F.AllClick;
    end;
    F.OkButton := TButton.Create(F);
    F.OkButton.Parent := F;
    F.OkButton.Caption := 'OK';
    F.OkButton.ModalResult := mrOk;
    F.OkButton.Default := True;
    if FirstRun then
      F.OkButton.SetBounds(534, Y + 9, 90, 30)
    else
    begin
      F.OkButton.SetBounds(436, Y + 9, 90, 30);
      B := TButton.Create(F);
      B.Parent := F;
      B.SetBounds(534, Y + 9, 90, 30);
      B.Caption := 'Cancel';
      B.ModalResult := mrCancel;
      B.Cancel := True;
    end;
    F.RadioClick(nil);
    F.ClientHeight := Y + 58;
    Result := F.ShowModal = mrOk;
    if Result or FirstRun then
      for Row := 0 to HABIT_ROWS-1 do
        C[Row] := F.Choice(Row);
  finally
    F.Free;
  end;
end;

function GetLanguageInfoByCode(const Code : String) : TLanguageInfo;
var
  i : Integer;
begin
  for i := 0 to SUPPORTED_LANGUAGES_COUNT - 1 do
    if SameText(SUPPORTED_LANGUAGES[i].Code, Code) then
    begin
      Result := SUPPORTED_LANGUAGES[i];
      Exit;
    end;
  Result := SUPPORTED_LANGUAGES[0]; // fallback: Greek, the community default
end;

// FEATURE: picks the initial target language for a NEW installation (no
// 'TargetLanguage' key in the ini yet), instead of always Greek. It follows
// the Windows "Language for non-Unicode programs" code page (GetACP), which
// is exactly what ANSI subtitle files on that PC are normally written in:
//  - 1253 -> Greek, 1251 -> Russian, 1254 -> Turkish
//  - 1252 / 1250 -> the Windows display language when it is in the list and
//    uses that same code page (e.g. French, Italian, Polish); for 1252
//    otherwise English
//  - anything else -> Greek, as before
// Existing users are not affected: their ini already holds a value, which
// LoadIni reads over this default.
function GetDefaultTargetLanguageCode : String;
var ACP : Cardinal;
    UICode : String;
begin
  Result := 'EL';
  ACP := GetACP;
  case ACP of
    1253 : Result := 'EL';
    1251 : Result := 'RU';
    1254 : Result := 'TR';
    1250, 1252 :
      begin
        case PRIMARYLANGID(GetUserDefaultUILanguage) of
          LANG_ENGLISH    : UICode := 'EN';
          LANG_GERMAN     : UICode := 'DE';
          LANG_ITALIAN    : UICode := 'IT';
          LANG_SPANISH    : UICode := 'ES';
          LANG_FRENCH     : UICode := 'FR';
          LANG_PORTUGUESE : UICode := 'PT';
          LANG_DUTCH      : UICode := 'NL';
          LANG_ROMANIAN   : UICode := 'RO';
          LANG_POLISH     : UICode := 'PL';
        else
          UICode := '';
        end;
        if (UICode <> '') and
           (Cardinal(GetLanguageInfoByCode(UICode).ANSICodepage) = ACP) then
          Result := UICode
        else if ACP = 1252 then
          Result := 'EN';
      end;
  end;
end;

const
  DefaultTimingShortcuts : array[0..5] of TDefaultActionShortcut = (
    (ActionName: 'ActionStop'; ShortCut: 'Esc'),
    (ActionName: 'ActionPlay'; ShortCut: 'F1'),
    (ActionName: 'ActionShowHideVideo'; ShortCut: 'F4'),
    (ActionName: 'ActionSave'; ShortCut: 'Ctrl+S'),
    (ActionName: 'ActionUndo'; ShortCut: 'Ctrl+Z'),
    (ActionName: 'ActionRedo'; ShortCut: 'Ctrl+Y')
  );

const
  VSSPRJ_ICON_INDEX = 1;
  SRT_ICON_INDEX = 2;
  SSA_ICON_INDEX = 2;
  ASS_ICON_INDEX = 2;

const
  ZIP_PATH = 'Select path...';
  DEF_PATH = 'Select path...';

var
  PreferencesForm: TPreferencesForm = nil;

function ASCIIEncrypt(Data, Cipher : String) : String;
var
  I, Z : integer;
  C : char;
  Code : byte;
begin
  Result:= '';
  if length(Data) > 0 then begin
    Z:= length(Cipher);
    for I:= 1 to length(Data) Do begin
      Code:= ord(Cipher[(I - 1) mod Z + 1]);
      if Data[I] >= #128 then
        C:= Chr(ord(Data[I]) xor (Code and $7F))
      else if Data[I] >= #64 then
        C:= Chr(ord(Data[I]) xor (Code and $3F))
      else if Data[I] >= #32 then
        C:= Chr(ord(Data[I]) xor (Code and $1F))
      else
        C:= Data[I];
      Result:= Result + C;
      end;
    end;
  //ShowMessage('>'+Data+'<'+#10#13+#10#13+'>'+Result+'<');
end;

{$IFNDEF enhanced}
function LocalLavCodecInstalled() : Boolean;
var
  resultMd5CalculationSplitter, resultMd5CalculationAudio, resultMd5CalculationVideo : String;
begin
 resultMd5CalculationSplitter := '';
 if FileExists(ExtractFilePath(ParamStr(0))+'CodecLav\LAVSplitter.ax') then
   resultMd5CalculationSplitter := uppercase(FileMD5Digest(ExtractFilePath(ParamStr(0))+'CodecLav\LAVSplitter.ax'));

 resultMd5CalculationAudio := '';
 if FileExists(ExtractFilePath(ParamStr(0))+'CodecLav\LAVAudio.ax') then
  resultMd5CalculationAudio := uppercase(FileMD5Digest(ExtractFilePath(ParamStr(0))+'CodecLav\LAVAudio.ax'));

 resultMd5CalculationVideo := '';
 if FileExists(ExtractFilePath(ParamStr(0))+'CodecLav\LAVVideo.ax') then
   resultMd5CalculationVideo := uppercase(FileMD5Digest(ExtractFilePath(ParamStr(0))+'CodecLav\LAVVideo.ax'));

 if (resultMd5CalculationSplitter <> 'E6C19B478CB5BD10ADDDD398786AF50C') OR
    (resultMd5CalculationAudio <> '9150D2133CE2A4127A2ECC4A2B3D2409') OR
    (resultMd5CalculationVideo <> '3AB5B08E59EDEC18719FA48276146A0B') then
      Result := False
 else
      Result := True;
end;
{$ELSE}
function LocalLavCodecInstalled() : Boolean;
begin
  Result := True;
end;
{$ENDIF}

// =============================================================================

function PreferencesFormInstance : TPreferencesForm;
begin
  if (PreferencesForm = nil) then
    Application.CreateForm(TPreferencesForm, PreferencesForm);
  Result := PreferencesForm;
end;

// =============================================================================

procedure THotkeyListItemData.Assign(Source : THotkeyListItemData);
begin
  Action := Source.Action;
  NormalShortCut := Source.NormalShortCut;
  TimingShortCut := Source.TimingShortCut;
end;

// =============================================================================

constructor TJSPluginInfo.Create;
begin
  ParamList := TList.Create;
end;

//------------------------------------------------------------------------------

destructor TJSPluginInfo.Destroy;
begin
  ClearParam;
  ParamList.Free;
end;

//------------------------------------------------------------------------------

procedure TJSPluginInfo.ClearParam;
var i : Integer;
begin
  for i:=0 to ParamList.Count-1 do
    Dispose(PJSPluginParam(ParamList[i]));
  ParamList.Clear;
end;

//------------------------------------------------------------------------------

procedure TJSPluginInfo.Assign(Value : TJSPluginInfo);
var i : Integer;
    pParamSrc, pParamDst : PJSPluginParam;
begin
  Self.Enabled := Value.Enabled;
  Self.Name := Value.Name;
  Self.Filename := Value.Filename;
  Self.Description := Value.Description;
  Self.Msg := Value.Msg;
  Self.Color := Value.Color;
  ClearParam;
  for i:=0 to Value.ParamList.Count-1 do
  begin
    pParamSrc := Value.ParamList[i];
    pParamDst := New(PJSPluginParam);
    pParamDst^ := pParamSrc^;
    Self.ParamList.Add(pParamDst);
  end;
end;

//------------------------------------------------------------------------------

function TJSPluginInfo.GetParamByName(Name : WideString) : PParamData;
var i : Integer;
begin
  Result := nil;
  for i:=0 to ParamList.Count-1 do
  begin
    if PJSPluginParam(ParamList[i]).Name = Name then
    begin
      Result := ParamList[i];
      Exit;
    end;
  end;
end;

// =============================================================================

constructor TConfigObject.Create;
begin
  ListHotkeys := TList.Create;
  ListDefaultHotkeys := TList.Create;
  ListJSPlugin := TList.Create;
  SetDefault;
end;

//------------------------------------------------------------------------------

destructor TConfigObject.Destroy;
var i : integer;
begin
  for i:= 0 to ListHotkeys.Count-1 do
    THotkeyListItemData(ListHotkeys[i]).Free;
  ListHotkeys.Free;

  for i:= 0 to ListDefaultHotkeys.Count-1 do
    THotkeyListItemData(ListDefaultHotkeys[i]).Free;
  ListDefaultHotkeys.Free;
  FreeAndNil(PresetBase);
  FreeAndNil(PresetKeys);

  ClearJSPluginInfoList;
  ListJSPlugin.Free;
  inherited;
end;

//------------------------------------------------------------------------------

function TConfigObject.GetJSPluginInfoByName(Name : WideString) : TJSPluginInfo;
var i : Integer;
begin
  Result := nil;
  for i:=0 to ListJSPlugin.Count-1 do
  begin
    if TJSPluginInfo(ListJSPlugin[i]).Name = Name then
    begin
      Result := ListJSPlugin[i];
      Break;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TConfigObject.ApplyParam(JSPlugin : TJavaScriptPlugin);
var JSPluginInfo : TJSPluginInfo;
    pParam : PJSPluginParam;
    i : Integer;
begin
  JSPluginInfo := GetJSPluginInfoByName(JSPlugin.Name);
  if Assigned(JSPluginInfo) then
  begin
    for i:=0 to JSPluginInfo.ParamList.Count-1 do
    begin
      pParam := JSPluginInfo.ParamList[i];
      JSPlugin.SetParamValue(pParam.Name, GetParamValueAsWideString(pParam));
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TConfigObject.SetDefault;
begin
  // Misc
  SwapSubtitlesList := False;
  DisableSubtitleEdition := True;
  EnableToggleCreation := True;
  RecheckAfterFix := False; // off by default: VSS 2's behaviour until the user turns it on
  BandZoom := 100;
  EnableMouseAntiOverlapping := False;
  EnableMouseSnapping := True;
  SpaceKeyModifyTiming := True;
  SpaceKeyCPSTarget := 18;
  RsTargetMode := 0;
  RsTargetValue := 23; // VSS 2 / Enhanced value
  RsTargetLevel := 0;
  ClearActivePreset;
  SpaceKeyMinimalDuration := 1000;
  SpaceKeyBlankBetweenSubtitles := 120;
  MaximumSubtitleDuration := 6000;
  LoadMostRecentProjectOnStartup := False;
  DictionaryOnLineEnabled := True;
  DictionaryOnLineExcludeTextPipe := False;
  QuickSmartSilentZonePanels := True;
  UseInternalFilters := True;
  DoNotUseInternalFiltersOnCreateProject := false;
  UseDefaultCodecOnCreateProject := false;
  UseAlternativeCodecOnCreateProject := true;
  ForceStopOnPausing := false;
  ForceWavDisplayPlayback := true;
  DoubledSubResolution := true;
  ForceNoDesktopComposition := false;
  PreferVmr7VideoRenderer := True;
  PreferVmr9VideoRenderer := False;
  UseReclockAudioRenderer := False;
  SpaceKeyMoveAfterSmartButtonIsUsed := 750;
  SubtitlePreviewDelay := 750;
  AutoPlaySmartButtonIsUsed := True;
  DesynchToolsAutoReset := True;
  DesynchUseColorsForSubtitles := True;
  DesynchUseIconsForSubtitles := True;
  DesynchAssumeFirstSubtitleSynched := True;
  DesynchLog := False;
  AutoScrollWavDisplay := True;
  AutoScrollSubtitles := False;
  SilentZoneThreshold := 100;
  SilentZoneDuration := 500;
  SilentZoneMinimunBetweenZones := 30;
  UseDefaultInternalCodec := False;
  UseAlternativeInternalCodec := True;
  LavVHwNone := true;
  LavVQuickSync := false;
  LavVCuda := false;
  LavVDxva2 := false;
  EnableLavAudioMixing := false;
  LavPreferredLanguages := 'eng,ita,fra,deu';
  ForceRegisteredCodecs := false;
  // FIX (built-in defaults, 20/11/2026): the defaults of the starter ini
  // the setup used to ship are built in now (no ini is shipped any more).
  CheckUpdates := true;
  DebugLog := False;
  AccentsAssistant := false;
  if GetLayoutShortName = 'IT' then AccentsAssistant := True;
  OnLineSearchDict1 := true;
  WordReferenceLanguage := 'ENGR (English-Greek)';
  ClaudeAPIKey := '';
  ChatGPTAPIKey := '';
  GeminiAPIKey := '';
  AIClaudeCodePath := '';
  AIClaudeCodeModel := '';
  AIClaudeCodeEffort := '';
  AICodexPath := '';
  AICodexModel := '';
  AICodexEffort := '';
  AIProvider := 3;
  AIPanelVisible := False;
  AIEnabled := False;
  AIUseClaudeCode := False;
  AIUseCodex := False;
  AIUseAPIKeys := False;
  AIUseServer := False;
  AIPanelWidth := 0;
  AIPanelDocked := False;
  AIPanelTab := 0;
  AIBesideContext := False;
  AIBesideHistory := False;
  AIBesideContextWidth := 0;
  AIBesideHistoryWidth := 0;
  AIChecksColumns := '';
  AIChecksShorten := 0;
  AIChecksPerRequest := 40;
  AIChecksTM := False;
  AIWebsiteTab := False;
  AIClaudeAPIModel := '';
  AIChatGPTAPIModel := '';
  AIGeminiAPIModel := '';
  AIServerURL := 'http://localhost:11434/v1'; // Ollama
  AIServerModel := '';
  AIServerKey := '';
  OnLineSearchDict3 := false;
  OnLineSearchDict5 := false;
  OnLineSearchDict6 := false; // Glosbe off: WordReference is the default
  GlosbeLanguage := 'ENEL (English-Greek)';
  OnLineSearchDictMerriamWebster := false;
  TextColorCustomColors := '';
  TranslationAlternativesCount := 3;
  TargetLanguage := GetDefaultTargetLanguageCode; // was always 'EL'
  LinkDictionaries := 'http://extensions.openoffice.org/';
  CustomText := '';
  SplitDivideLines := False; // keeps the previous behaviour by default
  FlippedPicture := false;
  FlippedSubtitles := false;
  // FIX: was 'false' - caused subtitle files to be saved using an ANSI
  // codepage instead of UTF-8, which silently destroys characters when a
  // line mixes Greek and English (e.g. English "smart quotes" have no
  // representation in the Greek codepage, and vice versa) - the file gets
  // permanently filled with '?' on save. UTF-8 has no such codepage
  // conflict, so this is always the safe choice for this project.
  UTF8AsDefault := true;
  KeepDurationIntact := False;
  if AccentsAssistant = True then UTF8AsDefault := True;

  //Default Wav Colors
  WavColors.WAV_COLOR := $00A7F24A;
  WavColors.WAV_BACK_COLOR := clBlack;
  WavColors.RANGE_COLOR_1 := $003333FF;
  WavColors.RANGE_COLOR_2 := $00FF8000;
  WavColors.RANGE_COLOR_NOT_EDITABLE := $00C0C0C0;
  WavColors.CURSOR_COLOR := clYellow;
  WavColors.SC_COLOR := $0036C9FF;

  // Web server
  ServerPort := 80;
  EnableCompression := False; // Some IE version doesn't support deflate but say they does :p
  // Error
  UpdatePluginList;
  // Mouse
  MouseWheelTimeScrollModifier := mwmCtrl;
  MouseWheelVZoomModifier := mwmShift;
  MouseWheelHZoomModifier := mwmNone;
  MouseEnableSSATimingMode := False;
  // Backup
  EnableBackup := True;
  AutoBackupEvery := 0;
  AutoSaveWhenPlaying := False;
  // Fonts
  SubListFont := 'Arial,8,0,0,clWindowText';
  SubTextFont := 'Arial,10,1,0,clWindowText';
  SubVideoFont := 'Arial,18,1,0,clWhite';
  TransparencySubVideoFont := 0;
  OutlineSubVideoFont := 2;
  OutlineSubVideoColorFont := clBlack;
  TransparencyOutlineSubVideoFont := 0;
  ShadowSubVideoFont := 3;
  ShadowSubVideoColorFont := clBlack;
  TransparencyShadowSubVideoFont := 4;

  // WAV Display
  ShowSceneChange := False;
  SceneChangeStartOffset := 130;
  SceneChangeStopOffset := 130;
  ShowTextInWAVDisplay := True;
  ShowSpecialTagSubs := True;
  SwapSubVO := False;
  DisableVOShowTextInWAVDisplay := False;
  SceneChangeFilterOffset := 250;
  SceneDetectMethod := 0;
  SceneFfmpegThreshold := 0.10;
  SceneFindMinScore := 0;
  EnableShowVideoForNewProject := True;
  EnableDetachedVideoForNewProject := False;
  VideoAlwaysOnTop := True;
  ImproveReadabilityTag := True;
  ImproveVisibilitySC := True;
  ApplicationTheme := 'Windows';
  //Default Path
  DefaultPath:=DEF_PATH;
  ForceDefaultPath:=False;

  // FIX: was 'for Italiansubs' - a leftover default from this project's
  // Italiansubs.net-forked origins. Combined with the ApplicationName
  // logic further down (LoadSettings), this silently became "VisualSubSync
  // for Italiansubs" in the window title - previously masked by the
  // unconditional 'VisualSubSync Enhanced' override, which is why it only
  // became visible once that override was removed. Empty by default means
  // ApplicationName stays plain 'VisualSubSync' unless the user
  // deliberately sets their own ModString.
  ModString := '';

  {$IFNDEF enhanced}
  //IsEnhanced := False;
  //IsUniversalAppEnviroment := False;
  {$ELSE}
  //IsEnhanced := True;
  //IsUniversalAppEnviroment := False;
  //if Pos('windowsapp', lowercase(g_ApplicationPath)) > 0 then
  //  IsUniversalAppEnviroment := True;
  {$ENDIF}

end;

//------------------------------------------------------------------------------

procedure TConfigObject.UpdatePluginList;
var JSPEnum : TJavaScriptPluginEnumerator;
    JSPlugin : TJavaScriptPlugin;
    JSPluginInfo : TJSPluginInfo;
begin
  JSPEnum := TJavaScriptPluginEnumerator.Create(g_PluginPath);
  JSPEnum.OnJSPluginError := LogForm.LogMsg;
  JSPEnum.Reset;
  while JSPEnum.GetNext(JSPlugin) do
  begin
    JSPluginInfo := TJSPluginInfo.Create;
    JSPluginInfo.Enabled := True;
    // plugin added in installation (default)
    if JSPlugin.Name = 'Greek typography' then JSPluginInfo.Enabled := False;
    JSPluginInfo.Name := JSPlugin.Name;
    JSPluginInfo.Filename := JSPlugin.Filename;
    JSPluginInfo.Description := JSPlugin.Description;
    JSPluginInfo.Color := JSColorToTColor(JSPlugin.Color);
    JSPluginInfo.Msg := JSPlugin.Msg;
    JSPlugin.FillParamList(JSPluginInfo.ParamList);
    ListJSPlugin.Add(JSPluginInfo);
    FreeAndNil(JSPlugin);
  end;
  JSPEnum.Free;
end;

//------------------------------------------------------------------------------

procedure TConfigObject.ClearJSPluginInfoList;
var i : Integer;
begin
  for i:=0 to ListJSPlugin.Count-1 do
    TJSPluginInfo(ListJSPlugin[i]).Free;
  ListJSPlugin.Clear;
end;

//------------------------------------------------------------------------------

function GetDefaultShortcut(ActionName : string; ArraySC : array of TDefaultActionShortcut) : TShortCut;
var i : integer;
begin
  Result := 0;
  for i:=0 to Length(ArraySC)-1 do
  begin
    if (ActionName = ArraySC[i].ActionName) then
    begin
      Result := TextToShortCut(ArraySC[i].ShortCut);
      Break;
    end;
  end;
end;

//------------------------------------------------------------------------------

// Fork: RS value of a target setting (mode 0 = value, 1 = at least a level).
function RsTargetOf(Mode : Integer; Value : Double; Level : Integer) : Double;
begin
  if (Mode = 1) and (Level >= Low(RS_LEVEL_TARGETS)) and
     (Level <= High(RS_LEVEL_TARGETS)) then
    Result := RS_LEVEL_TARGETS[Level]
  else
    Result := Value;
end;

// Fork: reads a lengthening target from Section: the fork keys
// (RsTargetMode / RsTargetValue / RsTargetLevel), or else Spirit's
// SpaceKeyRSTargetIndex (0..3, read as a value). False when neither is
// there (Mode / Value / Level are then left as they were).
function ReadRsTargetKeys(IniFile : TCustomIniFile; const Section : String;
  var Mode : Integer; var Value : Double; var Level : Integer) : Boolean;
var Idx : Integer;
begin
  Result := True;
  if IniFile.ValueExists(Section,'RsTargetMode') or IniFile.ValueExists(Section,'RsTargetValue') then
  begin
    Mode := IniFile.ReadInteger(Section,'RsTargetMode',Mode);
    Value := StrToFloatDef(IniFile.ReadString(Section,'RsTargetValue',''),
      Value, TFormatSettings.Invariant);
    Level := IniFile.ReadInteger(Section,'RsTargetLevel',Level);
  end
  else if IniFile.ValueExists(Section,'SpaceKeyRSTargetIndex') then
  begin
    Idx := IniFile.ReadInteger(Section,'SpaceKeyRSTargetIndex',0);
    if (Idx < 0) or (Idx > 3) then
      Idx := 0;
    Mode := 0;
    Value := SPIRIT_RS_TARGETS[Idx];
  end
  else
    Result := False;
  if (Mode < 0) or (Mode > 1) then
    Mode := 0;
  if (Level < 0) or (Level > 3) then
    Level := 0;
  if (Value < 5) or (Value > 60) then
    Value := 23;
end;

procedure WriteRsTargetKeys(IniFile : TCustomIniFile; const Section : String;
  Mode : Integer; Value : Double; Level : Integer);
begin
  IniFile.WriteInteger(Section,'RsTargetMode',Mode);
  IniFile.WriteString(Section,'RsTargetValue',FloatToStr(Value, TFormatSettings.Invariant));
  IniFile.WriteInteger(Section,'RsTargetLevel',Level);
end;

// Fork: language code set in Section (key TargetLanguage), '' if none or
// not a supported language.
function ReadLanguageCode(IniFile : TCustomIniFile; const Section : String) : String;
begin
  Result := Trim(IniFile.ReadString(Section,'TargetLanguage',''));
  if (Result = '') or not SameText(GetLanguageInfoByCode(Result).Code, Result) then
    Result := ''
  else
    Result := UpperCase(Result);
end;

// Fork: reading speed the fixes aim for when lengthening a too fast
// subtitle: the active preset's target if it sets one, else the app's.
function TConfigObject.EffectiveRsTarget : Double;
begin
  if PresetHasRsTarget then
    Result := PresetRsTarget
  else
    Result := RsTargetOf(RsTargetMode, RsTargetValue, RsTargetLevel);
end;

function TConfigObject.PresetRsTarget : Double;
begin
  Result := RsTargetOf(PresetRsTargetMode, PresetRsTargetValue, PresetRsTargetLevel);
end;

// Fork: the app settings and the active preset are kept apart. A preset
// takes priority for what it sets, only while it is active; with no preset
// (none chosen, "Disable the preset", a project without one) the app settings
// apply, never what a preset loaded before left behind. Before (as in VSS,
// Enhanced and Spirit) a preset overwrote the app settings, and what it set
// stayed after it, also in the saved app settings.
procedure CopyIniValues(Src, Dst : TCustomIniFile);
var Secs, Keys : TStringList;
    i, j : Integer;
begin
  Secs := TStringList.Create;
  Keys := TStringList.Create;
  try
    Src.ReadSections(Secs);
    for i := 0 to Secs.Count - 1 do
    begin
      Src.ReadSection(Secs[i], Keys);
      for j := 0 to Keys.Count - 1 do
        Dst.WriteString(Secs[i], Keys[j], Src.ReadString(Secs[i], Keys[j], ''));
    end;
  finally
    Keys.Free;
    Secs.Free;
  end;
end;

// Back to the app settings: the settings the active preset changed get the
// app's values again; the rest (changed meanwhile in Preferences, the
// toolbar...) stays as it is.
procedure TConfigObject.RestoreAppSettings;
var Cur : TMemIniFile;
begin
  FreeAndNil(PresetKeys);
  if not Assigned(PresetBase) then
  begin
    ClearActivePreset;
    Exit;
  end;
  Cur := TMemIniFile.Create('');
  try
    SaveIni(Cur);
    CopyIniValues(PresetBase, Cur);
    Cur.EraseSection('ActivePreset');
    LoadIni(Cur, False); // also forgets the active preset
  finally
    Cur.Free;
    FreeAndNil(PresetBase);
  end;
end;

// The app settings, then the preset on top. Remembers the app's value of
// every setting the preset changes.
procedure TConfigObject.ApplyPresetFile(const Path : WideString);
var Before, After : TMemIniFile;
    Preset : TIniFile;
    Secs, Keys : TStringList;
    i, j : Integer;
begin
  RestoreAppSettings;
  Before := TMemIniFile.Create('');
  After := TMemIniFile.Create('');
  Preset := TIniFile.Create(Path);
  Secs := TStringList.Create;
  Keys := TStringList.Create;
  try
    SaveIni(Before);
    LoadIni(Preset, True);
    SaveIni(After);
    PresetBase := TMemIniFile.Create('');
    PresetKeys := TMemIniFile.Create('');
    CopyIniValues(Preset, PresetKeys);
    Before.ReadSections(Secs);
    for i := 0 to Secs.Count - 1 do
    begin
      if SameText(Secs[i], 'ActivePreset') then
        Continue;
      Before.ReadSection(Secs[i], Keys);
      for j := 0 to Keys.Count - 1 do
        if Before.ReadString(Secs[i], Keys[j], '') <> After.ReadString(Secs[i], Keys[j], '') then
          PresetBase.WriteString(Secs[i], Keys[j], Before.ReadString(Secs[i], Keys[j], ''));
    end;
  finally
    Keys.Free;
    Secs.Free;
    Preset.Free;
    After.Free;
    Before.Free;
  end;
end;

// The settings to save: the app's, not the active preset's.
procedure TConfigObject.SaveAppSettings(IniFile : TCustomIniFile);
begin
  SaveIni(IniFile);
  if Assigned(PresetBase) then
    CopyIniValues(PresetBase, IniFile);
end;

// All the settings as they are now (to compare with them later).
function TConfigObject.Snapshot : TMemIniFile;
begin
  Result := TMemIniFile.Create('');
  SaveIni(Result);
end;

// A setting the active preset sets but changed since Before (in Preferences):
// the user chose it, so it becomes the app's value (it is saved, and stays
// when the preset is left).
procedure TConfigObject.KeepChangesAsAppSettings(Before : TMemIniFile);
var Now : TMemIniFile;
    Secs, Keys : TStringList;
    i, j : Integer;
begin
  if not Assigned(PresetBase) then
    Exit;
  Now := Snapshot;
  Secs := TStringList.Create;
  Keys := TStringList.Create;
  try
    PresetBase.ReadSections(Secs);
    for i := 0 to Secs.Count - 1 do
    begin
      PresetBase.ReadSection(Secs[i], Keys);
      for j := 0 to Keys.Count - 1 do
        if Before.ReadString(Secs[i], Keys[j], '') <> Now.ReadString(Secs[i], Keys[j], '') then
          PresetBase.DeleteKey(Secs[i], Keys[j]);
    end;
  finally
    Keys.Free;
    Secs.Free;
    Now.Free;
  end;
end;

function TConfigObject.PresetChangesSetting(const Section, Key : String) : Boolean;
begin
  Result := Assigned(PresetBase) and PresetBase.ValueExists(Section, Key);
end;

function TConfigObject.PresetSetsSetting(const Section, Key : String) : Boolean;
begin
  Result := Assigned(PresetKeys) and PresetKeys.ValueExists(Section, Key);
end;

// Fork: new app values for settings the active preset sets (the "Spirit /
// VSS 2 / Enhanced..." button of Preferences). The preset's values stay in
// use; these are saved and come back when the preset is left.
procedure TConfigObject.SetAppValues(Ini : TCustomIniFile);
var Secs, Keys : TStringList;
    i, j : Integer;
begin
  if not Assigned(PresetBase) then
    Exit;
  Secs := TStringList.Create;
  Keys := TStringList.Create;
  try
    Ini.ReadSections(Secs);
    for i := 0 to Secs.Count - 1 do
    begin
      Ini.ReadSection(Secs[i], Keys);
      for j := 0 to Keys.Count - 1 do
        if PresetSetsSetting(Secs[i], Keys[j]) then
          PresetBase.WriteString(Secs[i], Keys[j], Ini.ReadString(Secs[i], Keys[j], ''));
    end;
  finally
    Keys.Free;
    Secs.Free;
  end;
end;

procedure TConfigObject.ClearActivePreset;
begin
  PresetFile := '';
  PresetLanguage := '';
  PresetDictionary := '';
  PresetHasRsTarget := False;
  PresetRsTargetMode := 0;
  PresetRsTargetValue := 23;
  PresetRsTargetLevel := 0;
end;

// Fork: closest Spirit target index (0..3), kept for Spirit's plugins and
// written as [Misc] SpaceKeyRSTargetIndex so old Spirit builds still read it.
function TConfigObject.NearestSpiritRsTargetIndex : Integer;
var i : Integer;
    Target : Double;
begin
  Target := EffectiveRsTarget;
  Result := 0;
  for i := 1 to High(SPIRIT_RS_TARGETS) do
    if Abs(SPIRIT_RS_TARGETS[i] - Target) < Abs(SPIRIT_RS_TARGETS[Result] - Target) then
      Result := i;
end;

//------------------------------------------------------------------------------

procedure TConfigObject.SetDefaultHotKeys(ActionList : TTntActionList);
var i : integer;
    Action : TTntAction;
    HLID : THotkeyListItemData;
    SC : TShortCut;
begin
  for i:=0 to ActionList.ActionCount-1 do
  begin
    Action := TTntAction(ActionList.Actions[i]);
    if (Action.Tag = 1) then
    begin
      SC := GetDefaultShortcut(Action.Name, DefaultTimingShortcuts);

      HLID := THotkeyListItemData.Create;
      HLID.Action := Action;
      HLID.NormalShortCut := Action.ShortCut;
      HLID.TimingShortCut := SC;
      ListHotkeys.Add(HLID);

      HLID := THotkeyListItemData.Create;
      HLID.Action := Action;
      HLID.NormalShortCut := Action.ShortCut;
      HLID.TimingShortCut := SC;
      ListDefaultHotkeys.Add(HLID);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TConfigObject.SaveIni(IniFile : TCustomIniFile);
var i, j : integer;
    HLID : THotkeyListItemData;
    JSPluginInfo : TJSPluginInfo;
    pPluginParam : PJSPluginParam;
begin
  // Misc
  IniFile.WriteBool('Misc','SwapSubtitlesList',SwapSubtitlesList);
  IniFile.WriteBool('Misc','DisableSubtitleEdition',DisableSubtitleEdition);
  IniFile.WriteBool('Misc','EnableToggleCreation',EnableToggleCreation);
  IniFile.WriteBool('Misc','RecheckAfterFix',RecheckAfterFix);
  IniFile.WriteInteger('Misc','BandZoom',BandZoom);
  IniFile.WriteBool('Misc','SpaceKeyModifyTiming',SpaceKeyModifyTiming);
  IniFile.WriteInteger('Misc','SpaceKeyCPSTarget',SpaceKeyCPSTarget);
  WriteRsTargetKeys(IniFile,'Misc',RsTargetMode,RsTargetValue,RsTargetLevel);
  // Spirit key, so an exported preset still sets a close target there.
  IniFile.WriteInteger('Misc','SpaceKeyRSTargetIndex',NearestSpiritRsTargetIndex);
  IniFile.WriteInteger('Misc','SpaceKeyMinimalDuration',SpaceKeyMinimalDuration);
  IniFile.WriteBool('Misc','EnableMouseAntiOverlapping',EnableMouseAntiOverlapping);
  IniFile.WriteBool('Misc','EnableMouseSnapping',EnableMouseSnapping);
  IniFile.WriteInteger('Misc','SpaceKeyBlankBetweenSubtitles',SpaceKeyBlankBetweenSubtitles);
  IniFile.WriteInteger('Misc','MaximumSubtitleDuration',MaximumSubtitleDuration);
  IniFile.WriteBool('Misc','LoadMostRecentProjectOnStartup',LoadMostRecentProjectOnStartup);
  IniFile.WriteBool('Misc','DictionaryOnLineEnabled',DictionaryOnLineEnabled);
  IniFile.WriteBool('Misc','DictionaryOnLineExcludeTextPipe',DictionaryOnLineExcludeTextPipe);
  IniFile.WriteBool('Misc','QuickSmartSilentZonePanels',QuickSmartSilentZonePanels);
  IniFile.WriteBool('Misc','UseInternalFilters',UseInternalFilters);
  IniFile.WriteBool('Misc','DoNotUseInternalFiltersOnCreateProject',DoNotUseInternalFiltersOnCreateProject);
  IniFile.WriteBool('Misc','UseDefaultCodecOnCreateProject',UseDefaultCodecOnCreateProject);
  IniFile.WriteBool('Misc','UseAlternativeCodecOnCreateProject',UseAlternativeCodecOnCreateProject);
  IniFile.WriteBool('Misc','ForceStopOnPausing',ForceStopOnPausing);
  IniFile.WriteBool('Misc','ForceWavDisplayPlayback',ForceWavDisplayPlayback);
  IniFile.WriteBool('Misc','DoubledSubResolution',DoubledSubResolution);
  IniFile.WriteBool('Misc','ForceNoDesktopComposition',ForceNoDesktopComposition);
  IniFile.WriteBool('Misc','PreferVrm7VideoRenderer',PreferVmr7VideoRenderer);
  IniFile.WriteBool('Misc','PreferVrm9VideoRenderer',PreferVmr9VideoRenderer);
  IniFile.WriteBool('Misc','UseReclockAudioRenderer',UseReclockAudioRenderer);
  IniFile.WriteInteger('Misc','SpaceKeyMoveAfterSmartButtonIsUsed',SpaceKeyMoveAfterSmartButtonIsUsed);
  IniFile.WriteInteger('Misc','SubtitlePreviewDelay',SubtitlePreviewDelay);
  IniFile.WriteBool('Misc','UseDefaultInternalCodec',UseDefaultInternalCodec);
  IniFile.WriteBool('Misc','UseAlternativeInternalCodec',UseAlternativeInternalCodec);
  IniFile.WriteBool('Misc','LavVHwNone',LavVHwNone);
  IniFile.WriteBool('Misc','LavVQuickSync',LavVQuickSync);
  IniFile.WriteBool('Misc','LavVCuda',LavVCuda);
  IniFile.WriteBool('Misc','LavVDxva2',LavVDxva2);
  IniFile.WriteBool('Misc','EnableLavAudioMixing',EnableLavAudioMixing);
  IniFile.WriteString('Misc','LavPreferredLanguages',LavPreferredLanguages);
  IniFile.WriteBool('Misc','ForceRegisteredCodecs',ForceRegisteredCodecs);
  IniFile.WriteBool('Misc','CheckUpdates',CheckUpdates);
  IniFile.WriteBool('Misc','DebugLog',DebugLog);
  IniFile.WriteBool('Misc','OnLineSearchDict1',OnLineSearchDict1);
  IniFile.WriteString('Misc','WordReferenceLanguage',WordReferenceLanguage);
  IniFile.WriteString('Misc','ClaudeAPIKey',ClaudeAPIKey);
  IniFile.WriteString('Misc','ChatGPTAPIKey',ChatGPTAPIKey);
  IniFile.WriteString('Misc','GeminiAPIKey',GeminiAPIKey);
  IniFile.WriteString('AI','ClaudeCodePath',AIClaudeCodePath);
  IniFile.WriteString('AI','ClaudeCodeModel',AIClaudeCodeModel);
  IniFile.WriteString('AI','ClaudeCodeEffort',AIClaudeCodeEffort);
  IniFile.WriteString('AI','CodexPath',AICodexPath);
  IniFile.WriteString('AI','CodexModel',AICodexModel);
  IniFile.WriteString('AI','CodexEffort',AICodexEffort);
  IniFile.WriteInteger('AI','Provider',AIProvider);
  IniFile.WriteBool('AI','PanelVisible',AIPanelVisible);
  IniFile.WriteBool('AI','Enabled',AIEnabled);
  IniFile.WriteBool('AI','UseClaudeCode',AIUseClaudeCode);
  IniFile.WriteBool('AI','UseCodex',AIUseCodex);
  IniFile.WriteBool('AI','UseAPIKeys',AIUseAPIKeys);
  IniFile.WriteBool('AI','UseServer',AIUseServer);
  IniFile.WriteInteger('AI','PanelWidth',AIPanelWidth);
  IniFile.WriteBool('AI','PanelDocked',AIPanelDocked);
  IniFile.WriteInteger('AI','PanelTab',AIPanelTab);
  IniFile.WriteBool('AI','BesideContext',AIBesideContext);
  IniFile.WriteBool('AI','BesideHistory',AIBesideHistory);
  IniFile.WriteInteger('AI','BesideContextWidth',AIBesideContextWidth);
  IniFile.WriteInteger('AI','BesideHistoryWidth',AIBesideHistoryWidth);
  if AIChecksColumns <> '' then
    IniFile.WriteString('AI','ChecksColumns',AIChecksColumns);
  IniFile.WriteInteger('AI','ChecksShorten',AIChecksShorten);
  IniFile.WriteInteger('AI','ChecksPerRequest',AIChecksPerRequest);
  IniFile.WriteBool('AI','ChecksTM',AIChecksTM);
  IniFile.WriteBool('AI','WebsiteTab',AIWebsiteTab);
  IniFile.WriteString('AI','ClaudeAPIModel',AIClaudeAPIModel);
  IniFile.WriteString('AI','ChatGPTAPIModel',AIChatGPTAPIModel);
  IniFile.WriteString('AI','GeminiAPIModel',AIGeminiAPIModel);
  IniFile.WriteString('AI','ServerURL',AIServerURL);
  IniFile.WriteString('AI','ServerModel',AIServerModel);
  IniFile.WriteString('AI','ServerKey',AIServerKey);
  IniFile.WriteBool('Misc','OnLineSearchDict3',OnLineSearchDict3);
  IniFile.WriteBool('Misc','OnLineSearchDict5',OnLineSearchDict5);
  IniFile.WriteBool('Misc','OnLineSearchDict6',OnLineSearchDict6);
  IniFile.WriteString('Misc','GlosbeLanguage',GlosbeLanguage);
  IniFile.WriteBool('Misc','OnLineSearchDictMerriamWebster',OnLineSearchDictMerriamWebster);
  IniFile.WriteString('Misc','TextColorCustomColors',TextColorCustomColors);
  IniFile.WriteInteger('Misc','TranslationAlternativesCount',TranslationAlternativesCount);
  IniFile.WriteString('Misc','TargetLanguage',TargetLanguage);
  // Fork: active preset
  IniFile.EraseSection('ActivePreset');
  if PresetFile <> '' then
  begin
    IniFile.WriteString('ActivePreset','File',PresetFile);
    if PresetLanguage <> '' then
      IniFile.WriteString('ActivePreset','TargetLanguage',PresetLanguage);
    if PresetDictionary <> '' then
      IniFile.WriteString('ActivePreset','Dictionary',PresetDictionary);
    if PresetHasRsTarget then
      WriteRsTargetKeys(IniFile,'ActivePreset',PresetRsTargetMode,
        PresetRsTargetValue,PresetRsTargetLevel);
  end;
  IniFile.WriteString('Misc','LinkDictionaries',LinkDictionaries);
  IniFile.WriteString('Misc','CustomText',CustomText);
  IniFile.WriteBool('Misc','SplitDivideLines',SplitDivideLines);
  IniFile.WriteBool('Misc','FlippedPicture',FlippedPicture);
  IniFile.WriteBool('Misc','FlippedSubtitles',FlippedSubtitles);
  IniFile.WriteBool('Misc','UTF8AsDefault',UTF8AsDefault);
  IniFile.WriteBool('Misc','KeepDurationIntact',KeepDurationIntact);
  IniFile.WriteBool('Misc','AccentsAssistant',AccentsAssistant);

  //Custom Wav Colors
  IniFile.WriteInteger('Misc','WavColorsWC',  WavColors.WAV_COLOR);
  IniFile.WriteInteger('Misc','WavColorsWBC', WavColors.WAV_BACK_COLOR);
  IniFile.WriteInteger('Misc','WavColorsRC1', WavColors.RANGE_COLOR_1);
  IniFile.WriteInteger('Misc','WavColorsRC2', WavColors.RANGE_COLOR_2);
  IniFile.WriteInteger('Misc','WavColorsRCNE',WavColors.RANGE_COLOR_NOT_EDITABLE);
  IniFile.WriteInteger('Misc','WavColorsCC',  WavColors.CURSOR_COLOR);
  IniFile.WriteInteger('Misc','WavColorsSC',  WavColors.SC_COLOR);

  // Silent Zone parameters
  IniFile.WriteInteger('Misc','SilentZoneThreshold',SilentZoneThreshold);
  IniFile.WriteInteger('Misc','SilentZoneDuration',SilentZoneDuration);
  IniFile.WriteInteger('Misc','SilentZoneMinimunBetweenZones',SilentZoneMinimunBetweenZones);

  IniFile.WriteBool('Misc','AutoPlaySmartButtonIsUsed',AutoPlaySmartButtonIsUsed);
  IniFile.WriteBool('Misc','AutoScrollWavDisplay',AutoScrollWavDisplay);
  IniFile.WriteBool('Misc','AutoScrollSubtitles',AutoScrollSubtitles);

  // Web server
  IniFile.WriteInteger('WebServer','Port',ServerPort);
  IniFile.WriteBool('WebServer','EnableCompression',EnableCompression);

  // Error plugin
  for i:=0 to ListJSPlugin.Count-1 do
  begin
    JSPluginInfo := ListJSPlugin[i];
    IniFile.WriteBool(JSPluginInfo.Name, 'Enabled', JSPluginInfo.Enabled);
    for j:=0 to JSPluginInfo.ParamList.Count-1 do
    begin
      pPluginParam := JSPluginInfo.ParamList[j];
      case pPluginParam.ParamType of
        jsptBoolean: IniFile.WriteBool(JSPluginInfo.Name, pPluginParam.Name, pPluginParam.BooleanValue);
        jsptInteger: IniFile.WriteInteger(JSPluginInfo.Name, pPluginParam.Name, pPluginParam.IntegerValue);
        jsptDouble: IniFile.WriteFloat(JSPluginInfo.Name, pPluginParam.Name, pPluginParam.DoubleValue);
        jsptWideString: IniFile.WriteString(JSPluginInfo.Name, pPluginParam.Name, UTF8Encode(pPluginParam.WideStringValue));
      end;
    end;
  end;

  // Hotkeys
  IniFile.WriteBool('Hotkeys', 'UseIntegerShortcut', True);
  for i:=0 to ListHotkeys.Count-1 do
  begin
    HLID := ListHotkeys[i];
    IniFile.WriteInteger(
      'Hotkeys',
      HLID.Action.Name + '[Normal]',
      HLID.NormalShortCut);
    IniFile.WriteInteger(
      'Hotkeys',
      HLID.Action.Name + '[Timing]',
      HLID.TimingShortCut);
  end;

  // Mouse
  IniFile.WriteInteger('Mouse','WheelTimeScrollModifier',Ord(MouseWheelTimeScrollModifier));
  IniFile.WriteInteger('Mouse','WheelVZoomModifier',Ord(MouseWheelVZoomModifier));
  IniFile.WriteInteger('Mouse','WheelHZoomModifier',Ord(MouseWheelHZoomModifier));
  IniFile.WriteBool('Mouse','EnableSSATimingMode',MouseEnableSSATimingMode);

  // Backup
  IniFile.WriteBool('Backup','EnableBackup',EnableBackup);
  IniFile.WriteInteger('Backup','AutoBackupEvery',AutoBackupEvery);
  IniFile.WriteBool('Backup','AutoSaveWhenPlaying',AutoSaveWhenPlaying);

  // Fonts
  IniFile.WriteString('Fonts', 'SubList', SubListFont);
  IniFile.WriteString('Fonts', 'SubText', SubTextFont);
  IniFile.WriteString('Fonts', 'SubVideo', SubVideoFont);
  IniFile.WriteInteger('Fonts', 'TransparencyColorSubVideo', TransparencySubVideoFont);
  IniFile.WriteInteger('Fonts', 'OutlineSubVideo', OutlineSubVideoFont);
  IniFile.WriteInteger('Fonts', 'OutlineColorSubVideo', OutlineSubVideoColorFont);
  IniFile.WriteInteger('Fonts', 'TransparencyOutlineColorSubVideo', TransparencyOutlineSubVideoFont);
  IniFile.WriteInteger('Fonts', 'ShadowSubVideo', ShadowSubVideoFont);
  IniFile.WriteInteger('Fonts', 'ShadowColorSubVideo', ShadowSubVideoColorFont);
  IniFile.WriteInteger('Fonts', 'TransparencyShadowColorSubVideo', TransparencyShadowSubVideoFont);

  // WAV Display
  IniFile.WriteBool('WAVDisplay', 'ShowSceneChange', ShowSceneChange);
  IniFile.WriteInteger('WAVDisplay', 'SceneChangeStartOffset', SceneChangeStartOffset);
  IniFile.WriteInteger('WAVDisplay', 'SceneChangeStopOffset', SceneChangeStopOffset);
  IniFile.WriteInteger('WAVDisplay', 'SceneChangeFilterOffset', SceneChangeFilterOffset);
  IniFile.WriteInteger('SceneDetection', 'Method', SceneDetectMethod);
  IniFile.WriteString('SceneDetection', 'FfmpegThreshold',
    FormatFloat('0.00', SceneFfmpegThreshold, TFormatSettings.Invariant));
  IniFile.WriteString('SceneDetection', 'FindMinScore',
    FormatFloat('0.00', SceneFindMinScore, TFormatSettings.Invariant));
  IniFile.WriteBool('WAVDisplay', 'ShowTextInWAVDisplay', ShowTextInWAVDisplay);
  IniFile.WriteBool('WAVDisplay', 'ShowSpecialTagSubs', ShowSpecialTagSubs);
  IniFile.WriteBool('WAVDisplay', 'SwapSubVO', SwapSubVO);
  IniFile.WriteBool('WAVDisplay', 'DisableVOShowTextInWAVDisplay', DisableVOShowTextInWAVDisplay);
  IniFile.WriteBool('WAVDisplay', 'EnableShowVideoForNewProject', EnableShowVideoForNewProject);
  IniFile.WriteBool('WAVDisplay', 'EnableDetachedVideoForNewProject', EnableDetachedVideoForNewProject);
  IniFile.WriteBool('WAVDisplay', 'VideoAlwaysOnTop', VideoAlwaysOnTop);
  IniFile.WriteBool('WAVDisplay', 'ImproveReadabilityTag', ImproveReadabilityTag);
  IniFile.WriteBool('WAVDisplay', 'ImproveVisibilitySC', ImproveVisibilitySC);
  IniFile.WriteString('Misc', 'ApplicationTheme', ApplicationTheme);

  // Desynch tools
  IniFile.WriteBool('DesynchTools','DesynchToolsAutoReset',DesynchToolsAutoReset);
  IniFile.WriteBool('DesynchTools','DesynchUseColorsForSubtitles',DesynchUseColorsForSubtitles);
  IniFile.WriteBool('DesynchTools','DesynchUseIconsForSubtitles',DesynchUseIconsForSubtitles);
  IniFile.WriteBool('DesynchTools','DesynchAssumeFirstSubtitleSynched',DesynchAssumeFirstSubtitleSynched);
  IniFile.WriteBool('DesynchTools','DesynchLog',DesynchLog);

  //Default Path
  IniFile.WriteString('Misc','DefaultPath',DefaultPath);
  IniFile.WriteBool('Misc','ForceDefaultPath',ForceDefaultPath);

  IniFile.WriteString('Misc','LastUsedPath',GetCurrentDir);

  // Mod String
  IniFile.WriteString('Misc','ModString',ModString);

  // default for custom JS
  //IniFile.WriteInteger('Greek typography','Enabled', 0);

end;

//------------------------------------------------------------------------------

procedure TConfigObject.LoadIni(IniFile : TCustomIniFile; IsPresets : Boolean);
var i, j, IntValue : integer;
    HLID : THotkeyListItemData;
    JSPluginInfo : TJSPluginInfo;
    pPluginParam : PJSPluginParam;
    KeyName : string;
begin
  // Misc
  SwapSubtitlesList := IniFile.ReadBool('Misc','SwapSubtitlesList',SwapSubtitlesList);
  DisableSubtitleEdition := IniFile.ReadBool('Misc','DisableSubtitleEdition',DisableSubtitleEdition);
  EnableToggleCreation := IniFile.ReadBool('Misc','EnableToggleCreation',EnableToggleCreation);
  RecheckAfterFix := IniFile.ReadBool('Misc','RecheckAfterFix',RecheckAfterFix);
  BandZoom := IniFile.ReadInteger('Misc','BandZoom',BandZoom);
  SpaceKeyModifyTiming := IniFile.ReadBool('Misc','SpaceKeyModifyTiming',SpaceKeyModifyTiming);
  SpaceKeyCPSTarget := IniFile.ReadInteger('Misc','SpaceKeyCPSTarget',SpaceKeyCPSTarget);
  // Fork: lengthening target and language. A preset sets the active
  // preset's values (they take priority over the app settings, which stay
  // as they are); a preset without them leaves the app settings in charge.
  // Old Spirit presets: [Misc] SpaceKeyRSTargetIndex, read as a value.
  if IsPresets then
  begin
    ClearActivePreset;
    PresetFile := ExtractFileName(IniFile.FileName);
    PresetHasRsTarget := ReadRsTargetKeys(IniFile,'Misc',PresetRsTargetMode,
      PresetRsTargetValue,PresetRsTargetLevel);
    PresetLanguage := ReadLanguageCode(IniFile,'Misc');
    PresetDictionary := IniFile.ReadString('General','Dictionary','');
  end
  else
  begin
    ReadRsTargetKeys(IniFile,'Misc',RsTargetMode,RsTargetValue,RsTargetLevel);
    ClearActivePreset;
    PresetFile := IniFile.ReadString('ActivePreset','File','');
    if PresetFile <> '' then
    begin
      PresetHasRsTarget := ReadRsTargetKeys(IniFile,'ActivePreset',PresetRsTargetMode,
        PresetRsTargetValue,PresetRsTargetLevel);
      PresetLanguage := ReadLanguageCode(IniFile,'ActivePreset');
      PresetDictionary := IniFile.ReadString('ActivePreset','Dictionary','');
    end;
  end;
  SpaceKeyMinimalDuration := IniFile.ReadInteger('Misc','SpaceKeyMinimalDuration',SpaceKeyMinimalDuration);
  EnableMouseAntiOverlapping := IniFile.ReadBool('Misc','EnableMouseAntiOverlapping',EnableMouseAntiOverlapping);
  EnableMouseSnapping := IniFile.ReadBool('Misc','EnableMouseSnapping',EnableMouseSnapping);
  SpaceKeyBlankBetweenSubtitles := IniFile.ReadInteger('Misc','SpaceKeyBlankBetweenSubtitles',SpaceKeyBlankBetweenSubtitles);
  MaximumSubtitleDuration := IniFile.ReadInteger('Misc','MaximumSubtitleDuration',MaximumSubtitleDuration);
  LoadMostRecentProjectOnStartup := IniFile.ReadBool('Misc','LoadMostRecentProjectOnStartup',LoadMostRecentProjectOnStartup);
  DictionaryOnLineEnabled := IniFile.ReadBool('Misc','DictionaryOnLineEnabled',DictionaryOnLineEnabled);
  DictionaryOnLineExcludeTextPipe := IniFile.ReadBool('Misc','DictionaryOnLineExcludeTextPipe',DictionaryOnLineExcludeTextPipe);
  QuickSmartSilentZonePanels := IniFile.ReadBool('Misc','QuickSmartSilentZonePanels',QuickSmartSilentZonePanels);
  UseInternalFilters := IniFile.ReadBool('Misc','UseInternalFilters',UseInternalFilters);
  DoNotUseInternalFiltersOnCreateProject := IniFile.ReadBool('Misc','DoNotUseInternalFiltersOnCreateProject',DoNotUseInternalFiltersOnCreateProject);
  UseDefaultCodecOnCreateProject := IniFile.ReadBool('Misc','UseDefaultCodecOnCreateProject',UseDefaultCodecOnCreateProject);
  UseAlternativeCodecOnCreateProject := IniFile.ReadBool('Misc','UseAlternativeCodecOnCreateProject',UseAlternativeCodecOnCreateProject);
  ForceStopOnPausing := IniFile.ReadBool('Misc','ForceStopOnPausing',ForceStopOnPausing);
  ForceWavDisplayPlayback := IniFile.ReadBool('Misc','ForceWavDisplayPlayback',ForceWavDisplayPlayback);
  DoubledSubResolution := IniFile.ReadBool('Misc','DoubledSubResolution',DoubledSubResolution);
  ForceNoDesktopComposition := IniFile.ReadBool('Misc','ForceNoDesktopComposition',ForceNoDesktopComposition);
  PreferVmr7VideoRenderer := IniFile.ReadBool('Misc','PreferVrm7VideoRenderer',PreferVmr7VideoRenderer);
  PreferVmr9VideoRenderer := IniFile.ReadBool('Misc','PreferVrm9VideoRenderer',PreferVmr9VideoRenderer);
  PreferVmr9VideoRenderer := True;
  UseReclockAudioRenderer := IniFile.ReadBool('Misc','UseReclockAudioRenderer',UseReclockAudioRenderer);
  SpaceKeyMoveAfterSmartButtonIsUsed := IniFile.ReadInteger('Misc','SpaceKeyMoveAfterSmartButtonIsUsed',SpaceKeyMoveAfterSmartButtonIsUsed);
  SubtitlePreviewDelay := IniFile.ReadInteger('Misc','SubtitlePreviewDelay',SubtitlePreviewDelay);
  UseDefaultInternalCodec := IniFile.ReadBool('Misc','UseDefaultInternalCodec',UseDefaultInternalCodec);
  UseAlternativeInternalCodec := IniFile.ReadBool('Misc','UseAlternativeInternalCodec',UseAlternativeInternalCodec);
  LavVHwNone := IniFile.ReadBool('Misc','LavVHwNone',LavVHwNone);
  LavVQuickSync := IniFile.ReadBool('Misc','LavVQuickSync',LavVQuickSync);
  LavVCuda := IniFile.ReadBool('Misc','LavVCuda',LavVCuda);
  LavVDxva2 := IniFile.ReadBool('Misc','LavVDxva2',LavVDxva2);
  EnableLavAudioMixing := IniFile.ReadBool('Misc','EnableLavAudioMixing',EnableLavAudioMixing);
  LavPreferredLanguages := IniFile.ReadString('Misc','LavPreferredLanguages',LavPreferredLanguages);
  ForceRegisteredCodecs := IniFile.ReadBool('Misc','ForceRegisteredCodecs',ForceRegisteredCodecs);
  if LocalLavCodecInstalled = False then ForceRegisteredCodecs := True;
  CheckUpdates := IniFile.ReadBool('Misc','CheckUpdates',CheckUpdates);
  DebugLog := IniFile.ReadBool('Misc','DebugLog',DebugLog);
  OnLineSearchDict1 := IniFile.ReadBool('Misc','OnLineSearchDict1',OnLineSearchDict1);
  WordReferenceLanguage := IniFile.ReadString('Misc','WordReferenceLanguage',WordReferenceLanguage);
  ClaudeAPIKey := IniFile.ReadString('Misc','ClaudeAPIKey',ClaudeAPIKey);
  ChatGPTAPIKey := IniFile.ReadString('Misc','ChatGPTAPIKey',ChatGPTAPIKey);
  GeminiAPIKey := IniFile.ReadString('Misc','GeminiAPIKey',GeminiAPIKey);
  AIClaudeCodePath := IniFile.ReadString('AI','ClaudeCodePath',AIClaudeCodePath);
  AIClaudeCodeModel := IniFile.ReadString('AI','ClaudeCodeModel',AIClaudeCodeModel);
  AIClaudeCodeEffort := IniFile.ReadString('AI','ClaudeCodeEffort',AIClaudeCodeEffort);
  AICodexPath := IniFile.ReadString('AI','CodexPath',AICodexPath);
  AICodexModel := IniFile.ReadString('AI','CodexModel',AICodexModel);
  AICodexEffort := IniFile.ReadString('AI','CodexEffort',AICodexEffort);
  AIProvider := IniFile.ReadInteger('AI','Provider',AIProvider);
  AIPanelVisible := IniFile.ReadBool('AI','PanelVisible',AIPanelVisible);
  AIEnabled := IniFile.ReadBool('AI','Enabled',AIEnabled);
  AIUseClaudeCode := IniFile.ReadBool('AI','UseClaudeCode',AIUseClaudeCode);
  AIUseCodex := IniFile.ReadBool('AI','UseCodex',AIUseCodex);
  AIUseAPIKeys := IniFile.ReadBool('AI','UseAPIKeys',AIUseAPIKeys);
  AIUseServer := IniFile.ReadBool('AI','UseServer',AIUseServer);
  AIPanelWidth := IniFile.ReadInteger('AI','PanelWidth',AIPanelWidth);
  // Settings of 0.9.1 or before (no PanelDocked): the AI panel was on the
  // right of the main window; it stays there if it was shown. (A preset
  // without it changes nothing.)
  if IniFile.ValueExists('AI','PanelDocked') then
    AIPanelDocked := IniFile.ReadBool('AI','PanelDocked',AIPanelDocked)
  else if not IsPresets then
    AIPanelDocked := AIPanelVisible;
  AIPanelTab := IniFile.ReadInteger('AI','PanelTab',AIPanelTab);
  AIBesideContext := IniFile.ReadBool('AI','BesideContext',AIBesideContext);
  AIBesideHistory := IniFile.ReadBool('AI','BesideHistory',AIBesideHistory);
  AIBesideContextWidth := IniFile.ReadInteger('AI','BesideContextWidth',AIBesideContextWidth);
  AIBesideHistoryWidth := IniFile.ReadInteger('AI','BesideHistoryWidth',AIBesideHistoryWidth);
  AIChecksColumns := IniFile.ReadString('AI','ChecksColumns',AIChecksColumns);
  AIChecksShorten := IniFile.ReadInteger('AI','ChecksShorten',AIChecksShorten);
  AIChecksPerRequest := IniFile.ReadInteger('AI','ChecksPerRequest',AIChecksPerRequest);
  AIChecksTM := IniFile.ReadBool('AI','ChecksTM',AIChecksTM);
  AIWebsiteTab := IniFile.ReadBool('AI','WebsiteTab',AIWebsiteTab);
  AIClaudeAPIModel := IniFile.ReadString('AI','ClaudeAPIModel',AIClaudeAPIModel);
  AIChatGPTAPIModel := IniFile.ReadString('AI','ChatGPTAPIModel',AIChatGPTAPIModel);
  AIGeminiAPIModel := IniFile.ReadString('AI','GeminiAPIModel',AIGeminiAPIModel);
  AIServerURL := IniFile.ReadString('AI','ServerURL',AIServerURL);
  AIServerModel := IniFile.ReadString('AI','ServerModel',AIServerModel);
  AIServerKey := IniFile.ReadString('AI','ServerKey',AIServerKey);
  OnLineSearchDict3 := IniFile.ReadBool('Misc','OnLineSearchDict3',OnLineSearchDict3);
  OnLineSearchDict5 := IniFile.ReadBool('Misc','OnLineSearchDict5',OnLineSearchDict5);
  OnLineSearchDict6 := IniFile.ReadBool('Misc','OnLineSearchDict6',OnLineSearchDict6);
  GlosbeLanguage := IniFile.ReadString('Misc','GlosbeLanguage',GlosbeLanguage);
  OnLineSearchDictMerriamWebster := IniFile.ReadBool('Misc','OnLineSearchDictMerriamWebster',OnLineSearchDictMerriamWebster);
  TextColorCustomColors := IniFile.ReadString('Misc','TextColorCustomColors',TextColorCustomColors);
  TranslationAlternativesCount := IniFile.ReadInteger('Misc','TranslationAlternativesCount',TranslationAlternativesCount);
  if (TranslationAlternativesCount < 1) or (TranslationAlternativesCount > 5) then
    TranslationAlternativesCount := 3;
  // Fork: a preset's language goes to the active preset (see above); the
  // app setting is only read from the app ini.
  if not IsPresets then
  begin
    TargetLanguage := IniFile.ReadString('Misc','TargetLanguage',TargetLanguage);
    if SameText(GetLanguageInfoByCode(TargetLanguage).Code, TargetLanguage) = False then
      TargetLanguage := 'EL'; // unrecognized code (e.g. corrupted ini) -- fall back
  end;
  LinkDictionaries := IniFile.ReadString('Misc','LinkDictionaries',LinkDictionaries);
  CustomText := IniFile.ReadString('Misc','CustomText',CustomText);
  SplitDivideLines := IniFile.ReadBool('Misc','SplitDivideLines',SplitDivideLines);
  FlippedPicture := IniFile.ReadBool('Misc','FlippedPicture',FlippedPicture);
  FlippedSubtitles := IniFile.ReadBool('Misc','FlippedSubtitles',FlippedSubtitles);
  UTF8AsDefault := IniFile.ReadBool('Misc','UTF8AsDefault',UTF8AsDefault);
  KeepDurationIntact := IniFile.ReadBool('Misc','KeepDurationIntact',KeepDurationIntact);
  MainForm.MenuItemKeepDurationIntact.Checked := KeepDurationIntact;
  AccentsAssistant := IniFile.ReadBool('Misc','AccentsAssistant',AccentsAssistant);

  //Custom Wav Colors
  WavColors.WAV_COLOR               := IniFile.ReadInteger('Misc','WavColorsWC',  WavColors.WAV_COLOR);
  WavColors.WAV_BACK_COLOR          := IniFile.ReadInteger('Misc','WavColorsWBC', WavColors.WAV_BACK_COLOR);
  WavColors.RANGE_COLOR_1           := IniFile.ReadInteger('Misc','WavColorsRC1', WavColors.RANGE_COLOR_1);
  WavColors.RANGE_COLOR_2           := IniFile.ReadInteger('Misc','WavColorsRC2', WavColors.RANGE_COLOR_2);
  WavColors.RANGE_COLOR_NOT_EDITABLE:= IniFile.ReadInteger('Misc','WavColorsRCNE',WavColors.RANGE_COLOR_NOT_EDITABLE);
  WavColors.CURSOR_COLOR            := IniFile.ReadInteger('Misc','WavColorsCC',  WavColors.CURSOR_COLOR);
  WavColors.SC_COLOR                := IniFile.ReadInteger('Misc','WavColorsSC',  WavColors.SC_COLOR);

  SilentZoneThreshold := IniFile.ReadInteger('Misc','SilentZoneThreshold',SilentZoneThreshold);
  SilentZoneDuration := IniFile.ReadInteger('Misc','SilentZoneDuration',SilentZoneDuration);
  SilentZoneMinimunBetweenZones := IniFile.ReadInteger('Misc','SilentZoneMinimunBetweenZones',SilentZoneMinimunBetweenZones);
  MainForm.udThreshold.Position := SilentZoneThreshold;
  MainForm.udDuration.Position := SilentZoneDuration;
  MainForm.udMinimunBetweenZones.Position := SilentZoneMinimunBetweenZones;

  AutoPlaySmartButtonIsUsed := IniFile.ReadBool('Misc','AutoPlaySmartButtonIsUsed',AutoPlaySmartButtonIsUsed);
  AutoScrollWavDisplay := IniFile.ReadBool('Misc','AutoScrollWavDisplay',AutoScrollWavDisplay);
  AutoScrollSubtitles := IniFile.ReadBool('Misc','AutoScrollSubtitles',AutoScrollSubtitles);

  // Web server
  if (not IsPresets) then
  begin
    ServerPort := IniFile.ReadInteger('WebServer','Port',ServerPort);
    EnableCompression := IniFile.ReadBool('WebServer','EnableCompression',EnableCompression);
  end;

  // Error plugin
  for i:=0 to ListJSPlugin.Count-1 do
  begin
    JSPluginInfo := ListJSPlugin[i];
    JSPluginInfo.Enabled := IniFile.ReadBool(JSPluginInfo.Name, 'Enabled', JSPluginInfo.Enabled);
    for j:=0 to JSPluginInfo.ParamList.Count-1 do
    begin
      pPluginParam := JSPluginInfo.ParamList[j];
      case pPluginParam.ParamType of
        jsptBoolean: pPluginParam.BooleanValue := IniFile.ReadBool(JSPluginInfo.Name, pPluginParam.Name, pPluginParam.BooleanValue);
        jsptInteger: pPluginParam.IntegerValue := IniFile.ReadInteger(JSPluginInfo.Name, pPluginParam.Name, pPluginParam.IntegerValue);
        jsptDouble: pPluginParam.DoubleValue := IniFile.ReadFloat(JSPluginInfo.Name, pPluginParam.Name, pPluginParam.DoubleValue);
        jsptWideString: pPluginParam.WideStringValue := UTF8Decode(IniFile.ReadString(JSPluginInfo.Name, pPluginParam.Name, UTF8Encode(pPluginParam.WideStringValue)));
      end;
    end;
  end;

  // Hotkeys
  if IniFile.ReadBool('Hotkeys', 'UseIntegerShortcut', False) = True then
  begin
    for i:=0 to ListHotkeys.Count-1 do
    begin
      HLID := ListHotkeys[i];
      
      KeyName := HLID.Action.Name + '[Normal]';
      if IniFile.ValueExists('Hotkeys', KeyName) then
      begin
        HLID.NormalShortCut := IniFile.ReadInteger('Hotkeys', KeyName, HLID.NormalShortCut);
      end;

      KeyName := HLID.Action.Name + '[Timing]';
      if IniFile.ValueExists('Hotkeys', KeyName) then
      begin
        HLID.TimingShortCut := IniFile.ReadInteger('Hotkeys', KeyName, HLID.TimingShortCut);
      end;
    end;
  end
  else
  begin
    for i:=0 to ListHotkeys.Count-1 do
    begin
      HLID := ListHotkeys[i];

      KeyName := HLID.Action.Name + '[Normal]';
      // Check if value really exists
      if IniFile.ValueExists('Hotkeys', KeyName) then
      begin
        HLID.NormalShortCut := TextToShortCut(
          IniFile.ReadString('Hotkeys', KeyName, ShortCutToText(HLID.NormalShortCut)));
      end;

      KeyName := HLID.Action.Name + '[Timing]';
      if IniFile.ValueExists('Hotkeys', KeyName) then
      begin
        HLID.TimingShortCut := TextToShortCut(
          IniFile.ReadString('Hotkeys', KeyName, ShortCutToText(HLID.TimingShortCut)));
      end;
    end;
  end;

  // Mouse
  MouseWheelTimeScrollModifier := TMouseWheelModifier(IniFile.ReadInteger('Mouse',
    'WheelTimeScrollModifier',Ord(MouseWheelTimeScrollModifier)));
  MouseWheelVZoomModifier := TMouseWheelModifier(IniFile.ReadInteger('Mouse',
    'WheelVZoomModifier',Ord(MouseWheelVZoomModifier)));
  MouseWheelHZoomModifier := TMouseWheelModifier(IniFile.ReadInteger('Mouse',
    'WheelHZoomModifier',Ord(MouseWheelHZoomModifier)));
  MouseEnableSSATimingMode := IniFile.ReadBool('Mouse',
    'EnableSSATimingMode',MouseEnableSSATimingMode);

  if (not IsPresets) then
  begin
    // Backup
    EnableBackup := IniFile.ReadBool('Backup','EnableBackup',EnableBackup);
    AutoBackupEvery := IniFile.ReadInteger('Backup','AutoBackupEvery',AutoBackupEvery);
    AutoSaveWhenPlaying := IniFile.ReadBool('Backup','AutoSaveWhenPlaying',AutoSaveWhenPlaying);

    // Fonts
    SubListFont := IniFile.ReadString('Fonts', 'SubList', SubListFont);
    SubTextFont := IniFile.ReadString('Fonts', 'SubText', SubTextFont);
    SubVideoFont := IniFile.ReadString('Fonts', 'SubVideo', SubVideoFont);
    TransparencySubVideoFont := IniFile.ReadInteger('Fonts', 'TransparencyColorSubVideo',TransparencySubVideoFont);
    OutlineSubVideoFont := IniFile.ReadInteger('Fonts', 'OutlineSubVideo', OutlineSubVideoFont);
    OutlineSubVideoColorFont := IniFile.ReadInteger('Fonts', 'OutlineColorSubVideo',OutlineSubVideoColorFont);
    TransparencyOutlineSubVideoFont := IniFile.ReadInteger('Fonts', 'TransparencyOutlineColorSubVideo',TransparencyOutlineSubVideoFont);
    ShadowSubVideoFont := IniFile.ReadInteger('Fonts', 'ShadowSubVideo', ShadowSubVideoFont);
    ShadowSubVideoColorFont := IniFile.ReadInteger('Fonts', 'ShadowColorSubVideo',ShadowSubVideoColorFont);
    TransparencyShadowSubVideoFont := IniFile.ReadInteger('Fonts', 'TransparencyShadowColorSubVideo',TransparencyShadowSubVideoFont);

  end;

  // WAV Display
  ShowSceneChange := IniFile.ReadBool('WAVDisplay', 'ShowSceneChange', ShowSceneChange);
  SceneChangeStartOffset := IniFile.ReadInteger('WAVDisplay','SceneChangeStartOffset',SceneChangeStartOffset);
  SceneChangeStopOffset := IniFile.ReadInteger('WAVDisplay','SceneChangeStopOffset',SceneChangeStopOffset);
  SceneChangeFilterOffset := IniFile.ReadInteger('WAVDisplay','SceneChangeFilterOffset',SceneChangeFilterOffset);
  SceneDetectMethod := IniFile.ReadInteger('SceneDetection', 'Method', SceneDetectMethod);
  if (SceneDetectMethod < 0) or (SceneDetectMethod > 1) then
    SceneDetectMethod := 0;
  SceneFfmpegThreshold := ParseFloatRange(IniFile.ReadString('SceneDetection',
    'FfmpegThreshold', ''), SceneFfmpegThreshold, 0.01, 1);
  SceneFindMinScore := ParseFloatRange(IniFile.ReadString('SceneDetection',
    'FindMinScore', ''), SceneFindMinScore, 0, 1);
  ShowTextInWAVDisplay := IniFile.ReadBool('WAVDisplay', 'ShowTextInWAVDisplay', ShowTextInWAVDisplay);
  ShowSpecialTagSubs := IniFile.ReadBool('WAVDisplay', 'ShowSpecialTagSubs', ShowSpecialTagSubs);
  SwapSubVO := IniFile.ReadBool('WAVDisplay', 'SwapSubVO', SwapSubVO);
  DisableVOShowTextInWAVDisplay := IniFile.ReadBool('WAVDisplay', 'DisableVOShowTextInWAVDisplay', DisableVOShowTextInWAVDisplay);
  EnableShowVideoForNewProject := IniFile.ReadBool('WAVDisplay', 'EnableShowVideoForNewProject', EnableShowVideoForNewProject);
  EnableDetachedVideoForNewProject := IniFile.ReadBool('WAVDisplay', 'EnableDetachedVideoForNewProject', EnableDetachedVideoForNewProject);
  VideoAlwaysOnTop := IniFile.ReadBool('WAVDisplay', 'VideoAlwaysOnTop', VideoAlwaysOnTop);
  ImproveReadabilityTag := IniFile.ReadBool('WAVDisplay', 'ImproveReadabilityTag', ImproveReadabilityTag);
  ImproveVisibilitySC := IniFile.ReadBool('WAVDisplay', 'ImproveVisibilitySC', ImproveVisibilitySC);
  ApplicationTheme := IniFile.ReadString('Misc', 'ApplicationTheme', ApplicationTheme);

  // Desynch tools
  DesynchToolsAutoReset := IniFile.ReadBool('DesynchTools', 'DesynchToolsAutoReset', DesynchToolsAutoReset);
  DesynchUseColorsForSubtitles := IniFile.ReadBool('DesynchTools', 'DesynchUseColorsForSubtitles', DesynchUseColorsForSubtitles);
  DesynchUseIconsForSubtitles := IniFile.ReadBool('DesynchTools', 'DesynchUseIconsForSubtitles', DesynchUseIconsForSubtitles);
  DesynchAssumeFirstSubtitleSynched := IniFile.ReadBool('DesynchTools', 'DesynchAssumeFirstSubtitleSynched', DesynchAssumeFirstSubtitleSynched);
  DesynchLog := IniFile.ReadBool('DesynchTools', 'DesynchLog', DesynchLog);

  //Default Path
  DefaultPath:=IniFile.ReadString('Misc','DefaultPath',DefaultPath);
  ForceDefaultPath:=IniFile.ReadBool('Misc','ForceDefaultPath',ForceDefaultPath);

  WideSetCurrentDir(IniFile.ReadString('Misc','LastUsedPath',GetCurrentDir));

  // Mod String
  ModString := IniFile.ReadString('Misc','ModString',ModString);
  if ModString > '' then ApplicationName := 'VisualSubSync_Baguette ' + ModString;
  // FIX: removed the {$IFDEF enhanced} block that unconditionally forced
  // ApplicationName to 'VisualSubSync Enhanced' on every settings load.
  // This silently overrode the project's own branding decision (plain
  // "VisualSubSync", no "Enhanced") the moment anything reloaded the
  // window title (e.g. opening or closing a project) - the very first
  // caption set at startup used the correct default from GlobalUnit.pas,
  // but this line then quietly replaced it. ApplicationName now simply
  // keeps whatever it already was (GlobalUnit.pas's 'VisualSubSync'
  // default, or the ModString override above if the user has set one).
  // FIX (fork): added once only (settings are loaded again by Preferences).
  {$ifdef DEBUG}if Pos(' [DEBUG VERSION]', ApplicationName) = 0 then
    ApplicationName := ApplicationName + ' [DEBUG VERSION]';{$endif}
end;

// =============================================================================

procedure TPreferencesForm.UpdateAssociationCheckBoxes;
var IsExtReged : Boolean;
begin
  IsExtReged := ShellIsCurrentUserExtensionRegistered('vssprj', ApplicationName, 'Document', Application.ExeName);
  SetCheckedState(chkAssociateExtVSSPRJ, IsExtReged);

  IsExtReged := ShellIsCurrentUserExtensionRegistered('srt', ApplicationName, 'Document.srt', Application.ExeName);
  SetCheckedState(chkAssociateExtSRT, IsExtReged);

  IsExtReged := ShellIsCurrentUserExtensionRegistered('ssa', ApplicationName, 'Document.ssa', Application.ExeName);
  SetCheckedState(chkAssociateExtSSA, IsExtReged);

  IsExtReged := ShellIsCurrentUserExtensionRegistered('ass', ApplicationName, 'Document.ass', Application.ExeName);
  SetCheckedState(chkAssociateExtASS, IsExtReged);

  if Assigned(chkVideoContextMenu) then
    SetCheckedState(chkVideoContextMenu, ShellIsVideoContextMenuRegistered(Application.ExeName));
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ClearErrorList;
var i : integer;
begin
  ListPluginParam.Clear;
  for i:=0 to ListErrorChecking.Items.Count-1 do
    TJSPluginInfo(ListErrorChecking.Items.Objects[i]).Free;
  ListErrorChecking.Clear;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.LoadConfig(Config : TConfigObject);
var i : integer;
    HLID : THotkeyListItemData;
    ListItem : TTntListItem;
    JSPluginInfoSrc, JSPluginInfoDst  : TJSPluginInfo;
begin
  FConfig := Config;
  HabitAppValues.Clear;
  // Target language -- drives AI prompt wording and ANSI codepage detection
  cbbTargetLanguage.Items.Clear;
  for i := 0 to SUPPORTED_LANGUAGES_COUNT - 1 do
    cbbTargetLanguage.Items.Add(SUPPORTED_LANGUAGES[i].NameDisplay);
  cbbTargetLanguage.ItemIndex := 0;
  for i := 0 to SUPPORTED_LANGUAGES_COUNT - 1 do
    if SameText(SUPPORTED_LANGUAGES[i].Code, Config.TargetLanguage) then
    begin
      cbbTargetLanguage.ItemIndex := i;
      Break;
    end;
  // Fork: order = active preset, then project, then this setting.
  if Config.PresetLanguage <> '' then
    lblTargetLanguageNote.Caption := 'The active preset (' + Config.PresetFile +
      ') sets ' + GetLanguageInfoByCode(Config.PresetLanguage).NameEnglish +
      '. It is used instead of the project''s language and of this setting.'
  else
    lblTargetLanguageNote.Caption := 'Used when neither the active preset ' +
      'nor the project (Project properties) sets a language. The language ' +
      'also turns on the Greek and Italian only checks.';

  // Misc
  chkSwapSubList.Checked := Config.SwapSubtitlesList;
  chkDisableSubEditionInTimingMode.Checked := Config.DisableSubtitleEdition;
  chkEnableSubCreationWithSpaceKey.Checked := Config.EnableToggleCreation;
  chkEnableMouseAntiOverlapping.Checked := Config.EnableMouseAntiOverlapping;
  chkEnableMouseSnapping.Checked := Config.EnableMouseSnapping;
  chkSpaceKeyModifyTiming.Checked := Config.SpaceKeyModifyTiming;
  UpDownCPSTarget.Position := Config.SpaceKeyCPSTarget;
  // Fork: lengthening target
  edRsCustom.Text := FloatToStr(Config.RsTargetValue);
  cbRsLevel.ItemIndex := Config.RsTargetLevel;
  if Config.RsTargetMode = 1 then
    rbRsLevel.Checked := True
  else if Abs(Config.RsTargetValue - 23) < 0.001 then
    rbRsVss2.Checked := True
  else if Abs(Config.RsTargetValue - 20) < 0.001 then
    rbRsSpirit.Checked := True
  else
    rbRsCustom.Checked := True;
  if Config.PresetHasRsTarget then
    lblRsPresetNote.Caption := 'The active preset (' + Config.PresetFile +
      ') sets RS ' + FormatFloat('0.##', Config.PresetRsTarget) +
      '. It is used instead of this setting ("Disable the preset" in the Presets menu to go back to it).'
  else if Config.PresetFile <> '' then
    lblRsPresetNote.Caption := 'The active preset (' + Config.PresetFile +
      ') does not set a target: this setting is used.'
  else
    lblRsPresetNote.Caption := '';
  UpDownMinimalDuration.Position := Config.SpaceKeyMinimalDuration;
  UpDownBlankBetweenSub.Position := Config.SpaceKeyBlankBetweenSubtitles;
  UpDownMaximumDuration.Position := Config.MaximumSubtitleDuration;
  chkLoadMostRecentProjectOnStartup.Checked := Config.LoadMostRecentProjectOnStartup;
  chkDictionaryOnLineEnabled.Checked := Config.DictionaryOnLineEnabled;
  chkDictionaryOnLineExcludeTextPipe.Enabled := chkDictionaryOnLineEnabled.Checked;
  ChkOnLineSearchDict1.Enabled := chkDictionaryOnLineEnabled.Checked;
  //if not(lowercase(MainForm.ConfigObject.ModString) = 'for italiansubs') then
  //  ChkOnLineSearchDict1.Enabled := false;
  ChkOnLineSearchDict3.Enabled := chkDictionaryOnLineEnabled.Checked;
  ChkOnLineSearchDict5.Enabled := chkDictionaryOnLineEnabled.Checked;
  ChkOnLineSearchDict6.Enabled := chkDictionaryOnLineEnabled.Checked;
  chkOnLineSearchDictMerriamWebster.Enabled := chkDictionaryOnLineEnabled.Checked;
  chkDictionaryOnLineExcludeTextPipe.Checked := Config.DictionaryOnLineExcludeTextPipe;
  chkQuickSmartSilentZonePanels.Checked := Config.QuickSmartSilentZonePanels;
  if not ChkQuickSmartSilentZonePanels.Checked then
  begin
   TntLabelMoveAfterSmartButtonIsUsed.Font.Color := clGray;
   EditMoveAfterSmartButtonIsUsed.Enabled := False;
   ChkMoveAfterSmartButtonIsUsed.Enabled := False;
  end;
  ChkUseInternalFilters.Checked := Config.UseInternalFilters;
  ChkDoNotUseInternalFiltersOnCreateProject.Checked := Config.DoNotUseInternalFiltersOnCreateProject;
  ChkUseDefaultCodecOnCreateProject.Checked := Config.UseDefaultCodecOnCreateProject;
  {$IFDEF enhanced}
  ChkUseDefaultCodecOnCreateProject.Checked := False;
  Config.UseDefaultCodecOnCreateProject := False;
  {$ENDIF}
  ChkUseAlternativeCodecOnCreateProject.Checked := Config.UseAlternativeCodecOnCreateProject;
  {$IFDEF enhanced}
  ChkUseAlternativeCodecOnCreateProject.Checked := True;
  Config.UseAlternativeCodecOnCreateProject := True;
  {$ENDIF}
  ChkForceStopOnPausing.Checked := Config.ForceStopOnPausing;
  ChkForceWavDisplayPlayback.Checked := Config.ForceWavDisplayPlayback;
  ChkDoubledSubResolution.Checked := Config.DoubledSubResolution;
  ChkDisableDesktopComposition.Checked := Config.ForceNoDesktopComposition;
  {$IFDEF enhanced}
  ChkDisableDesktopComposition.Checked := False;
  ChkDisableDesktopComposition.Enabled := False;
  Config.ForceNoDesktopComposition := False;
  {$ELSE}
  if not ( (DSiGetWindowsVersion = wvWin7 ) OR (DSiGetWindowsVersion = wvWinVista ) ) then
  begin
    ChkDisableDesktopComposition.Checked := False;
    ChkDisableDesktopComposition.Enabled := False;
    Config.ForceNoDesktopComposition := False;
  end;
  {$ENDIF}
  ChkPreferVmr7VideoRenderer.Checked := Config.PreferVmr7VideoRenderer;
  ChkPreferVmr9VideoRenderer.Checked := Config.PreferVmr9VideoRenderer;
  ChkUseReclockAudioRenderer.Checked := Config.UseReclockAudioRenderer;
  UpDownMoveAfterSmartButtonIsUsed.Position := Config.SpaceKeyMoveAfterSmartButtonIsUsed;
  UpDownSubtitlePreviewDelay.Position := Config.SubtitlePreviewDelay;
  ChkMoveAfterSmartButtonIsUsed.Checked := Config.AutoPlaySmartButtonIsUsed;
  ChkDefaultInternalCodec.Checked := Config.UseDefaultInternalCodec;
  {$IFDEF enhanced}
  ChkDefaultInternalCodec.Checked := False;
  Config.UseDefaultInternalCodec := False;
  {$ENDIF}
  ChkAlternativeInternalCodec.Checked := Config.UseAlternativeInternalCodec;
  ChkLavVHwNone.Checked := Config.LavVHwNone;
  ChkLavVQuickSync.Checked := Config.LavVQuickSync;
  ChkLavVCuda.Checked := Config.LavVCuda;
  ChkLavVDxva2.Checked := Config.LavVDxva2;
  ChkEnableLavAudioMixing.Checked := Config.EnableLavAudioMixing;
  EditLavPreferredLanguages.Text := Config.LavPreferredLanguages;
  ChkForceRegisteredCodecs.Checked := Config.ForceRegisteredCodecs;
  if not LocalLavCodecInstalled then
   begin
    ChkForceRegisteredCodecs.Checked := True;
    ChkForceRegisteredCodecs.Enabled := False;
   end;
  ChkUpdates.Checked := Config.CheckUpdates;
  chkDebugLog.Checked := Config.DebugLog;
  {$IFDEF enhanced}
  if IsUniversalAppEnviroment = true then
  begin
    ChkUpdates.Checked := False;
    ChkUpdates.Enabled := False;
    ChkUpdates.Visible := False;
    Config.CheckUpdates := False;
  end;
  {$ENDIF}
  ChkOnLineSearchDict1.Checked := Config.OnLineSearchDict1;
  cbbWordReferenceLanguage.ItemIndex := cbbWordReferenceLanguage.Items.IndexOf(Config.WordReferenceLanguage);
  cbbWordReferenceLanguage.Enabled := ChkOnLineSearchDict1.Checked And ChkOnLineSearchDict1.Enabled;
  editClaudeAPIKey.Text := Config.ClaudeAPIKey;
  editChatGPTAPIKey.Text := Config.ChatGPTAPIKey;
  editGeminiAPIKey.Text := Config.GeminiAPIKey;
  edAIClaudePath.Text := Config.AIClaudeCodePath;
  SetModelCombo(cbAIClaudeModel, Config.AIClaudeCodeModel);
  cbAIClaudeEffort.ItemIndex := Max(0, cbAIClaudeEffort.Items.IndexOf(Config.AIClaudeCodeEffort));
  edAICodexPath.Text := Config.AICodexPath;
  cbAICodexModel.Text := Config.AICodexModel;
  cbAICodexEffort.ItemIndex := Max(0, cbAICodexEffort.Items.IndexOf(Config.AICodexEffort));
  if (Config.AIProvider >= 0) and (Config.AIProvider < cbAIProvider.Items.Count) then
    cbAIProvider.ItemIndex := AIListPos(Config.AIProvider)
  else
    cbAIProvider.ItemIndex := AIListPos(3);
  chkAIWebsiteTab.Checked := Config.AIWebsiteTab;
  FAILoading := True;
  try
    chkAIEnabled.Checked := Config.AIEnabled;
    chkAIUseClaudeCode.Checked := Config.AIUseClaudeCode;
    chkAIUseCodex.Checked := Config.AIUseCodex;
    chkAIUseAPIKeys.Checked := Config.AIUseAPIKeys;
    chkAIUseServer.Checked := Config.AIUseServer;
  finally
    FAILoading := False;
  end;
  UpdateAIUseControls;
  cbAIClaudeAPIModel.Text := Config.AIClaudeAPIModel;
  cbAIChatGPTAPIModel.Text := Config.AIChatGPTAPIModel;
  cbAIGeminiAPIModel.Text := Config.AIGeminiAPIModel;
  edAIServerURL.Text := Config.AIServerURL;
  edAIServerModel.Text := Config.AIServerModel;
  edAIServerKey.Text := Config.AIServerKey;
  cbbTranslationAlternativesCount.ItemIndex := cbbTranslationAlternativesCount.Items.IndexOf(IntToStr(Config.TranslationAlternativesCount));
  if cbbTranslationAlternativesCount.ItemIndex < 0 then
    cbbTranslationAlternativesCount.ItemIndex := 2; // '3', matches TConfigObject.SetDefault
  ChkOnLineSearchDict3.Checked := Config.OnLineSearchDict3;
  ChkOnLineSearchDict5.Checked := Config.OnLineSearchDict5;
  ChkOnLineSearchDict6.Checked := Config.OnLineSearchDict6;
  chkOnLineSearchDictMerriamWebster.Checked := Config.OnLineSearchDictMerriamWebster;
  cbbGlosbeLanguage.ItemIndex := cbbGlosbeLanguage.Items.IndexOf(Config.GlosbeLanguage);
  cbbGlosbeLanguage.Enabled := ChkOnLineSearchDict6.Checked And ChkOnLineSearchDict6.Enabled;
  lbledtLinkDictionaries.Text := Config.LinkDictionaries;
  EditCustomText.Text := Config.CustomText;
  if Config.CustomText <> '' then
    ChkCustomText.Checked := True
  else
    ChkCustomText.Checked := False;
  chkSplitDivideLines.Checked := Config.SplitDivideLines;
  ChkFlippedPicture.Checked := Config.FlippedPicture;
  ChkFlippedSubtitles.Checked := Config.FlippedSubtitles;
  ChkUTF8AsDefault.Checked := Config.UTF8AsDefault;
  chkAccentsAssistant.Checked := Config.AccentsAssistant;

  //Custom Wav Colors
  Config.WavColorsTemp  := Config.WavColors;
  ShapeWC.Brush.Color   := Config.WavColors.WAV_COLOR;
  ShapeWBC.Brush.Color  := Config.WavColors.WAV_BACK_COLOR;
  ShapeCC.Brush.Color   := Config.WavColors.CURSOR_COLOR;
  ShapeRC1.Brush.Color  := Config.WavColors.RANGE_COLOR_1;
  ShapeRC2.Brush.Color  := Config.WavColors.RANGE_COLOR_2;
  ShapeRCNE.Brush.Color := Config.WavColors.RANGE_COLOR_NOT_EDITABLE;
  ShapeSC.Brush.Color   := Config.WavColors.SC_COLOR;

  ChkDesynchToolsAutoReset.Checked := Config.DesynchToolsAutoReset;
  ChkDesynchUseColorsForSubtitles.Checked := Config.DesynchUseColorsForSubtitles;
  ChkDesynchUseIconsForSubtitles.Checked := Config.DesynchUseIconsForSubtitles;
  ChkDesynchAssumeFirstSubtitleSynched.Checked := Config.DesynchAssumeFirstSubtitleSynched;
  ChkDesynchLog.Checked := Config.DesynchLog;

  // Web server
  UpDownServerPort.Position := Config.ServerPort;
  chkEnableCompression.Checked := Config.EnableCompression;

  // Error plugin
  ClearErrorList;
  ListErrorChecking.Sorted := True;
  for i:=0 to Config.ListJSPlugin.Count-1 do
  begin
    // We do a local copy
    JSPluginInfoSrc := Config.ListJSPlugin[i];
    // Fork: VSS 2 checks already covered by a Spirit check are not listed
    if IsHiddenDuplicatePlugin(JSPluginInfoSrc.Filename) then
      Continue;
    JSPluginInfoDst := TJSPluginInfo.Create;
    JSPluginInfoDst.Assign(JSPluginInfoSrc);
    ListErrorChecking.AddItem(JSPluginInfoDst.Name +
      PluginOriginTag(JSPluginInfoDst.Filename), JSPluginInfoDst);
  end;
  ListErrorChecking.Sorted := False;
  GroupLanguageChecks;
  // Do the checking now cause sorting would have messed up the order 
  for i:=0 to ListErrorChecking.Items.Count-1 do
  begin
    JSPluginInfoSrc := TJSPluginInfo(ListErrorChecking.Items.Objects[i]);
    if not Assigned(JSPluginInfoSrc) then
      Continue; // Fork: a heading
    ListErrorChecking.Checked[i] := JSPluginInfoSrc.Enabled;
    // FIX: grey out Italian-only (ITASA) plugins when the target language
    // is not Italian - they are skipped at run time anyway (main.pas).
    // The tick is kept, so they work again on Italian projects.
    ListErrorChecking.ItemEnabled[i] :=
      MainForm.IsPluginAllowedForProject(JSPluginInfoSrc.Filename);
  end;
  UpdateLanguageLocks;
  ListPluginParam.OnPaintText := ListPluginParamPaintText;
  // Select the first item
  if (ListErrorChecking.Items.Count > 0) then
  begin
    ListErrorChecking.ItemIndex := 0;
    if ListErrorChecking.Header[0] and (ListErrorChecking.Items.Count > 1) then
      ListErrorChecking.ItemIndex := 1;
    ListErrorCheckingClick(nil);
  end;

  // Hotkeys
  ListHotkeys.Clear;
  for i:=0 to Config.ListHotkeys.Count-1 do
  begin
    HLID := THotkeyListItemData.Create;
    HLID.Assign(Config.ListHotkeys[i]);
    ListItem := ListHotkeys.Items.Add;
    ListItem.Data := HLID;
    ListItem.Caption := HLID.Action.Caption;
    ListItem.SubItems.Add(ShortCutToText(HLID.NormalShortCut));
    ListItem.SubItems.Add(ShortCutToText(HLID.TimingShortCut));
  end;

  // Default hotkeys never change once loaded
  // we just keep a pointer
  ListDefaultHotkeys := Config.ListDefaultHotkeys;

  // Mouse
  ComboWheelTimeScrollModifier.ItemIndex := Ord(Config.MouseWheelTimeScrollModifier);
  ComboWheelVZoomModifier.ItemIndex := Ord(Config.MouseWheelVZoomModifier);
  ComboWheelHZoomModifier.ItemIndex := Ord(Config.MouseWheelHZoomModifier);
  chkEnableSSATimingMode.Checked := Config.MouseEnableSSATimingMode;

  // Backup
  chkCreateBackup.Checked := Config.EnableBackup;
  UpDownBackupTime.Position := Config.AutoBackupEvery;
  chkAutoSaveWhenPlaying.Checked := Config.AutoSaveWhenPlaying;

  // Fonts
  EditSubListFont.Text := Config.SubListFont;
  String2Font(EditSubListFont.Text, EditSubListFont.Font);
  EditSubTextFont.Text := Config.SubTextFont;
  String2Font(EditSubTextFont.Text, EditSubTextFont.Font);
  EditSubVideoFont.Text := Config.SubVideoFont;
  String2FontNoSetColor(EditSubVideoFont.Text, EditSubVideoFont.Font);
  TrackBarTransparencySubVideo.Position := Config.TransparencySubVideoFont;
  UpDownSubVideoOutline.Position := Config.OutlineSubVideoFont;
  ShapeSubVideoOutline.Brush.Color := Config.OutlineSubVideoColorFont;
  TrackBarTransparencyOutline.Position := Config.TransparencyOutlineSubVideoFont;
  UpDownSubVideoShadow.Position := Config.ShadowSubVideoFont;
  ShapeSubVideoShadow.Brush.Color := Config.ShadowSubVideoColorFont;
  TrackBarTransparencyShadow.Position := Config.TransparencyShadowSubVideoFont;

  // WAV Display
  chkSceneChange.Checked := Config.ShowSceneChange;
  UpDownSCStart.Position := Config.SceneChangeStartOffset;
  UpDownSCStop.Position := Config.SceneChangeStopOffset;
  UpDownSCFilter.Position := Config.SceneChangeFilterOffset;
  rbSCFfmpeg.Checked := Config.SceneDetectMethod = 0;
  rbSCScenecut.Checked := Config.SceneDetectMethod = 1;
  edSCThreshold.Text := FormatFloat('0.00', Config.SceneFfmpegThreshold);
  edSCFindMinScore.Text := FormatFloat('0.00', Config.SceneFindMinScore);
  chkShowTextInWAVDisplay.Checked := Config.ShowTextInWAVDisplay;
  chkShowSpecialTagSubs.Checked := Config.ShowSpecialTagSubs;
  chkSwapSubVO.Checked := Config.SwapSubVO;
  chkDisableVOShowTextInWAVDisplay.Checked := Config.DisableVOShowTextInWAVDisplay;
  chkEnableShowVideoForNewProject.Checked := Config.EnableShowVideoForNewProject;
  chkEnableDetachedVideoForNewProject.Checked := Config.EnableDetachedVideoForNewProject;
  chkVideoAlwaysOnTop.Checked := Config.VideoAlwaysOnTop;
  chkImpoveReadabilityTag.Checked := Config.ImproveReadabilityTag;
  chkImproveVisibilitySC.Checked := Config.ImproveVisibilitySC;

  //Default Path
  LblDefaultPath.Caption:=Config.DefaultPath;
  if Config.DefaultPath <> DEF_PATH then
  begin
    ChkDefaultPath.Checked:=True;
    LblDefaultPath.Enabled:=True;
    LblDefaultPath.Hint:=Config.DefaultPath;
    ChkForceDefaultPath.Enabled:=True;
    ChkForceDefaultPath.Checked:=Config.ForceDefaultPath;
  end;

end;

//------------------------------------------------------------------------------

// Fork: "0.1" or "0,1" between Min and Max, else Default.
function ParseFloatRange(const Text : string; Default, Min, Max : Double) : Double;
begin
  Result := StrToFloatDef(StringReplace(Trim(Text), ',', '.', []), -1,
    TFormatSettings.Invariant);
  if (Trim(Text) = '') or (Result < Min) or (Result > Max) then
    Result := Default;
end;

// Fork: lengthening target. Accepts "23", "22.5" or "22,5"; outside RS 5..60
// keeps the previous value.
function ParseRsTarget(const Text : string; Default : Double) : Double;
begin
  Result := StrToFloatDef(StringReplace(Trim(Text), ',', '.', []), -1,
    TFormatSettings.Invariant);
  if (Result < 5) or (Result > 60) then
    Result := Default;
end;

procedure TPreferencesForm.SaveConfig(Config : TConfigObject);
var i : integer;
    HLID : THotkeyListItemData;
    JSPluginInfoSrc, JSPluginInfoDst : TJSPluginInfo;
begin
  // Target language
  if (cbbTargetLanguage.ItemIndex >= 0) and (cbbTargetLanguage.ItemIndex < SUPPORTED_LANGUAGES_COUNT) then
    Config.TargetLanguage := SUPPORTED_LANGUAGES[cbbTargetLanguage.ItemIndex].Code;

  // Misc
  Config.SwapSubtitlesList := chkSwapSubList.Checked;
  Config.DisableSubtitleEdition := chkDisableSubEditionInTimingMode.Checked;
  Config.EnableToggleCreation := chkEnableSubCreationWithSpaceKey.Checked;
  Config.EnableMouseAntiOverlapping := chkEnableMouseAntiOverlapping.Checked;
  Config.EnableMouseSnapping := chkEnableMouseSnapping.Checked;
  Config.SpaceKeyModifyTiming := chkSpaceKeyModifyTiming.Checked;
  Config.SpaceKeyCPSTarget := UpDownCPSTarget.Position;
  // Fork: lengthening target
  Config.RsTargetLevel := cbRsLevel.ItemIndex;
  if Config.RsTargetLevel < 0 then Config.RsTargetLevel := 0;
  if rbRsLevel.Checked then
    Config.RsTargetMode := 1
  else
  begin
    Config.RsTargetMode := 0;
    if rbRsVss2.Checked then
      Config.RsTargetValue := 23
    else if rbRsSpirit.Checked then
      Config.RsTargetValue := 20
    else
      Config.RsTargetValue := ParseRsTarget(edRsCustom.Text, Config.RsTargetValue);
  end;
  Config.SpaceKeyMinimalDuration := UpDownMinimalDuration.Position;
  Config.SpaceKeyBlankBetweenSubtitles := UpDownBlankBetweenSub.Position;
  Config.MaximumSubtitleDuration := UpDownMaximumDuration.Position;
  Config.LoadMostRecentProjectOnStartup := chkLoadMostRecentProjectOnStartup.Checked;
  Config.DictionaryOnLineEnabled := chkDictionaryOnLineEnabled.Checked;
  Config.DictionaryOnLineExcludeTextPipe := chkDictionaryOnLineExcludeTextPipe.Checked;
  Config.QuickSmartSilentZonePanels := chkQuickSmartSilentZonePanels.Checked;
  Config.UseInternalFilters := ChkUseInternalFilters.Checked;
  Config.DoNotUseInternalFiltersOnCreateProject := ChkDoNotUseInternalFiltersOnCreateProject.Checked;
  Config.UseDefaultCodecOnCreateProject := ChkUseDefaultCodecOnCreateProject.Checked;
  Config.UseAlternativeCodecOnCreateProject := ChkUseAlternativeCodecOnCreateProject.Checked;
  Config.ForceStopOnPausing := ChkForceStopOnPausing.Checked;
  Config.ForceWavDisplayPlayback := ChkForceWavDisplayPlayback.Checked;
  Config.DoubledSubResolution := ChkDoubledSubResolution.Checked;
  Config.ForceNoDesktopComposition := ChkDisableDesktopComposition.Checked;
  Config.PreferVmr7VideoRenderer := ChkPreferVmr7VideoRenderer.Checked;
  Config.PreferVmr9VideoRenderer := ChkPreferVmr9VideoRenderer.Checked;
  Config.UseReclockAudioRenderer := ChkUseReclockAudioRenderer.Checked;
  Config.SpaceKeyMoveAfterSmartButtonIsUsed := UpDownMoveAfterSmartButtonIsUsed.Position;
  Config.SubtitlePreviewDelay := UpDownSubtitlePreviewDelay.Position;
  Config.AutoPlaySmartButtonIsUsed := ChkMoveAfterSmartButtonIsUsed.Checked;
  Config.DesynchToolsAutoReset := ChkDesynchToolsAutoReset.Checked;
  Config.DesynchUseColorsForSubtitles := ChkDesynchUseColorsForSubtitles.Checked;
  Config.DesynchUseIconsForSubtitles := ChkDesynchUseIconsForSubtitles.Checked;
  Config.DesynchAssumeFirstSubtitleSynched := ChkDesynchAssumeFirstSubtitleSynched.Checked;
  Config.DesynchLog := ChkDesynchLog.Checked;
  Config.UseDefaultInternalCodec := ChkDefaultInternalCodec.Checked;
  {$IFDEF enhanced}
  Config.UseDefaultInternalCodec := False;
  {$ENDIF}
  Config.UseAlternativeInternalCodec := ChkAlternativeInternalCodec.Checked;
  if ChkCustomText.Checked then
    Config.CustomText := EditCustomText.Text
  else
    Config.CustomText := '';
  Config.SplitDivideLines := chkSplitDivideLines.Checked;

  Config.LavVHwNone := ChkLavVHwNone.Checked;
  Config.LavVQuickSync := ChkLavVQuickSync.Checked;
  Config.LavVCuda := ChkLavVCuda.Checked;
  Config.LavVDxva2 := ChkLavVDxva2.Checked;
  Config.EnableLavAudioMixing := ChkEnableLavAudioMixing.Checked;
  Config.LavPreferredLanguages := EditLavPreferredLanguages.Text;
  Config.ForceRegisteredCodecs := ChkForceRegisteredCodecs.Checked;
  Config.CheckUpdates := ChkUpdates.Checked;
  Config.DebugLog := chkDebugLog.Checked;
  Config.OnLineSearchDict1 := ChkOnLineSearchDict1.Checked;
  Config.WordReferenceLanguage := cbbWordReferenceLanguage.Text;
  Config.ClaudeAPIKey := editClaudeAPIKey.Text;
  Config.ChatGPTAPIKey := editChatGPTAPIKey.Text;
  Config.GeminiAPIKey := editGeminiAPIKey.Text;
  Config.AIClaudeCodePath := Trim(edAIClaudePath.Text);
  Config.AIClaudeCodeModel := ModelOfCombo(cbAIClaudeModel);
  if cbAIClaudeEffort.ItemIndex > 0 then
    Config.AIClaudeCodeEffort := cbAIClaudeEffort.Text
  else
    Config.AIClaudeCodeEffort := '';
  Config.AICodexPath := Trim(edAICodexPath.Text);
  Config.AICodexModel := Trim(cbAICodexModel.Text);
  if cbAICodexEffort.ItemIndex > 0 then
    Config.AICodexEffort := cbAICodexEffort.Text
  else
    Config.AICodexEffort := '';
  if cbAIProvider.ItemIndex >= 0 then
    Config.AIProvider := AIFromListPos(cbAIProvider.ItemIndex);
  Config.AIWebsiteTab := chkAIWebsiteTab.Checked;
  Config.AIEnabled := chkAIEnabled.Checked;
  Config.AIUseClaudeCode := chkAIUseClaudeCode.Checked;
  Config.AIUseCodex := chkAIUseCodex.Checked;
  Config.AIUseAPIKeys := chkAIUseAPIKeys.Checked;
  Config.AIUseServer := chkAIUseServer.Checked;
  Config.AIClaudeAPIModel := Trim(cbAIClaudeAPIModel.Text);
  Config.AIChatGPTAPIModel := Trim(cbAIChatGPTAPIModel.Text);
  Config.AIGeminiAPIModel := Trim(cbAIGeminiAPIModel.Text);
  Config.AIServerURL := Trim(edAIServerURL.Text);
  Config.AIServerModel := Trim(edAIServerModel.Text);
  Config.AIServerKey := Trim(edAIServerKey.Text);
  if cbbTranslationAlternativesCount.ItemIndex >= 0 then
    Config.TranslationAlternativesCount := StrToIntDef(cbbTranslationAlternativesCount.Text, 3);
  //if not(lowercase(MainForm.ConfigObject.ModString) = 'for Italiansubs') then
  //  Config.OnLineSearchDict1 := false;
  Config.OnLineSearchDict3 := ChkOnLineSearchDict3.Checked;
  Config.OnLineSearchDict5 := ChkOnLineSearchDict5.Checked;
  Config.OnLineSearchDict6 := ChkOnLineSearchDict6.Checked;
  Config.GlosbeLanguage := cbbGlosbeLanguage.Text;
  Config.OnLineSearchDictMerriamWebster := chkOnLineSearchDictMerriamWebster.Checked;
  Config.LinkDictionaries := lbledtLinkDictionaries.Text;
  Config.FlippedPicture := ChkFlippedPicture.Checked;
  Config.FlippedSubtitles := ChkFlippedSubtitles.Checked;
  Config.UTF8AsDefault := ChkUTF8AsDefault.Checked;
  Config.AccentsAssistant := chkAccentsAssistant.Checked;


  // Web server
  Config.ServerPort := UpDownServerPort.Position;
  Config.EnableCompression := chkEnableCompression.Checked;

  // Error plugin
  for i:=0 to ListErrorChecking.Items.Count-1 do
  begin
    JSPluginInfoSrc := TJSPluginInfo(ListErrorChecking.Items.Objects[i]);
    if not Assigned(JSPluginInfoSrc) then
      Continue; // Fork: a heading
    // Fork: matched by name (the list is sorted and skips hidden checks,
    // so its order is not the config's)
    JSPluginInfoDst := Config.GetJSPluginInfoByName(JSPluginInfoSrc.Name);
    if Assigned(JSPluginInfoDst) then
      JSPluginInfoDst.Assign(JSPluginInfoSrc);
  end;

  // Hotkeys
  for i:=0 to ListHotkeys.Items.Count-1 do
  begin
    HLID := ListHotkeys.Items.Item[i].Data;
    THotkeyListItemData(Config.ListHotkeys[i]).Assign(HLID);
  end;

  // Mouse
  Config.MouseWheelTimeScrollModifier := TMouseWheelModifier(ComboWheelTimeScrollModifier.ItemIndex);
  Config.MouseWheelVZoomModifier := TMouseWheelModifier(ComboWheelVZoomModifier.ItemIndex);
  Config.MouseWheelHZoomModifier := TMouseWheelModifier(ComboWheelHZoomModifier.ItemIndex);
  Config.MouseEnableSSATimingMode := chkEnableSSATimingMode.Checked;

  // Backup
  Config.EnableBackup := chkCreateBackup.Checked;
  Config.AutoBackupEvery := UpDownBackupTime.Position;
  Config.AutoSaveWhenPlaying := chkAutoSaveWhenPlaying.Checked;

  // Fonts
  Config.SubListFont := EditSubListFont.Text;
  Config.SubTextFont := EditSubTextFont.Text;
  Config.SubVideoFont := EditSubVideoFont.Text;
  Config.TransparencySubVideoFont := TrackBarTransparencySubVideo.Position;
  Config.OutlineSubVideoFont := UpDownSubVideoOutline.Position;
  Config.OutlineSubVideoColorFont := ShapeSubVideoOutline.Brush.Color;
  Config.TransparencyOutlineSubVideoFont := TrackBarTransparencyOutline.Position;
  Config.ShadowSubVideoFont := UpDownSubVideoShadow.Position;
  Config.ShadowSubVideoColorFont := ShapeSubVideoShadow.Brush.Color;
  Config.TransparencyShadowSubVideoFont := TrackBarTransparencyShadow.Position;

  // WAV Display
  Config.ShowSceneChange := chkSceneChange.Checked;
  Config.SceneChangeStartOffset := UpDownSCStart.Position;
  Config.SceneChangeStopOffset := UpDownSCStop.Position;
  Config.SceneChangeFilterOffset := UpDownSCFilter.Position;
  if rbSCScenecut.Checked then
    Config.SceneDetectMethod := 1
  else
    Config.SceneDetectMethod := 0;
  Config.SceneFfmpegThreshold := ParseFloatRange(edSCThreshold.Text,
    Config.SceneFfmpegThreshold, 0.01, 1);
  Config.SceneFindMinScore := ParseFloatRange(edSCFindMinScore.Text,
    Config.SceneFindMinScore, 0, 1);
  Config.ShowTextInWAVDisplay := chkShowTextInWAVDisplay.Checked;
  Config.ShowSpecialTagSubs := chkShowSpecialTagSubs.Checked;
  Config.SwapSubVO := chkSwapSubVO.Checked;
  Config.DisableVOShowTextInWAVDisplay := chkDisableVOShowTextInWAVDisplay.Checked;
  Config.EnableShowVideoForNewProject := chkEnableShowVideoForNewProject.Checked;
  Config.EnableDetachedVideoForNewProject := chkEnableDetachedVideoForNewProject.Checked;
  Config.VideoAlwaysOnTop := chkVideoAlwaysOnTop.Checked;
  Config.ImproveReadabilityTag := chkImpoveReadabilityTag.Checked;
  Config.ImproveVisibilitySC := chkImproveVisibilitySC.Checked;

  //Default Path
  if ChkDefaultPath.Checked and
    (LblDefaultPath.Hint <> DEF_PATH) then
  begin
    Config.DefaultPath := LblDefaultPath.Hint;
    Config.ForceDefaultPath := ChkForceDefaultPath.Checked;
  end
  else Config.DefaultPath := DEF_PATH;

end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.TempSaveWavColors(Config : TConfigObject);
begin
  Config.WavColors.WAV_COLOR                := ShapeWC.Brush.Color;
  Config.WavColors.WAV_BACK_COLOR           := ShapeWBC.Brush.Color;
  Config.WavColors.CURSOR_COLOR             := ShapeCC.Brush.Color;
  Config.WavColors.RANGE_COLOR_1            := ShapeRC1.Brush.Color;
  Config.WavColors.RANGE_COLOR_2            := ShapeRC2.Brush.Color;
  Config.WavColors.RANGE_COLOR_NOT_EDITABLE := ShapeRCNE.Brush.Color;
  Config.WavColors.SC_COLOR                 := ShapeSC.Brush.Color;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.bttOkClick(Sender: TObject);
begin
  ListPluginParam.EndEditNode;
  ModalResult := mrOk;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.bttCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListErrorCheckingClick(Sender: TObject);
var i : Integer;
    JSPluginInfo : TJSPluginInfo;
    paramData : PParamData;
    pNode : PVirtualNode;
begin
  if (ListErrorChecking.ItemIndex <> -1) and
    not Assigned(ListErrorChecking.Items.Objects[ListErrorChecking.ItemIndex]) then
  begin
    // Fork: a heading
    ListPluginParam.Clear;
    lbErrorDescription.Caption := '';
    Exit;
  end;
  if ListErrorChecking.ItemIndex <> -1 then
  begin
    JSPluginInfo := TJSPluginInfo(ListErrorChecking.Items.Objects[ListErrorChecking.ItemIndex]);
    ShapeErrorColor.Brush.Color := JSPluginInfo.Color;
    lbErrorDescription.Caption := JSPluginInfo.Description;
    // Fork: Typography and Line on Italian and Greek projects with the
    // checks of the language.
    if SameText(JSPluginInfo.Name, 'Typography') and PrefsTypoBlocked then
      lbErrorDescription.Caption := LangTypographyNote(MainForm.TargetLanguageCode) +
        lbErrorDescription.Caption
    else if SameText(JSPluginInfo.Name, 'Line') and (PrefsLineRiga > 0) then
      lbErrorDescription.Caption := LangLineNote(MainForm.TargetLanguageCode, PrefsLineRiga) +
        lbErrorDescription.Caption
    // FIX: explain why an Italian-only (ITASA) plugin is greyed out
    else if not MainForm.IsPluginAllowedForProject(JSPluginInfo.Filename) then
      lbErrorDescription.Caption := LanguageOnlyPluginNote(JSPluginInfo.Filename) +
        lbErrorDescription.Caption;
    ListPluginParam.Clear;
    for i:=0 to JSPluginInfo.ParamList.Count-1 do
    begin
      pNode := ListPluginParam.AddChild(nil);
      // FIX: allocate the real record separately (properly managed by
      // Delphi's New/Dispose, which correctly handles the WideString
      // field) and store just its pointer in the node's raw data slot.
      New(paramData);
      PPParamData(ListPluginParam.GetNodeData(pNode))^ := paramData;
      paramData.Param := JSPluginInfo.ParamList[i];
      paramData.ValueAsString := GetParamValueAsWideString(paramData.Param);
    end;
    ListPluginParam.FocusedColumn := 1;
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListErrorCheckingClickCheck(Sender: TObject);
var JSPluginInfo : TJSPluginInfo;
begin
  if (ListErrorChecking.ItemIndex <> -1) and
    Assigned(ListErrorChecking.Items.Objects[ListErrorChecking.ItemIndex]) then
  begin
    JSPluginInfo := TJSPluginInfo(ListErrorChecking.Items.Objects[ListErrorChecking.ItemIndex]);
    JSPluginInfo.Enabled := ListErrorChecking.Checked[ListErrorChecking.ItemIndex];
    // Fork: a check of the language ticked or unticked changes Typography
    // and Line.
    UpdateLanguageLocks;
  end;
end;

// Fork: the Prefs' copy of a check.
function TPreferencesForm.ListInfo(const Name : string) : TJSPluginInfo;
var i : Integer;
begin
  Result := nil;
  for i := 0 to ListErrorChecking.Items.Count - 1 do
    if Assigned(ListErrorChecking.Items.Objects[i]) and
      SameText(TJSPluginInfo(ListErrorChecking.Items.Objects[i]).Name, Name) then
      Exit(TJSPluginInfo(ListErrorChecking.Items.Objects[i]));
end;

// Fork: Italian project and ITASA - Common errors ticked here, or Greek
// project and the Greek check: Typography does not run (see TMainForm.
// LangBlocksTypography). Its tick is kept, for the other languages.
function TPreferencesForm.PrefsTypoBlocked : Boolean;
var Info : TJSPluginInfo;
begin
  Result := False;
  if LangTypographyBlocker(MainForm.TargetLanguageCode) = '' then
    Exit;
  Info := ListInfo(LangTypographyBlocker(MainForm.TargetLanguageCode));
  Result := Assigned(Info) and Info.Enabled;
end;

// Fork: Italian project and ITASA - Row splitter ticked here, or Greek
// project and the Greek check with its line length: that maximum per line,
// which Line follows. Else 0.
function TPreferencesForm.PrefsLineRiga : Integer;
var Info : TJSPluginInfo;
    i : Integer;
    Leader, MaxParam, SwitchParam : string;
    P : PJSPluginParam;
begin
  Result := 0;
  Leader := LangLineLeader(MainForm.TargetLanguageCode, MaxParam, SwitchParam);
  if Leader = '' then
    Exit;
  Info := ListInfo(Leader);
  if not (Assigned(Info) and Info.Enabled) then
    Exit;
  for i := 0 to Info.ParamList.Count - 1 do
  begin
    P := PJSPluginParam(Info.ParamList[i]);
    if (SwitchParam <> '') and SameText(P.Name, SwitchParam) and
      (StrToIntDef(GetParamValueAsWideString(P), 1) = 0) then
      Exit(0);
    if SameText(P.Name, MaxParam) then
      Result := StrToIntDef(GetParamValueAsWideString(P), 0);
  end;
  if Result < 0 then
    Result := 0;
end;

// Fork: a setting of Line shown with the value of the check of the
// language, greyed.
function TPreferencesForm.ParamLockedValue(ParamData : PParamData; out Value : WideString) : Boolean;
var Info : TJSPluginInfo;
    R : Integer;
begin
  Result := False;
  if (ListErrorChecking.ItemIndex < 0) or not Assigned(ParamData) then
    Exit;
  Info := TJSPluginInfo(ListErrorChecking.Items.Objects[ListErrorChecking.ItemIndex]);
  if not (Assigned(Info) and SameText(Info.Name, 'Line')) then
    Exit;
  R := PrefsLineRiga;
  Result := (R > 0) and LangLineValue(MainForm.TargetLanguageCode, ParamData.Param.Name, R, Value);
end;

// Fork: on an Italian or Greek project, the checks of the language,
// Typography and Line first, under a heading, then the other checks under
// another one.
procedure TPreferencesForm.GroupLanguageChecks;
var g, i, Dest : Integer;
    Group : TArray<string>;
begin
  Group := LangGroup(MainForm.TargetLanguageCode);
  if Length(Group) = 0 then
    Exit;
  Dest := 0;
  for g := 0 to High(Group) do
    for i := Dest to ListErrorChecking.Items.Count - 1 do
      if SameText(TJSPluginInfo(ListErrorChecking.Items.Objects[i]).Name, Group[g]) then
      begin
        ListErrorChecking.Items.Move(i, Dest);
        Inc(Dest);
        Break;
      end;
  ListErrorChecking.Items.InsertObject(0, LangGroupHeading(MainForm.TargetLanguageCode), nil);
  ListErrorChecking.Items.InsertObject(Dest + 1, 'Other checks', nil);
  ListErrorChecking.Header[0] := True;
  ListErrorChecking.Header[Dest + 1] := True;
end;

// Fork: Typography greyed while the check of the language is ticked
// (Italian, Greek project), and the settings shown again if they changed.
procedure TPreferencesForm.UpdateLanguageLocks;
var i : Integer;
    Info : TJSPluginInfo;
begin
  for i := 0 to ListErrorChecking.Items.Count - 1 do
  begin
    Info := TJSPluginInfo(ListErrorChecking.Items.Objects[i]);
    if Assigned(Info) and SameText(Info.Name, 'Typography') then
      // (not IsPluginAllowedForProject: it reads the saved settings, not
      // the ticks of this window). Fork (0.9.5): and greyed on a project
      // that is neither French nor English.
      ListErrorChecking.ItemEnabled[i] := (not PrefsTypoBlocked) and
        FrEnLanguageOK(MainForm.TargetLanguageCode);
  end;
  if ListErrorChecking.ItemIndex >= 0 then
  begin
    Info := TJSPluginInfo(ListErrorChecking.Items.Objects[ListErrorChecking.ItemIndex]);
    if Assigned(Info) and (SameText(Info.Name, 'Typography') or SameText(Info.Name, 'Line')) then
      ListErrorCheckingClick(nil);
  end;
end;

procedure TPreferencesForm.ListPluginParamPaintText(Sender: TBaseVirtualTree;
  const TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
  TextType: TVSTTextType);
var V : WideString;
begin
  if ParamLockedValue(PPParamData(Sender.GetNodeData(Node))^, V) then
    TargetCanvas.Font.Color := clGrayText;
end;

//------------------------------------------------------------------------------

function TPreferencesForm.GetCurrentModeShortCut(HLID : THotkeyListItemData) : TShortCut;
begin
  Result := 0;
  if Assigned(HLID) then
  begin
    if (ComboHotkeyMode.ItemIndex = 0) then
      Result := HLID.NormalShortCut
    else if (ComboHotkeyMode.ItemIndex = 1) then
      Result := HLID.TimingShortCut;
  end;
end;

//------------------------------------------------------------------------------

function TPreferencesForm.GetCurrentModeShortCutFromList : TShortCut;
var
  HLID : THotkeyListItemData;
begin
  if Assigned(ListHotkeys.ItemFocused) then
  begin
    HLID := ListHotkeys.ItemFocused.Data;
    Result := GetCurrentModeShortCut(HLID);
  end
  else
    Result := 0;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.SetCurrentModeShortCut(HLID : THotkeyListItemData; ShortCut : TShortCut);
begin
  if Assigned(HLID) then
  begin
    if (ComboHotkeyMode.ItemIndex = 0) then
      HLID.NormalShortCut := ShortCut
    else if (ComboHotkeyMode.ItemIndex = 1) then
      HLID.TimingShortCut := ShortCut;
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.SetCurrentModeShortCutFromList(ShortCut : TShortCut);
var
  HLID : THotkeyListItemData;
begin
  if Assigned(ListHotkeys.ItemFocused) then
  begin
    HLID := ListHotkeys.ItemFocused.Data;
    SetCurrentModeShortCut(HLID, ShortCut);
    ListHotkeys.ItemFocused.SubItems.Strings[ComboHotkeyMode.ItemIndex] := ShortCutToText(ShortCut);
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListHotkeysSelectItem(Sender: TObject;
  Item: TListItem; Selected: Boolean);
begin
  HotKey1.HotKey := GetCurrentModeShortCutFromList;
end;

//------------------------------------------------------------------------------


procedure TPreferencesForm.rbRsTargetClick(Sender: TObject);
begin
  // Clicking a known value shows it in the custom box too.
  if rbRsVss2.Checked then
    edRsCustom.Text := '23'
  else if rbRsSpirit.Checked then
    edRsCustom.Text := '20';
end;

procedure TPreferencesForm.edRsCustomChange(Sender: TObject);
begin
  if edRsCustom.Focused then
    rbRsCustom.Checked := True;
end;

procedure TPreferencesForm.cbRsLevelSelect(Sender: TObject);
begin
  rbRsLevel.Checked := True;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ComboHotkeyModeSelect(Sender: TObject);
begin
  HotKey1.HotKey := GetCurrentModeShortCutFromList;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListHotkeysDeletion(Sender: TObject;
  Item: TListItem);
begin
  THotkeyListItemData(Item.Data).Free;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.bttOpenBackupDirClick(Sender: TObject);
begin
  CheckBackupDirectory;
  ShellExecute(Handle, 'explore', PWideChar(g_BackupDirectory), nil,
    nil, SW_SHOWNORMAL);
end;

// Fork: shows debug.log in the Explorer (selected), to send it with a bug
// report; the settings folder when there is no log yet.
procedure TPreferencesForm.bttOpenDebugLogClick(Sender: TObject);
var LogFile : string;
begin
  LogFile := DiagLogFileOf(g_UserDataPath);
  if FileExists(LogFile) then
    ShellExecute(Handle, 'open', 'explorer.exe',
      PWideChar('/select,"' + LogFile + '"'), nil, SW_SHOWNORMAL)
  else
    ShellExecute(Handle, 'explore', PWideChar(string(g_UserDataPath)), nil,
      nil, SW_SHOWNORMAL);
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListPluginParamFreeNode(Sender: TBaseVirtualTree;
  Node: PVirtualNode);
var
  ParamData: PParamData;
begin
  // FIX: dispose of the separately-allocated TParamData record (see
  // ListErrorCheckingClick) whenever the tree frees a node - including
  // during ListPluginParam.Clear - to properly release its WideString
  // field and avoid a memory leak.
  ParamData := PPParamData(Sender.GetNodeData(Node))^;
  if Assigned(ParamData) then
    Dispose(ParamData);
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListPluginParamGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: string);
var
  ParamData: PParamData;
  LockedValue : WideString;
begin
  if (TextType = ttNormal) then
  begin
    ParamData := PPParamData(Sender.GetNodeData(Node))^;
    case Column of
      0: CellText := ParamData.Param.Name;
      1: if not ParamLockedValue(ParamData, LockedValue) then
           CellText := ParamData.ValueAsString
         else
           CellText := LockedValue;
      2: CellText := ParamData.Param.UnitStr;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListPluginParamEditing(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; var Allowed: Boolean);
var
  ParamData: PParamData;
  LockedValue : WideString;
begin
  with Sender do
  begin
    ParamData := PPParamData(GetNodeData(Node))^;
    Allowed := (Column = 1) and (ParamData.Param.ParamType <> jsptUnknown) and
      not ParamLockedValue(ParamData, LockedValue);
  end;
end;

//------------------------------------------------------------------------------
// FIX: editing never worked (neither F2 nor double-click) because the
// Value column's Options never included coAllowFocus (see the .dfm) --
// without it, VirtualTreeView silently refuses to ever set FocusedColumn
// to that column, so Column always came through as -1 in every edit-related
// event, which made ListPluginParamEditing's "Column = 1" check always
// fail. coAllowFocus has now been added to all three columns; this handler
// additionally keeps FocusedColumn pinned to the Value column (1) whenever
// a row gets focus, so F2 targets the right column too.

procedure TPreferencesForm.ListPluginParamFocusChanged(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex);
begin
  Sender.FocusedColumn := 1;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.ListPluginParamCreateEditor(
  Sender: TBaseVirtualTree; Node: PVirtualNode; Column: TColumnIndex;
  out EditLink: IVTEditLink);
begin
  EditLink := TPropertyEditLink.Create;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.WMEndEditing(var Message: TMessage);
begin
  ListPluginParam.EndEditNode;
end;

// =============================================================================
// Adapted from the VTV Advanced demo

destructor TPropertyEditLink.Destroy;
begin
  FEditControl.Free;
  inherited;
end;

//------------------------------------------------------------------------------

procedure TPropertyEditLink.EditIntegerKeyPress(Sender: TObject; var Key: Char);
begin
  if not (Key in [#8, '0'..'9']) then // #8 is Backspace
    Key := #0; // Discard the key
end;

//------------------------------------------------------------------------------

procedure TPropertyEditLink.EditFloatKeyPress(Sender: TObject; var Key: Char);
begin
  if not (Key in [#8, '0'..'9', '.']) then // #8 is Backspace
    Key := #0; // Discard the key
end;

//------------------------------------------------------------------------------

procedure TPropertyEditLink.EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  CanAdvance: Boolean;
  RootControl : TWinControl;
begin
  case Key of
    VK_RETURN:
      begin
        RootControl := FTree;
        while (RootControl.Parent <> nil) do
          RootControl := RootControl.Parent;
        PostMessage(RootControl.Handle, WM_ENDEDITING, 0, 0);
      end;
    VK_ESCAPE,
    VK_UP,
    VK_DOWN:
      begin
        // Consider special cases before finishing edit mode.
        CanAdvance := Shift = [];
        if FEditControl is TComboBox then
          CanAdvance := CanAdvance and not TComboBox(FEditControl).DroppedDown;

        if CanAdvance then
        begin
          // Forward the keypress to the tree. It will asynchronously change the focused node.
          PostMessage(FTree.Handle, WM_KEYDOWN, Key, 0);
          Key := 0;
        end;
      end;
  end;
end;

//------------------------------------------------------------------------------

function TPropertyEditLink.BeginEdit: Boolean;
begin
  Result := True;
  if not Assigned(FEditControl) then
  begin
    Result := False;
    Exit;
  end;
  FEditControl.Show;
  FEditControl.SetFocus;
end;

//------------------------------------------------------------------------------

function TPropertyEditLink.CancelEdit: Boolean;
begin
  Result := True;
  FEditControl.Hide;
end;

//------------------------------------------------------------------------------

function TPropertyEditLink.EndEdit: Boolean;
var
  ParamData: PParamData;
  Buffer: array[0..1024] of Char;
  S: WideString;
begin
  Result := True;

  ParamData := PPParamData(FTree.GetNodeData(FNode))^;
  if FEditControl is TComboBox then
    S := TComboBox(FEditControl).Text
  else
  begin
    GetWindowText(FEditControl.Handle, Buffer, 1024);
    S := Buffer;
  end;

  if S <> ParamData.ValueAsString then
  begin
    SetParamValueAsWideString(ParamData.Param, S);
    ParamData.ValueAsString := S;
    ParamData.Changed := True;
    FTree.InvalidateNode(FNode);
  end;
  FEditControl.Hide;
  FTree.SetFocus;
end;

//------------------------------------------------------------------------------

function TPropertyEditLink.GetBounds: TRect;
begin
  Result := FEditControl.BoundsRect;
end;

//------------------------------------------------------------------------------

function TPropertyEditLink.PrepareEdit(Tree: TBaseVirtualTree; Node: PVirtualNode; Column: TColumnIndex): Boolean;
var
  ParamData: PParamData;
begin
  Result := True;
  FTree := Tree as TVirtualStringTree;
  FNode := Node;
  FColumn := Column;

  ParamData := PPParamData(FTree.GetNodeData(Node))^;

  // determine what edit type actually is needed
  FEditControl.Free;
  FEditControl := nil;
  case ParamData.Param.ParamType of
    jsptWideString:
      begin
        FEditControl := TTntEdit.Create(nil);
        with FEditControl as TTntEdit do
        begin
          Visible := False;
          Parent := Tree;
          Text := ParamData.ValueAsString;
          OnKeyDown := EditKeyDown;
        end;
      end;
    jsptBoolean:
      begin
        FEditControl := TComboBox.Create(nil);
        with FEditControl as TComboBox do
        begin
          Visible := False;
          Parent := Tree;
          Text := ParamData.ValueAsString;
          Items.Add(BoolToStr(True));
          Items.Add(BoolToStr(False));
          OnKeyDown := EditKeyDown;
        end;
      end;
    jsptInteger, jsptDouble:
      begin
        FEditControl := TEdit.Create(nil);
        with FEditControl as TEdit do
        begin
          Visible := False;
          Parent := Tree;
          Text := ParamData.ValueAsString;
          OnKeyDown := EditKeyDown;
          if ParamData.Param.ParamType = jsptInteger then
            OnKeyPress := EditIntegerKeyPress;
          if ParamData.Param.ParamType = jsptDouble then
            OnKeyPress := EditFloatKeyPress;
        end;
      end;
  else
    Result := False;
  end;
end;

//------------------------------------------------------------------------------

procedure TPropertyEditLink.ProcessMessage(var Message: TMessage);
begin
  FEditControl.WindowProc(Message);
end;

//------------------------------------------------------------------------------

procedure TPropertyEditLink.SetBounds(R: TRect);
var
  Dummy: Integer;
begin
  // Since we don't want to activate grid extensions in the tree (this would influence how the selection is drawn)
  // we have to set the edit's width explicitly to the width of the column.
  FTree.Header.Columns.GetColumnBounds(FColumn, Dummy, R.Right);
  FEditControl.BoundsRect := R;
end;

//------------------------------------------------------------------------------

// FIX: with a VCL style other than 'Windows', the system dialog hooks
// (shDialogs) paint the Windows Font dialog, and the scroll-bar arrows
// of its font/style/size lists stop responding to clicks (the mouse
// wheel still works). This is a known VCL styles issue. We switch the
// dialog hooks off only while the Font dialog is open, so the dialog
// is drawn by Windows itself and works normally, and we always put
// them back afterwards (try/finally). Nothing else is affected.
function TPreferencesForm.ExecuteFontDialog : Boolean;
var
  OldHooks : TStyleManager.TSystemHooks;
begin
  OldHooks := TStyleManager.SystemHooks;
  TStyleManager.SystemHooks := OldHooks - [TStyleManager.TSystemHook.shDialogs];
  try
    Result := FontDialog1.Execute;
  finally
    TStyleManager.SystemHooks := OldHooks;
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.bttSubListFontClick(Sender: TObject);
begin
  FontDialog1.Font.Assign(EditSubListFont.Font);
  if ExecuteFontDialog then
  begin
    EditSubListFont.Font.Assign(FontDialog1.Font);
    EditSubListFont.Text := Font2String(EditSubListFont.Font);
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.bttSubTextFontClick(Sender: TObject);
begin
  FontDialog1.Font.Assign(EditSubTextFont.Font);
  if ExecuteFontDialog then
  begin
    EditSubTextFont.Font.Assign(FontDialog1.Font);
    EditSubTextFont.Text := Font2String(EditSubTextFont.Font);
  end;
end;

//------------------------------------------------------------------------------

{$IFDEF enhanced}
procedure TPreferencesForm.bttOpenBackupTempDirClick(Sender: TObject);
var TmpFolder : WideString;
begin
  TmpFolder := GetTemporaryFolder + WideIncludeTrailingBackslash(RootAppData);
  if WideDirectoryExists(TmpFolder) then
  begin
    ShellExecute(Handle, 'explore', PWideChar(TmpFolder), nil,
      nil, SW_SHOWNORMAL);
  end;
end;
{$ELSE}
procedure TPreferencesForm.bttOpenBackupTempDirClick(Sender: TObject);
var TmpFolder : WideString;
begin
  TmpFolder := GetTemporaryFolder + 'VisualSubSync';
  if WideDirectoryExists(TmpFolder) then
  begin
    ShellExecute(Handle, 'explore', PWideChar(TmpFolder), nil,
      nil, SW_SHOWNORMAL);
  end;
end;
{$ENDIF}
//------------------------------------------------------------------------------

procedure TPreferencesForm.ListPluginParamGetHint(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex;
  var LineBreakStyle: TVTTooltipLineBreakStyle; var HintText: string);
var
  ParamData: PParamData;
begin
  ParamData := PPParamData(Sender.GetNodeData(Node))^;
  case Column of
    0: HintText := ParamData.Param.Description;
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.pmiSelectAllClick(Sender: TObject);
var i : Integer;
    JSPluginInfo : TJSPluginInfo;
begin
  for i := 0 to ListErrorChecking.Count-1 do
  begin
    JSPluginInfo := TJSPluginInfo(ListErrorChecking.Items.Objects[i]);
    if not Assigned(JSPluginInfo) then
      Continue; // Fork: a heading
    ListErrorChecking.Checked[i] := True;
    JSPluginInfo.Enabled := True;
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.pmiUnselectAllClick(Sender: TObject);
var i : Integer;
    JSPluginInfo : TJSPluginInfo;
begin
  for i := 0 to ListErrorChecking.Count-1 do
  begin
    JSPluginInfo := TJSPluginInfo(ListErrorChecking.Items.Objects[i]);
    if not Assigned(JSPluginInfo) then
      Continue; // Fork: a heading
    ListErrorChecking.Checked[i] := False;
    JSPluginInfo.Enabled := False;
  end;
end;

//------------------------------------------------------------------------------

function TPreferencesForm.CheckRegistryAccess : Boolean;
begin
  if not IsRegistryCurrentUserRootKeyWritable then
  begin
    MessageBoxW(Handle, PWideChar(WideString('Sorry, but Administrator access rights are needed to change file association. Nothing has been changed.')),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    UpdateAssociationCheckBoxes;
    Result := False;
  end
  else
    Result := True;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.chkAssociateExtVSSPRJClick(Sender: TObject);
begin
  if not CheckRegistryAccess then
    Exit;

  if chkAssociateExtVSSPRJ.Checked then
  begin
    ShellRegisterCurrentUserExtension('vssprj', ApplicationName, 'Document', Application.ExeName, VSSPRJ_ICON_INDEX);
  end
  else
  begin
    ShellUnRegisterCurrentUserExtension('vssprj', ApplicationName, 'Document', Application.ExeName);
  end;
end;

//------------------------------------------------------------------------------

// FEATURE: "Create new VSS project" in the right-click menu of video files.
// Like the file associations above, written to the registry at once (not
// on OK), for the current user only.
procedure TPreferencesForm.chkVideoContextMenuClick(Sender : TObject);
begin
  if not CheckRegistryAccess then
    Exit;

  if chkVideoContextMenu.Checked then
    ShellRegisterVideoContextMenu(Application.ExeName)
  else
    ShellUnRegisterVideoContextMenu;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.chkAssociateExtSRTClick(Sender: TObject);
begin
  if not CheckRegistryAccess then
    Exit;

  if chkAssociateExtSRT.Checked then
  begin
    ShellRegisterCurrentUserExtension('srt', ApplicationName, 'Document.srt', Application.ExeName, SRT_ICON_INDEX);
  end
  else
  begin
    ShellUnRegisterCurrentUserExtension('srt', ApplicationName, 'Document.srt', Application.ExeName);
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.chkAssociateExtSSAClick(Sender: TObject);
begin
  if not CheckRegistryAccess then
    Exit;

  if chkAssociateExtSSA.Checked then
  begin
    ShellRegisterCurrentUserExtension('ssa', ApplicationName, 'Document.ssa', Application.ExeName, SSA_ICON_INDEX);
  end
  else
  begin
    ShellUnRegisterCurrentUserExtension('ssa', ApplicationName, 'Document.ssa', Application.ExeName);
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.chkAssociateExtASSClick(Sender: TObject);
begin
  if not CheckRegistryAccess then
    Exit;
    
  if chkAssociateExtASS.Checked then
  begin
    ShellRegisterCurrentUserExtension('ass', ApplicationName, 'Document.ass', Application.ExeName, ASS_ICON_INDEX);
  end
  else
  begin
    ShellUnRegisterCurrentUserExtension('ass', ApplicationName, 'Document.ass', Application.ExeName);
  end;
end;

//------------------------------------------------------------------------------

procedure TPreferencesForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) and (not ListPluginParam.IsEditing) and (not HotKey1.Focused) then
  begin
    Close;
  end;
end;

//------------------------------------------------------------------------------
procedure TPreferencesForm.ChkQuickSmartSilentZonePanelsClick(
  Sender: TObject);
begin
 TntLabelMoveAfterSmartButtonIsUsed.Font.Color := clWindowText;
 EditMoveAfterSmartButtonIsUsed.Enabled := True;
 ChkMoveAfterSmartButtonIsUsed.Enabled := True;
 if not ChkQuickSmartSilentZonePanels.Checked then
  begin
   TntLabelMoveAfterSmartButtonIsUsed.Font.Color := clGray;
   EditMoveAfterSmartButtonIsUsed.Enabled := False;
   ChkMoveAfterSmartButtonIsUsed.Enabled := False;
  end;
end;

procedure TPreferencesForm.chkDictionaryOnLineEnabledClick(
  Sender: TObject);
begin
  ChkDictionaryOnLineExcludeTextPipe.Enabled := chkDictionaryOnLineEnabled.Checked;
  ChkOnLineSearchDict1.Enabled := chkDictionaryOnLineEnabled.Checked;
  cbbWordReferenceLanguage.Enabled := ChkOnLineSearchDict1.Enabled And ChkOnLineSearchDict1.Checked;
  ChkOnLineSearchDict3.Enabled := chkDictionaryOnLineEnabled.Checked;
  ChkOnLineSearchDict5.Enabled := chkDictionaryOnLineEnabled.Checked;
  ChkOnLineSearchDict6.Enabled := chkDictionaryOnLineEnabled.Checked;
  cbbGlosbeLanguage.Enabled := ChkOnLineSearchDict6.Enabled And ChkOnLineSearchDict6.Checked;
  chkOnLineSearchDictMerriamWebster.Enabled := chkDictionaryOnLineEnabled.Checked;
end;

procedure TPreferencesForm.ChkUseInternalFiltersClick(Sender: TObject);
begin
 //ChkPreferVmr7VideoRenderer.Enabled := True;
 ChkPreferVmr9VideoRenderer.Enabled := True;
 ChkDefaultInternalCodec.Enabled := True;
 ChkAlternativeInternalCodec.Enabled := True;
 ChkLavVHwNone.Enabled := true;
 GroupBoxLavVideoHwModes.Enabled := True;
 GroupBoxCreateProject.Enabled := True;
 ChkForceRegisteredCodecs.Enabled := LocalLavCodecInstalled;
 ChkDoNotUseInternalFiltersOnCreateProject.Enabled := True;
 ChkUseDefaultCodecOnCreateProject.Enabled := True;
 ChkUseAlternativeCodecOnCreateProject.Enabled := True;
 if ChkDoNotUseInternalFiltersOnCreateProject.Checked = true then
  begin
   ChkUseDefaultCodecOnCreateProject.Enabled := False;
   ChkUseAlternativeCodecOnCreateProject.Enabled := False;
  end;
 if LavVideoQuickSyncModeAvaiable = true then ChkLavVQuickSync.Enabled := true;
 if LavVideoCudaAvaiable = true then ChkLavVCuda.Enabled := true;
 if LavVideoDxva2Avaiable = true then ChkLavVDxva2.Enabled := true;
 ChkEnableLavAudioMixing.Enabled := True;
 EditLavPreferredLanguages.Enabled := True;
 if not ChkUseInternalFilters.Checked Or not ChkUseInternalFilters.Enabled then
  begin
   ChkPreferVmr7VideoRenderer.Enabled := False;
   ChkPreferVmr9VideoRenderer.Enabled := False;
   ChkDefaultInternalCodec.Enabled := False;
   ChkAlternativeInternalCodec.Enabled := False;
   GroupBoxLavVideoHwModes.Enabled := False;
   GroupBoxCreateProject.Enabled := False;
   ChkDoNotUseInternalFiltersOnCreateProject.Enabled := False;
   ChkUseDefaultCodecOnCreateProject.Enabled := False;
   ChkUseAlternativeCodecOnCreateProject.Enabled := False;
   ChkLavVHwNone.Enabled := false;
   ChkLavVQuickSync.Enabled := False;
   ChkLavVCuda.Enabled := False;
   ChkLavVDxva2.Enabled := False;
   ChkEnableLavAudioMixing.Enabled := False;
   EditLavPreferredLanguages.Enabled := False;
   ChkForceRegisteredCodecs.Enabled := False;
  end;
 {$IFDEF enhanced}
 ChkDefaultInternalCodec.Enabled := False;
 ChkUseDefaultCodecOnCreateProject.Enabled := False;
 ChkUseAlternativeCodecOnCreateProject.Enabled := False;
 {$ENDIF}
end;

procedure TPreferencesForm.FormDestroy(Sender: TObject);
begin
 ClearErrorList;
 FreeAndNil(HabitAppValues);
end;

// Fork: the value of a habit key (WriteHabitKeys) shown in this window.
function TPreferencesForm.FormValue(const Section, Key : String) : String;
var i, j : Integer;
    Info : TJSPluginInfo;
begin
  Result := '';
  if SameText(Section, 'Mouse') and SameText(Key, 'WheelTimeScrollModifier') then
    Result := IntToStr(ComboWheelTimeScrollModifier.ItemIndex)
  else if SameText(Section, 'Mouse') and SameText(Key, 'WheelHZoomModifier') then
    Result := IntToStr(ComboWheelHZoomModifier.ItemIndex)
  else if SameText(Section, 'WAVDisplay') and SameText(Key, 'ShowSceneChange') then
    Result := IntToStr(Ord(chkSceneChange.Checked))
  else
    for i := 0 to ListErrorChecking.Items.Count-1 do
    begin
      Info := TJSPluginInfo(ListErrorChecking.Items.Objects[i]);
      if Assigned(Info) and SameText(Info.Name, Section) then
        for j := 0 to Info.ParamList.Count-1 do
          if SameText(PJSPluginParam(Info.ParamList[j]).Name, Key) then
            Result := GetParamValueAsWideString(PJSPluginParam(Info.ParamList[j]));
    end;
end;

// The app's value (not the active preset's) of a habit key.
function TPreferencesForm.HabitAppValue(const Section, Key : String) : String;
begin
  if HabitAppValues.ValueExists(Section, Key) then
    Result := HabitAppValues.ReadString(Section, Key, '')
  else if Assigned(FConfig) and FConfig.PresetChangesSetting(Section, Key) then
    Result := FConfig.PresetBase.ReadString(Section, Key, '')
  else
    Result := FormValue(Section, Key);
end;

function SameHabitValue(const A, B : String) : Boolean;
var FA, FB : Double;
begin
  if TryStrToFloat(StringReplace(A, ',', '.', []), FA, TFormatSettings.Invariant) and
     TryStrToFloat(StringReplace(B, ',', '.', []), FB, TFormatSettings.Invariant) then
    Result := SameValue(FA, FB)
  else
    Result := SameText(Trim(A), Trim(B));
end;

// The way the app setting of a row is set now, -1 if none of them.
function TPreferencesForm.CurrentHabit(Row : Integer) : Integer;
var Ini : TMemIniFile;
    Secs, Keys : TStringList;
    Way, i, j : Integer;
    Same : Boolean;
begin
  Result := -1;
  if Row = 0 then
  begin
    if rbRsSpirit.Checked then
      Result := 0
    else if rbRsVss2.Checked then
      Result := 1;
    Exit;
  end;
  Ini := TMemIniFile.Create('');
  Secs := TStringList.Create;
  Keys := TStringList.Create;
  try
    for Way := 0 to HabitWays(Row)-1 do
    begin
      Ini.Clear;
      WriteHabitKeys(Ini, Row, Way);
      Same := True;
      Ini.ReadSections(Secs);
      for i := 0 to Secs.Count-1 do
      begin
        Ini.ReadSection(Secs[i], Keys);
        for j := 0 to Keys.Count-1 do
          Same := Same and SameHabitValue(Ini.ReadString(Secs[i], Keys[j], ''),
            HabitAppValue(Secs[i], Keys[j]));
      end;
      if Same then
      begin
        Result := Way;
        Break;
      end;
    end;
  finally
    Keys.Free;
    Secs.Free;
    Ini.Free;
  end;
end;

// A setting the active preset sets: only the app's value changes (kept in
// HabitAppValues), the preset's stays in use. Else the control here.
procedure TPreferencesForm.SetHabitValue(const Section, Key, Value : String);
var i, j : Integer;
    Info : TJSPluginInfo;
begin
  if Assigned(FConfig) and FConfig.PresetSetsSetting(Section, Key) then
  begin
    HabitAppValues.WriteString(Section, Key, Value);
    Exit;
  end;
  if SameText(Section, 'Mouse') and SameText(Key, 'WheelTimeScrollModifier') then
    ComboWheelTimeScrollModifier.ItemIndex := StrToIntDef(Value, 0)
  else if SameText(Section, 'Mouse') and SameText(Key, 'WheelHZoomModifier') then
    ComboWheelHZoomModifier.ItemIndex := StrToIntDef(Value, 0)
  else if SameText(Section, 'WAVDisplay') and SameText(Key, 'ShowSceneChange') then
    chkSceneChange.Checked := Value = '1'
  else
    for i := 0 to ListErrorChecking.Items.Count-1 do
    begin
      Info := TJSPluginInfo(ListErrorChecking.Items.Objects[i]);
      if Assigned(Info) and SameText(Info.Name, Section) then
        for j := 0 to Info.ParamList.Count-1 do
          if SameText(PJSPluginParam(Info.ParamList[j]).Name, Key) then
            SetParamValueAsWideString(PJSPluginParam(Info.ParamList[j]), Value);
    end;
end;

// Fork: sets the 4 settings of the first start window again, with the same
// window. Changes the controls here (Cancel still cancels everything).
procedure TPreferencesForm.bttHabitsClick(Sender : TObject);
var C : THabitChoices;
    Ini : TMemIniFile;
    Secs, Keys : TStringList;
    Row, Way, i, j : Integer;
    Note : String;
    PresetSets : Boolean;
begin
  ListPluginParam.EndEditNode;
  Ini := TMemIniFile.Create('');
  Secs := TStringList.Create;
  Keys := TStringList.Create;
  try
    PresetSets := Assigned(FConfig) and FConfig.PresetHasRsTarget;
    for Row := 1 to HABIT_ROWS-1 do
      for Way := 0 to HabitWays(Row)-1 do
      begin
        Ini.Clear;
        WriteHabitKeys(Ini, Row, Way);
        Ini.ReadSections(Secs);
        for i := 0 to Secs.Count-1 do
        begin
          Ini.ReadSection(Secs[i], Keys);
          for j := 0 to Keys.Count-1 do
            PresetSets := PresetSets or (Assigned(FConfig) and
              FConfig.PresetSetsSetting(Secs[i], Keys[j]));
        end;
      end;
    Note := '';
    if PresetSets then
      Note := ' The active preset (' + FConfig.PresetFile + ') sets some of them: ' +
        'it stays in use, your choice applies without it.';
    for Row := 0 to HABIT_ROWS-1 do
      C[Row] := CurrentHabit(Row);
    if not AskHabits(C, False, Note) then
      Exit;
    for Row := 0 to HABIT_ROWS-1 do
    begin
      if C[Row] < 0 then
        Continue;
      if Row = 0 then
      begin
        if C[0] = 0 then
          rbRsSpirit.Checked := True
        else
          rbRsVss2.Checked := True;
        rbRsTargetClick(nil);
        Continue;
      end;
      Ini.Clear;
      WriteHabitKeys(Ini, Row, C[Row]);
      Ini.ReadSections(Secs);
      for i := 0 to Secs.Count-1 do
      begin
        Ini.ReadSection(Secs[i], Keys);
        for j := 0 to Keys.Count-1 do
          SetHabitValue(Secs[i], Keys[j], Ini.ReadString(Secs[i], Keys[j], ''));
      end;
    end;
    // The check settings shown may have changed.
    if ListErrorChecking.ItemIndex <> -1 then
      ListErrorCheckingClick(nil);
  finally
    Keys.Free;
    Secs.Free;
    Ini.Free;
  end;
end;

procedure TPreferencesForm.FormCreate(Sender: TObject);
var RowStep : Integer;
begin
  PageControlPreferences.ActivePage := tsGeneral;
  // Fork: the "Spirit / VSS 2 / Enhanced..." button, bottom left.
  HabitAppValues := TMemIniFile.Create('');
  bttHabits := TButton.Create(Self);
  bttHabits.Parent := Panel1;
  bttHabits.SetBounds(0, 9, 190, 25);
  bttHabits.Caption := 'Spirit / VSS 2 / Enhanced...';
  bttHabits.Hint := 'Set the settings that Spirit, VSS 2 and VSS Enhanced each set ' +
    'differently (asked at first start)';
  bttHabits.ShowHint := True;
  bttHabits.OnClick := bttHabitsClick;
  // The web server menu is hidden in the main window, so its settings
  // (port, compression) are hidden too, together with the spacer below
  // them; the other General groups (alTop) move up on their own. The
  // values are still read from and saved to the ini, unchanged.
  GroupBoxWebServer.Visible := False;
  Bevel2.Visible := False;
  // FIX: NodeDataSize is now SizeOf(PParamData) (a plain pointer), not
  // SizeOf(TParamData) - see PPParamData declaration for why.
  ListPluginParam.NodeDataSize := SizeOf(PParamData);
  ListPluginParam.TreeOptions.MiscOptions := ListPluginParam.TreeOptions.MiscOptions
    + [toEditOnDblClick] - [toToggleOnDblClick];
  EditLavPreferredLanguages.Hint := 'Enter your preferred languages as their 3-letter language codes, comma separated. ' + #13+ #10+ '(example: eng,ger,fre) http://en.wikipedia.org/wiki/List_of_ISO_639-2_codes';

  // FEATURE: Merriam-Webster - one row below "Include Urban Dictionary"
  // (created in code, so the .dfm stays unchanged). Placed from the other
  // checkboxes' own (already DPI-scaled) positions and row spacing, not from
  // fixed numbers. The group box grows by one row and the "Link to
  // additional dictionaries" field moves down by the same amount, since it
  // used to sit right where this new row goes.
  RowStep := chkOnLineSearchDict3.Top - chkOnLineSearchDict6.Top;
  chkOnLineSearchDictMerriamWebster := TCheckBox.Create(Self);
  chkOnLineSearchDictMerriamWebster.Parent := TntGroupBoxOnlineDictSearch;
  chkOnLineSearchDictMerriamWebster.SetBounds(chkOnLineSearchDict3.Left,
    chkOnLineSearchDict3.Top + RowStep, chkOnLineSearchDict3.Width,
    chkOnLineSearchDict3.Height);
  chkOnLineSearchDictMerriamWebster.Caption := 'Include Merriam-Webster';
  TntGroupBoxOnlineDictSearch.Height := TntGroupBoxOnlineDictSearch.Height + RowStep;
  // FIX (0.9.5): the field and its label were placed from fixed numbers made
  // before the Target language box was added above, so they sat over the
  // last checkboxes (Merriam-Webster). Now right under the online search box
  // (both boxes are aligned on top, one after the other).
  lbledtLinkDictionaries.Top := GroupBoxTargetLanguage.Height +
    TntGroupBoxOnlineDictSearch.Height + lbledtLinkDictionaries.EditLabel.Height +
    RowStep div 2;
  // FIX (0.9.5): and hidden, it did nothing: Edit > Spell check > Get more
  // dictionaries, the only thing that could use it, is greyed in this build
  // (as in Enhanced), and it opened a fixed address, never this one (VSS 2).
  lbledtLinkDictionaries.Visible := False;
  chkOnLineSearchDictMerriamWebster.Hint :=
    'English dictionary (meanings, idioms, examples). The thesaurus is one click away inside the page.';
  chkOnLineSearchDictMerriamWebster.ShowHint := True;

  // FEATURE: "Create new VSS project" in the right-click menu of video
  // files - on the right of "Associate project file (*.vssprj)", in the
  // General tab. Its state is read from the registry (see
  // UpdateAssociationCheckBoxes), like the file associations.
  chkVideoContextMenu := TCheckBox.Create(Self);
  chkVideoContextMenu.Parent := chkAssociateExtVSSPRJ.Parent;
  chkVideoContextMenu.SetBounds(
    chkAssociateExtVSSPRJ.Left + chkAssociateExtVSSPRJ.Width + MulDiv(19, chkAssociateExtVSSPRJ.Width, 265),
    chkAssociateExtVSSPRJ.Top,
    MulDiv(380, chkAssociateExtVSSPRJ.Width, 265),
    chkAssociateExtVSSPRJ.Height);
  chkVideoContextMenu.Caption := 'Add "Create new VSS project" to the right-click menu of video files';
  chkVideoContextMenu.Hint :=
    'Right-click a video file (on Windows 11: "Show more options")'#13#10 +
    'to open VisualSubSync in New Project with that video already filled in.'#13#10 +
    'Video files still open with your usual player on double click.';
  chkVideoContextMenu.ShowHint := True;
  chkVideoContextMenu.TabOrder := chkAssociateExtVSSPRJ.TabOrder + 1;
  chkVideoContextMenu.OnClick := chkVideoContextMenuClick;

  CreateAIControls;
end;

// Fork: the "AI" tab (created in code, the .dfm stays unchanged): the AI
// used by the AI panel, and for Claude and ChatGPT with the user's own
// subscription the program, the sign-in, the model and the effort. Sizes
// come from the existing (DPI-scaled) controls. FEATURE (0.9.5): VSS 2's API
// keys and "AI alternatives to suggest", in the Dictionary tab before, are
// moved here (the same controls, so the same settings).
procedure TPreferencesForm.CreateAIControls;
var RowH, LabelW, X, Y, EditW, GroupW, BtnW, KeyW, MX : Integer;
    Group : TGroupBox;
    L : TLabel;

  // FEATURE (0.9.5): an API key edit of the Dictionary tab moved into the
  // group (its own label hidden: AddLabel gives the new one).
  procedure MoveKey(ALabel : TControl; AEdit : TWinControl; ATop : Integer);
  begin
    ALabel.Visible := False;
    AEdit.Parent := Group;
    AEdit.Anchors := [akLeft, akTop];
    AEdit.SetBounds(X + LabelW, ATop, KeyW, AEdit.Height);
  end;

  function AddGroup(const ACaption : string; ATop, ARows : Integer) : TGroupBox;
  begin
    Result := TGroupBox.Create(Self);
    Result.Parent := sbAI;
    Result.Caption := ACaption;
    Result.SetBounds(X, ATop, GroupW, RowH * ARows + RowH div 2);
    // Fixed width (GroupW leaves room for the scroll bar): anchored to the
    // right, the groups above shrank when the scroll bar appeared.
    Result.Anchors := [akLeft, akTop];
  end;

  function AddLabel(const ACaption : string; ALeft, ATop : Integer) : TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Group;
    Result.Caption := ACaption;
    Result.Left := ALeft;
    Result.Top := ATop + 3;
  end;

  function AddEdit(ALeft, ATop, AWidth : Integer; const AHint : string) : TEdit;
  begin
    Result := TEdit.Create(Self);
    Result.Parent := Group;
    Result.SetBounds(ALeft, ATop, AWidth, editClaudeAPIKey.Height);
    Result.Hint := AHint;
    Result.ShowHint := True;
  end;

  function AddCombo(ALeft, ATop, AWidth : Integer; AStyle : TComboBoxStyle;
    const AItems : array of string; const AHint : string) : TComboBox;
  var s : string;
  begin
    Result := TComboBox.Create(Self);
    Result.Parent := Group;
    Result.Style := AStyle;
    Result.SetBounds(ALeft, ATop, AWidth, editClaudeAPIKey.Height);
    for s in AItems do
      Result.Items.Add(s);
    Result.Hint := AHint;
    Result.ShowHint := True;
  end;

  function AddButton(const ACaption : string; ALeft, ATop : Integer; AOnClick : TNotifyEvent) : TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := Group;
    Result.Caption := ACaption;
    Result.SetBounds(ALeft, ATop - 1, BtnW, editClaudeAPIKey.Height + 2);
    Result.OnClick := AOnClick;
  end;

  function AddCheck(const ACaption : string; ALeft, ATop, AWidth : Integer; const AHint : string) : TCheckBox;
  begin
    Result := TCheckBox.Create(Self);
    Result.Parent := Group;
    Result.Caption := ACaption;
    Result.SetBounds(ALeft, ATop, AWidth, editClaudeAPIKey.Height);
    Result.Hint := AHint;
    Result.ShowHint := True;
    Result.OnClick := chkAIUseClick;
  end;

begin
  RowH := editClaudeAPIKey.Height + MulDiv(8, editClaudeAPIKey.Height, 21);
  LabelW := MulDiv(110, editClaudeAPIKey.Width, 320);
  X := MulDiv(8, editClaudeAPIKey.Width, 320);
  EditW := editClaudeAPIKey.Width;
  BtnW := MulDiv(80, editClaudeAPIKey.Width, 320);
  GroupW := TntGroupBoxOnlineDictSearch.Width;

  tsAI := TTntTabSheet.Create(Self);
  tsAI.PageControl := PageControlPreferences;
  tsAI.Caption := 'AI';
  tsAI.OnShow := tsAIShow;
  // More than fits in the window: the tab scrolls.
  sbAI := TScrollBox.Create(Self);
  sbAI.Parent := tsAI;
  sbAI.Align := alClient;
  sbAI.BorderStyle := bsNone;
  sbAI.VertScrollBar.Tracking := True;
  sbAI.HorzScrollBar.Visible := False;
  GroupW := GroupW - GetSystemMetrics(SM_CXVSCROLL) - 2 * X;

  // FEATURE (0.9.2): AI off by default, each AI enabled on its own.
  Y := X;
  Group := AddGroup('Use of AI (off by default)', Y, 6);
  chkAIEnabled := AddCheck('Enable AI', X, RowH - RowH div 4, GroupW - 2 * X,
    'Off: VSS never starts Claude Code or Codex (not even to see whether you are signed in), ' +
    'reads none of their files, and sends nothing to any AI. The AI menu and the AI panel are off.');
  chkAIUseClaudeCode := AddCheck('Claude, with your subscription (Claude Code)', X + 2 * X, RowH * 2 - RowH div 4,
    GroupW div 2 - 2 * X, 'Ticked: VSS checks at once that Claude Code is signed in, then may use it.' +
    #13#10'Not ticked: VSS never starts Claude Code.');
  chkAIUseCodex := AddCheck('ChatGPT, with your subscription (Codex)', GroupW div 2, RowH * 2 - RowH div 4,
    GroupW div 2 - X, 'Ticked: VSS checks at once that Codex is signed in, then may use it.' +
    #13#10'Not ticked: VSS never starts Codex.');
  chkAIUseAPIKeys := AddCheck('Claude, ChatGPT, Gemini with an API key', X + 2 * X, RowH * 3 - RowH div 4,
    GroupW div 2 - 2 * X, 'Not ticked: VSS never sends anything with an API key.');
  chkAIUseServer := AddCheck('Server (local or online)', GroupW div 2, RowH * 3 - RowH div 4,
    GroupW div 2 - X, 'Not ticked: VSS never sends anything to a server.');
  L := AddLabel('VSS uses only the AIs ticked here. Turning one off does not sign you out of that ' +
    'program (Claude Code, Codex): your other uses of it stay as they are; VSS just never starts it. ' +
    'A request already sent still finishes.', X, RowH * 4 - RowH div 4);
  L.WordWrap := True;
  L.AutoSize := False;
  L.SetBounds(X, RowH * 4 - RowH div 4 + 3, GroupW - 2 * X, RowH * 2);

  // The AI used
  Inc(Y, Group.Height + X);
  Group := AddGroup('AI used by the AI panel (AI menu)', Y, 5);
  AddLabel('AI:', X, RowH - RowH div 4);
  cbAIProvider := AddCombo(X + LabelW, RowH - RowH div 4, EditW, csDropDownList,
    [AIListCaption(0), AIListCaption(1), AIListCaption(2), AIListCaption(3), AIListCaption(4),
     AIListCaption(5)],
    'Also in the list at the top of the AI panel.');
  L := AddLabel('With "your subscription", the AI uses your own Claude or ChatGPT account, through its ' +
    'official program (Claude Code, Codex), at no extra cost; VSS sees no password and stores no key. ' +
    'An API key is paid separately, per use, to Anthropic, OpenAI or Google: it is not included in ' +
    'the Claude or ChatGPT subscriptions (Gemini''s API has a limited free tier). The API keys are ' +
    'below; with a key the AI does all the same as with a subscription, ' +
    'except searching the web for Get context.', X, RowH * 2 - RowH div 4);
  L.WordWrap := True;
  L.AutoSize := False;
  L.SetBounds(X, RowH * 2 - RowH div 4 + 3, GroupW - 2 * X, RowH * 2);
  // Moved from the Dictionary tab (0.9.5)
  LabelTranslationAlternativesCount.Parent := Group;
  LabelTranslationAlternativesCount.Caption := 'Proposals for one subtitle:';
  LabelTranslationAlternativesCount.SetBounds(X, RowH * 4 - RowH div 4 + 3,
    LabelTranslationAlternativesCount.Width, LabelTranslationAlternativesCount.Height);
  LabelTranslationAlternativesCount.Anchors := [akLeft, akTop];
  LabelTranslationAlternativesCount.AutoSize := True;
  cbbTranslationAlternativesCount.Parent := Group;
  cbbTranslationAlternativesCount.Anchors := [akLeft, akTop];
  cbbTranslationAlternativesCount.SetBounds(X + LabelW + LabelW div 2, RowH * 4 - RowH div 4,
    cbbTranslationAlternativesCount.Width, cbbTranslationAlternativesCount.Height);
  cbbTranslationAlternativesCount.Hint := 'How many proposals the AI gives when you ask about one ' +
    'subtitle (Translate the VO, Shorten...).';
  cbbTranslationAlternativesCount.ShowHint := True;

  // Claude
  Inc(Y, Group.Height + X);
  Group := AddGroup('Claude, with your Claude subscription (Claude Code)', Y, 4);
  AddLabel('Program:', X, RowH - RowH div 4);
  edAIClaudePath := AddEdit(X + LabelW, RowH - RowH div 4, EditW,
    'claude.exe. Empty: found by itself (%USERPROFILE%\.local\bin, npm, PATH).'#13#10 +
    'Not installed? claude.com/claude-code');
  AddLabel('(empty: found by itself)', X + LabelW + EditW + X, RowH - RowH div 4);
  AddLabel('Account:', X, RowH * 2 - RowH div 4);
  lblAIClaudeStatus := AddLabel('', X + LabelW, RowH * 2 - RowH div 4);
  btnAIClaudeSignIn := AddButton('Sign in...', GroupW - 2 * BtnW - 2 * X, RowH * 2 - RowH div 4, btnAIClaudeSignInClick);
  btnAIClaudeCheck := AddButton('Check', GroupW - BtnW - X, RowH * 2 - RowH div 4, btnAICheckClick);
  AddLabel('Model:', X, RowH * 3 - RowH div 4);
  cbAIClaudeModel := AddCombo(X + LabelW, RowH * 3 - RowH div 4, EditW div 2, csDropDown,
    ['', 'fable (latest)', 'opus (latest)', 'sonnet (latest)', 'haiku (latest)'],
    'Empty: Claude Code''s own default.'#13#10 +
    'fable, opus, sonnet, haiku: the latest model of that family (Claude Code picks it).'#13#10 +
    'Or type a full model ID, e.g. claude-opus-5-5, to keep that version.'#13#10 +
    'The AI panel shows the exact model that answered.');
  AddLabel('Effort:', X + LabelW + EditW div 2 + X, RowH * 3 - RowH div 4);
  cbAIClaudeEffort := AddCombo(X + LabelW + EditW div 2 + X + LabelW div 2, RowH * 3 - RowH div 4,
    EditW div 3, csDropDownList, ['default', 'low', 'medium', 'high', 'xhigh', 'max'],
    'How long the AI thinks. Higher: better on hard lines, slower, uses more of your plan.');

  // ChatGPT
  Inc(Y, Group.Height + X);
  Group := AddGroup('ChatGPT, with your ChatGPT subscription (Codex)', Y, 4);
  AddLabel('Program:', X, RowH - RowH div 4);
  edAICodexPath := AddEdit(X + LabelW, RowH - RowH div 4, EditW,
    'codex.exe. Empty: found by itself (the Codex app, npm, PATH).'#13#10 +
    'Not installed? The Codex app (openai.com/codex), or "npm install -g @openai/codex".');
  AddLabel('(empty: found by itself)', X + LabelW + EditW + X, RowH - RowH div 4);
  AddLabel('Account:', X, RowH * 2 - RowH div 4);
  lblAICodexStatus := AddLabel('', X + LabelW, RowH * 2 - RowH div 4);
  btnAICodexSignIn := AddButton('Sign in...', GroupW - 2 * BtnW - 2 * X, RowH * 2 - RowH div 4, btnAICodexSignInClick);
  btnAICodexCheck := AddButton('Check', GroupW - BtnW - X, RowH * 2 - RowH div 4, btnAICheckClick);
  AddLabel('Model:', X, RowH * 3 - RowH div 4);
  cbAICodexModel := AddCombo(X + LabelW, RowH * 3 - RowH div 4, EditW div 2, csDropDown,
    [''], 'Empty: Codex''s own default. The list is the one Codex offers to your account.');
  AddLabel('Effort:', X + LabelW + EditW div 2 + X, RowH * 3 - RowH div 4);
  cbAICodexEffort := AddCombo(X + LabelW + EditW div 2 + X + LabelW div 2, RowH * 3 - RowH div 4,
    EditW div 3, csDropDownList, ['default', 'low', 'medium', 'high', 'xhigh'],
    'How long the AI thinks. Higher: better on hard lines, slower, uses more of your plan.');

  // Server
  Inc(Y, Group.Height + X);
  Group := AddGroup('Server compatible with OpenAI (local: Ollama, LM Studio; online: OpenRouter...)', Y, 3);
  AddLabel('Address:', X, RowH - RowH div 4);
  edAIServerURL := AddEdit(X + LabelW, RowH - RowH div 4, EditW,
    'Address up to /v1. Ollama: http://localhost:11434/v1  LM Studio: http://localhost:1234/v1'#13#10 +
    'OpenRouter: https://openrouter.ai/api/v1');
  AddLabel('Model:', X, RowH * 2 - RowH div 4);
  edAIServerModel := AddEdit(X + LabelW, RowH * 2 - RowH div 4, EditW div 2,
    'The model name on that server (e.g. llama3.1, mistral-nemo, openai/gpt-4o-mini).');
  AddLabel('Key (optional):', X + LabelW + EditW div 2 + X, RowH * 2 - RowH div 4);
  edAIServerKey := AddEdit(X + LabelW + EditW div 2 + X + LabelW, RowH * 2 - RowH div 4,
    EditW div 2, 'Only for an online server (OpenRouter...). Not needed for a local one. ' +
    'An online server is paid to that service, separately.');
  edAIServerKey.PasswordChar := '*';

  // With an API key: the key and the model of each one. FEATURE (0.9.5):
  // the keys were in the Dictionary tab (as in VSS 2); the same edits are
  // moved here, so the keys already typed stay.
  Inc(Y, Group.Height + X);
  Group := AddGroup('Claude, ChatGPT, Gemini with an API key (paid separately, per use: not included ' +
    'in the Claude or ChatGPT subscriptions)', Y, 4);
  // key: [.....................]  Model: [........] (empty: the default model)
  KeyW := EditW;
  AddLabel('Claude key:', X, RowH - RowH div 4);
  AddLabel('ChatGPT key:', X, RowH * 2 - RowH div 4);
  AddLabel('Gemini key:', X, RowH * 3 - RowH div 4);
  MoveKey(LabelClaudeAPIKey, editClaudeAPIKey, RowH - RowH div 4);
  MoveKey(LabelChatGPTAPIKey, editChatGPTAPIKey, RowH * 2 - RowH div 4);
  MoveKey(LabelGeminiAPIKey, editGeminiAPIKey, RowH * 3 - RowH div 4);
  MX := X + LabelW + KeyW + X;
  AddLabel('Model:', MX, RowH - RowH div 4);
  cbAIClaudeAPIModel := AddCombo(MX + LabelW div 2, RowH - RowH div 4, GroupW - MX - LabelW div 2 - X, csDropDown,
    ['', 'claude-sonnet-5-5', 'claude-opus-5-5', 'claude-haiku-5-5', 'claude-fable-5-2'],
    'Empty: ' + AI_API_DEFAULT_MODEL[0] + '. Or any model name of the Claude API.');
  AddLabel('Model:', MX, RowH * 2 - RowH div 4);
  cbAIChatGPTAPIModel := AddCombo(MX + LabelW div 2, RowH * 2 - RowH div 4, GroupW - MX - LabelW div 2 - X,
    csDropDown, ['', 'gpt-6.2-sol', 'gpt-6.2-astra', 'gpt-6.1-terra', 'gpt-6-luna'],
    'Empty: ' + AI_API_DEFAULT_MODEL[1] + '. Or any model name of the OpenAI API.');
  AddLabel('Model:', MX, RowH * 3 - RowH div 4);
  cbAIGeminiAPIModel := AddCombo(MX + LabelW div 2, RowH * 3 - RowH div 4, GroupW - MX - LabelW div 2 - X,
    csDropDown, ['', 'gemini-4-hydrogen', 'gemini-4-neon', 'gemini-4-argon', 'gemini-4-carbon'],
    'Empty: ' + AI_API_DEFAULT_MODEL[2] + '. Or any model name of the Gemini API.');

  // The "AI website" tab: off unless asked for.
  Inc(Y, Group.Height + X);
  Group := AddGroup('AI website tab', Y, 1);
  chkAIWebsiteTab := TCheckBox.Create(Self);
  chkAIWebsiteTab.Parent := Group;
  chkAIWebsiteTab.SetBounds(X, RowH - RowH div 4, GroupW - 2 * X, editClaudeAPIKey.Height);
  chkAIWebsiteTab.Caption := 'Show the "AI website" tab (the website of ChatGPT, Claude or Gemini ' +
    'in a small browser: a general chat, which does not see the project)';
  chkAIWebsiteTab.Hint := 'Off by default: the AI panel works on the subtitles, this tab is a ' +
    'general chat.';
  chkAIWebsiteTab.ShowHint := True;

  editClaudeAPIKey.Hint := 'Anthropic API key (console.anthropic.com). Paid separately, per use: ' +
    'not included in the Claude subscriptions.';
  editChatGPTAPIKey.Hint := 'OpenAI API key (platform.openai.com). Paid separately, per use: ' +
    'not included in the ChatGPT subscriptions.';
  editGeminiAPIKey.Hint := 'Google Gemini API key (aistudio.google.com). Limited free tier, then paid per use.';
  editClaudeAPIKey.ShowHint := True;
  editChatGPTAPIKey.ShowHint := True;
  editGeminiAPIKey.ShowHint := True;
end;

// FEATURE: the list shows "opus (latest)": only "opus" is saved, and a
// saved "opus" shows its line of the list. A model ID typed by hand stays
// as it is (an ID has no space).
function TPreferencesForm.ModelOfCombo(CB : TComboBox) : string;
begin
  Result := Trim(CB.Text);
  if Pos(' ', Result) > 0 then
    Result := Copy(Result, 1, Pos(' ', Result) - 1);
end;

procedure TPreferencesForm.SetModelCombo(CB : TComboBox; const Model : string);
var i : Integer;
    S : string;
begin
  for i := 0 to CB.Items.Count - 1 do
  begin
    S := CB.Items[i];
    if Pos(' ', S) > 0 then
      S := Copy(S, 1, Pos(' ', S) - 1);
    if SameText(S, Trim(Model)) then
    begin
      CB.ItemIndex := i;
      Exit;
    end;
  end;
  CB.Text := Model;
end;

procedure TPreferencesForm.tsAIShow(Sender : TObject);
var M : TArray<string>;
    s, Cur : string;
begin
  // The models Codex offers to this account
  Cur := cbAICodexModel.Text;
  cbAICodexModel.Items.Clear;
  cbAICodexModel.Items.Add('');
  M := CodexModels;
  for s in M do
    cbAICodexModel.Items.Add(s);
  cbAICodexModel.Text := Cur;
  btnAICheckClick(nil);
end;

// Asks both programs whether they are signed in, in a thread (it takes a
// second or two), and shows it.
procedure TPreferencesForm.btnAICheckClick(Sender : TObject);
var ClaudeExe, CodexExe : string;
begin
  // FEATURE (0.9.2): only the AIs enabled at the top of the tab.
  ClaudeExe := '';
  CodexExe := '';
  if not AIAllowClaudeCode then
    lblAIClaudeStatus.Caption := 'Not enabled (tick it under "Use of AI")'
  else
  begin
    ClaudeExe := FindClaudeCode(Trim(edAIClaudePath.Text));
    if ClaudeExe = '' then
      lblAIClaudeStatus.Caption := 'Claude Code is not installed (claude.com/claude-code)'
    else
      lblAIClaudeStatus.Caption := 'Checking...';
  end;
  if not AIAllowCodex then
    lblAICodexStatus.Caption := 'Not enabled (tick it under "Use of AI")'
  else
  begin
    CodexExe := FindCodex(Trim(edAICodexPath.Text));
    if CodexExe = '' then
      lblAICodexStatus.Caption := 'Codex is not installed (the Codex app, or npm install -g @openai/codex)'
    else
      lblAICodexStatus.Caption := 'Checking...';
  end;
  if (ClaudeExe = '') and (CodexExe = '') then
    Exit;
  TThread.CreateAnonymousThread(
    procedure
    var S1, S2 : string;
        B : Boolean;
    begin
      S1 := '';
      S2 := '';
      if ClaudeExe <> '' then
        S1 := AIAccountStatus(ClaudeExe, False, B);
      if CodexExe <> '' then
        S2 := AIAccountStatus(CodexExe, True, B);
      TThread.Queue(nil,
        procedure
        begin
          if S1 <> '' then
            lblAIClaudeStatus.Caption := S1;
          if S2 <> '' then
            lblAICodexStatus.Caption := S2;
        end);
    end).Start;
end;

// FEATURE (0.9.2): ticking an AI allows it at once (to check its account
// now); OK keeps it, Cancel puts back what was there (TMainForm.ApplyAIEnabled).
procedure TPreferencesForm.chkAIUseClick(Sender : TObject);
var WasClaude, WasCodex : Boolean;
begin
  if FAILoading then
    Exit;
  WasClaude := AIAllowClaudeCode;
  WasCodex := AIAllowCodex;
  UpdateAIUseControls;
  if (AIAllowClaudeCode and not WasClaude) or (AIAllowCodex and not WasCodex) then
    btnAICheckClick(nil)
  else
  begin
    if not AIAllowClaudeCode then
      lblAIClaudeStatus.Caption := 'Not enabled (tick it under "Use of AI")';
    if not AIAllowCodex then
      lblAICodexStatus.Caption := 'Not enabled (tick it under "Use of AI")';
  end;
end;

procedure TPreferencesForm.UpdateAIUseControls;
var On : Boolean;
begin
  On := chkAIEnabled.Checked;
  chkAIUseClaudeCode.Enabled := On;
  chkAIUseCodex.Enabled := On;
  chkAIUseAPIKeys.Enabled := On;
  chkAIUseServer.Enabled := On;
  chkAIWebsiteTab.Enabled := On;
  AIAllowClaudeCode := On and chkAIUseClaudeCode.Checked;
  AIAllowCodex := On and chkAIUseCodex.Checked;
  AIAllowAPIKeys := On and chkAIUseAPIKeys.Checked;
  AIAllowServer := On and chkAIUseServer.Checked;
  btnAIClaudeSignIn.Enabled := AIAllowClaudeCode;
  btnAIClaudeCheck.Enabled := AIAllowClaudeCode;
  btnAICodexSignIn.Enabled := AIAllowCodex;
  btnAICodexCheck.Enabled := AIAllowCodex;
end;

// Signing in happens in the program's own window (it opens the browser):
// VSS never sees the password. "Check" afterwards.
procedure TPreferencesForm.AISignIn(IsCodex : Boolean);
var Exe : string;
begin
  if (IsCodex and not AIAllowCodex) or ((not IsCodex) and not AIAllowClaudeCode) then
    Exit;
  if IsCodex then
    Exe := FindCodex(Trim(edAICodexPath.Text))
  else
    Exe := FindClaudeCode(Trim(edAIClaudePath.Text));
  if Exe = '' then
  begin
    if IsCodex then
      ShowMessage('Codex is not installed. Install the Codex app (openai.com/codex), or ' +
        '"npm install -g @openai/codex", then sign in here.')
    else
      ShowMessage('Claude Code is not installed. Install it (claude.com/claude-code), then sign in here.');
    Exit;
  end;
  ShellExecute(Handle, 'open', 'cmd.exe', PChar('/k "' + AISignInCommand(Exe, IsCodex) + '"'), nil, SW_SHOWNORMAL);
  ShowMessage('Sign in in the window that opened (it opens your browser).' + #13#10 +
    'Then close it and click "Check".');
end;

procedure TPreferencesForm.btnAIClaudeSignInClick(Sender : TObject);
begin
  AISignIn(False);
end;

procedure TPreferencesForm.btnAICodexSignInClick(Sender : TObject);
begin
  AISignIn(True);
end;

procedure TPreferencesForm.FormActivate(Sender: TObject);
begin
 Self.ClientHeight := 540;
 Self.ClientWidth := 740;
 UpdateAssociationCheckBoxes;
end;

procedure TPreferencesForm.UpdateLavVideoCodecHwModeSupported;
 var Renderer : TDShowRenderer; ModesAvaiable:String;
begin

 LavVideoQuickSyncModeAvaiable:=false;
 LavVideoCudaAvaiable:=false;
 LavVideoDxva2Avaiable:=false;

 Screen.Cursor := crHourGlass;

 Renderer := TDShowRenderer.Create;

 ModesAvaiable := Renderer.GetLavHwModeSupported;

 Renderer.Close;

 Screen.Cursor := crDefault;

 if pos('Intel Quick Sync', ModesAvaiable) >= 1 then LavVideoQuickSyncModeAvaiable:=true;
 if pos('Cuda', ModesAvaiable) >= 1 then LavVideoCudaAvaiable:=true;
 if pos('Dxva2(copy-back)', ModesAvaiable) >= 1  then LavVideoDxva2Avaiable:=true;

 if ChkAlternativeInternalCodec.Checked = true then
  begin
   if LavVideoQuickSyncModeAvaiable = false then ChkLavVQuickSync.Enabled := false else ChkLavVQuickSync.Enabled := true;
   if LavVideoCudaAvaiable = false then ChkLavVCuda.Enabled := false else ChkLavVCuda.Enabled := true;
   if LavVideoDxva2Avaiable = false then ChkLavVDxva2.Enabled := false else ChkLavVDxva2.Enabled := true;
  end
 else
  begin
   ChkLavVQuickSync.Enabled := False;
   ChkLavVCuda.Enabled := False;
   ChkLavVDxva2.Enabled := False;
  end;

end;

procedure TPreferencesForm.ChkDefaultInternalCodecClick(Sender: TObject);
begin
 ChkLavVHwNone.Enabled := False;
 ChkLavVQuickSync.Enabled := False;
 ChkLavVCuda.Enabled := False;
 ChkLavVDxva2.Enabled := False;
 ChkEnableLavAudioMixing.Enabled := False;
 EditLavPreferredLanguages.Enabled := False;
 if not ChkDefaultInternalCodec.Checked AND ChkUseInternalFilters.Enabled then
  begin
   ChkLavVHwNone.Enabled := True;
   if LavVideoQuickSyncModeAvaiable = true then ChkLavVQuickSync.Enabled := true;
   if LavVideoCudaAvaiable = true then ChkLavVCuda.Enabled := true;
   if LavVideoDxva2Avaiable = true then ChkLavVDxva2.Enabled := true;
   ChkEnableLavAudioMixing.Enabled := True;
   EditLavPreferredLanguages.Enabled := True;
  end;
end;

procedure TPreferencesForm.ChkAlternativeInternalCodecClick(
  Sender: TObject);
begin
 ChkLavVHwNone.Enabled := False;
 ChkLavVQuickSync.Enabled := False;
 ChkLavVCuda.Enabled := False;
 ChkLavVDxva2.Enabled := False;
 ChkEnableLavAudioMixing.Enabled := False;
 EditLavPreferredLanguages.Enabled := False;
 if ChkAlternativeInternalCodec.Checked AND ChkUseInternalFilters.Enabled then
  begin
   UpdateLavVideoCodecHwModeSupported;
   ChkLavVHwNone.Enabled := True;
   if LavVideoQuickSyncModeAvaiable = true then ChkLavVQuickSync.Enabled := true;
   if LavVideoCudaAvaiable = true then ChkLavVCuda.Enabled := true;
   if LavVideoDxva2Avaiable = true then ChkLavVDxva2.Enabled := true;
   ChkEnableLavAudioMixing.Enabled := True;
   EditLavPreferredLanguages.Enabled := True;
  end;
end;


procedure TPreferencesForm.ChkCustomTextClick(Sender: TObject);
begin
  EditCustomText.Visible := ChkCustomText.Checked;
end;

procedure TPreferencesForm.ShapeWCMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := TTntShape(Sender).Brush.Color;
  if ColorDialog1.Execute then
    TTntShape(Sender).Brush.Color := ColorDialog1.Color;
  MainForm.WAVDisplayer1UpdateColors(nil);
end;

procedure TPreferencesForm.ButtonDefaultWavColoursClick(Sender: TObject);
begin
  ShapeWC.Brush.Color   := $00A7F24A;
  ShapeWBC.Brush.Color  := clBlack;
  ShapeCC.Brush.Color   := clYellow;
  ShapeRC1.Brush.Color  := $003333FF;
  ShapeRC2.Brush.Color  := $00FF8000;
  ShapeRCNE.Brush.Color := $00C0C0C0;
  ShapeSC.Brush.Color   := $0036C9FF;
  MainForm.WAVDisplayer1UpdateColors(nil);
end;

procedure TPreferencesForm.ChkDoNotUseInternalFiltersOnCreateProjectClick(
  Sender: TObject);
begin
 ChkUseDefaultCodecOnCreateProject.Enabled := True;
 ChkUseAlternativeCodecOnCreateProject.Enabled := True;
 if ChkDoNotUseInternalFiltersOnCreateProject.Checked = true then
  begin
   ChkUseDefaultCodecOnCreateProject.Enabled := False;
   ChkUseAlternativeCodecOnCreateProject.Enabled := False;
  end;
 {$IFDEF enhanced}
 ChkUseDefaultCodecOnCreateProject.Enabled := False;
 ChkUseAlternativeCodecOnCreateProject.Enabled := False;
 {$ENDIF}
end;

procedure TPreferencesForm.ChkUseDefaultCodecOnCreateProjectClick(
  Sender: TObject);
begin
 if ChkUseDefaultCodecOnCreateProject.Checked = True then
  ChkUseAlternativeCodecOnCreateProject.Checked := False;
end;

procedure TPreferencesForm.ChkUseAlternativeCodecOnCreateProjectClick(
  Sender: TObject);
begin
 if ChkUseAlternativeCodecOnCreateProject.Checked = True then
  ChkUseDefaultCodecOnCreateProject.Checked := False;
end;

procedure TPreferencesForm.bttResetAllHotkeysClick(Sender: TObject);
var i,j : integer;
    HLID, HLID2 : THotkeyListItemData;
begin
  if not Assigned(ListDefaultHotkeys) then
    Exit;
  for i:=0 to ListHotkeys.Items.Count-1 do
  begin
    HLID := ListHotkeys.Items.Item[i].Data;
    // Search based on action, cause List is alpha. sorted
    for j:=0 to ListDefaultHotkeys.Count-1 do
    begin
      HLID2 := ListDefaultHotkeys[j];
      if (HLID.Action = HLID2.Action) then
      begin
        HLID.NormalShortCut := HLID2.NormalShortCut;
        ListHotkeys.Items.Item[i].SubItems[0] := ShortCutToText(HLID2.NormalShortCut);
        HLID.TimingShortCut := HLID2.TimingShortCut;
        ListHotkeys.Items.Item[i].SubItems[1] := ShortCutToText(HLID2.TimingShortCut);
        Break;
      end;
    end;
  end;
end;

procedure TPreferencesForm.bttSetHotkeyClick(Sender: TObject);
var i : integer;
    HLID : THotkeyListItemData;
    Shortcut : TShortCut;
begin
  // First check if the hotkey is not already used
  for i:=0 to ListHotkeys.Items.Count-1 do
  begin
    HLID := ListHotkeys.Items.Item[i].Data;
    Shortcut := GetCurrentModeShortCut(HLID);
    if (Shortcut <> 0) and (Shortcut = HotKey1.HotKey) then
    begin
      // Clear the hotkey
      SetCurrentModeShortCut(HLID, 0);
      ListHotkeys.Items.Item[i].SubItems.Strings[ComboHotkeyMode.ItemIndex] := ShortCutToText(0);
      Break;
    end;
  end;

  // Set the hotkey
  SetCurrentModeShortCutFromList(HotKey1.HotKey);
end;

procedure TPreferencesForm.bttClearHotkeyClick(Sender: TObject);
begin
  SetCurrentModeShortCutFromList(0);
end;

procedure TPreferencesForm.ChkDefaultPathClick(Sender: TObject);
begin
  if ChkDefaultPath.Checked then
  begin
    LblDefaultPath.Enabled := True;
    ChkForceDefaultPath.Enabled := True;
  end
  else
  begin
    LblDefaultPath.Enabled := False;
    ChkForceDefaultPath.Enabled := False;
  end;
end;

procedure TPreferencesForm.LblDefaultPathClick(Sender: TObject);
var seldir:String;
begin
  if SelectDirectory(DEF_PATH,'',seldir) then
  begin
    LblDefaultPath.Caption := seldir;
    LblDefaultPath.Hint := seldir;
  end;
end;

procedure TPreferencesForm.bttSubVideoFontClick(Sender: TObject);
var
  FontName : TFontName; FontSize : Integer; FontStyle : TFontStyles; FontCharset : TFontCharset; FontColor : TColor;
begin
  String2FontProperties(EditSubVideoFont.Text,FontName,FontSize,FontStyle,FontCharset,FontColor);
  FontDialog1.Font.Name := FontName;
  FontDialog1.Font.Size := FontSize;
  FontDialog1.Font.Style := FontStyle;
  FontDialog1.Font.Charset := FontCharset;
  FontDialog1.Font.Color := FontColor;
  if ExecuteFontDialog then
  begin
    EditSubVideoFont.Font.Assign(FontDialog1.Font);
    EditSubVideoFont.Font.Color := clWindowText;
    EditSubVideoFont.Text := Font2String(FontDialog1.Font);
  end;
end;

procedure TPreferencesForm.ShapeSubVideoOutlineMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := TTntShape(Sender).Brush.Color;
  if ColorDialog1.Execute then
    TTntShape(Sender).Brush.Color := ColorDialog1.Color;
end;

procedure TPreferencesForm.ShapeSubVideoShadowMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ColorDialog1.Color := TTntShape(Sender).Brush.Color;
  if ColorDialog1.Execute then
    TTntShape(Sender).Brush.Color := ColorDialog1.Color;
end;

procedure TPreferencesForm.ButtonDefaultSubtitlesVideoClick(
  Sender: TObject);
begin
  EditSubVideoFont.Text := 'Arial,18,1,0,clWhite';
  TrackBarTransparencySubVideo.Position := 0;
  UpDownSubVideoOutline.Position := 2;
  ShapeSubVideoOutline.Brush.Color := clBlack;
  TrackBarTransparencyOutline.Position := 0;
  UpDownSubVideoShadow.Position := 3;
  ShapeSubVideoShadow.Brush.Color := clBlack;
  TrackBarTransparencyShadow.Position := 4;
end;

procedure TPreferencesForm.chkOnLineSearchDict1Click(Sender: TObject);
begin
  cbbWordReferenceLanguage.Enabled := chkOnLineSearchDict1.Checked;
end;

procedure TPreferencesForm.chkOnLineSearchDict6Click(Sender: TObject);
begin
  cbbGlosbeLanguage.Enabled := chkOnLineSearchDict6.Checked;
end;

procedure TPreferencesForm.TimerCheckCodecTimer(Sender: TObject);
begin
 ChkDefaultInternalCodecClick(self);
 ChkAlternativeInternalCodecClick(self);
 TimerCheckCodec.enabled := False;
end;

procedure TPreferencesForm.bttBackupConfigurationClick(Sender: TObject);
var
  Zip: TZipFile;
  ConfigurationFile, CustomDictionary, BackupConfigurationFile : String;
  Year, Month, Day, DOW, Hour, Min, Sec, MSec : Word;
begin

 MainForm.SaveSettings;

 DOW := DayOfWeek(Now);
 DecodeDate(Now, Year, Month, Day);
 DecodeTime(Now, Hour, Min, Sec, MSec);

 // Use the SAME ini path the app itself actually reads/writes at runtime
 // (next to the .exe when that's writable, AppData only as a fallback) -
 // not a hardcoded AppData-only guess, which may point somewhere the app
 // never actually uses.
 ConfigurationFile := GetIniFilename;
 CustomDictionary := WideIncludeTrailingPathDelimiter(g_AppDataDictPath);
 CustomDictionary := CustomDictionary + 'perso.dic';

 // FIX: previously this always saved silently into a fixed AppData
 // folder with no way for the user to choose where it goes. Now we ask,
 // same as any normal "Save As" - the auto-generated name below is just
 // the suggested default, fully editable, and the user picks the folder.
 TntBackupConfigurationSaveDialog.InitialDir := GetUserDocumentsFolder;
 TntBackupConfigurationSaveDialog.FileName := 'VisualSubSync-' +
   Format('%4.4d%2.2d%2.2d%2.2d%2.2d%2.2d', [Year, Month, Day, Hour, Min, Sec]) +
   '.zip';

 if not TntBackupConfigurationSaveDialog.Execute then
   Exit;

 BackupConfigurationFile := TntBackupConfigurationSaveDialog.FileName;

 // FIX: switched from the third-party TKAZip to Delphi's own built-in
 // TZipFile (System.Zip). TKAZip was producing .zip files that even
 // Windows Explorer's own "Extract All" refused to open - a sign of a
 // non-standard/corrupt zip structure, most likely from calling
 // CreateZip and then immediately Open on the same file, which may leave
 // its internal state inconsistent. TZipFile is Embarcadero's own,
 // spec-compliant implementation, so anything it writes is guaranteed
 // to be a valid zip that Windows itself can always open.
 Zip := TZipFile.Create;
 try
   Zip.Open(BackupConfigurationFile, zmWrite);
   Zip.Add(ConfigurationFile, 'VisualSubSync.ini');
   // FIX: without a personal dictionary yet, the save stopped with "Cannot
   // open file ...perso.dic" and the zip only had the settings. Now the
   // settings are saved alone, without an error.
   if FileExists(CustomDictionary) then
     Zip.Add(CustomDictionary, 'perso.dic');
   Zip.Close;
 finally
   Zip.Free;
 end;

 // FIX: no more encryption - a settings file and a personal word list
 // have nothing in them worth hiding, and a plain, ordinary .zip means
 // anyone can open it (or peek inside it) without needing VSS at all.
 MessageDlg('The configuration has been stored in ' + ExtractFileName(BackupConfigurationFile) + '.',
   mtInformation, [mbOk], 0);
end;

procedure TPreferencesForm.bttRestoreConfigurationClick(Sender: TObject);
var
  Zip: TZipFile;
  PendingFolder : String;
  IsZipFile, HasDict : Boolean;
begin

 TntRestoreConfigurationOpenDialog.InitialDir := GetUserDocumentsFolder;

 if TntRestoreConfigurationOpenDialog.Execute = True then
 begin
  // FIX: the backup is now a plain .zip (see bttBackupConfigurationClick),
  // written with Delphi's own TZipFile instead of TKAZip - so we read it
  // back with the same TZipFile, guaranteeing both sides agree on the
  // exact same, standard zip format.
  IsZipFile := TZipFile.IsValid(TntRestoreConfigurationOpenDialog.FileName);
  if not IsZipFile then
  begin
    MessageDlg('The configuration file selected is not valid.', mtError,[mbOk],0);
    Exit;
  end;

  if MessageDlg('Are you sure to restore configuration file selected?', mtConfirmation,[mbYes, mbNo],0) <> mrYes then
    Exit;

  // FIX: extracting straight over VisualSubSync.ini/perso.dic here used
  // to fail (Windows error 0x80004005, "file in use") because the still-
  // running app already has both files open - the extraction would
  // silently produce a 0-byte file instead of actually restoring
  // anything. Extracting into this separate holding folder instead
  // always succeeds (nothing has these copies open), and
  // ApplyPendingRestoreIfAny (main.pas, called from the .dpr before
  // anything else touches a file) moves them into their real place the
  // moment the app starts back up, while nothing has them locked yet.
  PendingFolder := GetPendingRestoreFolder;
  ForceDirectories(PendingFolder);

  // FIX: a zip without perso.dic (saved without a personal dictionary)
  // stopped with "The specified file was not found." as if nothing was
  // restored, yet the settings already extracted were applied at the next
  // start without a word. Now: without the settings, nothing is restored;
  // without perso.dic, the settings are restored and the current personal
  // dictionary is kept. If anything fails, nothing is left pending.
  HasDict := False;
  Zip := TZipFile.Create;
  try
    try
      Zip.Open(TntRestoreConfigurationOpenDialog.FileName, zmRead);
      if Zip.IndexOf('VisualSubSync.ini') < 0 then
      begin
        Zip.Close;
        RemoveDir(PendingFolder);
        MessageDlg('This file is not a configuration saved by VisualSubSync (no VisualSubSync.ini in it). Nothing was restored.', mtError, [mbOk], 0);
        Exit;
      end;
      Zip.Extract('VisualSubSync.ini', PendingFolder, False);
      HasDict := Zip.IndexOf('perso.dic') >= 0;
      if HasDict then
        Zip.Extract('perso.dic', PendingFolder, False);
      Zip.Close;
    except
      on E : Exception do
      begin
        DeleteFile(PendingFolder + 'VisualSubSync.ini');
        DeleteFile(PendingFolder + 'perso.dic');
        RemoveDir(PendingFolder);
        MessageDlg('The configuration could not be restored: ' + E.Message + #13#10 + 'Nothing was changed.', mtError, [mbOk], 0);
        Exit;
      end;
    end;
  finally
    Zip.Free;
  end;

  if HasDict then
    MessageDlg('The configuration file and custom dictionary have been restored. The application will now close to let changes take effect.', mtInformation, [mbOk],0)
  else
    MessageDlg('The configuration file has been restored (this backup has no custom dictionary: yours is kept). The application will now close to let changes take effect.', mtInformation, [mbOk],0);
  Application.Terminate;
 end;
end;

end.
//------------------------------------------------------------------------------

