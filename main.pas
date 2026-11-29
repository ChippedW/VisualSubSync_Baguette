// -----------------------------------------------------------------------------
//  VisualSubSync
// -----------------------------------------------------------------------------
//  Copyright (C) 2003-2007 Christophe Paris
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
//
// SSA/ASS loading code contribution by Mirage (2005)
//
// -----------------------------------------------------------------------------
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026
// -----------------------------------------------------------------------------

unit main;

interface

uses
  GlobalUnit, Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls, WAVDisplayerUnit, SubStructUnit, ComCtrls, Menus, Renderer,
  MiniScrollBarUnit, VirtualTrees, VirtualTrees.Types, MiscToolsUnit,
  Buttons, TntCompatUnit, ImgList, ActnList,
  PeakCreationProgressFormUnit, ProjectUnit, ServerUnit, IniFiles,
  PreferencesFormUnit, MRUListUnit, StdActns,
  DetachedVideoFormUnit, XPMan, JavaScriptPluginUnit, Contnrs, DelayFormUnit,
  UndoableTaskUnit, UndoableSubTaskUnit, Types, LibHunspellUnit, TranslateFormUnit,
  OleCtrls, SHDocVw, XMLDoc, xmldom, XMLIntf, msxmldom, Edge, WebView2, UrlMon,
  Vcl.VirtualImageList, Vcl.BaseImageCollection, Vcl.Themes,
  Vcl.ImageCollection, System.ImageList, System.Actions,
  VirtualTrees.BaseAncestorVCL, VirtualTrees.BaseTree, VirtualTrees.AncestorVCL,
  Winapi.ActiveX, TMUnit, TMNomenclatureFormUnit, TMTerminologyFormUnit,
  TMCompletionHistoryFormUnit, TMImportConflictsFormUnit,
  TMToponymsFormUnit, TMMemoryFormUnit;

type
  // -----

  TPlayingModeType = (pmtAll, pmtSelection, pmtSelectionStart, pmtSelectionEnd);
  TTagType = (ttItalic, ttBold, ttUnderline, ttColor, ttSize, ttPosBottomLeft, ttPosBottomMiddle, ttPosBottomRight, ttPosTopLeft, ttPosTopMiddle, ttPosTopRight, ttPosMiddleRight, ttPosMiddleLeft, ttPosMiddleMiddle);

  // Fork: what the AI panel does with an answer (see RunAIRequest).
  TAIDoneProc = reference to procedure(OK : Boolean; Answer : WideString);

  TMainForm = class(TTntForm, TVSSCoreEngineIntf)
    TntMainMenu1: TTntMainMenu;
    MenuItemFile: TTntMenuItem;
    MenuItemNewProject: TTntMenuItem;
    MenuItemOpenProject: TTntMenuItem;
    N1: TTntMenuItem;
    MenuItemSave: TTntMenuItem;
    MenuItemSaveAs: TTntMenuItem;
    N2: TTntMenuItem;
    MenuItemExit: TTntMenuItem;
    PanelTop: TPanel;
    PanelVideo: TPanel;
    PanelWAVDisplay: TPanel;
    SplitterWAVDisplay_Video: TSplitter;
    MenuItemEdit: TTntMenuItem;
    MenuItemView: TTntMenuItem;
    TntActionList1: TTntActionList;
    ActionZoomIn: TTntAction;
    ImageList1: TImageList;
    ActionZoomOut: TTntAction;
    ActionZoomSelection: TTntAction;
    ActionZoomAll: TTntAction;
    ActionPlay: TTntAction;
    ActionStop: TTntAction;
    ActionLoop: TTntAction;
    MenuItemZoomIn: TTntMenuItem;
    MenuItemZoomOut: TTntMenuItem;
    MenuItemZoomSelection: TTntMenuItem;
    MenuItemZoomAll: TTntMenuItem;
    ActionExit: TTntAction;
    ActionNewProject: TTntAction;
    ActionShowHideVideo: TTntAction;
    N3: TTntMenuItem;
    MenuItemShowHideVideo: TTntMenuItem;
    TntOpenDialog1: TTntOpenDialog;
    ActionOpenProject: TTntAction;
    N4: TTntMenuItem;
    MenuItemProjectProperties: TTntMenuItem;
    ActionFind: TTntAction;
    MenuItemFind: TTntMenuItem;
    ActionSave: TTntAction;
    ActionSaveAs: TTntAction;
    TntSaveDialog1: TTntSaveDialog;
    MenuItemPlayback: TTntMenuItem;
    MenuItemPlay: TTntMenuItem;
    MenuItemStop: TTntMenuItem;
    MenuItemLoop: TTntMenuItem;
    SubListPopupMenu: TTntPopupMenu;
    ActionProjectProperties: TTntAction;
    pmiSubListDelete: TTntMenuItem;
    pmiSubListMerge: TTntMenuItem;
    MenuItemFindNext: TTntMenuItem;
    ActionFindNext: TTntAction;
    TimerStatusBarMsg: TTimer;
    MenuItemHelpRoot: TTntMenuItem;
    MenuItemAbout: TTntMenuItem;
    N5: TTntMenuItem;
    MenuItemPreferences: TTntMenuItem;
    Splitter2: TSplitter;
    N6: TTntMenuItem;
    SubMenuItemErrorChecking: TTntMenuItem;
    MenuItemErrorCheckingPreferences: TTntMenuItem;
    MenuItemDelay: TTntMenuItem;
    ActionCheckErrors: TTntAction;
    ActionDelay: TTntAction;
    ActionShowErrorReport: TTntAction;
    MenuItemShowErrorReport: TTntMenuItem;
    ActionNextSub: TTntAction;
    ActionPreviousSub: TTntAction;
    NextSub1: TTntMenuItem;
    PreviousSub1: TTntMenuItem;
    pmiSubListDelay: TTntMenuItem;
    TimerAutoScrollSub: TTimer;
    Goto1: TTntMenuItem;
    ActionGoto: TTntAction;
    SubMenuItemWebServer: TTntMenuItem;
    MenuItemStartWebServer: TTntMenuItem;
    MenuItemStopWebServer: TTntMenuItem;
    N7: TTntMenuItem;
    MenuItemShowSuggestions: TTntMenuItem;
    MenuItemOpenRecentRoot: TTntMenuItem;
    ActionPreferences: TTntAction;
    MenuItemClose: TTntMenuItem;
    ActionClose: TTntAction;
    ActionErrorPreferences: TTntAction;
    ActionShowSuggestions: TTntAction;
    MenuItemHelp: TTntMenuItem;
    N8: TTntMenuItem;
    MemoSubPopupMenu: TTntPopupMenu;
    pmiMemoSubCopy: TTntMenuItem;
    pmiMemoSubCut: TTntMenuItem;
    pmiMemoSubPaste: TTntMenuItem;
    EditCut1: TTntEditCut;
    EditSelectAll1: TTntEditSelectAll;
    EditDelete1: TTntEditDelete;
    pmiMemoSubUndo: TTntMenuItem;
    N9: TTntMenuItem;
    pmiMemoSubDelete: TTntMenuItem;
    N10: TTntMenuItem;
    pmiMemoSubSelectAll: TTntMenuItem;
    MenuItemHelpIndex: TTntMenuItem;
    MenuItemHelpIndexWAVDisplayControl: TTntMenuItem;
    N11: TTntMenuItem;
    ActionInsertTextFile: TTntAction;
    Inserttextfile1: TTntMenuItem;
    ActionClearSelection: TTntAction;
    ActionLoopSelStart: TTntAction;
    ActionLoopSelEnd: TTntAction;
    ActionAddSubtitle: TTntAction;
    ActionSetSubtitleTime: TTntAction;
    ActionSetPlaybackRate80: TTntAction;
    ActionSetPlaybackRate90: TTntAction;
    ActionSetPlaybackRate100: TTntAction;
    N12: TTntMenuItem;
    Rate1: TTntMenuItem;
    Setplaybackrateat1001: TTntMenuItem;
    Setplaybackrateat901: TTntMenuItem;
    Setplaybackrateat801: TTntMenuItem;
    Loopselectionstart1: TTntMenuItem;
    Loopselectionend1: TTntMenuItem;
    ActionShiftStartPlus100: TTntAction;
    ActionShiftStartMinus100: TTntAction;
    ActionShiftStopPlus100: TTntAction;
    ActionShiftStopMinus100: TTntAction;
    ActionShiftStartPlus10: TTntAction;
    ActionShiftStartMinus10: TTntAction;
    ActionShiftStopPlus10: TTntAction;
    ActionShiftStopMinus10: TTntAction;
    MenuItemVerticalScaling: TTntMenuItem;
    ActionZoomVertical: TTntAction;
    MemoTextPipe: TTntRichEdit;
    SplitterMemoTextPipe: TSplitter;
    ActionShowHideTextPipe: TTntAction;
    MenuItemTextPipe: TTntMenuItem;
    MenuItemLoadTextFileInPipe: TTntMenuItem;
    MenuItemShowHideTextPipe: TTntMenuItem;
    ActionLoadTextPipe: TTntAction;
    MemoTextPipePopupMenu: TTntPopupMenu;
    pmiLoadTextPipe: TTntMenuItem;
    pmiAddAsSubtitle: TTntMenuItem;
    ActionClearTextPipe: TTntAction;
    MenuItemClearTextPipe: TTntMenuItem;
    ActionSaveTextPipeAs: TTntAction;
    MenuItemSaveTextPipe: TTntMenuItem;
    ActionAddSubFromPipe: TTntAction;
    N13: TTntMenuItem;
    pmiAutoColorizeText: TTntMenuItem;
    pmiAutoDeleteText: TTntMenuItem;
    pmiAutoDeleteAllTextBefore: TTntMenuItem;
    ActionReplaceFromPipe: TTntAction;
    pmiReplaceSubtitleFromPipe: TTntMenuItem;
    TimerAutoBackup: TTimer;
    ActionDetachVideo: TTntAction;
    MenuItemDetachVideoWindow: TTntMenuItem;
    N14: TTntMenuItem;
    ShowHidelogs1: TTntMenuItem;
    N41: TTntMenuItem;
    MenuItemTheme: TTntMenuItem;
    ActionShowHideLogs: TTntAction;
    pmiFixError: TTntMenuItem;
    ActionFixErrorMain: TTntAction;
    ActionStartSub: TTntAction;
    ActionStopSub: TTntAction;
    ActionStopAndStartSub: TTntAction;
    N15: TTntMenuItem;
    ShowHideTextPipe1: TTntMenuItem;
    ActionInsertKaraokeMarker: TTntAction;
    pmiCreateKaraoke: TTntMenuItem;
    pmiClearKaraoke: TTntMenuItem;
    ActionShowStartFrame: TTntAction;
    ActionShowStopFrame: TTntAction;
    ActionShowFrameAtCursor: TTntAction;
    N16: TTntMenuItem;
    ActionExportToSSA: TTntAction;
    MenuItemExportToWAV: TTntMenuItem;
    ActionExportToWAV: TTntAction;
    ActionPlaySelStart: TTntAction;
    ActionPlaySelEnd: TTntAction;
    Playselectionstart1: TTntMenuItem;
    Playselectionend1: TTntMenuItem;
    ActionPlaceKaraokeCursorsAtEnd: TTntAction;
    ActionPlayToEnd: TTntAction;
    MenuItemPlayToEnd: TTntMenuItem;
    ActionPlay1sBefore: TTntAction;
    ActionSelectNextSub: TTntAction;
    ActionSelectPreviousSub: TTntAction;
    SubListHeaderPopupMenu: TTntPopupMenu;
    ActionSetSubtitleStartTime: TTntAction;
    ActionSetSubtitleStopTime: TTntAction;
    ActionSetSubtitleStopTimeAndGoToNext: TTntAction;
    ActionStyles: TTntAction;
    Styles1: TTntMenuItem;
    ActionSetPlaybackRate70: TTntAction;
    ActionSetPlaybackRate60: TTntAction;
    Setplaybackrateat701: TTntMenuItem;
    Setplaybackrateat601: TTntMenuItem;
    ActionPause: TTntAction;
    MenuItemPause: TTntMenuItem;
    ActionToggleTimingMode: TTntAction;
    ActionSetEditorFocus: TTntAction;
    ActionSetEditorFocusAndSelect: TTntAction;
    MenuItemShowFrameAtCursor: TTntMenuItem;
    MenuItemShowStartFrame: TTntMenuItem;
    MenuItemShowStopFrame: TTntMenuItem;
    ActionNextError: TTntAction;
    StatusBarMainPanel: TPanel;
    ActionUndo: TTntAction;
    ActionRedo: TTntAction;
    Undo2: TTntMenuItem;
    Redo1: TTntMenuItem;
    N17: TTntMenuItem;
    ActionWAVDisplayScrollRight: TTntAction;
    ActionWAVDisplayScrollLeft: TTntAction;
    ActionShowHideSceneChange: TTntAction;
    N18: TTntMenuItem;
    ActionTextItalic: TTntAction;
    ActionTextBold: TTntAction;
    pmiMemoSubItalic: TTntMenuItem;
    ActionTextUnderline: TTntAction;
    ActionTextColor: TTntAction;
    ActionTextSize: TTntAction;
    pmiMemoSubOtherStyle: TTntMenuItem;
    pmiMemoSubExtInBold: TTntMenuItem;
    pmiMemoSubExtinUnderline: TTntMenuItem;
    pmiMemoSubExtColor: TTntMenuItem;
    pmiMemoSubExtSize: TTntMenuItem;
    N19: TTntMenuItem;
    ActionStripTags: TTntAction;
    pmiStriptags: TTntMenuItem;
    ActionMerge: TTntAction;
    ActionSplitAtCursor: TTntAction;
    extinitalic1: TTntMenuItem;
    Otherstyles1: TTntMenuItem;
    extinbold2: TTntMenuItem;
    extinunderline2: TTntMenuItem;
    extcolor2: TTntMenuItem;
    extsize2: TTntMenuItem;
    MenuItemOpenProjectFolder: TTntMenuItem;
    ActionOpenProjectFolder: TTntAction;
    ActionPlay1sBeforeToEnd: TTntAction;
    ActionDeleteSceneChange: TTntAction;
    MenuItemShowHideSceneChange: TTntMenuItem;
    ActionReload: TTntAction;
    Reload1: TTntMenuItem;
    ActionMergeWithPrevious: TTntAction;
    ActionMergeWithNext: TTntAction;
    ActionMergeDialog: TTntAction;
    ActionFixSelectedErrors: TTntAction;
    pmiSubListMergeDialog: TTntMenuItem;
    ActionMergeOnOneLine: TTntAction;
    MenuItemJSTools: TTntMenuItem;
    N20: TTntMenuItem;
    ActionLoadPresets: TTntAction;
    MenuItemLoadPresets: TTntMenuItem;
    MenuSepBeforeTranslationMemory: TTntMenuItem;
    MenuItemTranslationMemory: TTntMenuItem;
    MenuItemTMImport: TTntMenuItem;
    MenuItemTMExport: TTntMenuItem;
    MenuItemTMExportAllBase: TTntMenuItem;
    MenuItemTMExportNomenclature: TTntMenuItem;
    MenuItemTMExportToponyms: TTntMenuItem;
    MenuItemTMExportTerminology: TTntMenuItem;
    MenuItemTMExportSeries: TTntMenuItem;
    MenuItemTMSepHistory: TTntMenuItem;
    MenuItemTMCompletionHistory: TTntMenuItem;
    ActionCopy: TTntAction;
    OpenDialogPresets: TTntOpenDialog;
    ActionShowSilentZones: TTntAction;
    Showsilentzones1: TTntMenuItem;
    N21: TTntMenuItem;
    ActionLiveSpellCheck: TTntAction;
    SubMenuItemSpellcheck: TTntMenuItem;
    MenuItemLiveSpellcheck: TTntMenuItem;
    N22: TTntMenuItem;
    N23: TTntMenuItem;
    MenuItemGetMoreDictionaries: TTntMenuItem;
    ActionSpellCheck: TTntAction;
    MenuItemSpellcheck: TTntMenuItem;
    StatusBarPanel1: TTntPanel;
    StatusBarPanel2: TTntPanel;
    StatusBarPanelTM: TTntPanel;
    ActionInsertSceneChange: TTntAction;
    ActionPaste: TTntAction;
    ActionPasteAtCursor: TTntAction;
    ActionToggleVO: TTntAction;
    N25: TTntMenuItem;
    MenuItemShowHideReferenceVO: TTntMenuItem;
    ActionShowHideSubs: TTntAction;
    MenuShowHideSubtitles: TTntMenuItem;
    ActionTranslationTemplate: TTntAction;
    MenuItemTranslationTemplate: TTntMenuItem;
    WAVDisplayPopupMenu: TTntPopupMenu;
    pmiWAVDispAddSubtitle: TTntMenuItem;
    pmiWAVDispDeleteRange: TTntMenuItem;
    pmiWAVDispSplitAtCursor: TTntMenuItem;
    pmiWAVDispSetSubtitleTime: TTntMenuItem;
    pmiWAVDispPasteAtCursor: TTntMenuItem;
    N24: TTntMenuItem;
    pmiInsertSC: TTntMenuItem;
    pmiDeleteSC: TTntMenuItem;
    pmiInsertKaraokeMarker: TTntMenuItem;
    ImageListWavDisplayer: TImageList;
    PageControlMain: TPageControl;
    TabSheetSub: TTabSheet;
    Splitter1: TSplitter;
    PanelMiddle: TPanel;
    vtvSubsList: TVirtualStringTree;
    PanelPlaybackControl: TPanel;
    bttPlay: TSpeedButton;
    bttStop: TSpeedButton;
    bttPause: TSpeedButton;
    bttLoop: TSpeedButton;
    bttZoomIn: TSpeedButton;
    bttZoomOut: TSpeedButton;
    bttShowHideVideo: TSpeedButton;
    bttVideoAlwaysOnTop: TSpeedButton;
    bttCheckErrors: TSpeedButton;
    bttPreviousSub: TSpeedButton;
    bttNextSub: TSpeedButton;
    bttZoomSel: TSpeedButton;
    bttZoomAll: TSpeedButton;
    bttShowSuggestions: TSpeedButton;
    bttWorkingMode: TTntSpeedButton;
    bttZoomVertical: TSpeedButton;
    bttPlayToEnd: TSpeedButton;
    bttShowPreferences: TSpeedButton;
    lblVolume: TTntLabel;
    tbVolume: TTntTrackBar;
    Panel1: TPanel;
    lbAutoScroll: TTntLabel;
    chkAutoScrollSub: TCheckBox;
    chkAutoScrollWAVDisp: TTntCheckBox;
    plCursorPos: TPanel;
    PanelTimeSelView: TPanel;
    Label1: TLabel;
    LabelSelLenght: TLabel;
    LabelSelEnd: TLabel;
    LabelSelBegin: TLabel;
    Label5: TLabel;
    edSelLength: TEdit;
    edSelEnd: TEdit;
	  edSelBegin: TEdit;
    edViewBegin: TEdit;
    edViewEnd: TEdit;
    edViewLength: TEdit;
    bttStyles: TTntButton;
    cbStyles: TTntComboBox;
    lblTheme: TTntLabel;
    cbTheme: TTntComboBox;
    PageQuickSmartSilentZonePanels: TPageControl;
    TabSheetQuickDelay: TTabSheet;
    LabelFastShiftDelayNegative: TLabel;
    bttFastLess200ms: TSpeedButton;
    bttFastLess100ms: TSpeedButton;
    bttFastLess50ms: TSpeedButton;
    bttFastLess10ms: TSpeedButton;
    bttFastSmartWavCursor: TSpeedButton;
    bttFastMore50ms: TSpeedButton;
    bttFastMore100ms: TSpeedButton;
    bttFastMore200ms: TSpeedButton;
    bttFastMore10ms: TSpeedButton;
    LabelFastShiftDelayPositive: TLabel;
    TabSheetSilentZone: TTabSheet;
    TntLabel1: TTntLabel;
    TntLabel2: TTntLabel;
    SpeedButtonUpQuickSilentZone: TSpeedButton;
    edThreshold: TTntEdit;
    udThreshold: TTntUpDown;
    edDuration: TTntEdit;
    udDuration: TTntUpDown;
    ComboBoxSilentZone: TComboBox;
    PanelBottom: TPanel;
    SplitterSubtitleVO: TTntSplitter;
    PanelTMTools: TPanel;
    cbTMSeries: TTntComboBox;
    ButtonTMSeriesAdd: TButton;
    MemoSubtitleText: TTntRichEdit;
    MemoLinesCounter: TTntRichEdit;
    MemoSubtitleVO: TTntRichEdit;
    TabSheetUrbanDictionary: TTabSheet;
    MenuItemQuickSmartDelay: TTntMenuItem;
    MenuItemSynchToCursor: TTntMenuItem;
    ActionDelaySynchToCursor: TTntAction;
    N26: TTntMenuItem;
    ActionDelayMoveNegative50: TTntAction;
    ActionDelayMoveNegative10: TTntAction;
    Movecurrentsubtitleby50Ms1: TTntMenuItem;
    Movecurrentsubtitleby10Ms1: TTntMenuItem;
    N27: TTntMenuItem;
    ActionDelayMoveNegative100: TTntAction;
    ActionDelayMoveNegative200: TTntAction;
    ActionDelayMovePositive10: TTntAction;
    ActionDelayMovePositive50: TTntAction;
    ActionDelayMovePositive100: TTntAction;
    ActionDelayMovePositive200: TTntAction;
    Movecurrentsubtitleby100Ms1: TTntMenuItem;
    Movecurrentsubtitleby200Ms1: TTntMenuItem;
    Movecurrentsubtitleby10Ms2: TTntMenuItem;
    Movecurrentsubtitleby50Ms2: TTntMenuItem;
    Movecurrentsubtitleby100Ms2: TTntMenuItem;
    Movecurrentsubtitleby200Ms2: TTntMenuItem;
    ActionScrollTextPipeUp: TTntAction;
    ActionScrollTextPipeDown: TTntAction;
    SpeedButtonGoCurrentSilentZone: TSpeedButton;
    ActionMoveForwardToClosestSilentZone: TTntAction;
    ActionMoveBackwardToClosestSilentZone: TTntAction;
    MenuItemsWaveCorrection: TTntMenuItem;
    MenuItemActionShiftForwardWaveForm: TTntMenuItem;
    ActionShiftForwardWaveForm: TTntAction;
    ActionShiftBackwardWaveForm: TTntAction;
    MenuItemActionShiftBackwardWaveForm: TTntMenuItem;
    ChangeFpsCinemaToPal: TTntMenuItem;
    MenuItemSmartDesynch: TTntMenuItem;
    ActionResynchToolsReset: TTntAction;
    ActionResynchToolsSetPos: TTntAction;
    ActionResynchToolsDelPos: TTntAction;
    MenuItemRTNew: TTntMenuItem;
    MenuItemRTDelete: TTntMenuItem;
    MenuItemRTReset: TTntMenuItem;
    MenuItemFpsAdaptation: TTntMenuItem;
    ChangeFpsNtscToPal: TTntMenuItem;
    ChangeFpsPalToNtsc: TTntMenuItem;
    ChangeFpsNtscToCinema: TTntMenuItem;
    ChangeFpsCinemaToNtsc: TTntMenuItem;
    ChangeFpsPalToCinema: TTntMenuItem;
    tntmntmResynchShowHide: TTntMenuItem;
    TntLabel3: TTntLabel;
    edMinimunBetweenZones: TTntEdit;
    udMinimunBetweenZones: TTntUpDown;
    ActionTextBottomLeft: TTntAction;
    ActionTextBottomMiddle: TTntAction;
    ActionTextBottomRight: TTntAction;
    ActionTextTopLeft: TTntAction;
    ActionTextTopMiddle: TTntAction;
    ActionTextTopRight: TTntAction;
    ActionTextMiddleLeft: TTntAction;
    ActionTextMiddleRight: TTntAction;
    ActionTextMiddleMiddle: TTntAction;
    N28: TTntMenuItem;
    BottomLeft1: TTntMenuItem;
    BottomMiddle1: TTntMenuItem;
    BottomRight1: TTntMenuItem;
    opLeft1: TTntMenuItem;
    opMiddle1: TTntMenuItem;
    opRight1: TTntMenuItem;
    MiddleLeft1: TTntMenuItem;
    MiddleMiddle1: TTntMenuItem;
    MiddleRight1: TTntMenuItem;
    TabSheetWordReference: TTabSheet;
    EdgeBrowserWordReference: TEdgeBrowser;
    PanelWordReferenceHalf: TPanel;
    TabSheetGlosbe: TTabSheet;
    EdgeBrowserGlosbe: TEdgeBrowser;
    PanelGlosbeHalf: TPanel;
    TabSheetChatAPI: TTabSheet;
    PanelChatAPIHalf: TPanel;
    PanelChatAPIToolbar: TPanel;
    ComboBoxChatAPIProvider: TComboBox;
    ButtonAskAI: TTntButton;
    MemoAIResult: TTntRichEdit;
    TabSheetChatAI: TTabSheet;
    PanelChatAIHalf: TPanel;
    PanelChatAIToolbar: TPanel;
    ComboBoxChatAIProvider: TComboBox;
    EdgeBrowserAI: TEdgeBrowser;
    bttShowProjectProperties: TSpeedButton;
    MemoSubtitleVOPopupMenu: TTntPopupMenu;
    pmiMemoSubtitleVOCopy: TTntMenuItem;
    N40: TTntMenuItem;
    pmiMemoSubtitleCopyVOToSubtitleText: TTntMenuItem;
    pmiMemoSubtitleVOAddToNomenclature: TTntMenuItem;
    pmiMemoSubtitleVOAddToTerminology: TTntMenuItem;
    pmiMemoSubtitleVOAddToToponyms: TTntMenuItem;
    pmiWAVDispCreateFromVO: TTntMenuItem;
    ActionMouseAntiOverlapping: TTntAction;
    ActionRangeStopDblClick: TTntAction;
    ActionRangeStartDblClick: TTntAction;
    MenuItemSetVideoResolution: TTntMenuItem;
    MenuItemSetVideoResolutionAdd50Perc: TTntMenuItem;
    MenuItemSetVideoResolutionAdd25Perc: TTntMenuItem;
    MenuItemSetVideoResolutionNormal: TTntMenuItem;
    MenuItemSetVideoResolutionTo50Perc: TTntMenuItem;
    MenuItemSetVideoResolutionTo33Perc: TTntMenuItem;
    MenuItemSetVideoResolutionTo25Perc: TTntMenuItem;
    MenuItemSetVideoResolutionTo75Perc: TTntMenuItem;
    ActionDiffSubFiles: TTntAction;
    DiffFile: TTntMenuItem;
    XPManifest1: TXPManifest;
    TabSheetTheFreeDictionary: TTabSheet;
    WebBrowserTheFreeDictionary: TWebBrowser;
    ChangeFpsTrueCinemaToPal: TTntMenuItem;
    ChangeFpsPalToTrueCinema: TTntMenuItem;
    MenuItemKeepDurationIntact: TTntMenuItem;
    N30: TTntMenuItem;
    extinlowercase: TTntMenuItem;
    extinuppercase: TTntMenuItem;
    extinuppercaseFirstLetter: TTntMenuItem;
    TimerChkUpdates: TTimer;
    N29: TTntMenuItem;
    MenuItemCheckUpdates: TTntMenuItem;
    pmiSelectAllTP: TTntMenuItem;
    pmiN31: TTntMenuItem;
    pmiN32: TTntMenuItem;
    pmiDeleteTP: TTntMenuItem;
    pmiMemoSubPasteTP: TTntMenuItem;
    pmiMemoSubCopyTP: TTntMenuItem;
    pmiMemoSubCutTP: TTntMenuItem;
    ChangeFpsCinemaToTrueCinema: TTntMenuItem;
    ChangeFpsTrueCinemaToCinema: TTntMenuItem;
    ChangeFpsTrueCinemaToNtsc: TTntMenuItem;
    ChangeFpsNtscToTrueCinema: TTntMenuItem;
    tntmntmZipSubtitle1: TTntMenuItem;
    ActionZipSubtitle: TTntAction;
    pmUndoTP: TTntMenuItem;
    N31: TTntMenuItem;
    MenuItemGooglePage: TTntMenuItem;
    chkFastSmartWavCursor: TTntCheckBox;
    ActionSaveSelectedAs: TTntAction;
    tntmntmN32: TTntMenuItem;
    pmiSaveSelectedAs: TTntMenuItem;
    TabSheetSmartDesynch: TTabSheet;
    TntSpeedButtonResynchToolsSetPos: TTntSpeedButton;
    TntSpeedButtonResynchToolsDelPos: TTntSpeedButton;
    TntSpeedButtonResynchToolsReset: TTntSpeedButton;
    TntSpeedButtonResynchShowHide: TTntSpeedButton;
    ActionResynchShowHide: TTntAction;
    N32: TTntMenuItem;
    SubMenuCustomDictionary: TTntMenuItem;
    MenuCustomDictionaryCopyToClipboard: TTntMenuItem;
    MenuCustomDictionaryPasteFromClipboard: TTntMenuItem;
    MenuCustomDictionaryAppendFromClipboard: TTntMenuItem;
    TimerSubtitlePreview: TTimer;
    RichEditUrbanDictionary: TTntRichEdit;
    PanelUrbanDictionaryHalf: TPanel;
    N33: TTntMenuItem;
    Checkerrors1: TTntMenuItem;
    MenuItemRemoveTextForHi: TTntMenuItem;
    ActionFixCommonErrors: TTntAction;
    ActionRemoveTextForHi: TTntAction;
    MenuItemFixCommonErrors: TTntMenuItem;
    MenuItemSEFix: TTntMenuItem;
    pmiWrapAroundSC: TMenuItem;
    ActionWrapAroundSC: TTntAction;
    procedure FormCreate(Sender: TObject);
    procedure bttVideoAlwaysOnTopClick(Sender: TObject);

    procedure WAVDisplayer1CursorChange(Sender: TObject);
    procedure WAVDisplayer1PlayCursorChange(Sender: TObject);
    procedure WAVDisplayer1SelectionChange(Sender: TObject);
    procedure WAVDisplayer1ViewChange(Sender: TObject);
    procedure WAVDisplayer1SelectedRange(Sender: TObject; SelectedRange : TRange; IsDynamic : Boolean);
    procedure WAVDisplayer1SelectedRangeChange(Sender: TObject);
    procedure WAVDisplayer1SelectedRangeChanged(Sender: TObject;
      OldStart, OldStop : Integer; NeedSort : Boolean);
    procedure WAVDisplayer1AutoScrollChange(Sender: TObject);
    procedure WAVDisplayPopup_DeleteRange(Sender: TObject);
    procedure WAVDisplayer1StartPlaying(Sender: TObject);
    procedure WAVDisplayer1KaraokeChanged(Sender: TObject;
        Range : TRange; SubTimeIndex, OldTime : Integer);
    procedure WAVDisplayer1SelectedKaraokeRange(Sender: TObject;
        Range : TRange);
    procedure WAVDisplayer1CustomDrawRange(Sender: TObject; ACanvas: TCanvas; Range : TRange; Rect : TRect);
    procedure WAVDisplayer1RangeStartDblClick(Sender: TObject; Range : TRange);
    procedure WAVDisplayer1RangeStopDblClick(Sender: TObject; Range : TRange);
    procedure WAVDisplayer1UpdateColors(Sender: TObject);
    procedure vtvSubsListGetText(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
      var CellText: string);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure FormDestroy(Sender: TObject);
    procedure MemoSubtitleTextChange(Sender: TObject);
    procedure MemoSubtitleVOChange(Sender: TObject);
    procedure vtvSubsListDblClick(Sender: TObject);
    procedure ActionZoomInExecute(Sender: TObject);
    procedure ActionZoomOutExecute(Sender: TObject);
    procedure ActionZoomSelectionExecute(Sender: TObject);
    procedure ActionZoomAllExecute(Sender: TObject);
    procedure ActionPlayExecute(Sender: TObject);
    procedure ActionStopExecute(Sender: TObject);
    procedure ActionLoopExecute(Sender: TObject);
    procedure ActionExitExecute(Sender: TObject);
    procedure ActionNewProjectExecute(Sender: TObject);
    procedure ActionShowHideVideoExecute(Sender: TObject);
    procedure ActionOpenProjectExecute(Sender: TObject);
    procedure ActionFindExecute(Sender: TObject);
    procedure MemoSubtitleTextSelectionChange(Sender: TObject);
    procedure ActionSaveExecute(Sender: TObject);
    procedure ActionSaveAsExecute(Sender: TObject);
    procedure ActionProjectPropertiesExecute(Sender: TObject);
    procedure pmiSubListDeleteClick(Sender: TObject);
    procedure SubListPopupMenuPopup(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure WAVDisplayPopupMenuPopup(Sender: TObject);
    procedure ActionFindNextExecute(Sender: TObject);
    procedure TimerStatusBarMsgTimer(Sender: TObject);
    procedure MenuItemAboutClick(Sender: TObject);
    procedure chkAutoScrollWAVDispClick(Sender: TObject);
    procedure ActionCheckErrorsExecute(Sender: TObject);
    procedure ActionDelayExecute(Sender: TObject);
    procedure ActionShowErrorReportExecute(Sender: TObject);
    procedure ActionNextSubExecute(Sender: TObject);
    procedure ActionPreviousSubExecute(Sender: TObject);
    procedure vtvSubsListCompareNodes(Sender: TBaseVirtualTree; Node1,
      Node2: PVirtualNode; Column: TColumnIndex; var Result: Integer);
    procedure chkAutoScrollSubClick(Sender: TObject);
    procedure TimerAutoScrollSubTimer(Sender: TObject);
    procedure ActionGotoExecute(Sender: TObject);
    procedure MenuItemStartWebServerClick(Sender: TObject);
    procedure MenuItemStopWebServerClick(Sender: TObject);
    procedure ActionPreferencesExecute(Sender: TObject);
    procedure ActionCloseExecute(Sender: TObject);
    procedure ActionErrorPreferencesExecute(Sender: TObject);
    procedure ActionShowSuggestionsExecute(Sender: TObject);
    procedure MenuItemHelpIndexClick(Sender: TObject);
    procedure MenuItemHelpIndexWAVDisplayControlClick(Sender: TObject);
    procedure ActionInsertTextFileExecute(Sender: TObject);
    procedure ActionClearSelectionExecute(Sender: TObject);
    procedure Splitter1CanResize(Sender: TObject; var NewSize: Integer;
      var Accept: Boolean);
    procedure bttWorkingModeClick(Sender: TObject);
    procedure ActionLoopSelStartExecute(Sender: TObject);
    procedure ActionLoopSelEndExecute(Sender: TObject);
    procedure ActionAddSubtitleExecute(Sender: TObject);
    procedure ActionSetSubtitleTimeExecute(Sender: TObject);
    procedure ActionSetPlaybackRate80Execute(Sender: TObject);
    procedure ActionSetPlaybackRate90Execute(Sender: TObject);
    procedure ActionSetPlaybackRate100Execute(Sender: TObject);
    procedure ActionShiftStartPlus100Execute(Sender: TObject);
    procedure ActionShiftStartMinus100Execute(Sender: TObject);
    procedure ActionShiftStopPlus100Execute(Sender: TObject);
    procedure ActionShiftStopMinus100Execute(Sender: TObject);
    procedure ActionShiftStartPlus10Execute(Sender: TObject);
    procedure ActionShiftStartMinus10Execute(Sender: TObject);
    procedure ActionShiftStopPlus10Execute(Sender: TObject);
    procedure ActionShiftStopMinus10Execute(Sender: TObject);
    procedure ActionZoomVerticalExecute(Sender: TObject);
    procedure ActionShowHideTextPipeExecute(Sender: TObject);
    procedure ActionLoadTextPipeExecute(Sender: TObject);
    procedure ActionClearTextPipeExecute(Sender: TObject);
    procedure ActionSaveTextPipeAsExecute(Sender: TObject);
    procedure ActionAddSubFromPipeExecute(Sender: TObject);
    procedure MemoTextPipePopupMenuPopup(Sender: TObject);
    procedure ActionReplaceFromPipeExecute(Sender: TObject);
    procedure TimerAutoBackupTimer(Sender: TObject);
    procedure ActionDetachVideoExecute(Sender: TObject);
    procedure ActionShowHideLogsExecute(Sender: TObject);
    procedure vtvSubsListFocusChanged(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex);
    procedure ActionFixErrorMainExecute(Sender: TObject);
    procedure TntFormActivate(Sender: TObject);
    procedure MemoSubtitleTextMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ActionStartSubExecute(Sender: TObject);
    procedure ActionStopSubExecute(Sender: TObject);
    procedure ActionStopAndStartSubExecute(Sender: TObject);
    procedure TntFormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure TntFormKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ActionInsertKaraokeMarkerExecute(Sender: TObject);
    procedure pmiCreateKaraokeClick(Sender: TObject);
    procedure pmiClearKaraokeClick(Sender: TObject);
    procedure ActionShowStartFrameExecute(Sender: TObject);
    procedure ActionShowStopFrameExecute(Sender: TObject);
    procedure ActionShowFrameAtCursorExecute(Sender: TObject);
    procedure ActionExportToWAVExecute(Sender: TObject);
    procedure ActionPlaySelStartExecute(Sender: TObject);
    procedure ActionPlaySelEndExecute(Sender: TObject);
    procedure ActionPlaceKaraokeCursorsAtEndExecute(Sender: TObject);
    procedure ActionPlayToEndExecute(Sender: TObject);
    procedure ActionPlay1sBeforeExecute(Sender: TObject);
    procedure ActionSelectNextSubExecute(Sender: TObject);
    procedure ActionSelectPreviousSubExecute(Sender: TObject);
    procedure PanelVideoResize(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure EnforceVideoPanelWidth;
    procedure EdgeBrowserWordReferenceCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
    procedure EdgeBrowserWordReferenceNavigationCompleted(Sender: TCustomEdgeBrowser;
      IsSuccess: Boolean; WebErrorStatus: TOleEnum);
    procedure EdgeBrowserWordReferenceNewWindowRequested(Sender: TCustomEdgeBrowser;
      Args: TNewWindowRequestedEventArgs);
    procedure EdgeBrowserGlosbeCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
    procedure EdgeBrowserGlosbeNavigationCompleted(Sender: TCustomEdgeBrowser;
      IsSuccess: Boolean; WebErrorStatus: TOleEnum);
    procedure EdgeBrowserGlosbeNewWindowRequested(Sender: TCustomEdgeBrowser;
      Args: TNewWindowRequestedEventArgs);
    procedure EdgeBrowserAINavigationCompleted(Sender: TCustomEdgeBrowser;
      IsSuccess: Boolean; WebErrorStatus: TOleEnum);
    procedure InjectUniformScrollbarCSS(Browser: TCustomEdgeBrowser);
    procedure HideCommonAdBanners(Browser: TCustomEdgeBrowser);
    procedure RegisterAdBlockFilters(Browser: TCustomEdgeBrowser);
    procedure EdgeBrowserAdBlockResourceRequested(Sender: TCustomEdgeBrowser;
      Args: TWebResourceRequestedEventArgs);
    procedure NavigateWordReference(const URL: WideString);
    procedure NavigateGlosbe(const URL: WideString);
    procedure ActionSetSubtitleStartTimeExecute(Sender: TObject);
    procedure ActionSetSubtitleStopTimeExecute(Sender: TObject);
    procedure ActionSetSubtitleStopTimeAndGoToNextExecute(Sender: TObject);
    procedure cbStylesSelect(Sender: TObject);
    procedure cbThemeSelect(Sender: TObject);
    procedure ActionStylesExecute(Sender: TObject);
    procedure ActionSetPlaybackRate70Execute(Sender: TObject);
    procedure ActionSetPlaybackRate60Execute(Sender: TObject);
    procedure ActionPauseExecute(Sender: TObject);
    procedure ActionToggleTimingModeExecute(Sender: TObject);
    procedure tbVolumeChange(Sender: TObject);
    procedure ActionSetEditorFocusExecute(Sender: TObject);
    procedure ActionSetEditorFocusAndSelectExecute(Sender: TObject);
    procedure ActionNextErrorExecute(Sender: TObject);
    procedure ActionUndoExecute(Sender: TObject);
    procedure ActionRedoExecute(Sender: TObject);
    procedure PanelVideoDblClick(Sender: TObject);
    procedure ActionWAVDisplayScrollRightExecute(Sender: TObject);
    procedure ActionWAVDisplayScrollLeftExecute(Sender: TObject);
    procedure ActionShowHideSceneChangeExecute(Sender: TObject);
    procedure vtvSubsListBeforeCellPaint(Sender: TBaseVirtualTree;
      TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
      CellPaintMode: TVTCellPaintMode; CellRect: TRect; var ContentRect: TRect);
    procedure ActionTextItalicExecute(Sender: TObject);
    procedure ActionTextBoldExecute(Sender: TObject);
    procedure ActionTextUnderlineExecute(Sender: TObject);
    procedure ActionTextColorExecute(Sender: TObject);
    procedure ActionTextSizeExecute(Sender: TObject);
    procedure ActionStripTagsExecute(Sender: TObject);
    procedure ActionMergeExecute(Sender: TObject);
    procedure ActionSplitAtCursorExecute(Sender: TObject);
    procedure pmiToggleColumn(Sender: TObject);
    procedure vtvSubsListPaintText(Sender: TBaseVirtualTree;
      const TargetCanvas: TCanvas; Node: PVirtualNode;
      Column: TColumnIndex; TextType: TVSTTextType);
    procedure ActionOpenProjectFolderExecute(Sender: TObject);
    procedure ActionPlay1sBeforeToEndExecute(Sender: TObject);
    procedure ActionDeleteSceneChangeExecute(Sender: TObject);
    procedure ActionReloadExecute(Sender: TObject);
    procedure ActionMergeWithPreviousExecute(Sender: TObject);
    procedure ActionMergeWithNextExecute(Sender: TObject);
    procedure ActionMergeDialogExecute(Sender: TObject);
    procedure ActionFixSelectedErrorsExecute(Sender: TObject);
    procedure ActionMergeOnOneLineExecute(Sender: TObject);
    procedure ActionLoadPresetsExecute(Sender: TObject);
    procedure ActionCopyExecute(Sender: TObject);
    procedure ActionCopyUpdate(Sender: TObject);
    procedure ActionShowSilentZonesExecute(Sender: TObject);
    procedure ActionLiveSpellCheckExecute(Sender: TObject);
    procedure MemoSubPopupMenuPopup(Sender: TObject);
    procedure MenuItemGetMoreDictionariesClick(Sender: TObject);
    procedure ActionSpellCheckExecute(Sender: TObject);
    procedure ActionSpellCheckUpdate(Sender: TObject);
    procedure ActionInsertSceneChangeExecute(Sender: TObject);
    procedure ActionPasteExecute(Sender: TObject);
    procedure ActionPasteUpdate(Sender: TObject);
    procedure ActionPasteAtCursorExecute(Sender: TObject);
    procedure ActionToggleVOExecute(Sender: TObject);
    procedure ActionShowHideSubsExecute(Sender: TObject);
    procedure ActionTranslationTemplateExecute(Sender: TObject);
    //procedure bttFastSmartWavCursorClick(Sender: TObject);
    procedure SpeedButtonUpQuickSilentZoneClick(Sender: TObject);
    procedure ComboBoxSilentZoneSelect(Sender: TObject);
    procedure PageQuickSmartSilentZonePanelsChange(Sender: TObject);
    procedure MemoSubtitleVOSelectionChange(Sender: TObject);
    procedure PageControlMainChange(Sender: TObject);
    procedure SplitterWordReferenceHalfMoved(Sender: TObject);
    procedure SplitterGlosbeHalfMoved(Sender: TObject);
    procedure SplitterChatAPIHalfMoved(Sender: TObject);
    procedure SplitterChatAIHalfMoved(Sender: TObject);
    procedure ButtonAskAIClick(Sender: TObject);
    procedure ComboBoxChatAIProviderChange(Sender: TObject);
    procedure EdgeBrowserAICreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
    procedure MemoTextPipeSelectionChange(Sender: TObject);
    procedure MemoTextPipeEnter(Sender: TObject);
    procedure MemoSubtitleVOEnter(Sender: TObject);
    procedure CursorPosPanelWndProc(var Msg: TMessage);
    procedure vtvSubsListHeaderDragged(Sender: TVTHeader;
      Column: TColumnIndex; OldPosition: Integer);
    procedure vtvSubsListHeaderColumnWidthTracking(Sender: TVTHeader;
      Column: TColumnIndex; Shift: TShiftState; var TrackPoint: TPoint;
      P: TPoint; var Allowed: Boolean);
    procedure ActionDelaySynchToCursorExecute(Sender: TObject);
    procedure ActionDelayMoveNegative50Execute(Sender: TObject);
    procedure ActionDelayMoveNegative10Execute(Sender: TObject);
    procedure ActionDelayMoveNegative200Execute(Sender: TObject);
    procedure ActionDelayMoveNegative100Execute(Sender: TObject);
    procedure ActionDelayMovePositive10Execute(Sender: TObject);
    procedure ActionDelayMovePositive50Execute(Sender: TObject);
    procedure ActionDelayMovePositive100Execute(Sender: TObject);
    procedure ActionDelayMovePositive200Execute(Sender: TObject);
    procedure MemoSubtitleVOMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MemoSubtitleVOMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure MemoTextPipeMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure MemoTextPipeMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ActionScrollTextPipeDownExecute(Sender: TObject);
    procedure ActionScrollTextPipeUpExecute(Sender: TObject);
    procedure SpeedButtonGoCurrentSilentZoneClick(Sender: TObject);
    procedure ActionMoveForwardToClosestSilentZoneExecute(Sender: TObject);
    procedure ActionMoveBackwardToClosestSilentZoneExecute(
      Sender: TObject);
    procedure ActionShiftForwardWaveFormExecute(Sender: TObject);
    procedure ActionShiftBackwardWaveFormExecute(Sender: TObject);
    procedure ChangeFpsCinemaToPalClick(Sender: TObject);
    procedure ChangeFpsPalToCinemaClick(Sender: TObject);
    procedure ActionResynchToolsSetPosExecute(Sender: TObject);
    procedure ActionResynchToolsDelPosExecute(Sender: TObject);
    procedure ActionResynchToolsResetExecute(Sender: TObject);
    procedure ChangeFpsCinemaToNtscClick(Sender: TObject);
    procedure ChangeFpsNtscToCinemaClick(Sender: TObject);
    procedure ChangeFpsPalToNtscClick(Sender: TObject);
    procedure ChangeFpsNtscToPalClick(Sender: TObject);
    procedure ActionTextBottomLeftExecute(Sender: TObject);
    procedure ActionTextBottomMiddleExecute(Sender: TObject);
    procedure ActionTextBottomRightExecute(Sender: TObject);
    procedure ActionTextTopLeftExecute(Sender: TObject);
    procedure ActionTextTopMiddleExecute(Sender: TObject);
    procedure ActionTextTopRightExecute(Sender: TObject);
    procedure ActionTextMiddleLeftExecute(Sender: TObject);
    procedure ActionTextMiddleRightExecute(Sender: TObject);
    procedure ActionTextMiddleMiddleExecute(Sender: TObject);
    procedure pmiMemoSubtitleCopyVOToSubtitleTextClick(Sender: TObject);
    procedure pmiWAVDispCreateFromVOClick(Sender: TObject);
    procedure ActionMouseAntiOverlappingExecute(Sender: TObject);
    procedure edThresholdChange(Sender: TObject);
    procedure edDurationChange(Sender: TObject);
    procedure edMinimunBetweenZonesChange(Sender: TObject);
    procedure ActionRangeStopDblClickExecute(Sender: TObject);
    procedure ActionRangeStartDblClickExecute(Sender: TObject);
    procedure MenuItemSetVideoResolutionAdd50PercClick(Sender: TObject);
    procedure MenuItemSetVideoResolutionAdd25PercClick(Sender: TObject);
    procedure MenuItemSetVideoResolutionNormalClick(Sender: TObject);
    procedure MenuItemSetVideoResolutionTo50PercClick(Sender: TObject);
    procedure MenuItemSetVideoResolutionTo75PercClick(Sender: TObject);
    procedure MenuItemSetVideoResolutionTo33PercClick(Sender: TObject);
    procedure MenuItemSetVideoResolutionTo25PercClick(Sender: TObject);
    procedure ActionDiffSubFilesExecute(Sender: TObject);
    procedure ChangeFpsTrueCinemaToPalClick(Sender: TObject);
    procedure ChangeFpsPalToTrueCinemaClick(Sender: TObject);
    procedure MenuItemKeepDurationIntactClick(Sender: TObject);
    procedure LabelSelBeginClick(Sender: TObject);
    procedure LabelSelEndClick(Sender: TObject);
    procedure LabelSelLenghtClick(Sender: TObject);
    procedure extinlowercaseClick(Sender: TObject);
    procedure extinuppercaseClick(Sender: TObject);
    procedure extinuppercaseFirstLetterClick(Sender: TObject);
    procedure TimerChkUpdatesTimer(Sender: TObject);
    procedure MenuItemUpdateClick(Sender: TObject);
    procedure MenuItemCheckUpdatesClick(Sender: TObject);
    procedure ChangeFpsCinemaToTrueCinemaClick(Sender: TObject);
    procedure ChangeFpsTrueCinemaToCinemaClick(Sender: TObject);
    procedure ChangeFpsTrueCinemaToNtscClick(Sender: TObject);
    procedure ChangeFpsNtscToTrueCinemaClick(Sender: TObject);
    procedure ActionZipSubtitleExecute(Sender: TObject);
    procedure pmUndoTPClick(Sender: TObject);
    procedure MenuItemGooglePageClick(Sender: TObject);
    procedure ActionSaveSelectedAsExecute(Sender: TObject);
    procedure MenuItemSplitSubtitleClick(Sender: TObject);
    procedure ActionResynchShowHideExecute(Sender: TObject);
    procedure MenuCustomDictionaryCopyToClipboardClick(Sender: TObject);
    procedure MenuCustomDictionaryPasteFromClipboardClick(Sender: TObject);
    procedure MenuCustomDictionaryAppendFromClipboardClick(
      Sender: TObject);
    procedure SubMenuCustomDictionaryClick(Sender: TObject);
    procedure TimerSubtitlePreviewTimer(Sender: TObject);
    procedure ActionFixCommonErrorsExecute(Sender: TObject);
    procedure ActionRemoveTextForHiExecute(Sender: TObject);
    procedure MenuItemSEFixClick(Sender: TObject);
    procedure ActionWrapAroundSCExecute(Sender: TObject);

  private

    { Private declarations }
    WAVDisplayer : TWAVDisplayer;
    // FEATURE: ANSI save safety net - see EncodeSubtitleAnsi/SaveSubtitles.
    FAnsiSaveDataLoss : Boolean;
    FLastAnsiFallbackNoticeTick : Cardinal;
    FLastAnsiFallbackLoggedFile : WideString;
    // FEATURE: the Delay window remembers its last "Apply to" range (All /
    // From cursor) and shift type - saved in the ini, see ActionDelayExecute.
    FDelayLastApplyTo : Integer;
    FDelayLastShiftType : Integer;
    // FEATURE: "Extract precise scene changes..." - created in code (no
    // .dfm change), see CreateExtractPreciseSCMenuItems.
    pmiExtractPreciseSC : TTntMenuItem;
    MenuItemExtractPreciseSC : TTntMenuItem;
    MenuItemCurrentSettings : TTntMenuItem;
    pmiFindSCInSelection : TTntMenuItem;
    // Fork: Checks menu items created in code (see CreateChecksMenuItems).
    MenuItemChecksDetectSC : TTntMenuItem;
    MenuItemCleanSdhVO : TTntMenuItem;
    // Fork: AI tab additions, created in code (see CreateAIControls).
    ComboBoxAITask : TComboBox;
    PanelAIProposals : TPanel;
    ListBoxAIProposals : TListBox;
    ButtonAIApply : TTntButton;
    FAIProposalNode : PVirtualNode;
    // Fork: the AI panel on the right of the list (see CreateAISidePanel).
    PanelAISide : TPanel;
    SplitterAISide : TSplitter;
    ButtonAIGetContext : TTntButton;
    ButtonAIContextOpen : TTntButton;
    EditAIInstruction : TEdit;
    MenuItemAI : TTntMenuItem;
    MenuItemAIShowPanel : TTntMenuItem;
    FAIBusy : Boolean;
    FAIContextHint : string;
    FAIModelUsed : string;  // FEATURE: "claude-opus-5-5 (Claude Code)", '' = not known
    // FEATURE: "No VO (sign/caption)" - created in code (no .dfm change),
    // see CreateNoVOMenuItems.
    pmiMemoSubtitleVONoVO : TTntMenuItem;
    pmiSubListNoVO : TTntMenuItem;
    // FEATURE: "Suggest Translation" in the translation field's right-click
    // menu (Antonis+Trias, 12/11/2026) -- see RebuildSuggestTranslationMenu.
    pmiMemoSubSuggestTranslation : TTntMenuItem;
    FSuggestSelStart : Integer;     // selection at the moment the menu opened
    FSuggestRawOffset, FSuggestRawLength : Integer;   // within that selection
    FSuggestCoreOffset, FSuggestCoreLength : Integer; // same, punctuation dropped
    FSuggestTexts : array of WideString;   // indexed by the menu item's Tag
    FSuggestUseCore : array of Boolean;
    // FEATURE: "Translate with CrispASR..." (Antonis+Trias, 12-13/11/2026)
    // -- see pmiCrispASRTranslateClick. Captured when the menu opens: the
    // trimmed selection, or the whole subtitle when nothing is selected,
    // and the field's whole text, to check it did not change meanwhile.
    FCrispSourceText : WideString;
    FCrispWholeSubtitle : Boolean;
    FCrispFieldText : WideString;
    // Debug log (Preferences, see DebugLogUnit).
    FDiagHeapTimer : TTimer;
    FDiagPrevActionExecute : TActionEvent;
    FDiagPrevActiveFormChange : TNotifyEvent;
    FDiagPrevOnException : TExceptionEvent;
    // Non-modal, reused singleton (Antonis+Trias, 29/8/2026, Option A):
    // opening Nomenclature again while one is already open brings the SAME
    // window forward instead of creating a second one. Nil until first
    // opened; stays alive (hidden, not freed) if the user closes it with X
    // -- see FNomenclatureForm's OnClose handling in
    // TMNomenclatureFormUnit.pas.
    FNomenclatureForm : TTMNomenclatureForm;
    // Same singleton pattern as FNomenclatureForm -- see the comment
    // above it. Terminology behaves the same way (series required);
    // Toponyms has no series concept at all, see OpenToponymsForm.
    FTerminologyForm : TTMTerminologyForm;
    FToponymsForm : TTMToponymsForm;
    // Translation Memory window (Antonis, 25/11/2026) -- same singleton
    // pattern as FNomenclatureForm.
    FMemoryForm : TTMMemoryForm;
    // Moved here from the .dfm-backed component section above (Antonis,
    // 15/9/2026, all 4 TM buttons -- ButtonTMToponyms/ButtonTMTerminology
    // first, ButtonTMCompletion/ButtonTMNomenclature added the same way
    // shortly after, once the same "no corresponding component" prompt
    // showed up for them too): all 4 are created dynamically in
    // InitTMToolsPanel, never placed in the .dfm, so leaving them in
    // that section made the Form Designer flag them every time the form
    // is opened in Design view. Fields down here aren't checked against
    // the .dfm, so the prompt stops appearing.
    ButtonTMCompletion : TButton;
    ButtonTMNomenclature : TButton;
    ButtonTMToponyms : TButton;
    ButtonTMTerminology : TButton;
    // TM and Auto Translate (Antonis, 25/11/2026), created the same way.
    ButtonTMMemory : TButton;
    ButtonTMAutoTranslate : TButton;
    TimerWavRedrawRetry : TTimer;
    TimerWavRedrawRetryCount : Integer;
    TimerThemeSortRetry : TTimer;
    TimerThemeSortRetryCount : Integer;
    FThemeSortPreservedRange : TSubtitleRange;
    // TEMP/FEATURE: see SetDelayIconForTheme. Captured once, the first
    // time the icon needs recoloring, straight from ImageList1 as it
    // ships (white) - every subsequent theme switch derives from this,
    // rather than from whatever ImageList1 was last swapped to.
    FDelayIconOriginal : TBitmap;
    FChatAIBrowserLoaded : Boolean;
    FChatAILoadedProviderIndex : Integer;
    FChatAIPendingPrompt : WideString;
    // Swallows WM_ERASEBKGND specifically for plCursorPos (see
    // CursorPosPanelWndProc below) -- the panel's own DoubleBuffered
    // paint already redraws its full client rect every time, so the
    // separate erase-then-redraw step Windows normally does first for a
    // bevelled TPanel is pure flicker with no visual purpose here.
    FOldCursorPosWndProc : TWndMethod;
    FWordReferencePendingURL : WideString;
    FGlosbePendingURL : WideString;
    SubRangeFactory : TSubtitleRangeFactory;
    PeakCreationProgressForm : TPeakCreationProgressForm;
    AudioOnlyRenderer : TDShowRenderer;
    SearchNodeIndex : Integer;
    SearchPos, SearchPosVo : Integer;
    SearchItem : ^TTntRichEdit;
    SearchItemPos : Integer;
    OldAutoScrollIdx : Integer;

    Server : THTTPServer;
    ServerRootDir : string;

    MRUList : TMRUList;

    Swapped : Boolean;
    PlayingMode : TPlayingModeType;
    ShowingVideo : Boolean;
    FormHasBeenActivated : Boolean;
    ShowingSubs : Boolean;

    StartSubtitleTime : Integer;
    ToggleStartSubtitleTime : Integer;
    SubtitleFileHeader : WideString;
    SubtitleFileFooter : WideString;
    // FIX: the "Comment:" lines of a loaded .ass / .ssa, written back on save
    SubtitleFileComments : WideString;
    VideoPreviewNeedSubtitleUpdate : Boolean;
    DisableVideoUpdatePreview : Boolean;

    StatusBarPrimaryText : WideString;
    StatusBarSecondaryText : WideString;

    GeneralJSPlugin : TSimpleJavascriptWrapper;

    UndoStack : TObjectStack;
    RedoStack : TObjectStack;
    // Used only during fix error
    UndoableMultiChangeTask : TUndoableMultiChangeTask;

    PrefFormInitialized : Boolean;

    StartupShowVideo, StartupDetachVideo : Boolean;

    StartupDictionary : WideString;

    HiddenByUserCoreColumnsList : TStrings;
    // Symmetric counterpart to HiddenByUserCoreColumnsList: some core
    // columns (VO/Other, Override) start hidden by default, so "user showed
    // it" needs its own list -- HiddenByUserCoreColumnsList only ever
    // records exceptions to a visible-by-default assumption, it has no way
    // to represent "user turned on a normally-hidden column".
    ShownByUserCoreColumnsList : TStrings;
    // The subtitle currently shown in MemoSubtitleVO -- set at the top of
    // every UpdateMemoVO call. Needed because two independent things can
    // drive what's displayed there (vtvSubsList.FocusedNode from the grid,
    // or WAVDisplayer.SelectedRange from the waveform) and they don't
    // always agree on the same subtitle. MemoSubtitleVOChange must write
    // the user's edit back to whichever one is actually on screen, not
    // blindly assume it's always the grid's FocusedNode.
    FVOMemoNodeData : PTreeData;

    WavDisplayerCursorPos : Integer;

    FZoneList : TObjectList;

    MouseLeftButtonIsUpOnMemoSubtitleVO : boolean;
    SaveSelectionForMemoSubtitleVO : WideString;
    SaveCompleteSelectionForMemoSubtitleVO : WideString;

    MouseLeftButtonIsUpOnMemoTextPipe : boolean;
    SaveSelectionForMemoTextPipe : WideString;
    SaveCompleteSelectionForMemoTextPipe : WideString;

    LastCursorPositionOnPause : Integer;

    CurrentMemoSubtitleTextSelectionOn : Boolean;

    procedure InitVTV;
    procedure InitTMToolsPanel;
    procedure ButtonTMCompletionClick(Sender: TObject);
    // Completion status (Antonis+Trias, 14/11/2026) -- see UpdateTMCompletionStatus.
    function GetTMPair(NodeData : PTreeData; out SourceText, TranslatedText : WideString) : Boolean;
    procedure UpdateTMCompletionStatus;
    procedure cbTMSeriesChange(Sender: TObject);
    procedure MenuItemTMCompletionHistoryClick(Sender: TObject);
    procedure StatusBarPanelTMDblClick(Sender: TObject);
    procedure ButtonTMSeriesAddClick(Sender: TObject);
    procedure ButtonTMNomenclatureClick(Sender: TObject);
    procedure OpenNomenclatureForm(const PrefilledSearchText : WideString);
    procedure NomenclatureFormClose(Sender: TObject; var Action: TCloseAction);
    procedure pmiMemoSubtitleVOAddToNomenclatureClick(Sender: TObject);
    procedure ButtonTMTerminologyClick(Sender: TObject);
    procedure OpenTerminologyForm(const PrefilledSearchText : WideString);
    procedure TerminologyFormClose(Sender: TObject; var Action: TCloseAction);
    procedure pmiMemoSubtitleVOAddToTerminologyClick(Sender: TObject);
    procedure ButtonTMToponymsClick(Sender: TObject);
    procedure OpenToponymsForm(const PrefilledSearchText : WideString);
    procedure ToponymsFormClose(Sender: TObject; var Action: TCloseAction);
    procedure pmiMemoSubtitleVOAddToToponymsClick(Sender: TObject);
    procedure ButtonTMMemoryClick(Sender: TObject);
    procedure OpenMemoryForm;
    procedure MemoryFormClose(Sender: TObject; var Action: TCloseAction);
    procedure MenuItemTMImportClick(Sender: TObject);
    procedure ExportTMTableViaDialog(const TableName, DefaultFilename : WideString);
    procedure MenuItemTMExportAllBaseClick(Sender: TObject);
    procedure MenuItemTMExportNomenclatureClick(Sender: TObject);
    procedure MenuItemTMExportToponymsClick(Sender: TObject);
    procedure MenuItemTMExportTerminologyClick(Sender: TObject);
    procedure MenuItemTMExportSeriesClick(Sender: TObject);
    procedure RefreshTMSeriesDropdown;
    procedure InitVTVExtraColumns;
    procedure EnableControl(Enable : Boolean);
    procedure EnableFpsMenu(Enable : Boolean);
    procedure EnableStyleControls(Enable : Boolean);
    procedure LoadSubtitles(Filename: WideString; var IsUTF8 : Boolean);
    procedure LoadVO(Filename: WideString);
    procedure SaveSubtitles(Filename: WideString; PreviousFilename : WideString;
      InUTF8 : Boolean; BackupOnly : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
    procedure SaveProject(Project : TVSSProject; SilentSave : Boolean);
    procedure LoadVOOverridesFile(SrtFilename : WideString);
    procedure SaveVOOverridesFile(SrtFilename : WideString);
    procedure UpdateLinesCounter;
    function CheckSubtitlesAreSaved : Boolean;
    procedure SaveProjectStateSilently;
    procedure UpdateDetachedVideoTopMost;
    procedure UpdateVideoAlwaysOnTopIcon;
    procedure UpdateShowHideVideoIcon;
    procedure PopulateThemeControls;
    function GetThemeDisplayName(const RealName : WideString) : WideString;
    function GetThemeRealName(const DisplayName : WideString) : WideString;
    procedure ApplyTheme(const AStyleName : WideString);
    // TEMP/FEATURE: legacy ImageList1 index 20 (used by ActionDelaySynchToCursor
    // and ActionDelay - the "Align entries to the cursor" toolbar icon) predates
    // the VirtualImageList/ImageCollection system and was hand-made white for
    // dark-theme visibility only. This recolors it in place for light themes -
    // see SetDelayIconForTheme's implementation for details.
    procedure SetDelayIconForTheme(DarkTheme : Boolean);
    procedure MenuItemThemeClick(Sender: TObject);
    procedure TimerWavRedrawRetryTimer(Sender: TObject);
    procedure TimerThemeSortRetryTimer(Sender: TObject);
    procedure SyncBrowserPanelWidth(NewWidth : Integer);

    procedure WAVDisplayer1OnPeakFileCreation(Sender: TObject;
      EventType : TPeakFileCreationEventType; Param : Integer);
    procedure CurrentProjectOnDirtyChange(Sender : TObject);
    procedure CurrentProjectOnDirtySet(Sender: TObject);

    procedure FullSortTreeAndSubList;

    procedure OnRecentMenuItemClick(Sender : TObject);
    procedure SetShortcut(TimingMode : Boolean);

    procedure OffsetCurrentSubtitleStartTime(Offset : Integer);
    procedure OffsetCurrentSubtitleStopTime(Offset : Integer);

    function ColorizeOrDeleteTextPipe : TUndoableTask;
    procedure LoadColumnsSettings(IniFile : TIniFile);
    procedure EnforceSubsListColumnsTotalWidth;
    procedure ApplyMiscSettings;
    procedure ApplyMouseSettings;
    procedure ApplyAutoBackupSettings;
    procedure UpdateVideoRendererWindow;
    procedure ApplyFontSettings;
    procedure AutoFitSubsListColumns;

    procedure OnSubtitleRangeJSWrapperChangeStart(Sender : TSubtitleRangeJSWrapper;
      SubtitleRange : TSubtitleRange; NewValue : Integer);
    procedure OnSubtitleRangeJSWrapperChangeStop(Sender : TSubtitleRangeJSWrapper;
      SubtitleRange : TSubtitleRange;  NewValue : Integer);
    procedure OnSubtitleRangeJSWrapperChangeText(Sender : TSubtitleRangeJSWrapper;
      SubtitleRange : TSubtitleRange; NewValue : WideString);

    procedure SaveSubtitlesAsSRT(Filename, PreviousExt: WideString; InUTF8 : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
    procedure SaveSubtitlesAsSSA(Filename, PreviousExt: WideString; InUTF8 : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
    procedure SaveSubtitlesAsASS(Filename, PreviousExt: WideString; InUTF8 : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
    procedure SaveSubtitlesAsCUE(Filename: WideString; InUTF8 : Boolean; ExcludeUnselected : Boolean);
    procedure SaveSubtitlesAsTXT(Filename, PreviousExt: WideString; InUTF8 : Boolean; ExcludeUnselected : Boolean);
    procedure SaveSubtitlesAsCSV(Filename, PreviousExt: WideString; InUTF8 : Boolean; ExcludeUnselected : Boolean);
    procedure SelectPreviousSub;
    procedure SelectNextSub;
    function LoadVOSubs(Filename: WideString) : Boolean;
    function LoadSRT(Filename: WideString; var IsUTF8 : Boolean) : Boolean;
    function LoadASS(Filename: WideString; var IsUTF8 : Boolean; IsSSA : Boolean) : Boolean;
    procedure AdvanceToNextSubtitleAfterFocus;
    procedure SetFocusedSubtitleStopTime(Advance: Boolean; KeepStopIfSuperiorToCPSTarget : Boolean);
    procedure UpdateStylesComboboxFromSelection;
    procedure UpdateStylesComboBox;
    procedure UpdateVolume;
    procedure UpdateSubtitleForPreview(ForceUpdate: Boolean);
    procedure SetSubtitleStartTime(SetStopTime : Boolean);
    procedure Merge(MergeType : TMergeType; MergeRange : TMergeRange);

    function DetectCharsetDataLoss : Boolean;
    // FEATURE: ANSI code page used to WRITE subtitle files - the project's
    // target language one, the same the parsers use to READ them.
    function GetSubtitleAnsiCodePage : Cardinal;
    function EncodeSubtitleAnsi(const S : WideString) : AnsiString;
    procedure ReportAnsiSaveFallback(const Filename : WideString; BackupOnly : Boolean);

    procedure TagText(StartTag, StopTag : WideString); overload;
    procedure TagTextMemo(StartTag, StopTag : WideString);
    procedure TagTextLines(StartTag, StopTag : WideString);
    procedure TagText(TagType : TTagType); overload;

    // General JS plugins
    procedure CallJSOnSubtitleModification;
    procedure CallJSOnSelectedSubtitle;
    procedure GetCurrentPreviousNextSubtitles(CurrentNode : PVirtualNode; var CurrentSub,
      PreviousSub, NextSub : TSubtitleRange);
    procedure UpdateStatusBar;
    procedure OnJsSetStatusBarText(const Msg : WideString);

    procedure OnJavascriptAction(Sender : TObject);
    procedure UpdateAfterJSChange;
    procedure SortAfterJSChange(Task : TUndoableMultiChangeTask);

    // Undo/Redo stuff
    procedure PushUndoableTask(UndoableTask : TUndoableTask);
    procedure ClearStack(Stack : TObjectStack);

    procedure OnUndo(Sender: TTntRichEdit; UndoTask : TUndoableTask);

    procedure LoadPresetFile(Filename : WideString);
    procedure FillPresetsMenu;
    procedure OnManagePresetsMenuItemClick(Sender: TObject);
    procedure OnLoadPresetMenuItemClick(Sender: TObject);
    procedure OnClearPresetMenuItemClick(Sender: TObject);

    procedure OnSpellcheckLanguageMenuItemClick(Sender: TObject);
    procedure OnSpellcheckSuggestionMenuItemClick(Sender: TObject);
    procedure OnLoadDictionary(Sender: TObject);
    procedure OnLoadDictionaryTerminate(Sender: TObject);
    procedure OnSpellcheckAddToDictionaryMenuItemClick(Sender: TObject);
    procedure OnSpellcheckIgnoreMenuItemClick(Sender: TObject);

    procedure CloseProject;

    function GetTextPipeAutoOption : Integer;
    procedure SetTextPipeAutoOption(Option : Integer);

    function SearchMemo(FindText : WideString) : Boolean;
    function SearchSubtitles(FindText : WideString) : Boolean;
    function HighlightFindMatchOnNode(Node : PVirtualNode) : Boolean;
    procedure ReplaceTextMemo;
    procedure ReplaceTextSubs;
    function ReplaceAllTextMemo(FindText : WideString) : Integer;
    function ReplaceAllTextSubs(FindText : WideString) : Integer;

    procedure UpdateDurationWithSubOnly;

    procedure ShowColumn(Column : TVirtualTreeColumn; Show : Boolean = True; FromUser : Boolean = False);

    procedure MoveToFromCurrentToEnd(DelayToApply : integer; CheckOverlap : boolean; UpdateIconIndex : Integer);

    procedure FillZone(ZoneList : TList);

    procedure ChangeFps(FPSSource : double; FPSDestination : double);

    procedure ActionSubtitleEdit(RemoveTextForHiExecute, FixCommonErrorsExecute : boolean);

    function ClaudeJSONEscape(const S: WideString): WideString;
    function JSONExtractStringValue(const Raw: UTF8String; const Key: UTF8String; StartPos: Integer): UTF8String;
    function JSONUnescape(const S: UTF8String): UTF8String;
    function ClaudeBuildRequestBody(const Prompt: WideString): UTF8String;
    function ClaudeExtractResponseText(const RawResponse: UTF8String): WideString;
    function ClaudeAskForSuggestion(const APIKey: string; const CurrentText, PreviousText, NextText: WideString): WideString;
    function BuildAlternativesInstruction(Count: Integer; const LanguageName: WideString): WideString;
    function GetEffectiveLanguageInfo: TLanguageInfo;
    // FEATURE: exposes the effective target language code (e.g. 'it',
    // 'el') to the JS plugin bridge, via TVSSCoreEngineIntf - see
    // SubStructUnit.pas.
    function GetTargetLanguage : WideString;
    // Fork (Spirit): VSSCore.IsUnicode for JS plugins - see SubStructUnit.pas.
    function IsSubtitleUnicode : Boolean;
    // FEATURE: keeps the 'Fix typos' JS Tools menu item's Enabled state
    // in sync with the current project's target language - called
    // whenever that language could have changed (project loaded,
    // Project Properties edited).
    procedure UpdateFixTyposMenuState;
    procedure SyncDictionaryLanguagesToTarget;
    // Fork: spelling dictionary that goes with the language.
    function DictionaryForLanguage(const Code : String) : WideString;
    procedure SyncSpellDictionaryToLanguage(UsePresetDictionary : Boolean);
    function ChatGPTBuildRequestBody(const Prompt: WideString): UTF8String;
    function ChatGPTExtractResponseText(const RawResponse: UTF8String): WideString;
    function ChatGPTAskForSuggestion(const APIKey: string; const CurrentText, PreviousText, NextText: WideString): WideString;
    function GeminiBuildRequestBody(const Prompt: WideString): UTF8String;
    function GeminiExtractResponseText(const RawResponse: UTF8String): WideString;
    function GeminiAskForSuggestion(const APIKey: string; const CurrentText, PreviousText, NextText: WideString): WideString;
    procedure SetRichEditUnicodeText(RE: TTntRichEdit; const WS: WideString);
    function UTF8BytesToWideString(const B: UTF8String): WideString;

  private
    // FEATURE: "Lock video window with columns" - see SetVideoInColumns.
    FVideoInColumns : Boolean;
    FColumnsVideoWidth : Integer; // divider position chosen by the user (ini)
    FSubsListMinWidth : Integer;
    FVideoParkingWnd : HWND;
    PanelVideoColumns : TPanel;
    SplitterVideoColumns : TSplitter;
    MenuItemVideoInColumns : TTntMenuItem;
    VideoPanelsPopupMenu : TTntPopupMenu;
    pmiVideoPanelsLockInColumns : TTntMenuItem;
    // Same video, shown in the dictionary / AI tabs - see UpdateColumnsVideoHost.
    FTabVideoSheets : array[0..5] of TTabSheet;
    FTabVideoLeftPanels : array[0..5] of TPanel;
    FTabVideoSplitters : array[0..5] of TSplitter; // nil = the tab has none
    FTabVideoPanels : array[0..5] of TPanel;
    FTabsVideoLayoutApplied : Boolean;
    FSavedBrowserPanelWidth : Integer;
    FVideoBoundPanel : TPanel; // panel the video belongs in, "columns" mode
    FColumnsVideoWnd : HWND;   // window this mode last gave the video to
    // FEATURE: Split at cursor divides the text at the text cursor -
    // see GetSplitTextCaretPos. 0 = use the fixed line rule.
    FSplitTextPos : Integer;
    // FEATURE: Merriam-Webster dictionary tab - created in code (see
    // CreateMerriamWebsterTab), same layout/behaviour as the Glosbe tab.
    TabSheetMerriamWebster : TTabSheet;
    PanelMerriamWebsterHalf : TPanel;
    SplitterMerriamWebsterHalf : TSplitter;
    EdgeBrowserMerriamWebster : TEdgeBrowser;
    FMerriamWebsterPendingURL : WideString;
    // FEATURE: "Align VO to the cursor" - see ActionAlignVOToCursorExecute.
    ActionAlignVOToCursor : TTntAction;
    bttFastSmartWavCursorVO : TSpeedButton;
    // FEATURE: video from the right-click "Create new VSS project" (see
    // ProcessParams), used once by ActionNewProjectExecute.
    FNewProjectVideoFile : WideString;
    procedure CreateMerriamWebsterTab;
    procedure CreateAlignVOControls;
    procedure ActionAlignVOToCursorExecute(Sender : TObject);
    function BuildShiftedVOFile(const Filename : WideString; FromTimeMs, DelayMs : Integer;
      out OldBytes, NewBytes : TBytes; out ErrorMsg : WideString) : Boolean;
    function WriteVOFileBytes(const Filename : WideString;
      const ExpectedBytes, NewBytes : TBytes) : Boolean;
    procedure NavigateMerriamWebster(const Word : WideString);
    procedure EdgeBrowserMerriamWebsterCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
    procedure EdgeBrowserMerriamWebsterNavigationCompleted(Sender: TCustomEdgeBrowser;
      IsSuccess: Boolean; WebErrorStatus: TOleEnum);
    procedure EdgeBrowserMerriamWebsterNewWindowRequested(Sender: TCustomEdgeBrowser;
      Args: TNewWindowRequestedEventArgs);
    procedure SplitterMerriamWebsterHalfMoved(Sender: TObject);
    procedure BindColumnsVideoWindow(Wnd : HWND);
    function GetSplitTextCaretPos(SubRange : TSubtitleRange) : Integer;
    procedure CreateVideoInColumnsControls;
    // FIX: text sent to Chat AI / Chat API - see GetCurrentSubtitleContext.
    function FlattenTextForAI(const S : WideString) : WideString;
    function GetVOTextForAI(NodeData : PTreeData) : WideString;
    procedure CreateTabVideoPanels;
    function GetColumnsVideoRectInTab : TRect;
    procedure UpdateColumnsVideoHost(ForceHandle : Boolean);
    procedure RestoreTabsVideoLayout;
    procedure PanelVideoColumnsResize(Sender : TObject);
    procedure ShowColumnsVideoPanel(Show : Boolean);
    procedure GetColumnsVideoWidthRange(out MinWidth, MaxWidth : Integer);
    procedure UpdateColumnsVideoWidth;
    procedure UpdateVideoInColumnsMenus;
    procedure MenuItemVideoInColumnsClick(Sender : TObject);
    procedure VideoPanelsPopupMenuPopup(Sender : TObject);
    procedure SplitterVideoColumnsCanResize(Sender : TObject;
      var NewSize : Integer; var Accept : Boolean);
    procedure SplitterVideoColumnsMoved(Sender : TObject);
    procedure SubsListParentResize(Sender : TObject);
    procedure vtvSubsListColumnResize(Sender : TVTHeader; Column : TColumnIndex);
    procedure PanelVideoColumnsBeforeDestroyWnd(Sender : TObject);
    procedure PanelVideoColumnsAfterCreateWnd(Sender : TObject);

  public
    CurrentProject : TVSSProject;
    ConfigObject : TConfigObject;
    VideoRenderer : TDShowRenderer;
    FSpellChecker : THunspellChecker;

    { Public declarations }

    // FIX: False when the plugin is Italian-only (ITASA) and the effective
    // target language (GetTargetLanguage) is not Italian. Checked before
    // running a plugin's check or fix, and used by Preferences to grey it
    // (public, because PreferencesFormUnit.pas calls it).
    function IsPluginAllowedForProject(const PluginFilename : WideString) : Boolean;
    // Fork: the check of the target language (ITASA - Common errors in
    // Italian, the Greek check in Greek) is on: Typography does not run.
    // LangLineMax: the maximum per line of the check Line follows (ITASA -
    // Row splitter in Italian, the Greek check's line length in Greek), 0 if
    // none. ApplyPluginParams: the settings of a check before it runs, Line's
    // following that check.
    function LangBlocksTypography : Boolean;
    function LangLineMax : Integer;
    procedure ApplyPluginParams(JPlugin : TJavaScriptPlugin);
    // Fork: GetTargetLanguage, for the Preferences.
    function TargetLanguageCode : WideString;
    // FEATURE: "Current settings..." (File menu, see CurrentSettingsFormUnit):
    // one row per setting in use, "Group<TAB>Setting<TAB>Value<TAB>Origin".
    procedure GetCurrentSettings(Rows : TStrings);
    procedure ActionCurrentSettingsClick(Sender : TObject);

    // FEATURE: "Lock video window with columns" (public, because the
    // detached video window's right-click menu uses it too).
    procedure SetVideoInColumns(Enable : Boolean);
    property VideoInColumns : Boolean read FVideoInColumns;

    procedure ShowStatusBarMessage(const Text : WideString; const Duration : Integer = 4000);
    procedure SelectNode(Node : PVirtualNode);
    procedure SelectNodeFromTimestamps(Start, Stop : Integer);
    procedure SelectNodeAtIndex(Index : Integer);
    procedure StartStopServer(Stop : Boolean = False);
    procedure SaveSettings;
    procedure LoadSettings;
    procedure ShowPreferences(TabSheet : TTntTabSheet);
    procedure LoadVideoSceneChange;
    // FEATURE: precise scene change extraction for an open project, and the
    // fixed-interval keyframe (WEB-DL) check - see their implementation.
    procedure CreateExtractPreciseSCMenuItems;
    procedure ActionExtractPreciseSceneChangeClick(Sender : TObject);
    // Fork: "Detect scene changes..." and "Clean the SDH of the VO..." in
    // the Checks menu.
    procedure CreateChecksMenuItems;
    procedure CreateAIControls;
    function BuildAIPrompt(Task : Integer; out Prompt, ErrorText : WideString) : Boolean;
    procedure FillAIProposals(const Answer : WideString; Task : Integer);
    function AINonEndingWords : WideString;
    function AIDialogDash : WideString;
    function AITypographyRule : WideString;
    procedure ButtonAIApplyClick(Sender : TObject);
    procedure AskAIAgent;
    procedure CreateAISidePanel;
    procedure ApplyAISettings;
    procedure ApplyAIWebsiteTab;
    procedure SetAIPanelVisible(Show : Boolean);
    procedure MenuItemAIShowPanelClick(Sender : TObject);
    procedure MenuItemAISettingsClick(Sender : TObject);
    procedure MenuItemAIAskClick(Sender : TObject);
    procedure SplitterAISideMoved(Sender : TObject);
    procedure ComboBoxChatAPIProviderChangeAI(Sender : TObject);
    procedure EditAIInstructionKeyPress(Sender : TObject; var Key : Char);
    function AIContextFile : WideString;
    function AIReadContext : WideString;
    function AIAllSubtitles(VO : Boolean) : WideString;
    function AIModelLine : WideString;
    procedure RunAIRequest(const SystemPrompt, Prompt : WideString; AllowWeb : Boolean;
      TimeoutMs : Cardinal; const OnDone : TAIDoneProc);
    procedure ButtonAIGetContextClick(Sender : TObject);
    procedure ButtonAIContextOpenClick(Sender : TObject);
    function AISdhVOFile : WideString;
    function AISdhVOText(Start, Stop : Integer) : WideString;
    procedure ActionCleanSdhVOClick(Sender : TObject);
    // FEATURE: "No VO" override for on-screen signs/captions that have no
    // spoken VO - see IsNoVOOverride.
    function IsNoVOOverride(const S : WideString) : Boolean;
    procedure SetNoVOOverride(NodeData : PTreeData; NoVO : Boolean);
    procedure CreateNoVOMenuItems;
    procedure CreateSuggestTranslationMenu;
    procedure RebuildSuggestTranslationMenu;
    procedure pmiSuggestTranslationItemClick(Sender : TObject);
    procedure pmiCrispASRTranslateClick(Sender : TObject);
    procedure MemoSubtitleVOPopupMenuPopup(Sender : TObject);
    procedure pmiMemoSubtitleVONoVOClick(Sender : TObject);
    procedure pmiSubListNoVOClick(Sender : TObject);
    procedure MemoSubtitleVOExit(Sender : TObject);
    procedure vtvSubsListFreeNodeVO(Sender : TBaseVirtualTree; Node : PVirtualNode);
    // Debug log (Preferences, see DebugLogUnit).
    procedure DiagHeapTimerTimer(Sender : TObject);
    procedure DiagActionExecute(Action : TBasicAction; var Handled : Boolean);
    procedure DiagAppException(Sender : TObject; E : Exception);
    procedure DiagActiveFormChange(Sender : TObject);
    function CanExtractPreciseSceneChange(ShowMessages : Boolean) : Boolean;
    procedure RunPreciseSceneChangeExtraction(Method : Integer = -1);
    function AskSceneChangeMethod(const Msg, Title, NoCaption : WideString) : Integer;
    procedure RememberSceneChangeNo;
    procedure ActionFindSceneChangeInSelectionClick(Sender : TObject);
    function HasFixedKeyframeInterval(const SCArray : TIntegerDynArray; out IntervalMs : Integer) : Boolean;
    function AreKeyframesUnreliable(const SCArray : TIntegerDynArray; out Reason : WideString) : Boolean;
    procedure ClearVideoSceneChange;
    procedure LoadProject(Filename : WideString);
    procedure LoadVideoInfo(VideoFilename : WideString);
    procedure SwapSubList(SwapSizeAlso : Boolean = True);
    procedure FinishLoadSettings;
    procedure LoadAfterParamsSettings;
    function CanFixError(PluginFilename : WideString) : Boolean;
    procedure FixErrorInList(ErrorList : TList);
    function FixErrorDeleteTask : TUndoableDeleteTask;
    procedure RenameStyle(OldName, NewName : WideString);
    procedure CurrentProjectSetDirty;
    function GetVideoRendererFiltersList(list : TStrings) : Boolean;
    procedure SetStatusBarPrimaryText(const Text : WideString);
    procedure ProcessParams;
    procedure TurnOffVO;
    procedure TurnOnVO;
    procedure AdjustShowVO;
    function GetVOText(NodeData: PTreeData; Enhanced : Boolean) : WideString;
    function GetCurrentSubtitleContext(out CurrentText, PreviousText, NextText: WideString): Boolean;
    procedure InjectPromptIntoBrowser(Browser: TCustomEdgeBrowser; const Selector, PromptText: WideString);
    function GetChatAIProviderURL(ProviderIndex: Integer): WideString;
    function GetChatAIProviderSelector(ProviderIndex: Integer): WideString;
    procedure LoadOrInjectChatAI;
    procedure UpdateMemoVO(NodeData : PTreeData);

    function IsTimingMode : Boolean;
    function IsNormalMode : Boolean;

    procedure ApplyDelay(var Indexes : array of Integer;
      DelayInMs : Integer; DelayShiftType : TDelayShiftType);
    function AddSubtitle(StartTime, StopTime : Integer; Text : WideString; UpdateDisplay : Boolean) : PVirtualNode; overload;
    function AddSubtitle(SubRange : TSubtitleRange; UpdateDisplay : Boolean) : PVirtualNode; overload;
    function AddSubtitle(StartTime, StopTime : Integer; Text : WideString;
      UpdateDisplay : Boolean; AutoSelect : Boolean) : PVirtualNode; overload;
    procedure DeleteSubtitle(Index : Integer);
    procedure DeleteSubtitles(var Indexes : array of Integer);
    procedure CloneSubtitles(var Indexes : array of Integer; List : TList);
    procedure RestoreSubtitles(List : TList; Indexes : TIntegerDynArray = nil);
    function SetSubtitleTime(Index, NewStartTime, NewStopTime : Integer) : Integer;
    procedure SplitSubtitle(Index, SplitTime, BlankTime : Integer);
    procedure RestoreSubtitleText(Index : Integer; const Text : WideString);
    function MergeSubtitles(var FIndexes : array of Integer; MergeType : TMergeType) : TSubtitleRange;
    procedure FocusNode(Node : PVirtualNode; WAVDisplaySelect : Boolean); overload;
    procedure FocusNodeAt(Index : Integer); overload;
    procedure ClearWAVSelection;
    procedure ProcessMultiChangeSub(ChangeList : TList; IsUndo : Boolean);
    procedure ResetFind;
    procedure ShowMatchingSubOnly(DisplayAll : Boolean);
    procedure ReplaceText;
    procedure ReplaceAllText;
    function LastFindSucceded : Boolean;
    procedure InitGeneralJSPlugin;

    procedure InsertSceneChange(SrcSCArray : TIntegerDynArray);
    function DeleteSceneChange(StartTimeMs, StopTimeMs : Integer) : TIntegerDynArray;

    procedure SetSelection(Start, Stop : Integer);
    procedure SmartAccents(RichEdit : TTntRichEdit);
    procedure SmartUppercase(RichEdit : TTntRichEdit; PreviousSubtitleText: String);
    procedure TagHighlight(RichEdit : TTntRichEdit; TagIndex : Integer);
    procedure LoadDict(Idx : Integer);
    function GetSpellChecker : THunspellChecker;
    // Fork: for the preset manager (PresetManagerUnit).
    procedure UsePreset(const Name : WideString);
    procedure NoActivePreset;
    procedure ApplyAppSettingsNoPreset;
    procedure PresetsChanged(const EditedName : WideString);
    function CurrentLanguage : WideString;

    // TVSSCoreEngineIntf
    procedure RegisterJavascriptAction(AName, ACaption, ADefaultShortcut : WideString);
    function GetSubCount : Integer;
    function GetFirst : TSubtitleRange;
    function GetNext(SubtitleRange : TSubtitleRange) : TSubtitleRange;
    function GetPrevious(SubtitleRange : TSubtitleRange) : TSubtitleRange;
    function GetSelectedCount : Integer;
    function GetFirstSelected : TSubtitleRange;
    function GetNextSelected(SubtitleRange : TSubtitleRange) : TSubtitleRange;
    function GetAt(Index : Integer) : TSubtitleRange;
    function GetVOCount : Integer;
    function GetVOAt(Index : Integer) : TSubtitleRange;
    function GetTextSelectionStart : Integer;
    function GetTextSelectionLength : Integer;
    function GetAudioCursorPosition : Integer;
    function GetPluginParamValue(JsSection, JsParameter : WideString) : Integer;
    procedure JsDeleteSubtitle(Index : Integer);

    procedure DisableJavascriptItemMenu(ACaption : WideString);
    procedure EnableJavascriptItemMenu(ACaption : WideString);
    procedure InsertBreakBeforeJavascriptMenuItem(ACaption : WideString);
    procedure InsertBreakAfterJavascriptMenuItem(ACaption : WideString);
    procedure SetPluginParamValue(JsSection, JsParameter : WideString; Value: Integer);
    function GetCursorPosition : Integer;
    procedure SetSubColor(StartIndex,LastIndex : Integer; Color : TColor);
    procedure ResetSubColor;
    procedure SetSubIcon(Index : Integer; BitMapIndex : Integer);
    function GetSubIcon(Index : Integer) : Integer;
    procedure CheckResynchToolMenu;
    procedure CheckUpdates(Silent:Boolean);
    function GetUTF8Default : boolean;

    procedure ConvertSubToNetFlixFormat(Filename, NewFileName : WideString);
    procedure ConvertFromSupportedFormat(Filename, NewFileName, Ext : WideString);
    procedure ConvertSubToYouTubeSbv(Filename, NewFileName : WideString);
    procedure ConvertSubTowebVTT(Filename, NewFileName : WideString);
    procedure ExportWithSubtitleEdit(const NewFileName : WideString; FilterIndex : Integer);
    procedure SaveSubtitlesInFormat(const NewFileName : WideString; FilterIndex : Integer);

  end;

const
  StartEndPlayingDuration: Integer = 500;
  EnableExperimentalKaraoke: Boolean = True;
  UTF8BOM : array[0..2] of BYTE = ($EF,$BB,$BF);
  // FEATURE: longest waveform selection "Find scene change in selection"
  // accepts - it decodes the whole range, so it must stay quick.
  FIND_SC_MAX_SELECTION_MS = 30000;
  INDEX_COL_INDEX = 0;
  START_COL_INDEX = 1;
  STOP_COL_INDEX = 2;
  STYLE_COL_INDEX = 3;
  TEXT_COL_INDEX = 4;
  VO_COL_INDEX = 5;
  OVERRIDE_COL_INDEX = 6;
  LAST_CORE_COL_INDEX = OVERRIDE_COL_INDEX;
  COLUMN_COUNT = LAST_CORE_COL_INDEX + 1;
  // FEATURE: "No VO" override (Antonis, 27/10/2026). In memory a "No VO"
  // subtitle has a whitespace-only VOTextOverride; in the .override file it
  // is stored as this marker, because TMemIniFile trims the spaces around
  // a value on load and a plain " " would come back as "no override".
  NO_VO_OVERRIDE_TEXT = ' ';
  NO_VO_OVERRIDE_MARKER = '#NOVO#';
  NO_VO_COLUMN_TEXT = '[No VO]';
  MemoVOMaxUnassigned : Integer = 100;
  MemoVOMaxLength : Integer = 40;
  MemoVOMaxRows : Integer = 4;

var
  MainForm: TMainForm;

// Exposed here (declaration only - implementation stays below, after
// 'implementation') so other units, e.g. PreferencesFormUnit.pas's Save/
// Restore configuration, can resolve the SAME ini file path the app itself
// actually uses at runtime, instead of independently re-deriving a path
// that may point somewhere else entirely.
function GetIniFilename : WideString;

// FIX: the Translation Memory database lives in the SAME folder as the
// ini file actually in use (next to the exe for portable / writable
// installs, the user's AppData folder for a Program Files install),
// instead of always next to the exe - a standard user cannot create
// files in Program Files ("unable to open database file").
function GetTMDatabaseFilename : WideString;

// FIX: True for JS error-checking plugins meant for Italian text only
// (ITASA plugins, file name 'itasa_*.js'). Used by TMainForm.
// IsPluginAllowedForProject and by PreferencesFormUnit.pas.
function IsItalianOnlyPlugin(const PluginFilename : WideString) : Boolean;
// Fork: True for the Greek-only plugin (file name 'greek_*.js').
function IsGreekOnlyPlugin(const PluginFilename : WideString) : Boolean;
// Fork: True for the French-only plugins (file name '*_french.js').
function IsFrenchOnlyPlugin(const PluginFilename : WideString) : Boolean;
// Fork: language code of a dictionary file name ('fr-moderne.dic' -> 'FR').
function DictLanguageCode(const DictName : WideString) : String;
// Fork: '(Italian projects only) ' / '(Greek projects only) ' / ''.
function LanguageOnlyPluginNote(const PluginFilename : WideString) : WideString;
// Fork: VSS 2 checks fully covered by a Spirit check (too long line, too
// many lines -> line; unclosed tags -> tag; flashing -> scene change).
// Hidden and never run, so the same error is not reported twice.
function IsHiddenDuplicatePlugin(const PluginFilename : WideString) : Boolean;
// Fork: ' (Spirit)' for the checks that come from the Spirit edition, ''
// for the others. Shown next to the check's name / message.
function PluginOriginTag(const PluginFilename : WideString) : WideString;

// Fork: on Italian and Greek projects, the checks of the language and two
// Spirit checks undo each other. With ITASA - Common errors on (Italian) or
// the Greek check on (Greek), Typography does not run: it adds characters
// they remove or change (curly apostrophe, ellipsis, French quotes, dashes,
// no-break spaces). With ITASA - Row splitter on (it joins the lines of a
// short subtitle and splits a long one its own way), or the Greek check's
// line length on (it flags a longer line but cannot fix it), Line follows
// that line length.
const
  ITASA_COMMON_ERRORS = 'ITASA - Common errors';
  ITASA_ROW_SPLITTER = 'ITASA - Row splitter';
  GREEK_TYPOGRAPHY = 'Fansubbers.gr Greek typography';
// Fork: for a language code ('IT', 'EL'): the check that turns Typography
// off ('' if none); the check Line follows ('' if none), its setting with
// the maximum per line and the setting that must be on for it ('' if none);
// the checks listed together under a heading, and that heading.
function LangTypographyBlocker(const Lang : WideString) : string;
function LangLineLeader(const Lang : WideString; out MaxParam, SwitchParam : string) : string;
function LangGroup(const Lang : WideString) : TArray<string>;
function LangGroupHeading(const Lang : WideString) : string;
// Fork: True for a setting of Line that follows the check of the language
// (Value: the value used, MaxPerLine: that check's maximum per line).
function LangLineValue(const Lang, Param : WideString; MaxPerLine : Integer;
  out Value : WideString) : Boolean;
// Fork: why Typography is off / why Line's lengths are fixed.
function LangTypographyNote(const Lang : WideString) : WideString;
function LangLineNote(const Lang : WideString; MaxPerLine : Integer) : WideString;

// Restore Configuration no longer overwrites VisualSubSync.ini/perso.dic
// directly while the app is running (Windows can refuse those writes -
// error 0x80004005 - because the running app already has the files open).
// Instead it extracts the backup into this "holding" folder, the app
// closes as before, and ApplyPendingRestoreIfAny (called from the .dpr,
// before any form or settings touch a single file) moves them into place
// on the very next startup, while nothing has them open yet.
function GetPendingRestoreFolder : WideString;
procedure ApplyPendingRestoreIfAny;

implementation

uses Math, StrUtils, FindFormUnit, AboutFormUnit,
  ErrorReportFormUnit, SuggestionFormUnit, GotoFormUnit,
  VerticalScalingFormUnit,
  LogWindowFormUnit, CursorManager, FileCtrl, WAVFileUnit, PageProcessorUnit,
  RichEdit, StyleFormUnit, SplitSubtitleFormUnit, SSAParserUnit, TntRichEditCustomUndoUnit, RGBHSLColorUnit,
  SceneChangeUnit, SilentZoneFormUnit, RegExpr, SRTParserUnit, ShellAPI,
  VSSClipboardUnit, BgThreadTaskUnit, SpellCheckFormUnit, DeCAL,MediaInfoDll,
  ResynchToolFormUnit, DSiWin32, DiffSubsFormUnit,
  SubtitleTimingFormUnit, System.Zip, mshtml, ClipBrd, uLkJSON, WinINet,
  Registry, SourceFileOperationCancel,
  CrispASRUnit, CrispASRTranslateFormUnit, CrispASRSettingsFormUnit,
  SdhCleanUnit, PresetManagerUnit, AIAgentUnit, System.IOUtils, DebugLogUnit,
  CurrentSettingsFormUnit;

{$R *.dfm}


// Tags a synthetic Dialogue line (the manually-drawn opaque-box rectangle)
// so LoadASS/LoadVOSubs can recognise and skip it on load - see the "Manual
// opaque box export feature" comment above SaveSubtitlesAsASS, further down
// in this unit, for the full explanation.
const
  SSA_BOX_LINE_EFFECT_MARKER = 'VSSAutoBox';

//==============================================================================
// FEATURE: "Lock video window with columns" - the panel that shows the video
// next to the subtitle list. A plain TPanel that also tells MainForm right
// before its window is destroyed and right after it is created again.
// VCL destroys and re-creates a control's window when the control changes
// parent ("Swap subtitles list") and when the theme changes. The video is
// drawn inside that window, so it has to be moved somewhere safe before the
// window goes away, and moved back once the new window exists - see
// TMainForm.PanelVideoColumnsBeforeDestroyWnd / ...AfterCreateWnd.
type
  TColumnsVideoPanel = class(TPanel)
  private
    FOnBeforeDestroyWnd : TNotifyEvent;
    FOnAfterCreateWnd : TNotifyEvent;
  protected
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
  public
    property OnBeforeDestroyWnd : TNotifyEvent read FOnBeforeDestroyWnd write FOnBeforeDestroyWnd;
    property OnAfterCreateWnd : TNotifyEvent read FOnAfterCreateWnd write FOnAfterCreateWnd;
  end;

procedure TColumnsVideoPanel.CreateWnd;
begin
  inherited CreateWnd;
  if Assigned(FOnAfterCreateWnd) then
    FOnAfterCreateWnd(Self);
end;

procedure TColumnsVideoPanel.DestroyWnd;
begin
  if Assigned(FOnBeforeDestroyWnd) then
    FOnBeforeDestroyWnd(Self);
  inherited DestroyWnd;
end;

//==============================================================================
// FEATURE: "Align VO to the cursor" - Undo/Redo of a VO shift. The VO file
// is rewritten at once, so the task simply keeps the whole file as it was
// before and after the shift (VO files are small) and writes back the right
// one - exact, whatever the format (SRT/ASS/SSA) or encoding. A file changed
// outside VSS in between is never overwritten (see WriteVOFileBytes).
type
  TUndoableVOShiftTask = class(TUndoableTask)
  private
    FFilename : WideString;
    FOldBytes, FNewBytes : TBytes;
  public
    Succeeded : Boolean;
    constructor Create(const Filename : WideString; const OldBytes, NewBytes : TBytes);
    procedure DoTask; override;
    function GetName : WideString; override;
    procedure UndoTask; override;
  end;

constructor TUndoableVOShiftTask.Create(const Filename : WideString; const OldBytes, NewBytes : TBytes);
begin
  inherited Create;
  FFilename := Filename;
  FOldBytes := Copy(OldBytes, 0, Length(OldBytes));
  FNewBytes := Copy(NewBytes, 0, Length(NewBytes));
  Succeeded := False;
end;

procedure TUndoableVOShiftTask.DoTask;
begin
  Succeeded := MainForm.WriteVOFileBytes(FFilename, FOldBytes, FNewBytes);
end;

function TUndoableVOShiftTask.GetName : WideString;
begin
  Result := 'Shift VO';
end;

procedure TUndoableVOShiftTask.UndoTask;
begin
  Succeeded := MainForm.WriteVOFileBytes(FFilename, FNewBytes, FOldBytes);
end;

//==============================================================================

// TODO : Configurable backup directory, backup n last version

// TODO : Test project properties dialog
// TODO : When opening a project fail, show the project properties page for modification
// TODO : Add some checking in project unit ok button

// TODO : Web : number of suggestion for current sub, and current suggestions
// TODO : Web : We need real gzip compression, deflate support is b0rked in IE

// TODO : Split at cursor for submemo
// TODO : Check HD space before extraction

// TODO : Rework project handling which is a bit messy ATM
// TODO : Separate subtitle file loading/saving, stats according to format into a new classes

//------------------------------------------------------------------------------

// TODO : auto clear karaoke timing that are out of subtitle bound ???
// TODO : update documentation (timing button)

//==============================================================================

// -----------------------------------------------------------------------------
// TWebBrowser (used by the TheFreeDictionary tab) renders pages in old IE7 "quirks" emulation by default,
// regardless of what browser is actually installed on the system -- this
// is a well-known, long-standing Delphi/Windows gotcha. That causes subtly
// wrong table/CSS layout behavior (e.g. a hidden <td> not collapsing its
// column). Registering this .exe under FEATURE_BROWSER_EMULATION forces it
// to use a modern IE11 rendering engine instead. Must run before any
// TWebBrowser control first navigates.
procedure SetBrowserEmulationMode;
var
  Reg : TRegistry;
  ExeName : string;
begin
  ExeName := ExtractFileName(ParamStr(0));
  Reg := TRegistry.Create(KEY_WRITE);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKey('Software\Microsoft\Internet Explorer\Main\FeatureControl\FEATURE_BROWSER_EMULATION', True) then
    begin
      Reg.WriteInteger(ExeName, 11001); // IE11 edge mode
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

procedure TMainForm.FormCreate(Sender: TObject);
var i : integer;
    CustomMemo : TTntRichEditCustomUndo;
    MenuItem : TTntMenuItem;
    NewIconButtons : array[0..6] of TSpeedButton;
    NewIconButton : TSpeedButton;
begin
  // Fork: debug log hooks. The log itself is off unless chosen in
  // Preferences (see DebugLogUnit); it is turned on once the settings are read.
  FDiagPrevOnException := Application.OnException;
  Application.OnException := DiagAppException;
  FDiagPrevActionExecute := Application.OnActionExecute;
  Application.OnActionExecute := DiagActionExecute;
  FDiagPrevActiveFormChange := Screen.OnActiveFormChange;
  Screen.OnActiveFormChange := DiagActiveFormChange;
  FDiagHeapTimer := TTimer.Create(Self);
  FDiagHeapTimer.Interval := 1000;
  FDiagHeapTimer.OnTimer := DiagHeapTimerTimer;
  FDiagHeapTimer.Enabled := True;

  SetBrowserEmulationMode;

  // FIX: the new hand-drawn playback icons (Play/Pause/Stop/Next/Previous/
  // Loop/PlayToEnd) use the same "magenta bottom-left pixel = transparent"
  // convention documented for TSpeedButton.Glyph, and the raw bitmap data
  // is correct - but the automatic corner-pixel detection wasn't kicking
  // in for these specific 32bpp glyphs, leaving the magenta square visible
  // instead of transparent. Setting Transparent/TransparentColor
  // explicitly here forces the correct behaviour regardless of whatever
  // auto-detection quirk was skipping it.
  NewIconButtons[0] := bttPlay;
  NewIconButtons[1] := bttPause;
  NewIconButtons[2] := bttStop;
  NewIconButtons[3] := bttNextSub;
  NewIconButtons[4] := bttPreviousSub;
  NewIconButtons[5] := bttLoop;
  NewIconButtons[6] := bttPlayToEnd;
  for NewIconButton in NewIconButtons do
  begin
    NewIconButton.Glyph.Transparent := True;
    NewIconButton.Glyph.TransparentColor := clFuchsia;
  end;

  Self.Caption := ApplicationName + ' ' + AppVersionText;

  CustomMemo := TTntRichEditCustomUndo.Create(MemoSubtitleText.Owner);
  CustomMemo.Parent := MemoSubtitleText.Parent;
  CustomMemo.Font.Assign(MemoSubtitleText.Font);
  CustomMemo.OnChange := MemoSubtitleText.OnChange;
  CustomMemo.OnMouseDown := MemoSubtitleText.OnMouseDown;
  CustomMemo.OnSelectionChange := MemoSubtitleText.OnSelectionChange;
  CustomMemo.PopupMenu := MemoSubtitleText.PopupMenu;
  CustomMemo.ScrollBars := MemoSubtitleText.ScrollBars;
  CustomMemo.Width := MemoSubtitleText.Width;
  CustomMemo.Height := MemoSubtitleText.Height;
  CustomMemo.Top := MemoSubtitleText.Top;
  CustomMemo.Left := MemoSubtitleText.Left;
  CustomMemo.Align := MemoSubtitleText.Align;
  CustomMemo.HideSelection := MemoSubtitleText.HideSelection;
  CustomMemo.WordWrap := False;
  //CustomMemo.DisableWindowsUndo;
  MemoSubtitleText.Free;
  MemoSubtitleText := CustomMemo;
  CustomMemo.OnUndo := OnUndo;
  HiddenByUserCoreColumnsList := TStringList.Create;
  ShownByUserCoreColumnsList := TStringList.Create;

  // Enable/disable experimental karaoke stuff
  pmiCreateKaraoke.Visible := EnableExperimentalKaraoke;
  pmiClearKaraoke.Visible := EnableExperimentalKaraoke;

  plCursorPos.DoubleBuffered := True;
  // FIX: stops the VCL Style engine from painting its own themed
  // background for this panel via WM_ERASEBKGND, which was fighting with
  // CursorPosPanelWndProc's anti-flicker swallow of that same message -
  // whichever "won" left either a flicker or a stuck-light background in
  // dark themes. With StyleElements excluded, nothing else touches this
  // panel's background at all; Color is set explicitly to the right
  // theme-appropriate value in ApplyTheme instead.
  plCursorPos.StyleElements := [];
  // Same flicker fix already used by TWAVDisplayer's own WM_EraseBKGND
  // handler, applied here via a WindowProc hook since plCursorPos is a
  // plain TPanel (no custom class to add a message handler to directly).
  FOldCursorPosWndProc := plCursorPos.WindowProc;
  plCursorPos.WindowProc := CursorPosPanelWndProc;
  LogForm := TLogForm.Create(nil);

  UndoStack := TObjectStack.Create;
  RedoStack := TObjectStack.Create;
  ActionUndo.Enabled := False;
  ActionRedo.Enabled := False;
  MRUList := TMRUList.Create(MenuItemOpenRecentRoot);
  MRUList.OnRecentMenuItemClick := OnRecentMenuItemClick;
  ConfigObject := TConfigObject.Create;

  ServerRootDir := ExtractFilePath(Application.ExeName);
  ServerRootDir := IncludeTrailingPathDelimiter(ServerRootDir) + 'web\';

  vtvSubsList.Constraints.MinWidth := 600;
  PanelMiddle.Constraints.MinHeight := 125;
  PanelBottom.Constraints.MinHeight := 40;
  Splitter1.MinSize := 1;

  // Clear speed button caption text filled by action :p
  for i := 0 to Pred(PanelPlaybackControl.ControlCount) do
      if PanelPlaybackControl.Controls[i] is TSpeedButton then
        TSpeedButton(PanelPlaybackControl.Controls[i]).Caption := '';

  bttWorkingMode.Caption := 'Normal';
  ShowingSubs := True;
  MenuShowHideSubtitles.Checked := ShowingSubs;
  SubRangeFactory := TSubtitleRangeFactory.Create;

  WAVDisplayer := TWAVDisplayer.Create(nil);
  WAVDisplayer.Left := 0;
  WAVDisplayer.Top := 0;
  WAVDisplayer.Width := PanelWAVDisplay.Width;
  WAVDisplayer.Height := PanelWAVDisplay.Height - 12;
  WAVDisplayer.Align := alClient;
  // FIX: same VCL Styles background-hijacking issue already fixed for
  // PanelVideo/DetachedVideoForm. WAVDisplayer is a TCustomControl (a real
  // HWND), so the style engine's background repaint applies to it too -
  // painting over the custom double-buffered waveform/subtitle-text
  // rendering everywhere except the small area the mouse last touched
  // (wherever UpdateView's own redraw last ran). Set before Parent is
  // assigned so the control never gets style-hooked with the wrong
  // background even for the first frame.
  WAVDisplayer.StyleElements := [];
  WAVDisplayer.Parent := PanelWAVDisplay;

  // FIX: gives a jump-to-subtitle redraw (Next/Prev) the same "several
  // quick free attempts" that continuous playback and mouse movement get
  // for free from their own next frame(s). Short burst (a few firings),
  // restarted (not accumulated) on every SelectNode call - see SelectNode
  // below.
  TimerWavRedrawRetry := TTimer.Create(Self);
  TimerWavRedrawRetry.Enabled := False;
  TimerWavRedrawRetry.Interval := 200;
  TimerWavRedrawRetry.OnTimer := TimerWavRedrawRetryTimer;
  TimerWavRedrawRetryCount := 0;

  // FIX: see ApplyTheme - a short burst of refocus retries spread across
  // real time (not same-tick ForceQueue chaining), since switching to the
  // unstyled default "Windows" look specifically seems to finish its
  // internal control refresh later/slower than switching between two
  // actual custom styles does. (Refocus only - see TimerThemeSortRetryTimer.)
  TimerThemeSortRetry := TTimer.Create(Self);
  TimerThemeSortRetry.Enabled := False;
  TimerThemeSortRetry.Interval := 200;
  TimerThemeSortRetry.OnTimer := TimerThemeSortRetryTimer;
  TimerThemeSortRetryCount := 0;

  CreateExtractPreciseSCMenuItems;
  CreateChecksMenuItems;
  CreateAIControls;
  CreateAISidePanel;
  CreateNoVOMenuItems;
  CreateSuggestTranslationMenu;

  WAVDisplayer.OnCursorChange := WAVDisplayer1CursorChange;
  WAVDisplayer.OnPlayCursorChange := WAVDisplayer1PlayCursorChange;
  WAVDisplayer.OnSelectionChange := WAVDisplayer1SelectionChange;
  WAVDisplayer.OnViewChange := WAVDisplayer1ViewChange;
  WAVDisplayer.OnSelectedRange := WAVDisplayer1SelectedRange;
  WAVDisplayer.OnPeakFileCreation := WAVDisplayer1OnPeakFileCreation;
  WAVDisplayer.OnSelectedRangeChange := WAVDisplayer1SelectedRangeChange;
  WAVDisplayer.OnSelectedRangeChanged := WAVDisplayer1SelectedRangeChanged;
  WAVDisplayer.OnAutoScrollChange := WAVDisplayer1AutoScrollChange;
  // VO Sync Fix: manual override editing -- wired here in code since we
  // don't have main.dfm access to set the OnChange property directly.
  MemoSubtitleVO.OnChange := MemoSubtitleVOChange;
  // Refresh the VO field when leaving it with an emptied override -- see
  // MemoSubtitleVOExit.
  MemoSubtitleVO.OnExit := MemoSubtitleVOExit;
  // FIX (10/11/2026): forget the VO field's subtitle the moment its tree
  // node is freed -- see vtvSubsListFreeNodeVO.
  vtvSubsList.OnFreeNode := vtvSubsListFreeNodeVO;
  // VCL Styles otherwise resets our custom override-text font color back
  // to the theme's default on every redraw, except on the Default style
  // (same known pattern already fixed elsewhere in this project, e.g. the
  // spell-check underline color).
  MemoSubtitleVO.StyleElements := MemoSubtitleVO.StyleElements - [seFont];
  WAVDisplayer.OnStartPlaying := WAVDisplayer1StartPlaying;
  WAVDisplayer.OnKaraokeChanged := WAVDisplayer1KaraokeChanged;
  WAVDisplayer.OnSelectedKaraokeRange := WAVDisplayer1SelectedKaraokeRange;
  WAVDisplayer.OnCustomDrawRange := WAVDisplayer1CustomDrawRange;
  WAVDisplayer.OnRangeStartDblClick := WAVDisplayer1RangeStartDblClick;
  WAVDisplayer.OnRangeStopDblClick := WAVDisplayer1RangeStopDblClick;

  WAVDisplayer.UpdateColors;

  WAVDisplayer.Enabled := False;
  WAVDisplayer.PopupMenu := WAVDisplayPopupMenu;
  InitVTV;
  InitTMToolsPanel;
  // Wired here in code, not via the .dfm OnClick property -- the .dfm
  // version was throwing an unexplained EReadError ("Invalid property
  // value") at startup even though the method exists and everything
  // compiles cleanly. Same workaround already used successfully for
  // MemoSubtitleVO.OnChange earlier in the VO Sync Fix work.
  ButtonTMSeriesAdd.OnClick := ButtonTMSeriesAddClick;
  cbTMSeries.OnChange := cbTMSeriesChange; // Completion status, 14/11/2026
  pmiMemoSubtitleVOAddToNomenclature.OnClick := pmiMemoSubtitleVOAddToNomenclatureClick;
  pmiMemoSubtitleVOAddToTerminology.OnClick := pmiMemoSubtitleVOAddToTerminologyClick;
  pmiMemoSubtitleVOAddToToponyms.OnClick := pmiMemoSubtitleVOAddToToponymsClick;
  MenuItemTMImport.OnClick := MenuItemTMImportClick;
  MenuItemTMExportAllBase.OnClick := MenuItemTMExportAllBaseClick;
  MenuItemTMExportNomenclature.OnClick := MenuItemTMExportNomenclatureClick;
  MenuItemTMExportToponyms.OnClick := MenuItemTMExportToponymsClick;
  MenuItemTMExportTerminology.OnClick := MenuItemTMExportTerminologyClick;
  MenuItemTMExportSeries.OnClick := MenuItemTMExportSeriesClick;
  // Completion history (14/11/2026): menu item + double-click on the TM status.
  MenuItemTMCompletionHistory.OnClick := MenuItemTMCompletionHistoryClick;
  StatusBarPanelTM.OnDblClick := StatusBarPanelTMDblClick;
  RefreshTMSeriesDropdown;

  MemoSubtitleText.Font.Name := 'Arial';
  MemoSubtitleText.Font.Style := MemoSubtitleText.Font.Style + [fsBold];
  MemoSubtitleText.Font.Size := 10;
  MemoLinesCounter.Font.Assign(MemoSubtitleText.Font);
  MemoTextPipe.Font.Assign(MemoSubtitleText.Font);
  MemoSubtitleVO.Font.Name := 'Arial';
  MemoSubtitleVO.Font.Style := MemoSubtitleVO.Font.Style + [fsBold];
  MemoSubtitleVO.Font.Size := 10;

  EnableControl(False);
  EnableStyleControls(False);

  CurrentProject := TVSSProject.Create;
  CurrentProject.OnDirtyChange := CurrentProjectOnDirtyChange;
  CurrentProject.OnDirtySet := CurrentProjectOnDirtySet;
  AudioOnlyRenderer := TDShowRenderer.Create;
  AudioOnlyRenderer.SetAutoInsertCustomVSFilter(True);
  VideoRenderer := TDShowRenderer.Create;
  VideoRenderer.SetAutoInsertCustomVSFilter(True);
  ShowingVideo := False;
  CreateMerriamWebsterTab;
  CreateAlignVOControls;
  CreateVideoInColumnsControls;
  UpdateShowHideVideoIcon;
  VideoPreviewNeedSubtitleUpdate := False;
  DisableVideoUpdatePreview := False;

  g_GlobalContext.SubList := WAVDisplayer.RangeList;
  g_GlobalContext.CurrentProject := CurrentProject;
  StartSubtitleTime := -1;
  ToggleStartSubtitleTime := -1;
  //StartStopServer;
  // The built-in web server (from the original VSS) is no longer offered:
  // its menu is hidden, but the code stays - ServerUnit is still used by
  // Export to WAV, and the server simply never starts.
  SubMenuItemWebServer.Visible := False;
  Application.HintHidePause := 10000;
  MenuItemKeepDurationIntact.Checked := ConfigObject.KeepDurationIntact;

  StatusBarPrimaryText := '';
  StatusBarSecondaryText := '';

  // Init spellchecker menu
  FSpellChecker := THunspellChecker.Create;
  {$IFNDEF enhanced}
  FSpellChecker.LoadPersonalDict(g_DictPath + 'perso.dic');
  FSpellChecker.FindDict(g_DictPath);
  {$ELSE}
  FSpellChecker.LoadPersonalDict(WideIncludeTrailingBackslash(g_AppDataDictPath) + 'perso.dic');
  FSpellChecker.FindDict(g_ApplicationPath + 'Dict');
  {$ENDIF}

  for i := 0 to FSpellChecker.GetDictCount-1 do
  begin
    MenuItem := TTntMenuItem.Create(Self);
    MenuItem.GroupIndex := 1;
    MenuItem.RadioItem := True;
    MenuItem.AutoCheck := True;
    MenuItem.Caption := FSpellChecker.GetDict(i);
    MenuItem.Tag := i;
    MenuItem.OnClick := OnSpellcheckLanguageMenuItemClick;
    SubMenuItemSpellcheck.Insert(
      SubMenuItemSpellcheck.IndexOf(MenuItemLiveSpellcheck) + 2 + i, MenuItem);
  end;
  if (FSpellChecker.GetDictCount = 0) then
  begin
    MenuItem := TTntMenuItem.Create(Self);
    MenuItem.Caption := 'No dictionary';
    MenuItem.Enabled := False;
    SubMenuItemSpellcheck.Insert(
      SubMenuItemSpellcheck.IndexOf(MenuItemLiveSpellcheck) + 2, MenuItem);
  end;

  // Fill the presets menu
  FillPresetsMenu;

  // silent zone in MainForm
  FZoneList := TObjectList.Create(True);
  PageControlMain.ActivePage := TabSheetSub;

  // Fill the Theme combo/menu from whichever VCL Styles were embedded.
  // The actual style to apply (saved preference, or the in-code default)
  // gets set later in LoadSettings, once ConfigObject is loaded from ini.
  PopulateThemeControls;
end;

//------------------------------------------------------------------------------

// Intercepts plCursorPos's messages purely to swallow WM_ERASEBKGND --
// everything else is passed straight through to the panel's normal
// WindowProc unchanged, so this can't affect anything about how the
// panel otherwise behaves (clicks, resizing, painting of the bevel/text
// itself all still happen exactly as before). Setting Msg.Result := 1
// tells Windows "the background is already handled, don't erase it
// yourself" -- true here, since DoubleBuffered painting repaints the
// full client rect (bevel and text included) on every Caption change
// anyway, and letting Windows also do its own separate erase first was
// the extra step causing the visible flash during video playback.
//
// FIX (superseded): a previous version of this only swallowed
// WM_ERASEBKGND for the plain unstyled look, letting it through when a
// VCL Style was active so its style hook could paint a themed background
// - that fixed plCursorPos staying light/unstyled in dark themes, but
// brought back the exact flicker this whole hook exists to prevent,
// every single time (not just under the old unstyled look), since the
// style hook's own erase isn't double-buffered either.
//
// FIX (current): plCursorPos now has StyleElements := [] (see FormCreate)
// and its Color is set explicitly to the right theme color in ApplyTheme,
// so there's no longer a style hook fighting over this panel's background
// at all - nothing needs through-access to WM_ERASEBKGND anymore, so it
// can go back to being swallowed unconditionally, flicker-free in every
// theme.
procedure TMainForm.CursorPosPanelWndProc(var Msg: TMessage);
begin
  if Msg.Msg = WM_ERASEBKGND then
    Msg.Result := 1
  else
    FOldCursorPosWndProc(Msg);
end;

//------------------------------------------------------------------------------

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  // Debug log: unhook before anything is freed.
  if Assigned(FDiagHeapTimer) then
    FDiagHeapTimer.Enabled := False;
  Application.OnActionExecute := FDiagPrevActionExecute;
  Screen.OnActiveFormChange := FDiagPrevActiveFormChange;
  Application.OnException := FDiagPrevOnException;
  DiagLog('FormDestroy (normal exit)');
  FreeAndNil(FDelayIconOriginal);
  if Assigned(FSpellChecker) then
  begin
    {$IFNDEF enhanced}
    FSpellChecker.SavePersonalDict(g_DictPath + 'perso.dic');
    {$ELSE}
    FSpellChecker.SavePersonalDict(WideIncludeTrailingBackslash(g_AppDataDictPath) + 'perso.dic');
    {$ENDIF}
    FreeAndNil(FSpellChecker);
  end;
  StartStopServer(True);
  if Assigned(g_VSSCoreWrapper) then
  begin
    g_VSSCoreWrapper.SetVSSCoreEngine(nil);
  end;
  FreeAndNil(GeneralJSPlugin);
  FreeAndNil(AudioOnlyRenderer);
  FreeAndNil(VideoRenderer);
  if (FVideoParkingWnd <> 0) then
  begin
    Classes.DeallocateHWnd(FVideoParkingWnd);
    FVideoParkingWnd := 0;
  end;
  FreeAndNil(WAVDisplayer);
  FreeAndNil(SubRangeFactory);
  FreeAndNil(MRUList);
  FreeAndNil(ConfigObject);
  FreeAndNil(CurrentProject);
  ClearStack(RedoStack);
  FreeAndNil(RedoStack);
  ClearStack(UndoStack);
  FreeAndNil(UndoStack);
  if Assigned(LogForm) then
    FreeAndNil(LogForm);
  FreeAndNil(HiddenByUserCoreColumnsList);
  FreeAndNil(ShownByUserCoreColumnsList);
end;

//------------------------------------------------------------------------------

function TMainForm.GetTextPipeAutoOption : Integer;
begin
  if pmiAutoColorizeText.Checked then
    Result := 0
  else if pmiAutoDeleteText.Checked then
    Result := 1
  else if pmiAutoDeleteAllTextBefore.Checked then
    Result := 2
  else
    Result := 0;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SetTextPipeAutoOption(Option : Integer);
begin
  pmiAutoColorizeText.Checked := (Option = 0);
  pmiAutoDeleteText.Checked := (Option = 1);
  pmiAutoDeleteAllTextBefore.Checked := (Option = 2);
end;

//------------------------------------------------------------------------------

procedure SaveFormPosition(IniFile : TIniFile; Form : TForm);
//var
//  WindowPlacement: TWindowPlacement;
begin
  {
  form placement using windows API
  todo: check why it creates problems

  WindowPlacement.length := Sizeof(WindowPlacement);
  GetWindowPlacement(Form.Handle, @WindowPlacement);
  IniFile.WriteInteger('Windows', Form.Name + '_Left', WindowPlacement.rcNormalPosition.Left);
  IniFile.WriteInteger('Windows', Form.Name + '_Top',  WindowPlacement.rcNormalPosition.Top);
  IniFile.WriteInteger('Windows', Form.Name + '_Width', WindowPlacement.rcNormalPosition.Right - WindowPlacement.rcNormalPosition.Left);
  IniFile.WriteInteger('Windows', Form.Name + '_Height', WindowPlacement.rcNormalPosition.Bottom - WindowPlacement.rcNormalPosition.Top);
  IniFile.WriteInteger('Windows', Form.Name + '_State', Ord(Form.WindowState));
  }
  //using direct form placement instead
  if Ord(Form.WindowState) <> 2 then
   begin
    IniFile.WriteInteger('Windows', Form.Name + '_Left',  Form.Left);
    IniFile.WriteInteger('Windows', Form.Name + '_Top',   Form.Top);
    IniFile.WriteInteger('Windows', Form.Name + '_Width', Form.Width);
    IniFile.WriteInteger('Windows', Form.Name + '_Height',Form.Height);
   end; 
  IniFile.WriteInteger('Windows', Form.Name + '_State', Ord(Form.WindowState));
end;

//------------------------------------------------------------------------------

//------------------------------------------------------------------------------

procedure LoadFormPosition(IniFile : TIniFile; Form : TForm);
var i : integer;
    MonRect, FormRect, InterRect : TRect;
    FormIsVisible : Boolean;
    MainMonitor : TMonitor;
    L,T,W,H : Integer;
//    WindowPlacement: TWindowPlacement;
begin
  {
  form placement using windows API
  todo: check why it creates problems

  WindowPlacement.length := Sizeof(WindowPlacement);
  WindowPlacement.rcNormalPosition.Left := IniFile.ReadInteger('Windows', Form.Name + '_Left', Form.Left);
  WindowPlacement.rcNormalPosition.Top := IniFile.ReadInteger('Windows', Form.Name + '_Top', Form.Top);
  W := IniFile.ReadInteger('Windows', Form.Name + '_Width', Form.Width);
  WindowPlacement.rcNormalPosition.Right := WindowPlacement.rcNormalPosition.Left + W;
  H := IniFile.ReadInteger('Windows', Form.Name + '_Height', Form.Height);
  WindowPlacement.rcNormalPosition.Bottom := WindowPlacement.rcNormalPosition.Top + H;
  SetWindowPlacement(Form.Handle,@WindowPlacement);
  }
  //using direct form placement instead
  L := IniFile.ReadInteger('Windows', Form.Name + '_Left', Form.Left);
  T := IniFile.ReadInteger('Windows', Form.Name + '_Top', Form.Top);
  W := IniFile.ReadInteger('Windows', Form.Name + '_Width', Form.Width);
  H := IniFile.ReadInteger('Windows', Form.Name + '_Height', Form.Height);
  Form.SetBounds(L, T, W, H);
  Form.WindowState := TWindowState(IniFile.ReadInteger('Windows', Form.Name + '_State', Ord(Form.WindowState)));
  // Put the form on main screen if it's not on any screen
  FormIsVisible := False;
  MainMonitor := nil;
  for i:=0 to Screen.MonitorCount-1 do
  begin
    MonRect := Screen.Monitors[i].BoundsRect;
    InflateRect(MonRect,-10,-10);
    GetWindowRect(Form.Handle,FormRect);
    if IntersectRect(InterRect,MonRect,FormRect) = True then
    begin
      FormIsVisible := True;
      Break;
    end;
    if Screen.Monitors[i].Primary then
      MainMonitor := Screen.Monitors[i];
  end;
  if (not FormIsVisible) then
  begin
    if Assigned(MainMonitor) then
    begin
      Form.Left := MainMonitor.Left + 100;
      Form.Top := MainMonitor.Top + 100;
    end
    else
    begin
      Form.Left := 100;
      Form.Top := 100;
    end;
  end;
end;

//------------------------------------------------------------------------------

function IsItalianOnlyPlugin(const PluginFilename : WideString) : Boolean;
begin
  Result := StartsText('itasa_', WideExtractFileName(PluginFilename));
end;

function IsGreekOnlyPlugin(const PluginFilename : WideString) : Boolean;
begin
  Result := StartsText('greek_', WideExtractFileName(PluginFilename));
end;

function IsFrenchOnlyPlugin(const PluginFilename : WideString) : Boolean;
begin
  Result := EndsText('_french.js', WideExtractFileName(PluginFilename));
end;

function IsHiddenDuplicatePlugin(const PluginFilename : WideString) : Boolean;
var F : WideString;
begin
  F := LowerCase(WideExtractFileName(PluginFilename));
  Result := (F = 'too_long_line.js') or (F = 'too_many_lines.js') or
    (F = 'un-closed_tags.js') or (F = 'flashing.js');
end;

function PluginOriginTag(const PluginFilename : WideString) : WideString;
const SPIRIT_FILES : array[0..13] of string = ('anti_blink.js', 'case.js',
  'dialog.js', 'filter_inside.js', 'line.js', 'overlapping.js',
  'scene_change.js', 'series_of_fast_subtitles.js',
  'series_of_scene_changes.js', 'spelling_common_errors_french.js',
  'speed.js', 'sticky_blank.js', 'tag.js', 'typography.js');
var F : WideString;
    i : Integer;
begin
  Result := '';
  F := LowerCase(WideExtractFileName(PluginFilename));
  for i := Low(SPIRIT_FILES) to High(SPIRIT_FILES) do
    if F = SPIRIT_FILES[i] then
    begin
      Result := ' (Spirit)';
      Exit;
    end;
end;

function LanguageOnlyPluginNote(const PluginFilename : WideString) : WideString;
begin
  if IsItalianOnlyPlugin(PluginFilename) then
    Result := '(Italian projects only) '
  else if IsGreekOnlyPlugin(PluginFilename) then
    Result := '(Greek projects only) '
  else if IsFrenchOnlyPlugin(PluginFilename) then
    Result := '(French projects only) '
  else
    Result := '';
end;

function LangTypographyBlocker(const Lang : WideString) : string;
begin
  if SameText(Lang, 'IT') then
    Result := ITASA_COMMON_ERRORS
  else if SameText(Lang, 'EL') then
    Result := GREEK_TYPOGRAPHY
  else
    Result := '';
end;

function LangLineLeader(const Lang : WideString; out MaxParam, SwitchParam : string) : string;
begin
  MaxParam := '';
  SwitchParam := '';
  if SameText(Lang, 'IT') then
  begin
    Result := ITASA_ROW_SPLITTER;
    MaxParam := 'ParamMaxPerRiga';
  end
  else if SameText(Lang, 'EL') then
  begin
    Result := GREEK_TYPOGRAPHY;
    MaxParam := 'ParamMaxCharsPerLine';
    SwitchParam := 'ParamCheckLineLength';
  end
  else
    Result := '';
end;

function LangGroup(const Lang : WideString) : TArray<string>;
begin
  if SameText(Lang, 'IT') then
    Result := [ITASA_COMMON_ERRORS, ITASA_ROW_SPLITTER, 'Typography', 'Line']
  else if SameText(Lang, 'EL') then
    Result := [GREEK_TYPOGRAPHY, 'Typography', 'Line']
  else
    Result := [];
end;

function LangGroupHeading(const Lang : WideString) : string;
begin
  if SameText(Lang, 'IT') then
    Result := 'Italian: the ITASA checks and the checks they change'
  else if SameText(Lang, 'EL') then
    Result := 'Greek: the Greek check and the checks it changes'
  else
    Result := '';
end;

function LangLineValue(const Lang, Param : WideString; MaxPerLine : Integer;
  out Value : WideString) : Boolean;
begin
  Result := True;
  if SameText(Param, 'ParamMode') then
    Value := '1'
  else if SameText(Param, 'ParamMaxPerLine') or SameText(Param, 'ParamStrictMaxPerLine') then
    Value := IntToStr(MaxPerLine)
  else if SameText(Param, 'ParamMaxLines') then
    Value := '2'
  // Italian: Row splitter does its own line breaks.
  else if SameText(Lang, 'IT') and (SameText(Param, 'ParamUnbalancedLinesRatio') or
    SameText(Param, 'ParamNoNeedForTwoLines') or SameText(Param, 'ParamDetectBadSplits')) then
    Value := '0'
  else if SameText(Lang, 'IT') and SameText(Param, 'ParamLanguage') then
    Value := 'none'
  else
    Result := False;
end;

function LangTypographyNote(const Lang : WideString) : WideString;
begin
  if SameText(Lang, 'EL') then
    Result := 'Greek, with Fansubbers.gr Greek typography on: Typography does not run (a preset ' +
      'has it unticked, and it cannot be ticked). Its characters (ellipsis, curly apostrophe, ' +
      'French quotes and spaces, dialogue dash followed by a space) are changed back by the Greek ' +
      'check, and the curly apostrophe even ends up as a quotation mark. '
  else
    Result := 'Italian, with ITASA - Common errors on: Typography does not run (a preset has it ' +
      'unticked, and it cannot be ticked). Its characters (curly apostrophe, ellipsis, French ' +
      'quotes, dashes, no-break spaces) are changed back by ITASA or turned into "^", and its ' +
      'French spaces before ? ! : are removed again. ';
end;

function LangLineNote(const Lang : WideString; MaxPerLine : Integer) : WideString;
begin
  if SameText(Lang, 'EL') then
    Result := Format('Greek, with the line length check of Fansubbers.gr Greek typography on: the ' +
      'line lengths follow it (%d characters per line, one or two lines, length in characters) and ' +
      'cannot be changed here. The Greek check flags a longer line but cannot fix it; Line fixes ' +
      'it, with the same limit. ', [MaxPerLine])
  else
    Result := Format('Italian, with ITASA - Row splitter on: the line lengths follow Row splitter ' +
      '(%d characters per line, one or two lines, no "no need for two lines", no balance, bad ' +
      'split or word list rule, length in characters) and cannot be changed here. Row splitter ' +
      'joins the lines of a short subtitle and splits a long one its own way, so other limits ' +
      'would undo it. ', [MaxPerLine]);
end;

//------------------------------------------------------------------------------

function GetIniFilename : WideString;
begin
  // FIX (user data folder, 20/11/2026): the ini always lives in the one
  // user data folder decided at startup (GlobalUnit.pas, InitUserDataPath):
  // next to the exe for a portable copy, %LOCALAPPDATA%\VisualSubSync_Baguette for
  // an installed one. The old "can we write next to the exe?" guess here,
  // with its fallback to %APPDATA%, and the copy of the setup's starter ini
  // are no longer needed: the defaults are built into the program and the
  // files of older versions are moved over once, at startup.
  if (g_UserDataPath <> '') then
    Result := g_UserDataPath + 'VisualSubSync.ini'
  else
    Result := WideExtractFilePath(TntApplication.ExeName) + 'VisualSubSync.ini';
end;

//------------------------------------------------------------------------------

var
  g_TMDatabaseFilename : WideString = '';

function GetTMDatabaseFilename : WideString;
begin
  // Resolved once (the ini location does not change while running).
  if (g_TMDatabaseFilename = '') then
    g_TMDatabaseFilename := WideExtractFilePath(GetIniFilename) + 'VSS_TranslationMemory.db';
  Result := g_TMDatabaseFilename;
end;

//------------------------------------------------------------------------------

function GetPendingRestoreFolder : WideString;
begin
  // FIX (user data folder, 20/11/2026): inside the user data folder.
  Result := g_UserDataPath + 'PendingRestore\';
end;

//------------------------------------------------------------------------------

procedure ApplyPendingRestoreIfAny;
var
  PendingFolder, PendingIni, PendingDict, RealIni, RealDict : WideString;
begin
  PendingFolder := GetPendingRestoreFolder;
  PendingIni := PendingFolder + 'VisualSubSync.ini';
  PendingDict := PendingFolder + 'perso.dic';

  if not WideFileExists(PendingIni) then
    Exit; // Nothing pending - ordinary startup, nothing to do here.

  try
    RealIni := GetIniFilename;
    RealDict := WideIncludeTrailingPathDelimiter(g_AppDataDictPath) + 'perso.dic';

    // This runs before any form is created and before LoadSettings has
    // read a single byte, so nothing in the app has these files open yet -
    // a plain overwrite-copy is safe here in a way it isn't once the app
    // is actually running (see bttRestoreConfigurationClick).
    WideCopyFile(PendingIni, RealIni, False);
    if WideFileExists(PendingDict) then
      WideCopyFile(PendingDict, RealDict, False);
  finally
    // Clean up regardless of outcome, so a partial/failed restore doesn't
    // keep re-triggering on every future startup.
    if WideFileExists(PendingIni) then DeleteFile(PendingIni);
    if WideFileExists(PendingDict) then DeleteFile(PendingDict);
    RemoveDir(PendingFolder);
  end;
end;

//------------------------------------------------------------------------------

function GetVTVColumnByName(Vtv : TVirtualStringTree; Name : WideString) : TVirtualTreeColumn;
var i : Integer;
    Column : TVirtualTreeColumn;
begin
  for i := 0 to Vtv.Header.Columns.Count-1 do
  begin
    Column := Vtv.Header.Columns.Items[i];
    if (Column.Text = Name) then
    begin
      Result := Column;
      Exit;
    end;
  end;
  Result := nil;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveSettings;
var IniFile : TIniFile;
    IniFilename : WideString;
    i : Integer;
    VisibleExtraColumnsList : TStrings;
    ColumnsPositionList : TStrings;
    ColumnsWidthList : TStrings;
    ColumnName : WideString;
    Column : TVirtualTreeColumn;
begin
  IniFilename := GetIniFilename;
  try
    IniFile := TIniFile.Create(IniFilename);
    MRUList.SaveIni(IniFile, 'MRUList');
    // Fork: the app settings, not those of the active preset.
    ConfigObject.SaveAppSettings(IniFile);
    SaveFormPosition(IniFile, MainForm);
    SaveFormPosition(IniFile, ErrorReportForm);
    SaveFormPosition(IniFile, SuggestionForm);
    SaveFormPosition(IniFile, DetachedVideoForm);
    SaveFormPosition(IniFile, LogForm);
    SaveFormPosition(IniFile, FindForm);
    SaveFormPosition(IniFile, DiffSubsForm);
    if PrefFormInitialized then
      SaveFormPosition(IniFile, PreferencesFormInstance);
    if Assigned(SilentZoneForm) then
      SaveFormPosition(IniFile, SilentZoneForm);
    if Assigned(SpellCheckForm) then
      SaveFormPosition(IniFile, SpellCheckForm);
    // Translation Memory forms -- same lazy-creation pattern as
    // SilentZoneForm/SpellCheckForm above (Antonis+Trias, 15/9/2026).
    if Assigned(FNomenclatureForm) then
    begin
      SaveFormPosition(IniFile, FNomenclatureForm);
      FNomenclatureForm.SaveColumnWidths(IniFile);
    end;
    if Assigned(FTerminologyForm) then
    begin
      SaveFormPosition(IniFile, FTerminologyForm);
      FTerminologyForm.SaveColumnWidths(IniFile);
    end;
    if Assigned(FToponymsForm) then
    begin
      SaveFormPosition(IniFile, FToponymsForm);
      FToponymsForm.SaveColumnWidths(IniFile);
    end;
    if Assigned(FMemoryForm) then
    begin
      SaveFormPosition(IniFile, FMemoryForm);
      FMemoryForm.SaveColumnWidths(IniFile);
    end;

    IniFile.WriteInteger('Windows', 'MainForm_PanelTop_Height', PanelTop.Height);
    IniFile.WriteInteger('Windows', 'MainForm_PanelBottom_Height', PanelBottom.Height);
    IniFile.WriteBool('Windows', 'DetachedVideo', MenuItemDetachVideoWindow.Checked);
    IniFile.WriteBool('Windows', 'ShowVideo', ShowingVideo);
    IniFile.WriteInteger('Windows', 'ColumnsVideoPanel_Width', FColumnsVideoWidth);

    IniFile.WriteInteger('General', 'Volume', tbVolume.Position);
    IniFile.WriteInteger('General', 'DelayLastApplyTo', FDelayLastApplyTo);
    IniFile.WriteInteger('General', 'DelayLastShiftType', FDelayLastShiftType);

    // Save column settings
    VisibleExtraColumnsList := TStringList.Create;
    for i := 0 to GeneralJSPlugin.ExtraColumnsCount-1 do
    begin
      ColumnName := GeneralJSPlugin.GetColumnTitle(LAST_CORE_COL_INDEX + 1 + i);
      Column := GetVTVColumnByName(vtvSubsList, ColumnName);
      if Assigned(Column) and (coVisible in Column.Options)  then
      begin
        VisibleExtraColumnsList.Add(ColumnName);
      end;
    end;
    IniFile.WriteString('General', 'VisibleExtraColumns', VisibleExtraColumnsList.CommaText);
    FreeAndNil(VisibleExtraColumnsList);

    ColumnsPositionList := TStringList.Create;
    ColumnsWidthList := TStringList.Create;
    // FIX: key by column NAME (Column.Text) instead of raw positional
    // index. The old format saved plain "50,100,100,..." lists, matched
    // back up on load purely by counting -- the moment the actual set of
    // columns changes between app versions (a column added, removed, or
    // just added in a different spot, like Style/Duration/Stop here),
    // "the 7th saved number" no longer means the same thing as "the 7th
    // column today", and everything from that point on reads back wrong
    // or gets silently skipped. Name=Value pairs have no such fragility:
    // whichever columns exist today just look themselves up by name,
    // unaffected by anything that changed around them.
    for i := 0 to vtvSubsList.Header.Columns.Count-1 do
    begin
      Column := vtvSubsList.Header.Columns.Items[i];
      ColumnsPositionList.Values[Column.Text] := IntToStr(Column.Position);
      ColumnsWidthList.Values[Column.Text] := IntToStr(Column.Width);
    end;
    IniFile.WriteString('General', 'ColumnsPosition', ColumnsPositionList.CommaText);
    FreeAndNil(ColumnsPositionList);
    IniFile.WriteString('General', 'ColumnsWidth', ColumnsWidthList.CommaText);
    FreeAndNil(ColumnsWidthList);
    
    IniFile.WriteString('General', 'HiddenByUserCoreColumns', HiddenByUserCoreColumnsList.CommaText);
    IniFile.WriteString('General', 'ShownByUserCoreColumns', ShownByUserCoreColumnsList.CommaText);

    // VO textbox
    IniFile.WriteInteger('Windows', 'MemoSubtitleVO_Width', MemoSubtitleVO.Width);

    // Browser panel (WordReference/Glosbe/Chat API/Chat AI) width - shared across all 4 tabs
    // FEATURE: "Lock video window with columns" - while the video is shown in
    // the dictionary / AI tabs their width is borrowed; save the user's own.
    if FTabsVideoLayoutApplied then
      IniFile.WriteInteger('Windows', 'BrowserPanel_Width', FSavedBrowserPanelWidth)
    else
      IniFile.WriteInteger('Windows', 'BrowserPanel_Width', PanelGlosbeHalf.Width);

    // Text pipe
    IniFile.WriteBool('TextPipe', 'ShowTextPipe', MemoTextPipe.Visible);
    IniFile.WriteInteger('TextPipe', 'TextPipeAutoOption', GetTextPipeAutoOption);

    // Default dictionnry
    IniFile.WriteString('General', 'Dictionary', StartupDictionary);

    IniFile.Free;
  except
    on E: Exception do MessageBox(Handle, PChar(E.Message), nil, MB_OK or MB_ICONERROR);
  end;
end;

//------------------------------------------------------------------------------

// Fork: the very first start asks, for each setting that the Spirit edition,
// VSS 2 and VSS Enhanced set differently, which one to use (AskHabits, in
// PreferencesFormUnit; Preferences has a button to set them again). The
// answers are written to the ini at once and then read like any other
// setting: they are the app's settings, and a preset that sets one of them
// overrides it while it is active.
procedure AskFirstRunSettings(IniFile : TCustomIniFile);
var C : THabitChoices;
    Row : Integer;
begin
  for Row := 0 to HABIT_ROWS-1 do
    C[Row] := -1;
  AskHabits(C, True, '');
  // Closed some other way (Alt+F4): a row left without an answer keeps the
  // in-code default (VSS 2).
  for Row := 0 to HABIT_ROWS-1 do
  begin
    if C[Row] < 0 then
      C[Row] := 1;
    WriteHabitKeys(IniFile, Row, C[Row]);
  end;
end;

procedure TMainForm.LoadSettings;
var IniFile : TIniFile;
    IniFilename : WideString;
    i : Integer;
begin
  ConfigObject.SetDefaultHotKeys(TntActionList1);

  IniFilename := GetIniFilename;
  // FIX: make VisualSubSync.ini Unicode once, at startup, before anything
  // writes to it - otherwise non-ANSI (e.g. Chinese/Japanese) file names
  // in the recent files list (MRU) were saved as "?". Once the file has
  // the UTF-16 BOM, every later TIniFile write to it (MRU, settings,
  // hotkeys...) is Unicode too. See EnsureUnicodeIniFile (MiscToolsUnit).
  EnsureUnicodeIniFile(IniFilename);
  IniFile := TIniFile.Create(IniFilename);

  MRUList.LoadIni(IniFile, 'MRUList');

  // Fork: first start (no lengthening target saved yet): ask for the settings
  // that differ between the Spirit edition and VSS 2 / Enhanced. The answers
  // are saved at once and then read below like any other setting.
  if not (IniFile.ValueExists('Misc', 'RsTargetMode') or
    IniFile.ValueExists('Misc', 'RsTargetValue') or
    IniFile.ValueExists('Misc', 'SpaceKeyRSTargetIndex')) then
    AskFirstRunSettings(IniFile);
  ConfigObject.LoadIni(IniFile, False);
  // Fork: the saved settings are the app's; the preset active when VSS was
  // closed goes on top of them again.
  if ConfigObject.PresetFile <> '' then
  begin
    if WideFileExists(PresetFilePath(ConfigObject.PresetFile)) then
      ConfigObject.ApplyPresetFile(PresetFilePath(ConfigObject.PresetFile))
    else
      ConfigObject.ClearActivePreset;
    for i := 0 to MenuItemLoadPresets.Count-1 do
      MenuItemLoadPresets[i].Checked := (ConfigObject.PresetFile <> '') and
        SameText(MenuItemLoadPresets[i].Hint, ConfigObject.PresetFile);
  end;
  DiagSetEnabled(ConfigObject.DebugLog, g_UserDataPath,
    ApplicationName + ' ' + AppVersionText);
  // Keep the toolbar toggle button in sync with the setting it controls,
  // whether that setting was just loaded from ini or is still at its
  // in-code default.
  bttVideoAlwaysOnTop.Down := ConfigObject.VideoAlwaysOnTop;
  UpdateVideoAlwaysOnTopIcon;
  // Same idea as VideoAlwaysOnTop above: apply whatever theme was saved
  // last session (or the in-code default 'Windows' the very first time).
  // cbTheme/MenuItemTheme were already filled in FormCreate, so this just
  // has to select/check the right one and switch the actual style.
  ApplyTheme(ConfigObject.ApplicationTheme);
  SetShortcut(IsTimingMode);
  ApplyMouseSettings;
  ApplyFontSettings;
  ApplyMiscSettings;

  // FIX (built-in defaults, 20/11/2026): the very first start (nothing
  // saved yet) opens the main window maximized.
  if not IniFile.ValueExists('Windows', 'MainForm_State') then
    MainForm.WindowState := wsMaximized;
  LoadFormPosition(IniFile,MainForm);
  LoadFormPosition(IniFile,ErrorReportForm);
  LoadFormPosition(IniFile,SuggestionForm);
  LoadFormPosition(IniFile,DetachedVideoForm);
  LoadFormPosition(IniFile,LogForm);
  LoadFormPosition(IniFile,FindForm);
  LoadFormPosition(IniFile,DiffSubsForm);

  Show;

  PanelTop.Height := IniFile.ReadInteger('Windows', 'MainForm_PanelTop_Height',
    PanelTop.Height);
  PanelBottom.Height := IniFile.ReadInteger('Windows', 'MainForm_PanelBottom_Height',
    PanelBottom.Height);
  StatusBarMainPanel.Top := Maxint;

  tbVolume.Position := IniFile.ReadInteger('General', 'Volume', 100);
  // -1 = nothing remembered yet: the Delay window keeps its own defaults.
  FDelayLastApplyTo := IniFile.ReadInteger('General', 'DelayLastApplyTo', -1);
  FDelayLastShiftType := IniFile.ReadInteger('General', 'DelayLastShiftType', -1);

  StartupDetachVideo := IniFile.ReadBool('Windows', 'DetachedVideo', False);
  StartupShowVideo := IniFile.ReadBool('Windows', 'ShowVideo', True);
  // 0 = never set => 1/3 of the row (see UpdateColumnsVideoWidth)
  FColumnsVideoWidth := IniFile.ReadInteger('Windows', 'ColumnsVideoPanel_Width', 0);

  // Default dictionary
  StartupDictionary := IniFile.ReadString('General','Dictionary','');

  // VO textbox
  MemoSubtitleVO.Width := IniFile.ReadInteger('Windows', 'MemoSubtitleVO_Width', 400);

  // Browser panel (WordReference/Glosbe/Chat API/Chat AI) width - shared across all 4 tabs
  SyncBrowserPanelWidth(IniFile.ReadInteger('Windows', 'BrowserPanel_Width', 594));

  // Text pipe
  if IniFile.ReadBool('TextPipe', 'ShowTextPipe', False) then
    ActionShowHideTextPipe.Execute;
  SetTextPipeAutoOption(IniFile.ReadInteger('TextPipe', 'TextPipeAutoOption', 0));

  // Autoscroll options
  chkAutoScrollWAVDisp.Checked := ConfigObject.AutoScrollWavDisplay;
  chkAutoScrollSub.Checked := ConfigObject.AutoScrollSubtitles;

  LoadColumnsSettings(IniFile);

  WAVDisplayer.UpdateColors;

  // Hide/disable menu items that aren't relevant to this build.
  MenuItemHelp.Visible := False;
  if IsUniversalAppEnviroment = True then MenuItemCheckUpdates.Visible := False;
  N29.Visible := False;
  N31.Visible := False;
  MenuItemGooglePage.Visible := False;
  MenuItemGetMoreDictionaries.Enabled := False;

  IniFile.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.LoadColumnsSettings(IniFile : TIniFile);
var Column : TVirtualTreeColumn;
    z, NewPos, NewWidth : Integer;
    MenuItem : TTntMenuItem;
    ColumnsPositionList, ColumnsWidthList : TStrings;
    SavedValue : string;

    StartupHiddenByUserCoreColumns, StartupShownByUserCoreColumns, StartupColumnsPosition, StartupColumnsWidth : string;
    TargetPositions : array of Integer;
    p : Integer;
begin
  StartupHiddenByUserCoreColumns := IniFile.ReadString('General', 'HiddenByUserCoreColumns', '');
  StartupShownByUserCoreColumns := IniFile.ReadString('General', 'ShownByUserCoreColumns', '');
  StartupColumnsPosition := IniFile.ReadString('General', 'ColumnsPosition', '');
  StartupColumnsWidth := IniFile.ReadString('General', 'ColumnsWidth', '');

  ColumnsPositionList := TStringList.Create;
  ColumnsPositionList.CommaText := StartupColumnsPosition;
  ColumnsWidthList := TStringList.Create;
  ColumnsWidthList.CommaText := StartupColumnsWidth;
  HiddenByUserCoreColumnsList.CommaText := StartupHiddenByUserCoreColumns;
  ShownByUserCoreColumnsList.CommaText := StartupShownByUserCoreColumns;

  // -1 = no valid saved position for that column (keep its current one)
  SetLength(TargetPositions, vtvSubsList.Header.Columns.Count);
  for z := 0 to High(TargetPositions) do
    TargetPositions[z] := -1;

  // FIX: look up each column's saved Position/Width by its NAME
  // (Column.Text) rather than by matching/assuming positional index --
  // see the matching comment in SaveSettings for why the old index-based
  // scheme silently broke once the set of columns changed between
  // versions (Style/Duration/Stop existing today but not when an older
  // .ini was last saved). A name that isn't found in the saved lists
  // (SavedValue = '') just means "nothing saved for this column yet" --
  // keep its current (design-time default) value rather than touching it.
  for z := 0 to vtvSubsList.Header.Columns.Count-1 do
  begin
    Column := vtvSubsList.Header.Columns.Items[z];

    SavedValue := ColumnsPositionList.Values[Column.Text];
    // FIX (built-in defaults, 20/11/2026): with no saved position, the
    // Override column goes last, after the extra columns (RS/CPS/Duration).
    if (SavedValue = '') and (Column.Text = 'Override') then
      TargetPositions[z] := vtvSubsList.Header.Columns.Count - 1;
    if (SavedValue <> '') then
    begin
      NewPos := StrToIntDef(SavedValue, Column.Position);
      // Same defensive reasoning as the width floor below: a saved
      // position outside the valid range can only be leftover bad data,
      // never something the user actually did by dragging a column.
      // FIX: only remember the target here - the actual Position
      // assignments are done after this loop, see the comment there.
      if (NewPos >= 0) and (NewPos < vtvSubsList.Header.Columns.Count) then
        TargetPositions[z] := NewPos;
    end;

    SavedValue := ColumnsWidthList.Values[Column.Text];
    if (SavedValue <> '') then
    begin
      NewWidth := StrToIntDef(SavedValue, Column.Width);
      // Defensive floor: a width smaller than the column's own MinWidth
      // can only be a leftover bad value (e.g. from an intermediate build
      // during development that saved a corrupted 0/near-0 width for this
      // column) rather than something the user deliberately chose -- a
      // column shrunk below its own declared minimum isn't a valid state
      // to begin with, so treat it the same as "nothing saved" instead of
      // faithfully reproducing whatever got written.
      if (NewWidth < Column.MinWidth) then
        NewWidth := Column.MinWidth;
      Column.Width := NewWidth;
    end;

    // FIX: this list is specifically "hidden by user *CORE* columns" --
    // it's only ever meant to apply to the hardcoded columns InitVTV adds
    // (#, Start, Stop, Style, Text, VO/Other). "Extra" columns coming from
    // the JS plugin (RS, CPS, Duration -- anything past LAST_CORE_COL_INDEX)
    // have their own separate visibility list (VisibleExtraColumnsList),
    // already correctly applied earlier in InitVTVExtraColumns. Applying
    // this check unconditionally to every column meant an extra column
    // whose name had ever ended up in this list -- e.g. from an earlier,
    // buggy build that could mix the two lists up -- would get silently
    // re-hidden here on every single load, even though InitVTVExtraColumns
    // had just correctly turned it back on moments earlier.
    if (z <= LAST_CORE_COL_INDEX) and (HiddenByUserCoreColumnsList.IndexOf(Column.Text) <> -1) then
    begin
      Column.Options := Column.Options - [coVisible];
    end
    else if (z <= LAST_CORE_COL_INDEX) and (ShownByUserCoreColumnsList.IndexOf(Column.Text) <> -1) then
    begin
      Column.Options := Column.Options + [coVisible];
    end;
    MenuItem := TTntMenuItem.Create(SubListHeaderPopupMenu);
    MenuItem.Caption := Column.Text;
    MenuItem.OnClick := pmiToggleColumn;
    MenuItem.Checked := (coVisible in Column.Options);
    MenuItem.Tag := Integer(Column);
    Column.Tag := Integer(MenuItem);
    SubListHeaderPopupMenu.Items.Add(MenuItem);
  end;
  ColumnsPositionList.Free;
  ColumnsWidthList.Free;

  // FIX: setting a column's Position MOVES it, shifting every column in
  // between by one place. The saved positions used to be applied in column
  // INDEX order (#, Start, Stop, ... RS, CPS, Duration), so a later move
  // could push an already-placed column out of its place - e.g. moving
  // Duration to position 0 last shifted everything else one place right.
  // Any order that brought extra columns (RS/CPS/Duration) to the front
  // came back scrambled on the next start, and got a bit worse every time
  // it was saved again. Applying them in ascending TARGET position order
  // (position 0 first, then 1, ...) never disturbs a column already placed.
  for p := 0 to High(TargetPositions) do
    for z := 0 to High(TargetPositions) do
      if (TargetPositions[z] = p) then
        vtvSubsList.Header.Columns.Items[z].Position := p;

  // FIX: everything above restores each column's width exactly as the
  // user last set it (or its design-time default) - it never checks
  // whether the combined total still fits the tree's visible width. That
  // was fine as long as the set of columns stayed the same, but adding a
  // new column elsewhere (e.g. "Override") can push the total past the
  // window from the very first launch, before the user has touched
  // anything, forcing horizontal scrolling. This one-time pass after
  // loading/restoring fixes that without touching how columns behave
  // during interactive resizing (see vtvSubsListHeaderColumnWidthTracking
  // for that, separate, live-drag case).
  EnforceSubsListColumnsTotalWidth;
end;

//------------------------------------------------------------------------------

// One-time correction: if the combined width of all currently visible
// vtvSubsList columns exceeds the tree's visible width, shrink starting
// from the rightmost (last in display Position order) visible column
// inward, down to each column's own MinWidth, until the total fits.
// Columns the user has explicitly sized are left completely untouched
// unless shrinking is unavoidable to make everything fit without a
// horizontal scrollbar - and even then, only as many columns as needed,
// starting from the right, are touched.
procedure TMainForm.EnforceSubsListColumnsTotalWidth;
var
  i, j, Total, Excess, ColCount, Reducible, Temp : Integer;
  OrderedIndexes : array of Integer;
  Column : TVirtualTreeColumn;
  Header : TVTHeader;
begin
  Header := vtvSubsList.Header;
  ColCount := Header.Columns.Count;
  if ColCount = 0 then Exit;

  SetLength(OrderedIndexes, ColCount);
  for i := 0 to ColCount - 1 do
    OrderedIndexes[i] := i;

  // Descending sort by display Position (column count is small, a simple
  // bubble sort is more than fast enough here).
  for i := 0 to ColCount - 2 do
    for j := 0 to ColCount - 2 - i do
      if Header.Columns[OrderedIndexes[j]].Position < Header.Columns[OrderedIndexes[j + 1]].Position then
      begin
        Temp := OrderedIndexes[j];
        OrderedIndexes[j] := OrderedIndexes[j + 1];
        OrderedIndexes[j + 1] := Temp;
      end;

  Total := 0;
  for i := 0 to ColCount - 1 do
    if coVisible in Header.Columns[i].Options then
      Inc(Total, Header.Columns[i].Width);

  Excess := Total - vtvSubsList.ClientWidth;
  if Excess <= 0 then Exit;

  for i := 0 to ColCount - 1 do
  begin
    if Excess <= 0 then Break;

    Column := Header.Columns[OrderedIndexes[i]];
    if not (coVisible in Column.Options) then Continue;

    Reducible := Column.Width - Column.MinWidth;
    if Reducible <= 0 then Continue;

    if Reducible >= Excess then
    begin
      Column.Width := Column.Width - Excess;
      Excess := 0;
    end
    else
    begin
      Column.Width := Column.MinWidth;
      Dec(Excess, Reducible);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ApplyMiscSettings;
begin
  WAVDisplayer.SceneChangeEnabled := ConfigObject.ShowSceneChange;
  WAVDisplayer.SceneChangeStartOffset := ConfigObject.SceneChangeStartOffset;
  WAVDisplayer.SceneChangeStopOffset := ConfigObject.SceneChangeStopOffset;
  WAVDisplayer.SceneChangeFilterOffset := ConfigObject.SceneChangeFilterOffset;
  WAVDisplayer.MinimumBlank := ConfigObject.SpaceKeyBlankBetweenSubtitles;
  // FIX: the cached scene-change zones / minimum-blank indicators don't
  // notice changed offsets or minimum blank by themselves - rebuild them.
  WAVDisplayer.InvalidateOverlayCaches;
  WAVDisplayer.UpdateView([uvfRange]);
  g_SceneChangeWrapper.SetOffsets(ConfigObject.SceneChangeStartOffset,
    ConfigObject.SceneChangeStopOffset,
    ConfigObject.SceneChangeFilterOffset);
  g_SceneChangeWrapper.SetVisible(ConfigObject.ShowSceneChange);

  g_VSSCoreWrapper.SetCpsTarget(ConfigObject.SpaceKeyCPSTarget);
  g_VSSCoreWrapper.SetRsTargetIndex(ConfigObject.NearestSpiritRsTargetIndex);
  g_VSSCoreWrapper.SetRsTargetX100(Round(ConfigObject.EffectiveRsTarget * 100));
  g_VSSCoreWrapper.SetMinimumDuration(ConfigObject.SpaceKeyMinimalDuration);
  g_VSSCoreWrapper.SetMinimumBlank(ConfigObject.SpaceKeyBlankBetweenSubtitles);
  g_VSSCoreWrapper.SetMaximumDuration(ConfigObject.MaximumSubtitleDuration);

  MenuItemShowHideSceneChange.Checked := ConfigObject.ShowSceneChange;

  // Quick & Smart & Silent Zone Panels
  PageQuickSmartSilentZonePanels.Visible := ConfigObject.QuickSmartSilentZonePanels;

  if CurrentProject.ShowVO then
   WAVDisplayer.ShowVO(not ConfigObject.DisableVOShowTextInWAVDisplay);

  // desktop composition
  if ConfigObject.ForceNoDesktopComposition AND DSiAeroIsEnabled AND
     ( (DSiGetWindowsVersion = wvWin7 ) OR (DSiGetWindowsVersion = wvWinVista ) ) then
   begin
    DSiAeroDisable();
   end;

  // check updates
  TimerChkUpdates.Enabled := false;
  if ConfigObject.CheckUpdates then
   TimerChkUpdates.Enabled := true;

end;

//------------------------------------------------------------------------------

procedure TMainForm.FinishLoadSettings;
var i : Integer;
begin
  if(ConfigObject.SwapSubtitlesList) then
    Self.SwapSubList(False);

  ApplyAutoBackupSettings;
  ApplyAISettings;

  // Fork: tick the active preset remembered from the last session (the
  // menu is built in FormCreate, before the settings are read).
  for i := 0 to MenuItemLoadPresets.Count-1 do
    MenuItemLoadPresets[i].Checked := (MenuItemLoadPresets[i].Hint <> '') and
      SameText(MenuItemLoadPresets[i].Hint, ConfigObject.PresetFile);
end;

//------------------------------------------------------------------------------

procedure TMainForm.LoadAfterParamsSettings;
var Idx : Integer;
begin
  if (not Assigned(CurrentProject)) or (CurrentProject.Dictionary = '') then
  begin
    // Fork: the last used dictionary, unless it is for another language
    // than the current one (preset > project > app): then the language's.
    Idx := FSpellChecker.GetDictIdx(StartupDictionary);
    if (GetTargetLanguage <> '') and
      not SameText(DictLanguageCode(StartupDictionary), GetTargetLanguage) and
      (DictionaryForLanguage(GetTargetLanguage) <> '') then
      Idx := FSpellChecker.GetDictIdx(DictionaryForLanguage(GetTargetLanguage));
    if (Idx <> -1) then
    begin
      LoadDict(Idx);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.InitVTV;
var Column : TVirtualTreeColumn;
begin
  with vtvSubsList do
  begin
    Font.Name := 'Arial';
    NodeDataSize := SizeOf(TTreeData);
    TreeOptions.MiscOptions := TreeOptions.MiscOptions + [toReportMode];
    TreeOptions.SelectionOptions := TreeOptions.SelectionOptions +
      [toFullRowSelect, toMultiSelect, toDisableDrawSelection {,toExtendedFocus}];
    TreeOptions.PaintOptions := TreeOptions.PaintOptions -
      [toShowTreeLines, toShowRoot] +
      [toHideFocusRect, toShowHorzGridLines, toShowVertGridLines, toUseBlendedSelection
        {, toHotTrack, toAlwaysHideSelection}];

    Header.Options := Header.Options + [hoVisible, hoDrag];
    Header.Style := hsFlatButtons;

    Column := Header.Columns.Add;
    Column.Text := '#';
    Column.Width := 50;
    Column.MinWidth := 25;
    Column.Options := Column.Options - [coAllowClick];

    Column := Header.Columns.Add;
    Column.Text := 'Start';
    Column.Width := 100;
    Column.MinWidth := 50;
    Column.Options := Column.Options - [coAllowClick];

    Column := Header.Columns.Add;
    Column.Text := 'Stop';
    Column.Width := 100;
    Column.MinWidth := 50;
    Column.Options := Column.Options - [coAllowClick];

    Column := Header.Columns.Add;
    Column.Text := 'Style';
    Column.Width := 100;
    Column.MinWidth := 60;
    Column.Options := Column.Options - [coAllowClick];

    Column := Header.Columns.Add;
    Column.Text := 'Text';
    Column.Options := Column.Options - [coAllowClick];
    Column.Width := 500;
    Column.MinWidth := 100;

    Column := Header.Columns.Add;
    Column.Text := 'VO/Other';
    Column.Options := Column.Options - [coAllowClick] - [coVisible];
    Column.Width := 500;
    Column.MinWidth := 100;

    Column := Header.Columns.Add;
    Column.Text := 'Override';
    Column.Options := Column.Options - [coAllowClick] - [coVisible];
    Column.Width := 300;
    Column.MinWidth := 100;

    //FocusedColumn := 2;

    OnGetText := vtvSubsListGetText;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.InitTMToolsPanel;
const
  LEFT_COL_LEFT = 5;
  LEFT_COL_WIDTH = 125;
  RIGHT_COL_LEFT = 145;
  RIGHT_COL_WIDTH = 100;
  ROW_GAP = 1;
  // Both columns use the same button height (Antonis, 25/11/2026).
  BUTTON_HEIGHT = 18;
  // Series row (cbTMSeries/ButtonTMSeriesAdd) is design-time, in the .dfm,
  // spanning the full panel width at the top (y=3..25). Everything below
  // starts right after that -- squeezed to every available pixel
  // (Antonis, 29/8/2026): panel now at the absolute 88px ceiling, minimal
  // padding/gaps throughout.
  ROW2_TOP = 27;
var
  Btn : TButton;
  YPos : Integer;
begin
  // Panel itself is design-time (main.dfm): series dropdown+button span
  // the full width at the top, two columns of three buttons sit below it:
  // TM / Save to TM / Auto Translate on the left, Toponyms / Nomenclature /
  // Terminology on the right (Antonis's sketch, 25/11/2026 -- before that
  // the left column was one tall Completion button). PanelTMTools' real
  // parent (PanelPlaybackControl) has a hard Height = 88 ceiling,
  // confirmed by walking the actual .dfm nesting -- everything here fits
  // inside that. Visible bvLowered border matches the other toolbox
  // groups. The buttons are created here in code rather than in the .dfm,
  // per VSS_TM_Proschedio v1 Section 8.2.
  //
  // Both columns use the same rows, height, font and gaps, so each left
  // button lines up with the right one next to it.
  //
  // Temporary styling until real icons are ready (Antonis): smaller font,
  // text captions kept for now. Once icons exist, these become icon-only
  // buttons with the caption moved to Hint/tooltip instead.

  // Left column: TM / Save to TM / Auto Translate.
  YPos := ROW2_TOP;

  Btn := TButton.Create(Self);
  Btn.Parent := PanelTMTools;
  Btn.SetBounds(LEFT_COL_LEFT, YPos, LEFT_COL_WIDTH, BUTTON_HEIGHT);
  Btn.Font.Size := 7;
  Btn.Font.Style := [fsBold];
  Btn.Caption := 'TM';
  Btn.Hint := 'Browse and edit the Translation Memory';
  Btn.ShowHint := True;
  Btn.OnClick := ButtonTMMemoryClick;
  ButtonTMMemory := Btn;
  Inc(YPos, BUTTON_HEIGHT + ROW_GAP);

  // Save to TM: the former Completion button (renamed 25/11/2026) -- same
  // field and handler, only its caption, size and hint changed.
  ButtonTMCompletion := TButton.Create(Self);
  ButtonTMCompletion.Parent := PanelTMTools;
  ButtonTMCompletion.SetBounds(LEFT_COL_LEFT, YPos, LEFT_COL_WIDTH, BUTTON_HEIGHT);
  ButtonTMCompletion.Font.Size := 7;
  ButtonTMCompletion.Font.Style := [fsBold];
  ButtonTMCompletion.Caption := 'Save to TM';
  ButtonTMCompletion.Hint := 'Save the selected subtitles (all of them, if none is selected) ' +
    'into the Translation Memory';
  ButtonTMCompletion.ShowHint := True;
  ButtonTMCompletion.OnClick := ButtonTMCompletionClick;
  Inc(YPos, BUTTON_HEIGHT + ROW_GAP);

  // Auto Translate: visible but disabled until that project is done.
  Btn := TButton.Create(Self);
  Btn.Parent := PanelTMTools;
  Btn.SetBounds(LEFT_COL_LEFT, YPos, LEFT_COL_WIDTH, BUTTON_HEIGHT);
  Btn.Font.Size := 7;
  Btn.Font.Style := [fsBold];
  Btn.Caption := 'Auto Translate';
  Btn.Enabled := False;
  ButtonTMAutoTranslate := Btn;

  // Right column: Toponyms / Nomenclature / Terminology, on the same rows.
  YPos := ROW2_TOP;

  Btn := TButton.Create(Self);
  Btn.Parent := PanelTMTools;
  Btn.SetBounds(RIGHT_COL_LEFT, YPos, RIGHT_COL_WIDTH, BUTTON_HEIGHT);
  Btn.Font.Size := 7;
  Btn.Font.Style := [fsBold];
  Btn.Caption := 'Toponyms';
  Btn.OnClick := ButtonTMToponymsClick;
  ButtonTMToponyms := Btn;
  Inc(YPos, BUTTON_HEIGHT + ROW_GAP);

  Btn := TButton.Create(Self);
  Btn.Parent := PanelTMTools;
  Btn.SetBounds(RIGHT_COL_LEFT, YPos, RIGHT_COL_WIDTH, BUTTON_HEIGHT);
  Btn.Font.Size := 7;
  Btn.Font.Style := [fsBold];
  Btn.Caption := 'Nomenclature';
  Btn.OnClick := ButtonTMNomenclatureClick;
  ButtonTMNomenclature := Btn;
  Inc(YPos, BUTTON_HEIGHT + ROW_GAP);

  Btn := TButton.Create(Self);
  Btn.Parent := PanelTMTools;
  Btn.SetBounds(RIGHT_COL_LEFT, YPos, RIGHT_COL_WIDTH, BUTTON_HEIGHT);
  Btn.Font.Size := 7;
  Btn.Font.Style := [fsBold];
  Btn.Caption := 'Terminology';
  Btn.OnClick := ButtonTMTerminologyClick;
  ButtonTMTerminology := Btn;
end;

//------------------------------------------------------------------------------

procedure TMainForm.RefreshTMSeriesDropdown;
var
  AllSeries : TArray<WideString>;
  I : Integer;
  PreviouslySelected : WideString;
begin
  PreviouslySelected := cbTMSeries.Text;

  cbTMSeries.Items.BeginUpdate;
  try
    cbTMSeries.Items.Clear;
    AllSeries := TMGetAllSeries(GetTMDatabaseFilename);
    for I := 0 to High(AllSeries) do
      cbTMSeries.Items.Add(AllSeries[I]);
  finally
    cbTMSeries.Items.EndUpdate;
  end;

  // Keep whatever was selected before the refresh, if it's still there
  // (e.g. after adding an unrelated new series via the "..." button).
  if PreviouslySelected <> '' then
    cbTMSeries.ItemIndex := cbTMSeries.Items.IndexOf(PreviouslySelected);
  // Setting ItemIndex in code does not fire OnChange (14/11/2026).
  UpdateTMCompletionStatus;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ButtonTMSeriesAddClick(Sender: TObject);
var
  SeriesNameInput : string;
begin
  DiagLog('Button Series ...');
  SeriesNameInput := '';
  if not InputQuery('Translation Memory', 'New series name:', SeriesNameInput) then
    Exit; // user cancelled

  SeriesNameInput := Trim(SeriesNameInput);
  if SeriesNameInput = '' then
  begin
    MessageBoxW(Handle, 'Series name cannot be empty.', 'Translation Memory',
      MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  if TMAddSeries(GetTMDatabaseFilename, SeriesNameInput) then
  begin
    RefreshTMSeriesDropdown;
    cbTMSeries.ItemIndex := cbTMSeries.Items.IndexOf(SeriesNameInput);
    UpdateTMCompletionStatus; // the newly added series is now selected
  end
  else
    MessageBoxW(Handle, 'Something went wrong while adding the series.', 'Translation Memory',
      MB_OK or MB_ICONERROR or MB_TOPMOST);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ButtonTMNomenclatureClick(Sender: TObject);
begin
  DiagLog('Button Nomenclature');
  OpenNomenclatureForm('');
end;

//------------------------------------------------------------------------------

// Shared by the Nomenclature button and the VO context menu item.
// PrefilledSearchText: '' means just open/bring forward with whatever
// search text is already there; non-empty means set it and search.
procedure TMainForm.OpenNomenclatureForm(const PrefilledSearchText : WideString);
var
  IniFile : TIniFile;
begin
  DiagLog('OpenNomenclatureForm: start');
  // The form opens with or without a selected series (Antonis+Trias,
  // 12/11/2026): searching, filters, Copy, Modify, Delete and Export don't
  // need one. Only Save (a NEW entry is tagged with the series) does, and
  // the form checks that itself at Save time -- see OnGetCurrentSeries.

  if not Assigned(FNomenclatureForm) then
  begin
    FNomenclatureForm := TTMNomenclatureForm.Create(Self);
    // PopupParent fixes staying above the main VSS window itself (same
    // fix already used for Find/Check Errors/Suggestions etc.) -- but it
    // can't outrank the video panel's own, separate Win32 HWND_TOPMOST
    // status. See below for how that's actually handled.
    FNomenclatureForm.PopupParent := Self;
    FNomenclatureForm.Init(GetTMDatabaseFilename, Trim(cbTMSeries.Text));
    // Overrides the plain caHide-only handler Init sets internally --
    // this version also restores the video's topmost status (see below).
    FNomenclatureForm.OnClose := NomenclatureFormClose;
    // Save asks for the series at the moment it saves, so picking a series
    // in the panel while the form is already open still counts.
    FNomenclatureForm.OnGetCurrentSeries :=
      function : WideString
      begin
        Result := Trim(cbTMSeries.Text);
      end;

    // Restores last saved window size/position (same [Windows] mechanism
    // as every other auxiliary form, e.g. SilentZoneForm) -- Init already
    // set Constraints.MinWidth/MinHeight from the as-designed size before
    // this runs, so a saved size can only grow the window, never shrink
    // it past that floor. Column widths are separate (see
    // TTMNomenclatureForm.LoadColumnWidths, called from Init) -- they
    // live in their own ini section since SaveFormPosition/LoadFormPosition
    // only know about the window itself. Antonis+Trias, 15/9/2026.
    IniFile := TIniFile.Create(GetIniFilename);
    try
      LoadFormPosition(IniFile, FNomenclatureForm);
      FNomenclatureForm.LoadColumnWidths(IniFile);
    finally
      IniFile.Free;
    end;
  end
  else
    // Already open (or hidden after being closed with X) -- refresh the
    // series in case the dropdown selection changed since it was created.
    FNomenclatureForm.UpdateCurrentSeries(Trim(cbTMSeries.Text));

  if PrefilledSearchText <> '' then
    FNomenclatureForm.SearchFor(PrefilledSearchText);

  // Rather than fight over which window "wins" real topmost status
  // (fragile, and made this form float over unrelated apps like the
  // browser in an earlier attempt), unconditionally suspend the video's
  // topmost while this form is open -- regardless of *why* it was
  // topmost (the checkbox, or just being on the Subtitle tab, where
  // UpdateDetachedVideoTopMost makes it topmost unconditionally).
  // Restored via that same, authoritative procedure on close, instead of
  // us trying to remember or guess what state to put it back in.
  // Antonis+Trias, 29/8/2026.
  if MenuItemDetachVideoWindow.Checked and DetachedVideoForm.HandleAllocated then
    SetWindowPos(DetachedVideoForm.Handle, HWND_NOTOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);

  // Non-modal (Antonis+Trias, 29/8/2026): stays on top but doesn't block
  // interacting with the main form (e.g. copying from a subtitle) while
  // it's open.
  FNomenclatureForm.Show;
  FNomenclatureForm.BringToFront;
end;

//------------------------------------------------------------------------------

procedure TMainForm.NomenclatureFormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide; // never destroy -- see FNomenclatureForm singleton reuse
  UpdateDetachedVideoTopMost; // restore whatever the video's real state should be
end;

//------------------------------------------------------------------------------

procedure TMainForm.pmiMemoSubtitleVOAddToNomenclatureClick(Sender: TObject);
begin
  DiagLog('VO menu: Add to Nomenclature');
  OpenNomenclatureForm(MemoSubtitleVO.SelText);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ButtonTMTerminologyClick(Sender: TObject);
begin
  DiagLog('Button Terminology');
  OpenTerminologyForm('');
end;

//------------------------------------------------------------------------------

// Shared by the Terminology button and the VO context menu item -- same
// pattern as OpenNomenclatureForm, including the series requirement.
procedure TMainForm.OpenTerminologyForm(const PrefilledSearchText : WideString);
var
  IniFile : TIniFile;
begin
  DiagLog('OpenTerminologyForm: start');
  // Opens with or without a selected series -- see OpenNomenclatureForm.

  if not Assigned(FTerminologyForm) then
  begin
    DiagLog('Terminology: Create');
    FTerminologyForm := TTMTerminologyForm.Create(Self);
    FTerminologyForm.PopupParent := Self;
    DiagLog('Terminology: Init (database)');
    FTerminologyForm.Init(GetTMDatabaseFilename, Trim(cbTMSeries.Text));
    DiagLog('Terminology: Init done');
    FTerminologyForm.OnClose := TerminologyFormClose;
    // See OpenNomenclatureForm.
    FTerminologyForm.OnGetCurrentSeries :=
      function : WideString
      begin
        Result := Trim(cbTMSeries.Text);
      end;

    // See OpenNomenclatureForm's comment for why this is here.
    IniFile := TIniFile.Create(GetIniFilename);
    try
      LoadFormPosition(IniFile, FTerminologyForm);
      FTerminologyForm.LoadColumnWidths(IniFile);
    finally
      IniFile.Free;
    end;
  end
  else
  begin
    DiagLog('Terminology: UpdateCurrentSeries');
    FTerminologyForm.UpdateCurrentSeries(Trim(cbTMSeries.Text));
  end;

  if PrefilledSearchText <> '' then
  begin
    DiagLog('Terminology: SearchFor');
    FTerminologyForm.SearchFor(PrefilledSearchText);
  end;

  // Same video-topmost suspend/restore as Nomenclature -- see
  // OpenNomenclatureForm's comment for why.
  if MenuItemDetachVideoWindow.Checked and DetachedVideoForm.HandleAllocated then
    SetWindowPos(DetachedVideoForm.Handle, HWND_NOTOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);

  DiagLog('Terminology: Show');
  FTerminologyForm.Show;
  FTerminologyForm.BringToFront;
  DiagLog('Terminology: shown');
end;

//------------------------------------------------------------------------------

procedure TMainForm.TerminologyFormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide; // never destroy -- see FTerminologyForm singleton reuse
  UpdateDetachedVideoTopMost;
end;

//------------------------------------------------------------------------------

procedure TMainForm.pmiMemoSubtitleVOAddToTerminologyClick(Sender: TObject);
begin
  DiagLog('VO menu: Add to Terminology');
  OpenTerminologyForm(MemoSubtitleVO.SelText);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ButtonTMToponymsClick(Sender: TObject);
begin
  DiagLog('Button Toponyms');
  OpenToponymsForm('');
end;

//------------------------------------------------------------------------------

// Shared by the Toponyms button and the VO context menu item. Unlike
// Nomenclature/Terminology, Toponyms has no series concept at all -- no
// series check, no series passed to Init (VSS_TM_Proschedio v6 Section
// 4/6). Always opens freely.
procedure TMainForm.OpenToponymsForm(const PrefilledSearchText : WideString);
var
  IniFile : TIniFile;
begin
  DiagLog('OpenToponymsForm: start');
  if not Assigned(FToponymsForm) then
  begin
    FToponymsForm := TTMToponymsForm.Create(Self);
    FToponymsForm.PopupParent := Self;
    FToponymsForm.Init(GetTMDatabaseFilename);
    FToponymsForm.OnClose := ToponymsFormClose;

    // See OpenNomenclatureForm's comment for why this is here.
    IniFile := TIniFile.Create(GetIniFilename);
    try
      LoadFormPosition(IniFile, FToponymsForm);
      FToponymsForm.LoadColumnWidths(IniFile);
    finally
      IniFile.Free;
    end;
  end;

  if PrefilledSearchText <> '' then
    FToponymsForm.SearchFor(PrefilledSearchText);

  if MenuItemDetachVideoWindow.Checked and DetachedVideoForm.HandleAllocated then
    SetWindowPos(DetachedVideoForm.Handle, HWND_NOTOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);

  FToponymsForm.Show;
  FToponymsForm.BringToFront;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ToponymsFormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide; // never destroy -- see FToponymsForm singleton reuse
  UpdateDetachedVideoTopMost;
end;

//------------------------------------------------------------------------------

procedure TMainForm.pmiMemoSubtitleVOAddToToponymsClick(Sender: TObject);
begin
  DiagLog('VO menu: Add to Toponyms');
  OpenToponymsForm(MemoSubtitleVO.SelText);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ButtonTMMemoryClick(Sender: TObject);
begin
  OpenMemoryForm;
end;

//------------------------------------------------------------------------------

// Translation Memory window (Antonis, 25/11/2026) -- same pattern as
// OpenNomenclatureForm (singleton, window size/columns from the ini,
// video topmost suspended while it is open). It opens on the series
// selected top right, or empty if there is none.
procedure TMainForm.OpenMemoryForm;
var
  IniFile : TIniFile;
begin
  if not Assigned(FMemoryForm) then
  begin
    FMemoryForm := TTMMemoryForm.Create(Self);
    FMemoryForm.PopupParent := Self;
    FMemoryForm.Init(GetTMDatabaseFilename, Trim(cbTMSeries.Text));
    FMemoryForm.OnClose := MemoryFormClose;
    // See OpenNomenclatureForm.
    FMemoryForm.OnGetCurrentSeries :=
      function : WideString
      begin
        Result := Trim(cbTMSeries.Text);
      end;

    IniFile := TIniFile.Create(GetIniFilename);
    try
      LoadFormPosition(IniFile, FMemoryForm);
      FMemoryForm.LoadColumnWidths(IniFile);
    finally
      IniFile.Free;
    end;
  end
  else
    FMemoryForm.UpdateCurrentSeries(Trim(cbTMSeries.Text));

  // Same video-topmost suspend/restore as Nomenclature -- see
  // OpenNomenclatureForm's comment for why.
  if MenuItemDetachVideoWindow.Checked and DetachedVideoForm.HandleAllocated then
    SetWindowPos(DetachedVideoForm.Handle, HWND_NOTOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);

  FMemoryForm.Show;
  FMemoryForm.BringToFront;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MemoryFormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide; // never destroy -- see FMemoryForm singleton reuse
  UpdateDetachedVideoTopMost;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemTMImportClick(Sender: TObject);
var
  OpenDlg : TTntOpenDialog;
  DatabaseFilename : WideString;
  ImportedCount, SkippedCount : Integer;
  ResultMessage : WideString;
  // Import that also corrects (Antonis, 22/11/2026).
  Conflicts : TTMImportConflictArray;
  UpdatedCount, FailedCount, I, KeptCount : Integer;
  ImportOk : Boolean;
begin
  OpenDlg := TTntOpenDialog.Create(Self);
  try
    OpenDlg.Title := 'Import Translation Memory';
    OpenDlg.Filter := 'XML files (*.xml)|*.xml|All files (*.*)|*.*';
    OpenDlg.Options := OpenDlg.Options + [ofFileMustExist];
    if not OpenDlg.Execute then
      Exit;

    DatabaseFilename := GetTMDatabaseFilename;

    // ExpectedTable = '' -- auto-detects and routes to whichever table
    // the file is for (v6 Proschedio Section 5, Option A;
    // Antonis+Trias, 15/9/2026). This is now the ONLY way to import --
    // the per-form Import buttons were removed the same day: those forms
    // require an already-selected series just to open (Nomenclature/
    // Terminology), which someone importing an unfamiliar series can't
    // do yet, so keeping Import only here avoids that dead end.
    //
    // Import that also corrects (Antonis, 22/11/2026): Nomenclature/
    // Toponyms/Terminology entries that already exist but differ come
    // back in Conflicts and are listed (TMImportConflictsFormUnit); only
    // the ticked ones are updated.
    //
    // TM_Main (Antonis, 25/11/2026): subtitles already in the memory (same
    // VO, same translation) are skipped; if some VO lines exist there with
    // another translation, one question decides whether those are added.
    ImportOk := TMImportFromXMLEx(DatabaseFilename, OpenDlg.FileName, '', ImportedCount,
      SkippedCount, ResultMessage, Conflicts,
      function (NewCount, SameCount, OtherCount : Integer) : TTMMainVariantsAnswer
      var
        Q : WideString;
      begin
        Q := WideFormat('%d new subtitles will be imported. %d are already in the ' +
          'Translation Memory and will be skipped.', [NewCount, SameCount]) + #13#10#13#10 +
          WideFormat('%d already exist with a different translation. Add these %d as well?',
            [OtherCount, OtherCount]) + #13#10#13#10 +
          WideFormat('Yes - add them (import %d)', [NewCount + OtherCount]) + #13#10 +
          WideFormat('No - skip them (import %d)', [NewCount]) + #13#10 +
          'Cancel - import nothing';
        case MessageBoxW(Handle, PWideChar(Q), 'Translation Memory Import',
          MB_YESNOCANCEL or MB_ICONQUESTION or MB_TOPMOST) of
          IDYES : Result := mvaAdd;
          IDNO  : Result := mvaSkip;
        else
          Result := mvaCancel;
        end;
      end);
    if ImportOk and (Length(Conflicts) > 0) then
    begin
      if TTMImportConflictsForm.Execute(Conflicts) then
      begin
        UpdatedCount := TMApplyImportConflicts(DatabaseFilename, Conflicts, FailedCount);
        KeptCount := 0;
        for I := 0 to High(Conflicts) do
          if not Conflicts[I].Apply then
            Inc(KeptCount);
        ResultMessage := ResultMessage + #13#10#13#10 +
          WideFormat('Updated with the file''s version: %d. Kept yours: %d.',
            [UpdatedCount, KeptCount]);
        if FailedCount > 0 then
          ResultMessage := ResultMessage + #13#10 + WideFormat('%d could not be ' +
            'updated (the term would collide with another existing entry).',
            [FailedCount]);
      end
      else
        ResultMessage := ResultMessage + #13#10#13#10 +
          WideFormat('Kept yours for all %d.', [Length(Conflicts)]);
    end;
    if ImportOk then
      MessageBoxW(Handle, PWideChar(ResultMessage), 'Translation Memory Import',
        MB_OK or MB_ICONINFORMATION or MB_TOPMOST)
    else
      MessageBoxW(Handle, PWideChar(ResultMessage), 'Translation Memory Import',
        MB_OK or MB_ICONERROR or MB_TOPMOST);

    // The series dropdown, and any of the 3 entry forms if currently
    // open, may now be stale (new series and/or new entries just came
    // in) -- refresh what's cheap and visible to refresh.
    RefreshTMSeriesDropdown;
    if Assigned(FMemoryForm) and FMemoryForm.Visible then
      FMemoryForm.Reload;
  finally
    OpenDlg.Free;
  end;
end;

//------------------------------------------------------------------------------

// Shared Save-dialog + export + result-message boilerplate for all 5
// Export submenu items -- only the table name and suggested filename
// differ between them.
procedure TMainForm.ExportTMTableViaDialog(const TableName, DefaultFilename : WideString);
var
  SaveDlg : TTntSaveDialog;
  DatabaseFilename : WideString;
  RecordCount : Integer;
begin
  SaveDlg := TTntSaveDialog.Create(Self);
  try
    SaveDlg.Title := 'Export Translation Memory - ' + TableName;
    SaveDlg.Filter := 'XML files (*.xml)|*.xml';
    SaveDlg.DefaultExt := 'xml';
    SaveDlg.FileName := DefaultFilename;
    SaveDlg.Options := SaveDlg.Options + [ofOverwritePrompt];
    if not SaveDlg.Execute then
      Exit;

    DatabaseFilename := GetTMDatabaseFilename;

    if TMExportTableToXML(DatabaseFilename, TableName, SaveDlg.FileName, RecordCount) then
      MessageBoxW(Handle, PWideChar(Format('Exported %d record(s) to:'#13#10'%s',
        [RecordCount, SaveDlg.FileName])), 'Translation Memory Export',
        MB_OK or MB_ICONINFORMATION or MB_TOPMOST)
    else
      MessageBoxW(Handle, 'Something went wrong while exporting.', 'Translation Memory Export',
        MB_OK or MB_ICONERROR or MB_TOPMOST);
  finally
    SaveDlg.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemTMExportAllBaseClick(Sender: TObject);
begin
  // "TM" (renamed from "All Base", Antonis 25/11/2026) = the whole TM_Main
  // table (the Save to TM button's data) -- confirmed with Trias, 15/9/2026.
  ExportTMTableViaDialog('Main', TMSuggestedExportFilename('VSS_TM_Main'));
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemTMExportNomenclatureClick(Sender: TObject);
begin
  ExportTMTableViaDialog('Nomenclature', TMSuggestedExportFilename('VSS_TM_Nomenclature'));
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemTMExportToponymsClick(Sender: TObject);
begin
  ExportTMTableViaDialog('Toponyms', TMSuggestedExportFilename('VSS_TM_Toponyms'));
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemTMExportTerminologyClick(Sender: TObject);
begin
  ExportTMTableViaDialog('Terminology', TMSuggestedExportFilename('VSS_TM_Terminology'));
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemTMExportSeriesClick(Sender: TObject);
begin
  ExportTMTableViaDialog('Series', TMSuggestedExportFilename('VSS_TM_Series'));
end;

//------------------------------------------------------------------------------

procedure TMainForm.ButtonTMCompletionClick(Sender: TObject);
// Save to TM (the former Completion, renamed by Antonis 25/11/2026). Saves
// the VO/translation pairs of the selected subtitles -- or of every
// subtitle, when none is selected -- into the Translation Memory, under
// the duplicate rule (TMClassifyMainPairs): the same pair is never saved
// twice, and the same VO with another translation only if the person
// says so. At most one question is asked.
var
  Node : PVirtualNode;
  NodeData : PTreeData;
  SourceTextForTM : WideString;
  TranslatedTextForTM : WideString;
  IdealDurationMs : Integer;
  SeriesNameInput : WideString;
  DatabaseFilename : WideString;
  SavedCount, SkippedCount, SamePairCount, NewCount, OtherCount,
    OtherSkippedCount, UsedCount, N, I : Integer;
  SummaryMsg : WideString;
  Sources, Translations : TArray<WideString>;
  Status : TTMMainPairStatusArray;
  UseAll, SaveOther : Boolean;
  ProjectFileName : WideString;
  LastRec : TTMCompletionRecord;
  Question : WideString;
begin
  DiagLog('Button Save to TM');

  // Series now comes from the persistent dropdown (VSS_TM_Proschedio v6
  // Section 3), not a per-click prompt. Explicit error, not a silent
  // fallback, if nothing is selected there.
  SeriesNameInput := Trim(cbTMSeries.Text);
  if SeriesNameInput = '' then
  begin
    MessageBoxW(Handle, 'Select a series first (top right dropdown).', 'Translation Memory',
      MB_OK or MB_ICONWARNING or MB_TOPMOST);
    Exit;
  end;

  DatabaseFilename := GetTMDatabaseFilename;

  // No subtitle selected = every subtitle of the project (25/11/2026),
  // confirmed by the question below.
  UseAll := vtvSubsList.SelectedCount = 0;

  SavedCount := 0;
  SkippedCount := 0;
  OtherSkippedCount := 0;
  UsedCount := 0;

  // 1. Collect the VO/translation pairs (GetTMPair: the same rules as
  // before -- override first, empty ones skipped), from the selection or
  // from every subtitle.
  N := 0;
  SetLength(Sources, 0);
  SetLength(Translations, 0);
  if UseAll then
    Node := vtvSubsList.GetFirst
  else
    Node := vtvSubsList.GetFirstSelected;
  while Assigned(Node) do
  begin
    Inc(UsedCount);
    NodeData := vtvSubsList.GetNodeData(Node);
    if GetTMPair(NodeData, SourceTextForTM, TranslatedTextForTM) then
    begin
      if N >= Length(Sources) then
      begin
        SetLength(Sources, N + 256);
        SetLength(Translations, N + 256);
      end;
      Sources[N] := SourceTextForTM;
      Translations[N] := TranslatedTextForTM;
      Inc(N);
    end
    else
      Inc(SkippedCount); // no translation and/or no VO/reference text
    if UseAll then
      Node := vtvSubsList.GetNext(Node)
    else
      Node := vtvSubsList.GetNextSelected(Node);
  end;
  SetLength(Sources, N);
  SetLength(Translations, N);

  if UsedCount = 0 then
  begin
    MessageBoxW(Handle, 'There are no subtitles to save.', 'Translation Memory',
      MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    Exit;
  end;

  // 2. Duplicate rule (Antonis, 25/11/2026) -- works for subtitles saved
  // before it existed too.
  Status := TMClassifyMainPairs(DatabaseFilename, SeriesNameInput, Sources, Translations);
  NewCount := 0;
  SamePairCount := 0;
  OtherCount := 0;
  for I := 0 to High(Status) do
    case Status[I] of
      mpsNew : Inc(NewCount);
      mpsSamePair : Inc(SamePairCount);
      mpsOtherTranslation : Inc(OtherCount);
    end;

  // 3. One question at most: when nothing was selected, and/or when some
  // VO lines are already there with another translation.
  SaveOther := True;
  if UseAll or (OtherCount > 0) then
  begin
    if UseAll then
      Question := WideFormat('No subtitles are selected, so all %d subtitles will be used.',
        [UsedCount])
    else
      Question := WideFormat('%d subtitles are selected.', [UsedCount]);
    Question := Question + #13#10#13#10 + WideFormat('%d new ones will be saved.', [NewCount]);
    if SamePairCount > 0 then
      Question := Question + WideFormat(' %d are already in the Translation Memory ' +
        'for "%s" and will be skipped.', [SamePairCount, SeriesNameInput]);
    if SkippedCount > 0 then
      Question := Question + WideFormat(' %d have no translation and/or no VO/reference text.',
        [SkippedCount]);
    ProjectFileName := '';
    if Assigned(CurrentProject) then
      ProjectFileName := WideExtractFileName(CurrentProject.Filename);
    if TMGetLastCompletion(DatabaseFilename, SeriesNameInput, ProjectFileName, LastRec) then
      Question := Question + #13#10 + WideFormat('Last Save to TM of this project: %s (%d saved).',
        [TMFormatDisplayDate(LastRec.CreatedDate), LastRec.SavedCount]);

    if OtherCount > 0 then
    begin
      Question := Question + #13#10#13#10 +
        WideFormat('%d already exist with a different translation. Add these %d as well?',
          [OtherCount, OtherCount]) + #13#10#13#10 +
        WideFormat('Yes - add them (save %d)', [NewCount + OtherCount]) + #13#10 +
        WideFormat('No - skip them (save %d)', [NewCount]) + #13#10 +
        'Cancel - save nothing';
      case MessageBoxW(Handle, PWideChar(Question), 'Translation Memory',
        MB_YESNOCANCEL or MB_ICONQUESTION or MB_TOPMOST) of
        IDYES : SaveOther := True;
        IDNO  : SaveOther := False;
      else
        Exit;
      end;
    end
    else
    begin
      Question := Question + #13#10#13#10 + 'Continue?';
      if MessageBoxW(Handle, PWideChar(Question), 'Translation Memory',
           MB_YESNO or MB_ICONQUESTION or MB_TOPMOST) <> IDYES then
        Exit;
    end;
  end;

  // 4. Save.
  for I := 0 to N - 1 do
  begin
    if Status[I] = mpsSamePair then
      Continue; // already there -- never saved twice
    if (Status[I] = mpsOtherTranslation) and not SaveOther then
    begin
      Inc(OtherSkippedCount);
      Continue;
    end;
    IdealDurationMs := TMCalculateIdealDurationMs(Translations[I]);
    if TMSaveMainEntry(DatabaseFilename, Sources[I], Translations[I],
         SeriesNameInput, IdealDurationMs) then
      Inc(SavedCount)
    else
      Inc(SkippedCount); // save itself failed -- treated the same as skipped
  end;

  // 5. History (14/11/2026): which project, when, how many of how many.
  // The kind stays 'Completion' in the database -- only the name on
  // screen changed -- so the history keeps recognising older rows.
  if SavedCount > 0 then
  begin
    ProjectFileName := '';
    if Assigned(CurrentProject) then
      ProjectFileName := WideExtractFileName(CurrentProject.Filename);
    TMAddCompletionRecord(DatabaseFilename, SeriesNameInput, ProjectFileName,
      'Completion', SavedCount, UsedCount);
  end;

  SummaryMsg := WideFormat('Saved %d to Translation Memory.', [SavedCount]);
  if SamePairCount > 0 then
    SummaryMsg := SummaryMsg + WideFormat(' %d already there (not saved again).', [SamePairCount]);
  if OtherSkippedCount > 0 then
    SummaryMsg := SummaryMsg + WideFormat(' %d with a different translation skipped.',
      [OtherSkippedCount]);
  if SkippedCount > 0 then
    SummaryMsg := SummaryMsg + WideFormat(' %d skipped (no translation and/or no VO/reference text).', [SkippedCount]);
  ShowStatusBarMessage(SummaryMsg);
  UpdateTMCompletionStatus;
  if Assigned(FMemoryForm) and FMemoryForm.Visible then
    FMemoryForm.Reload;
end;

//------------------------------------------------------------------------------

// The VO/translation pair Completion saves for one subtitle. Per
// VSS_TM_Proschedio v2 Section 0.3: override first if present, otherwise
// the normally computed VO text. False (nothing to save) when either side
// is empty -- v1 Section 7.1's Completion filter, confirmed with
// Antonis/Trias 26/8/2026; a "No VO" override is whitespace only, so it
// ends up empty here too. Moved out of ButtonTMCompletionClick unchanged
// (14/11/2026) so the status bar count uses exactly the same pairs.
function TMainForm.GetTMPair(NodeData : PTreeData;
  out SourceText, TranslatedText : WideString) : Boolean;
begin
  SourceText := '';
  TranslatedText := '';
  Result := False;
  if not Assigned(NodeData) then
    Exit;
  TranslatedText := Trim(NodeData.Range.Text);
  if NodeData.Range.VOTextOverride <> '' then
    SourceText := NodeData.Range.VOTextOverride
  else
    SourceText := GetVOText(NodeData, False);
  SourceText := Trim(SourceText);
  Result := (TranslatedText <> '') and (SourceText <> '');
end;

//------------------------------------------------------------------------------

// FEATURE: Completion status (Antonis+Trias, 14/11/2026). The TM part of
// the status bar (StatusBarPanelTM, right side): how many of this
// project's subtitles (the same pairs Completion saves) are already in the
// Translation Memory for the selected series, plus the last Completion
// recorded for this project file (TM_Completions). The count comes from
// TM_Main itself, so it also works for projects completed before the
// history existed. Refreshed on project load/close, series change,
// Completion and Import -- not on every edit.
procedure TMainForm.UpdateTMCompletionStatus;
var
  Node : PVirtualNode;
  NodeData : PTreeData;
  Src, Trn, SeriesName, DatabaseFilename, S : WideString;
  Sources, Translations : TArray<WideString>;
  InMemory : TArray<Boolean>;
  N, I, Found : Integer;
  LastRec : TTMCompletionRecord;
begin
  if not Assigned(StatusBarPanelTM) then
    Exit;
  if (not Assigned(CurrentProject)) or (CurrentProject.Filename = '') then
  begin
    StatusBarPanelTM.Caption := '';
    StatusBarPanelTM.Hint := '';
    Exit;
  end;
  SeriesName := Trim(cbTMSeries.Text);
  if SeriesName = '' then
  begin
    StatusBarPanelTM.Caption := ' TM: select a series to see the Save to TM status';
    StatusBarPanelTM.Hint := StatusBarPanelTM.Caption;
    Exit;
  end;

  DatabaseFilename := GetTMDatabaseFilename;
  N := 0;
  SetLength(Sources, 0);
  SetLength(Translations, 0);
  Node := vtvSubsList.GetFirst;
  while Assigned(Node) do
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    if GetTMPair(NodeData, Src, Trn) then
    begin
      if N >= Length(Sources) then
      begin
        SetLength(Sources, N + 256);
        SetLength(Translations, N + 256);
      end;
      Sources[N] := Src;
      Translations[N] := Trn;
      Inc(N);
    end;
    Node := vtvSubsList.GetNext(Node);
  end;
  SetLength(Sources, N);
  SetLength(Translations, N);

  try
    InMemory := TMPairsInMain(DatabaseFilename, SeriesName, Sources, Translations);
  except
    SetLength(InMemory, 0); // a status line must never stop VSS
  end;
  Found := 0;
  for I := 0 to High(InMemory) do
    if InMemory[I] then
      Inc(Found);

  if N = 0 then
    S := WideFormat(' TM (%s): no subtitles with both VO and translation yet', [SeriesName])
  else
    S := WideFormat(' TM (%s): %d of %d subtitles already in memory', [SeriesName, Found, N]);
  try
    if TMGetLastCompletion(DatabaseFilename, SeriesName,
         WideExtractFileName(CurrentProject.Filename), LastRec) then
      S := S + WideFormat(' - last Save to TM %s (%d saved)',
        [TMFormatDisplayDate(LastRec.CreatedDate), LastRec.SavedCount]);
  except
    // history only
  end;
  StatusBarPanelTM.Caption := S;
  StatusBarPanelTM.Hint := S + ' (double-click: Save to TM history)';
end;

procedure TMainForm.cbTMSeriesChange(Sender: TObject);
begin
  UpdateTMCompletionStatus;
end;

// Completion history window (Antonis+Trias, 14/11/2026) -- see
// TMCompletionHistoryFormUnit. Opens on the series selected top right.
procedure TMainForm.MenuItemTMCompletionHistoryClick(Sender: TObject);
begin
  TTMCompletionHistoryForm.ShowHistory(GetTMDatabaseFilename,
    Trim(cbTMSeries.Text));
end;

procedure TMainForm.StatusBarPanelTMDblClick(Sender: TObject);
begin
  MenuItemTMCompletionHistoryClick(Sender);
end;

//------------------------------------------------------------------------------

procedure TMainForm.InitVTVExtraColumns;
var Column : TVirtualTreeColumn;
    i : Integer;
    VisibleExtraColumnsList : TStrings;
    IniFile : TIniFile;
    IniFilename : WideString;
    StartupVisibleExtraColumns : string;
begin
  IniFilename := GetIniFilename;
  IniFile := TIniFile.Create(IniFilename);
  StartupVisibleExtraColumns := IniFile.ReadString('General', 'VisibleExtraColumns', '');
  IniFile.Free;

  VisibleExtraColumnsList := TStringList.Create;
  VisibleExtraColumnsList.CommaText := StartupVisibleExtraColumns;
  for i := 0 to GeneralJSPlugin.ExtraColumnsCount-1 do
  begin
    Column := vtvSubsList.Header.Columns.Add;
    Column.Text := GeneralJSPlugin.GetColumnTitle(LAST_CORE_COL_INDEX + 1 + i);
    Column.MinWidth := GeneralJSPlugin.GetColumnSize(LAST_CORE_COL_INDEX + 1 + i);
    // FIX: only MinWidth was ever set here, never Width itself. Whatever
    // the library's own default Width for a freshly Added column happens
    // to be, it's not guaranteed to be a sensible visible size -- give it
    // an explicit, reasonable starting Width (LoadColumnsSettings will
    // override this with a saved value once the user has resized it at
    // least once).
    Column.Width := Column.MinWidth;
    Column.Options := Column.Options - [coAllowClick];
    if (VisibleExtraColumnsList.IndexOf(Column.Text) = -1) then
    begin
      Column.Options := Column.Options - [coVisible];
    end;
  end;
  VisibleExtraColumnsList.Free;

  // FEATURE: "Lock video window with columns" - columns added/removed
  UpdateColumnsVideoWidth;
end;

//------------------------------------------------------------------------------


procedure TMainForm.InitGeneralJSPlugin;
var GeneralJSFilename : WideString;
begin
  // Init VSS Core Wrapper
  g_VSSCoreWrapper.Set_INDEX_COL_IDX(INDEX_COL_INDEX);
  g_VSSCoreWrapper.Set_START_COL_IDX(START_COL_INDEX);
  g_VSSCoreWrapper.Set_STOP_COL_IDX(STOP_COL_INDEX);
  g_VSSCoreWrapper.Set_STYLE_COL_IDX(STYLE_COL_INDEX);
  g_VSSCoreWrapper.Set_TEXT_COL_IDX(TEXT_COL_INDEX);
  g_VSSCoreWrapper.Set_VO_COL_IDX(VO_COL_INDEX);
  g_VSSCoreWrapper.Set_LAST_CORE_COL_IDX(LAST_CORE_COL_INDEX);

  g_VSSCoreWrapper.OnSubtitleChangeStart := OnSubtitleRangeJSWrapperChangeStart;
  g_VSSCoreWrapper.OnSubtitleChangeStop := OnSubtitleRangeJSWrapperChangeStop;
  g_VSSCoreWrapper.OnSubtitleChangeText := OnSubtitleRangeJSWrapperChangeText;

  g_VSSCoreWrapper.SetVSSCoreEngine(Self);

  GeneralJSPlugin := TSimpleJavascriptWrapper.Create;
  GeneralJSPlugin.CoreColumnsCount := COLUMN_COUNT;
  GeneralJSFilename := g_PluginPath + 'general\general_plugin.js';
  if WideFileExists(GeneralJSFilename) then
  begin
    GeneralJSPlugin.OnJSPluginError := LogForm.LogMsg;
    if GeneralJSPlugin.LoadScript(GeneralJSFilename) then
    begin
      GeneralJSPlugin.OnJSPluginSetStatusBarText := OnJsSetStatusBarText;
      InitVTVExtraColumns;
    end
    else
      LogForm.SilentLogMsg('Can''t load ' + GeneralJSFilename);
  end
  else
    LogForm.SilentLogMsg('Can''t find ' + GeneralJSFilename);
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnRecentMenuItemClick(Sender : TObject);
var MenuItem : TTntMenuItem;
begin
  MenuItem := Sender as TTntMenuItem;
  LoadProject(MenuItem.Caption);
end;

//------------------------------------------------------------------------------

procedure TMainForm.SetStatusBarPrimaryText(const Text : WideString);
begin
  StatusBarPrimaryText := Text;
  UpdateStatusBar;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateStatusBar;
var NewText : WideString;
begin
  if Length(StatusBarPrimaryText) > 0 then
  begin
    if Length(StatusBarSecondaryText) > 0 then
    begin
      NewText := StatusBarSecondaryText + ' (' + StatusBarPrimaryText + ')';
    end
    else
    begin
      NewText := StatusBarPrimaryText;
    end;
  end
  else
  begin
    NewText := StatusBarSecondaryText;
  end;


  if (NewText <> StatusBarPanel2.Caption) then
  begin
    StatusBarPanel2.Caption := NewText;
    StatusBarPanel2.Repaint;
  end;

end;

//------------------------------------------------------------------------------

procedure TMainForm.ShowStatusBarMessage(const Text : WideString;
  const Duration : Integer);
begin
  if (Text <> StatusBarSecondaryText) then
  begin
    StatusBarSecondaryText := Text;
    UpdateStatusBar;
  end;
  TimerStatusBarMsg.Interval := Duration;
  TimerStatusBarMsg.Enabled := True;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TimerStatusBarMsgTimer(Sender: TObject);
begin
  StatusBarSecondaryText := '';
  TimerStatusBarMsg.Enabled := False;
  UpdateStatusBar;
end;

//------------------------------------------------------------------------------

procedure TMainForm.EnableStyleControls(Enable : Boolean);
begin
  ActionStyles.Enabled := Enable;
  cbStyles.Enabled := Enable;
  bttStyles.Enabled := Enable;
end;

//------------------------------------------------------------------------------

procedure TMainForm.EnableControl(Enable : Boolean);
var i : Integer;
begin

  //ActionPreferences.Enabled := not Enable;
  ActionPlay.Enabled := Enable and (VideoRenderer.IsOpen or AudioOnlyRenderer.IsOpen);
  ActionStop.Enabled := ActionPlay.Enabled;
  ActionLoop.Enabled := ActionPlay.Enabled;
  ActionLoopSelStart.Enabled := ActionPlay.Enabled;
  ActionLoopSelEnd.Enabled := ActionPlay.Enabled;
  ActionNextSub.Enabled := Enable;
  ActionPreviousSub.Enabled := Enable;
  ActionPlaySelStart.Enabled := ActionPlay.Enabled;
  ActionPlaySelEnd.Enabled := ActionPlay.Enabled;
  ActionPlayToEnd.Enabled := ActionPlay.Enabled;
  ActionPlay1sBefore.Enabled := ActionPlay.Enabled;
  ActionPause.Enabled := ActionPlay.Enabled;
  ActionSetPlaybackRate60.Enabled := ActionPlay.Enabled;
  ActionSetPlaybackRate70.Enabled := ActionPlay.Enabled;
  ActionSetPlaybackRate80.Enabled := ActionPlay.Enabled;
  ActionSetPlaybackRate90.Enabled := ActionPlay.Enabled;
  ActionSetPlaybackRate100.Enabled := ActionPlay.Enabled;
  ActionShiftForwardWaveForm.Enabled := ActionPlay.Enabled;
  ActionShiftBackwardWaveForm.Enabled := ActionPlay.Enabled;

  ActionToggleTimingMode.Enabled := ActionPlay.Enabled;
  bttWorkingMode.Enabled := ActionToggleTimingMode.Enabled;

  ActionZoomIn.Enabled := Enable;
  ActionZoomOut.Enabled := Enable;
  ActionZoomSelection.Enabled := Enable;
  ActionZoomAll.Enabled := Enable;
  ActionZoomVertical.Enabled := Enable;

  ActionFind.Enabled := Enable;
  ActionFindNext.Enabled := Enable;
  ActionGoto.Enabled := Enable;
  ActionCheckErrors.Enabled := Enable;
  ActionFixCommonErrors.Enabled := Enable;
  ActionRemoveTextForHi.Enabled := Enable;
  MenuItemSeFix.Enabled := Enable;
  if not NetFramework4Installed() then
  begin
    ActionFixCommonErrors.Enabled := False;
    ActionRemoveTextForHi.Enabled := False;
    MenuItemSeFix.Enabled := False;
  end;
  ActionDelay.Enabled := Enable;
  ActionDelaySynchToCursor.Enabled := Enable;
  if Assigned(ActionAlignVOToCursor) then
    ActionAlignVOToCursor.Enabled := Enable;
  ActionDelayMoveNegative200.Enabled := Enable;
  ActionDelayMoveNegative100.Enabled := Enable;
  ActionDelayMoveNegative50.Enabled := Enable;
  ActionDelayMoveNegative10.Enabled := Enable;
  ActionDelayMovePositive200.Enabled := Enable;
  ActionDelayMovePositive100.Enabled := Enable;
  ActionDelayMovePositive50.Enabled := Enable;
  ActionDelayMovePositive10.Enabled := Enable;
  ActionResynchToolsSetPos.Enabled := Enable;
  if not Enabled then ActionResynchToolsDelPos.Enabled := Enable;
  if not Enabled then ActionResynchToolsReset.Enabled := Enable;
  ActionInsertTextFile.Enabled := Enable;
  ActionDiffSubFiles.Enabled := Enable AND (CurrentProject.SubtitlesVO<>'');

  ActionShowHideSceneChange.Enabled := Enable;
  ActionShowHideVideo.Enabled := Enable AND (CurrentProject.VideoStreamCount > '');
  ActionDetachVideo.Enabled := Enable;
  ActionProjectProperties.Enabled := Enable;
  ActionReload.Enabled := Enable;
  ActionSaveAs.Enabled := Enable;
  ActionZipSubtitle.Enabled := Enable;
  ActionExportToSSA.Enabled := Enable;
  ActionExportToWAV.Enabled := Enable;
  ActionShowStartFrame.Enabled := Enable and VideoRenderer.IsOpen;
  ActionShowStopFrame.Enabled := Enable and VideoRenderer.IsOpen;
  ActionShowFrameAtCursor.Enabled := Enable and VideoRenderer.IsOpen;

  vtvSubsList.Enabled := Enable;
  MemoLinesCounter.Enabled := Enable;
  MemoSubtitleText.Enabled := Enable and
    ((not ConfigObject.DisableSubtitleEdition) or IsNormalMode);
  MemoSubtitleVO.Enabled := Enable and
    ((not ConfigObject.DisableSubtitleEdition) or IsNormalMode);
  ActionToggleVO.Enabled := Enable;
  ActionShowHideSubs.Enabled := Enable;

  edSelBegin.Enabled := Enable;
  labelSelBegin.Enabled := Enable;
  edSelEnd.Enabled := Enable;
  labelSelEnd.Enabled := Enable;
  edSelLength.Enabled := Enable;
  labelSelLenght.Enabled := Enable;
  edViewBegin.Enabled := Enable;
  edViewEnd.Enabled := Enable;
  edViewLength.Enabled := Enable;

  bttFastLess200ms.Enabled := Enable;
  bttFastLess100ms.Enabled := Enable;
  bttFastLess50ms.Enabled := Enable;
  bttFastLess10ms.Enabled := Enable;

  bttFastMore200ms.Enabled := Enable;
  bttFastMore100ms.Enabled := Enable;
  bttFastMore50ms.Enabled := Enable;
  bttFastMore10ms.Enabled := Enable;

  bttFastSmartWavCursor.Enabled := Enable;
  // The VO button follows its action (ActionAlignVOToCursor), so the action
  // is switched too - also keeps its menu item / hotkey off with no project.
  if Assigned(ActionAlignVOToCursor) then
    ActionAlignVOToCursor.Enabled := Enable;
  if Assigned(bttFastSmartWavCursorVO) then
    bttFastSmartWavCursorVO.Enabled := Enable;
  chkFastSmartWavCursor.Enabled := Enable;

  PageQuickSmartSilentZonePanels.Enabled := Enable;
  PageQuickSmartSilentZonePanels.ActivePageIndex := 0;


  chkAutoScrollWAVDisp.Enabled := Enable;
  chkAutoScrollSub.Enabled := Enable;
  lbAutoScroll.Enabled := Enable;

  ActionClose.Enabled := Enable;
  if Assigned(CurrentProject) then
    ActionSave.Enabled := CurrentProject.IsDirty
  else
    ActionSave.Enabled := False;
  ActionOpenProjectFolder.Enabled := Enable;
  ActionTranslationTemplate.Enabled := Enable;

  lblVolume.Enabled := Enable;
  tbVolume.Enabled := Enable;

  PanelVideo.Enabled := Enable;
  if Assigned(PanelVideoColumns) then
  begin
    PanelVideoColumns.Enabled := Enable;
    for i := 0 to High(FTabVideoPanels) do
      if Assigned(FTabVideoPanels[i]) then
        FTabVideoPanels[i].Enabled := Enable;
  end;
  
  EnableFpsMenu(Enable);

end;

//------------------------------------------------------------------------------

procedure TMainForm.EnableFpsMenu(Enable : Boolean);
begin
  MenuItemFpsAdaptation.Enabled:= Enable;
  if not Enable then Exit;

  ChangeFpsTrueCinemaToCinema.Enabled := False;
  ChangeFpsPalToCinema.Enabled := False;
  ChangeFpsNtscToCinema.Enabled := False;

  ChangeFpsCinemaToTrueCinema.Enabled := False;
  ChangeFpsPalToTrueCinema.Enabled := False;
  ChangeFpsNtscToTrueCinema.Enabled := False;

  ChangeFpsCinemaToPal.Enabled := False;
  ChangeFpsTrueCinemaToPal.Enabled := False;
  ChangeFpsNtscToPal.Enabled := False;

  ChangeFpsCinemaToNtsc.Enabled := False;
  ChangeFpsTrueCinemaToNtsc.Enabled := False;
  ChangeFpsPalToNtsc.Enabled := False;

  if Enable and (CurrentProject <> nil) then
    if Pos(WideString('23.976'), CurrentProject.VideoFrameRate) = 1  then
      begin
       ChangeFpsPalToCinema.Enabled := True;
       ChangeFpsNtscToCinema.Enabled := True;
       ChangeFpsTrueCinemaToCinema.Enabled := True;
      end;

  if Enable and (CurrentProject <> nil) then
    if Pos(WideString('24'), CurrentProject.VideoFrameRate) = 1 then
      begin
       ChangeFpsCinemaToTrueCinema.Enabled := True;
       ChangeFpsPalToTrueCinema.Enabled := True;
       ChangeFpsNtscToTrueCinema.Enabled := True;
      end;

  if Enable and (CurrentProject <> nil) then
    if Pos(WideString('25'), CurrentProject.VideoFrameRate) = 1 then
       begin
        ChangeFpsCinemaToPal.Enabled := True;
        ChangeFpsTrueCinemaToPal.Enabled := True;
        ChangeFpsNtscToPal.Enabled := True;
       end;

  if Enable and (CurrentProject <> nil) then
    if Pos(WideString('29.970'), CurrentProject.VideoFrameRate) = 1 then
       begin
        ChangeFpsCinemaToNtsc.Enabled := True;
        ChangeFpsTrueCinemaToNtsc.Enabled := True;
        ChangeFpsPalToNtsc.Enabled := True;
       end;

end;

//------------------------------------------------------------------------------


procedure TMainForm.WAVDisplayer1CursorChange(Sender: TObject);
begin
  if not WAVDisplayer.IsPlaying then
    begin
     plCursorPos.Caption := TimeMsToString(WAVDisplayer.GetCursorPos);
     WavDisplayerCursorPos := WAVDisplayer.GetCursorPos;
    end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1PlayCursorChange(Sender: TObject);
begin
  plCursorPos.Caption := TimeMsToString(WAVDisplayer.GetPlayCursorPos);
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1SelectionChange(Sender: TObject);
begin
  edSelBegin.Text := TimeMsToString(WAVDisplayer.Selection.StartTime);
  edSelEnd.Text := TimeMsToString(WAVDisplayer.Selection.StopTime);
  edSelLength.Text := TimeMsToString(WAVDisplayer.Selection.StopTime -
    WAVDisplayer.Selection.StartTime);
  if (not WAVDisplayer.SelectionIsEmpty) then
  begin
    case PlayingMode of
      pmtAll: ; // do nothing
      pmtSelection:
        WAVDisplayer.UpdatePlayRange(WAVDisplayer.Selection.StartTime,
          WAVDisplayer.Selection.StopTime);
      pmtSelectionStart:
        WAVDisplayer.UpdatePlayRange(
          WAVDisplayer.Selection.StartTime,
          Min(WAVDisplayer.Selection.StartTime + StartEndPlayingDuration,WAVDisplayer.Selection.StopTime));
      pmtSelectionEnd:
        WAVDisplayer.UpdatePlayRange(
          Max(WAVDisplayer.Selection.StartTime, WAVDisplayer.Selection.StopTime - StartEndPlayingDuration),
          WAVDisplayer.Selection.StopTime);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1ViewChange(Sender: TObject);
begin
  edViewBegin.Text := TimeMsToString(WAVDisplayer.Position);
  edViewEnd.Text := TimeMsToString(WAVDisplayer.Position + WAVDisplayer.PageSize);
  edViewLength.Text := TimeMsToString(WAVDisplayer.PageSize);
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1SelectedRange(Sender: TObject; SelectedRange : TRange; IsDynamic : Boolean);
var Node : PVirtualNode;
begin

  if not ConfigObject.ShowSpecialTagSubs And
    (copy(TSubtitleRange(WAVDisplayer.SelectedRange).Text,1,1) = '{') And
    (pos('}',TSubtitleRange(WAVDisplayer.SelectedRange).Text) > -1) then Exit;

  if Assigned(WAVDisplayer.SelectedRange) then
   begin
    Node := TSubtitleRange(WAVDisplayer.SelectedRange).Node;
    vtvSubsList.ScrollIntoView(Node,True);
    if vtvSubsList.FocusedNode <> Node then
      vtvSubsList.FocusedNode := Node
    else
      // special case for Autoscroll subtitles, force focus update
      vtvSubsListFocusChanged(vtvSubsList, Node, 0);
    vtvSubsList.ClearSelection;
    vtvSubsList.Selected[Node] := True;
    if (not MemoSubtitleText.Focused) and (MemoSubtitleText.Enabled) then
     begin
      Try MemoSubtitleText.SetFocus; except end;
     end;
    if ShowingVideo and (not WAVDisplayer.IsPlaying) and (not IsDynamic) then
     begin
      ActionShowStartFrameExecute(nil);
    end;
   end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1SelectedRangeChange(Sender: TObject);
var SubRange : TSubtitleRange;
    NodeData : PTreeData;
begin

  // Update subtitle timestamps
  if Assigned(WAVDisplayer.SelectedRange) then
  begin

    SubRange := TSubtitleRange(WAVDisplayer.SelectedRange);
    vtvSubsList.RepaintNode(SubRange.Node);

    // Update VO
    if (WAVDisplayer.RangeListVO.Count > 0) then
    begin
      NodeData := vtvSubsList.GetNodeData(SubRange.Node);
      UpdateMemoVO(NodeData);
    end;

    DisableVideoUpdatePreview := True;
    CurrentProject.IsDirty := True;
    UpdateLinesCounter;
    DisableVideoUpdatePreview := False;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1SelectedRangeChanged(
  Sender: TObject; OldStart, OldStop : Integer; NeedSort : Boolean);
var SubRange : TSubtitleRange;
    UndoableSetTimeTask : TUndoableSetTimeTask;
begin
  if Assigned(WAVDisplayer.SelectedRange) then
  begin
    SubRange := TSubtitleRange(WAVDisplayer.SelectedRange);
    UndoableSetTimeTask := TUndoableSetTimeTask.Create;
    UndoableSetTimeTask.SetData(SubRange.Node.Index, OldStart, OldStop,
      SubRange.StartTime, SubRange.StopTime);
    UndoableSetTimeTask.DoTask;
    PushUndoableTask(UndoableSetTimeTask);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1OnPeakFileCreation(Sender: TObject;
  EventType : TPeakFileCreationEventType; Param : Integer);
begin
  case EventType of
    pfcevtStart:
      begin
        PeakCreationProgressForm := TPeakCreationProgressForm.Create(nil);
        PeakCreationProgressForm.PopupParent := Self;
        PeakCreationProgressForm.Show;
        Self.Enabled := False;
      end;
    pfcevtProgress:
      begin
        PeakCreationProgressForm.SetProgress(Param);
        Application.ProcessMessages;
      end;
    pfcevtStop:
      begin
        Self.Enabled := True;
        PeakCreationProgressForm.Free;
        PeakCreationProgressForm := nil;
        Application.ProcessMessages;
      end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1AutoScrollChange(Sender: TObject);
begin
  SetCheckedState(chkAutoScrollWAVDisp, WAVDisplayer.AutoScrolling);
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1UpdateColors(Sender: TObject);
begin
  PreferencesFormInstance.TempSaveWavColors(ConfigObject);
  WAVDisplayer.UpdateColors;
end;

//------------------------------------------------------------------------------

procedure TMainForm.chkAutoScrollWAVDispClick(Sender: TObject);
begin
  WAVDisplayer.AutoScrolling := chkAutoScrollWAVDisp.Checked;
  ConfigObject.AutoScrollWavDisplay := chkAutoScrollWAVDisp.Checked;
end;

//------------------------------------------------------------------------------

procedure TMainForm.CurrentProjectOnDirtyChange(Sender : TObject);
var s : WideString;
begin
  if CurrentProject.IsDirty then s := '*' else s := '';
  Self.Caption := ApplicationName + ' ' + AppVersionText + ' - ' +
    WideExtractFileName(CurrentProject.Filename) + s;
  ActionSave.Enabled := CurrentProject.IsDirty;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayPopup_DeleteRange(Sender: TObject);
var DeleteIdx : Integer;
    UndoableDeleteTask : TUndoableDeleteTask;
begin
  DeleteIdx := WAVDisplayer.RangeList.GetRangeIdxAt(WAVDisplayer.GetCursorPos);
  if (DeleteIdx <> -1) then
  begin
    UndoableDeleteTask := TUndoableDeleteTask.Create;
    UndoableDeleteTask.SetCapacity(1);
    UndoableDeleteTask.AddSubtitleIndex(DeleteIdx);
    UndoableDeleteTask.DoTask;
    PushUndoableTask(UndoableDeleteTask);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSplitAtCursorExecute(Sender: TObject);
var Idx : Integer;
    Range : TRange;
    UndoableSplitTask : TUndoableSplitTask;
begin
  Idx := WAVDisplayer.RangeList.GetRangeIdxAt(WAVDisplayer.GetCursorPos);
  if (Idx <> -1) then
  begin
    UndoableSplitTask := TUndoableSplitTask.Create;
    Range := WAVDisplayer.RangeList[Idx];
    UndoableSplitTask.SetData(Idx, Range.StartTime, Range.StopTime,
      WAVDisplayer.GetCursorPos, ConfigObject.SpaceKeyBlankBetweenSubtitles);
    // FEATURE: where the text cursor is (if it's inside this subtitle's
    // text) - used by SplitSubtitle for this split only.
    if (Range is TSubtitleRange) then
      FSplitTextPos := GetSplitTextCaretPos(TSubtitleRange(Range))
    else
      FSplitTextPos := 0;
    try
      UndoableSplitTask.DoTask;
    finally
      FSplitTextPos := 0;
    end;
    PushUndoableTask(UndoableSplitTask);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.LoadSubtitles(Filename: WideString; var IsUTF8 : Boolean);
var Ext : WideString;
    StyleColumn : TVirtualTreeColumn;
    EnableStyle : Boolean;
begin
  EnableStyle := False;
  StyleColumn := vtvSubsList.Header.Columns.Items[STYLE_COL_INDEX];
  g_WebRWSynchro.BeginWrite;
  try
    vtvSubsList.BeginUpdate;
    Ext := WideLowerCase(WideExtractFileExt(Filename));
    if (Ext = '.srt') then
    begin
      LoadSRT(Filename, IsUTF8);
      ShowColumn(StyleColumn, False);
    end
    else if (Ext = '.ass') then
    begin
      EnableStyle := True;
      LoadASS(Filename, IsUTF8, False);
      ShowColumn(StyleColumn, True);
      StyleFormInstance.ConfigureMode(sfmASS);
    end
    else if (Ext = '.ssa') then
    begin
      EnableStyle := True;
      LoadASS(Filename, IsUTF8, True);
      ShowColumn(StyleColumn, True);
      StyleFormInstance.ConfigureMode(sfmSSA);
    end;

    // FIX: a loaded file now KEEPS its own encoding (IsUTF8 comes from
    // LoadSRT/LoadASS). This used to force IsUTF8 := True for every file,
    // which silently turned ANSI files into UTF-8 and also undid the
    // user's own "Save as UTF-8" choice in Project Properties on every
    // open/reload. It was safe to keep ANSI only once ANSI saving itself
    // was fixed: files are now written with the project's target language
    // code page (the one they're read with), and any save that would lose
    // characters in ANSI is written as UTF-8 instead, with a message -
    // see EncodeSubtitleAnsi / ReportAnsiSaveFallback.
  finally
    g_WebRWSynchro.EndWrite;
    vtvSubsList.EndUpdate;
  end;
  WAVDisplayer.UpdateView([uvfRange]);

  AutoFitSubsListColumns;

  FullSortTreeAndSubList;

  vtvSubsList.Repaint;

  if StyleFormInstance.GetCount = 0 then
  begin
    StyleFormInstance.AddDefaultStyle;
  end;
  UpdateStylesComboBox;

  EnableStyleControls(EnableStyle);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ShowColumn(Column : TVirtualTreeColumn; Show, FromUser : Boolean);
var i, j : Integer;
    MenuItem : TMenuItem;
    HiddenByUser, ShownByUser : Boolean;
begin
  i := HiddenByUserCoreColumnsList.IndexOf(Column.Text);
  HiddenByUser := (i <> -1);
  j := ShownByUserCoreColumnsList.IndexOf(Column.Text);
  ShownByUser := (j <> -1);

  if (FromUser = True) then
  begin
    // User force this column to always be displayed or hidden
    if (Show) then
    begin
      Column.Options := Column.Options + [coVisible];
      if (HiddenByUser) then
        HiddenByUserCoreColumnsList.Delete(i);
      if (not ShownByUser) then
        ShownByUserCoreColumnsList.Add(Column.Text);
    end
    else
    begin
      Column.Options := Column.Options - [coVisible];
      if (not HiddenByUser) then
        HiddenByUserCoreColumnsList.Add(Column.Text);
      if (ShownByUser) then
        ShownByUserCoreColumnsList.Delete(j);
    end;
  end
  else
  begin
    if (Show) and (not HiddenByUser) then
      Column.Options := Column.Options + [coVisible]
    else
      Column.Options := Column.Options - [coVisible];
  end;

  // Update the popup menu
  for i := 0 to SubListHeaderPopupMenu.Items.Count-1 do
  begin
    MenuItem := SubListHeaderPopupMenu.Items[i];
    Column := (TObject(MenuItem.Tag) as TVirtualTreeColumn);
    MenuItem.Checked := (coVisible in Column.Options);
  end;

  // FEATURE: "Lock video window with columns"
  UpdateColumnsVideoWidth;
end;

//------------------------------------------------------------------------------

procedure TMainForm.LoadVO(Filename: WideString);
begin
  g_WebRWSynchro.BeginWrite;
  try
    vtvSubsList.BeginUpdate;
    LoadVOSubs(Filename);
    AdjustShowVO;
  finally
    g_WebRWSynchro.EndWrite;
    vtvSubsList.EndUpdate;
  end;
  FullSortTreeAndSubList;
  vtvSubsList.Repaint;
  if Assigned(vtvSubsList.FocusedNode) then
    UpdateMemoVO(vtvSubsList.GetNodeData(vtvSubsList.FocusedNode));
end;

//------------------------------------------------------------------------------

// Fork: VO subtitles for the JS plugins (read only).
function TMainForm.GetVOCount : Integer;
begin
  if Assigned(WAVDisplayer) and Assigned(WAVDisplayer.RangeListVO) then
    Result := WAVDisplayer.RangeListVO.Count
  else
    Result := 0;
end;

function TMainForm.GetVOAt(Index : Integer) : TSubtitleRange;
begin
  if (Index >= 0) and (Index < GetVOCount) then
    Result := TSubtitleRange(WAVDisplayer.RangeListVO[Index])
  else
    Result := nil;
end;

//------------------------------------------------------------------------------

function TMainForm.LoadVOSubs(Filename: WideString) : Boolean;
var
  i, Start, Stop : Integer;
  NewRange : TRange;
  SRTParser : TSRTParser;
  SRTSub : TSRTSubtitle;
  SSAParser : TSSAParser;
  Ext, SubText : WideString;
begin
  Result := False;
  WAVDisplayer.ClearRangeListVO;
  if not WideFileExists(Filename) then
  begin
    Exit;
  end;

  Ext := WideLowerCase(WideExtractFileExt(Filename));
  if (Ext = '.srt') then
  begin
    SRTParser := TSRTParser.Create;
    SRTParser.Load(Filename, GetEffectiveLanguageInfo.ANSICodepage);
    for i := 0 to SRTParser.GetCount-1 do
    begin
      SRTSub := SRTParser.GetAt(i);
      NewRange := SubRangeFactory.CreateRangeSS(SRTSub.Start, SRTSub.Stop);
      TSubtitleRange(NewRange).Text := SRTSub.Text;
      WAVDisplayer.RangeListVO.AddAtEnd(NewRange);
    end;
    FreeAndNil(SRTParser);
  end
  else if (Ext = '.ass') or (Ext = '.ssa') then
  begin
    SSAParser := TSSAParser.Create;
    SSAParser.Load(Filename, GetEffectiveLanguageInfo.ANSICodepage);
    for i := 0 to SSAParser.GetDialoguesCount-1 do
    begin
      // Synthetic opaque-box shape line - never a real VO line, skip it.
      if SameText(Trim(SSAParser.GetDialogueValueAsString(i, 'Effect')), SSA_BOX_LINE_EFFECT_MARKER) then
        Continue;

      Start := TimeStringToMS_SSA(SSAParser.GetDialogueValueAsString(i, 'Start'));
      Stop := TimeStringToMS_SSA(SSAParser.GetDialogueValueAsString(i, 'End'));
      if (Start <> -1) and (Stop <> -1) then
      begin
        NewRange := SubRangeFactory.CreateRangeSS(Start, Stop);
        SubText := SSAParser.GetDialogueValueAsString(i, 'Text');
        TSubtitleRange(NewRange).Text := StringReplace(SubText, '\N', CRLF,[rfReplaceAll]);
        WAVDisplayer.RangeListVO.AddAtEnd(NewRange);
      end;
    end;
    FreeAndNil(SSAParser);
  end;

  WAVDisplayer.RangeListVO.FullSort;

  Result := True;
end;

//------------------------------------------------------------------------------

function TMainForm.LoadSRT(Filename: WideString; var IsUTF8 : Boolean) : Boolean;
var
  i : integer;
  NewRange : TRange;
  Node: PVirtualNode;
  NodeData: PTreeData;
  SRTParser : TSRTParser;
  SRTSub : TSRTSubtitle;
begin
  Result := False;
  if not WideFileExists(Filename) then
  begin
    WAVDisplayer.ClearRangeList;
    vtvSubsList.Clear;
    // FIX: no file yet (a new project closed before its first save): the
    // encoding can't come from the file, so it's the "UTF-8 by default"
    // preference, not whatever IsUTF8 held (ANSI for a project just opened).
    IsUTF8 := GetUTF8Default;
    Exit;
  end;

  SubtitleFileHeader := '';
  SubtitleFileFooter := '';
  SubtitleFileComments := '';
  WAVDisplayer.ClearRangeList;

  SRTParser := TSRTParser.Create;
  SRTParser.Load(Filename, GetEffectiveLanguageInfo.ANSICodepage);
  IsUTF8 := SRTParser.IsUTF8;
  for i := 0 to SRTParser.GetCount-1 do
  begin
    SRTSub := SRTParser.GetAt(i);
    NewRange := SubRangeFactory.CreateRangeSS(SRTSub.Start, SRTSub.Stop);
    TSubtitleRange(NewRange).Text := SRTSub.Text;
    if (EnableExperimentalKaraoke = True) then
      NewRange.UpdateSubTimeFromText(TSubtitleRange(NewRange).Text);
    WAVDisplayer.RangeList.AddAtEnd(NewRange);
  end;
  WAVDisplayer.RangeList.FullSort;

  vtvSubsList.Clear;
  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    Node := vtvSubsList.AddChild(nil);
    NodeData := vtvSubsList.GetNodeData(Node);
    NodeData.Range := TSubtitleRange(WAVDisplayer.RangeList[i]);
    TSubtitleRange(WAVDisplayer.RangeList[i]).Node := Node;
  end;
  WAVDisplayer.UpdateView([uvfRange]);
  if SRTParser.AutoCorrectedFile then
    CurrentProject.IsDirty := True;
  FreeAndNil(SRTParser);
  Result := True;
end;

//------------------------------------------------------------------------------

function TMainForm.LoadASS(Filename: WideString; var IsUTF8 : Boolean; isSSA : Boolean) : Boolean;
var
  i, Start, Stop : Integer;
  SubText : WideString;
  StyleName : WideString;
  NewRange : TRange;
  Node: PVirtualNode;
  NodeData: PTreeData;
  ssaParser : TSSAParser;
begin
  Result := False;
  if not WideFileExists(Filename) then
  begin
    SubtitleFileHeader := '';
    SubtitleFileFooter := '';
    SubtitleFileComments := '';
    WAVDisplayer.ClearRangeList;
    vtvSubsList.Clear;
    IsUTF8 := GetUTF8Default; // FIX: no file yet, see LoadSRT
    StyleFormInstance.ClearAll;
    StyleFormInstance.AddDefaultStyle;
    Exit;
  end;

  WAVDisplayer.ClearRangeList;

  ssaParser := TSSAParser.Create;
  ssaParser.Load(Filename, GetEffectiveLanguageInfo.ANSICodepage);
  IsUTF8 := ssaParser.GetIsUTF8;
  SubtitleFileHeader := ssaParser.GetHeaderLines;
  SubtitleFileFooter := ssaParser.GetFooterLines;
  SubtitleFileComments := ssaParser.GetCommentLines;

  StyleFormInstance.LoadStylesFromParser(ssaParser);

  for i := 0 to ssaParser.GetDialoguesCount-1 do
  begin
    // Synthetic opaque-box shape line (see SaveSubtitlesAsASS) - regenerated
    // fresh on every export, never a real, editable subtitle. Skip it.
    if SameText(Trim(ssaParser.GetDialogueValueAsString(i, 'Effect')), SSA_BOX_LINE_EFFECT_MARKER) then
      Continue;

    Start := TimeStringToMS_SSA(ssaParser.GetDialogueValueAsString(i, 'Start'));
    Stop := TimeStringToMS_SSA(ssaParser.GetDialogueValueAsString(i, 'End'));
    if (Start <> -1) and (Stop <> -1) then
    begin
      NewRange := SubRangeFactory.CreateRangeSS(Start, Stop);
      SubText := ssaParser.GetDialogueValueAsString(i, 'Text');
      TSubtitleRange(NewRange).Text := StringReplace(SubText, '\N', CRLF,[rfReplaceAll]);
      if ssaParser.GetIsASS then
        TSubtitleRange(NewRange).Layer := ssaParser.GetDialogueValueAsString(i, 'Layer')
      else
        TSubtitleRange(NewRange).Marked := ssaParser.GetDialogueValueAsString(i, 'Marked');
      TSubtitleRange(NewRange).Effect := ssaParser.GetDialogueValueAsString(i, 'Effect');
      TSubtitleRange(NewRange).RightMarg := ssaParser.GetDialogueValueAsString(i, 'MarginR');
      TSubtitleRange(NewRange).LeftMarg := ssaParser.GetDialogueValueAsString(i, 'MarginL');
      TSubtitleRange(NewRange).VertMarg := ssaParser.GetDialogueValueAsString(i, 'MarginV');
      // Defensive fallback: a subtitle "stuck" on a _NoBox companion style
      // (e.g. from a file saved before this filtering existed) is treated
      // as using its base style instead of an orphaned, invisible one.
      StyleName := ssaParser.GetDialogueValueAsString(i, 'Style');
      if IsNoBoxCompanionStyleName(StyleName) then
        StyleName := Copy(StyleName, 1, Length(StyleName) - Length(NoBoxStyleSuffix));
      TSubtitleRange(NewRange).Style := StyleName;
      TSubtitleRange(NewRange).Actor := ssaParser.GetDialogueValueAsString(i, 'Name');
      if (EnableExperimentalKaraoke = True) then
        NewRange.UpdateSubTimeFromText(TSubtitleRange(NewRange).Text);
      WAVDisplayer.RangeList.AddAtEnd(NewRange);
    end;
  end;
  ssaParser.Free;

  WAVDisplayer.RangeList.FullSort;

  vtvSubsList.Clear;
  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    Node := vtvSubsList.AddChild(nil);
    NodeData := vtvSubsList.GetNodeData(Node);
    NodeData.Range := TSubtitleRange(WAVDisplayer.RangeList[i]);
    TSubtitleRange(WAVDisplayer.RangeList[i]).Node := Node;
  end;

  Result := True;
end;

//------------------------------------------------------------------------------

function TMainForm.GetVOText(NodeData: PTreeData; Enhanced : Boolean) : WideString;

  function SearchStartVO(timing : Integer) : Integer;
  	var i : Integer;
  begin
  	if WAVDisplayer.RangeListVO.Count > 0 then
    begin
  		for i := 0 to (WAVDisplayer.RangeListVO.Count - 1) do
      begin
  			if WAVDisplayer.RangeListVO[i].StopTime >= timing then
        begin
  				Result := i;
          exit;
        end;
      end;
  	end;
  	Result := WAVDisplayer.RangeListVO.Count;
  end;

  function SearchEndVO(timing : Integer) : Integer;
  	var i : Integer;
  begin
  	if WAVDisplayer.RangeListVO.Count > 0 then
    begin
  		for i := (WAVDisplayer.RangeListVO.Count - 1) downto 0 do
      begin
  			if WAVDisplayer.RangeListVO[i].StartTime <= timing then
        begin
  				Result := i;
          exit;
        end;
      end;
  	end;
  	Result := -1;
  end;

  var
    CurrSub : Integer;
    FirstVO : Integer;
    LastVO : Integer;
    PrevVO : Integer;
    NextVO : Integer;
    Text : WideString;
    PrevText : WideString;
    NextText : WideString;
    i : Integer;
begin
  Result := '';
  CurrSub := WAVDisplayer.RangeList.IndexOf(NodeData.Range);
  if (CurrSub >= 0) and (WAVDisplayer.RangeListVO.Count > 0) then
  begin
    FirstVO := SearchStartVO(NodeData.Range.StartTime);
    LastVO := SearchEndVO(NodeData.Range.StopTime);

    if CurrSub > 0 then
      PrevVO := SearchEndVO(WAVDisplayer.RangeList[CurrSub - 1].StopTime) + 1
    else
      PrevVO := 0;

    if CurrSub < (WAVDisplayer.RangeList.Count - 1) then
      NextVO := SearchStartVO(WAVDisplayer.RangeList[CurrSub + 1].StartTime) - 1
    else
      NextVO := WAVDisplayer.RangeListVO.Count - 1;

    Text := '';
    PrevText := '';
    NextText := '';

  	for i := FirstVO to LastVO do
    begin
  		if i > FirstVO then
        Text := Text + '|';
      Text := Text +
        StringConvertCRLFToPipe(
          StringConvertPipeToSpace(
            TSubtitleRange(WAVDisplayer.RangeListVO[i]).Text));
    end;

  	for i := (FirstVO - 1) downto PrevVO do
    begin
  		if i < (FirstVO - 1) then
        PrevText := ' ' + PrevText;
      PrevText := TSubtitleRange(WAVDisplayer.RangeListVO[i]).Text + PrevText;
      if Length(PrevText) > MemoVOMaxUnassigned then
        break;
    end;

  	for i := (LastVO + 1) to NextVO do
    begin
  		if i > (LastVO + 1) then
        NextText := NextText + ' ';
      NextText := NextText + TSubtitleRange(WAVDisplayer.RangeListVO[i]).Text;
      if Length(NextText) > MemoVOMaxUnassigned then
        break;
    end;

    if Enhanced then
    begin
      Text :=
        StringConvertShrinkSpace(PrevText)
        + '|'
        + Text
        + '|'
        + StringConvertShrinkSpace(NextText);
    end
    else
    begin
      if PrevText <> '' then
        Text := '[<<<] ' + Text;
      if NextText <> '' then
        Text := Text + ' [>>>]';
      Text := StringConvertShrinkSpace(Text);
    end;

    Result := Text;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateMemoVO(NodeData : PTreeData);
  var
    EnhText : WideString;
    PrevText : WideString;
    CurrText : WideString;
    NextText : WideString;
    TextFirst : Integer;
    TextLast : Integer;
    CountRows : Integer;
    StartCount : Integer;
    RowAvail : Integer;
    eventMask : Integer;
begin
  DiagLog('UpdateMemoVO');

  FVOMemoNodeData := NodeData;

  // Manual VO override takes priority over the computed, time-overlap-based
  // VO text -- shown as-is (no [<<<]/[>>>] context markers or row-wrapping,
  // the user is expected to have already entered exactly what they want).
  if (NodeData.Range.VOTextOverride <> '') then
  begin
    eventMask := MemoSubtitleVO.Perform(EM_SETEVENTMASK, 0, 0);
    MemoSubtitleVO.Lines.BeginUpdate;
    MemoSubtitleVO.Tag := 0;
    // "No VO" (whitespace-only override): show an empty field, not spaces.
    if IsNoVOOverride(NodeData.Range.VOTextOverride) then
      MemoSubtitleVO.Text := ''
    else
      MemoSubtitleVO.Text := NodeData.Range.VOTextOverride;
    MemoSubtitleVO.SelectAll;
    // RGB(255, 105, 180) "Hot Pink" -- chosen (24/8/2026, Antonis+Trias)
    // for better legibility across all VCL Styles themes, replacing the
    // earlier Medium Violet Red which was hard to read on Slate Gray.
    SetRESelectionColor(MemoSubtitleVO, RGB(255, 105, 180));
    SetReUnderline(MemoSubtitleVO, False);
    SetRESelection(MemoSubtitleVO, 0, 0);
    MemoSubtitleVO.Lines.EndUpdate;
    MemoSubtitleVO.Perform(EM_SETEVENTMASK, 0, eventMask);
    MemoSubtitleVO.Tag := 1;
    Exit;
  end;

  EnhText := GetVOText(NodeData, True);

  for TextFirst := 1 to Length(EnhText) do
    if EnhText[TextFirst] = '|' then
      Break;

  for TextLast := Length(EnhText) downto 1 do
    if EnhText[TextLast] = '|' then
      Break;

  if TextLast <= TextFirst then // Something wrong
  begin
    MemoSubtitleVO.Tag := 0;
    MemoSubtitleVO.Text := EnhText;
    MemoSubtitleVO.Tag := 1;
    exit;
  end;

  PrevText := Copy(EnhText, 1, TextFirst - 1);
  If PrevText <> '' then
    PrevText := PrevText + ' [<<<]';
  CurrText := Copy(EnhText, TextFirst + 1, TextLast - TextFirst - 1);
  NextText := Copy(EnhText, TextLast + 1, Length(EnhText) - TextLast);
  If NextText <> '' then
    NextText := '[>>>] ' + NextText;

  // A little shrinking

  if Length(PrevText) > MemoVOMaxLength then
    PrevText := '[...]' + Copy(PrevText, Length(PrevText) - MemoVOMaxLength + 6, MemoVOMaxLength - 5);

  if Length(NextText) > MemoVOMaxLength then
    NextText := Copy(NextText, 0, MemoVOMaxLength - 5) + '[...]';

  StartCount := 0;
  CountRows := 1;

  repeat
    StartCount := PosEx('|', CurrText, StartCount + 1);
    if StartCount > 0 then
      Inc(CountRows);
  until StartCount <= 0;

  RowAvail := MemoVOMaxRows;
  if PrevText <> '' then
    Dec(RowAvail);
  if NextText <> '' then
    Dec(RowAvail);

  if CountRows > RowAvail then
  begin
    CurrText := StringConvertShrinkSpace(CurrText);
    StartCount := 0;
    while RowAvail > 1 do
    begin
      StartCount := PosEx(' ', CurrText, StartCount + 1 + ((Length(CurrText) - StartCount - 1) div RowAvail));
      if StartCount <= 0 then
        break;
      CurrText := Copy(CurrText, 1, StartCount - 1) + '|' + Copy(CurrText, StartCount + 1, Length(CurrText) - StartCount);
      Dec(RowAvail);
    end;
  end;

  CurrText := StringConvertPipeToCRLF(CurrText);

  // Prepare text

  if (PrevText <> '') and ((CurrText <> '') or (NextText <> '')) then
    PrevText := PrevText + #13#10;

  TextFirst := Length(PrevText);

  if (CurrText <> '') and (NextText <> '') then
    CurrText := CurrText + #13#10;

  TextLast := TextFirst + Length(CurrText);

  EnhText := PrevText + CurrText + NextText;

  // Editbox

  MemoSubtitleVO.Tag := 0;
  MemoSubtitleVO.Text := EnhText;

  eventMask := MemoSubtitleVO.Perform(EM_SETEVENTMASK, 0, 0);
  MemoSubtitleVO.Lines.BeginUpdate;

  MemoSubtitleVO.SelectAll;
  SetRESelectionColor(MemoSubtitleVO, StyleServices.GetSystemColor(clWindowText));
  SetReUnderline(MemoSubtitleVO, False);

  if TextFirst > 0 then
  begin
    SetRESelection(MemoSubtitleVO, 0, TextFirst);
    SetRESelectionColor(MemoSubtitleVO, StyleServices.GetSystemColor(clGrayText));
  end;

  if TextLast > TextFirst then
  begin
    SetRESelection(MemoSubtitleVO, TextFirst, TextLast - TextFirst);
    SetRESelectionColor(MemoSubtitleVO, StyleServices.GetSystemColor(clWindowText));
  end;

  if Length(EnhText) > TextLast then
  begin
    SetRESelection(MemoSubtitleVO, TextLast, Length(EnhText) - TextLast);
    SetRESelectionColor(MemoSubtitleVO, StyleServices.GetSystemColor(clGrayText));
  end;

  SetRESelection(MemoSubtitleVO, 0, 0);

  MemoSubtitleVO.Lines.EndUpdate;
  MemoSubtitleVO.Perform(EM_SETEVENTMASK, 0, eventMask);
  MemoSubtitleVO.Tag := 1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.vtvSubsListGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: string);
var
  NodeData: PTreeData;
  CurrentSub, PreviousSub, NextSub : TSubtitleRange;
begin
  NodeData := Sender.GetNodeData(Node);

  case Column of
    -1: CellText := ''; // -1 if columns are hidden
    INDEX_COL_INDEX: CellText := IntToStr(Node.Index+1);
    START_COL_INDEX: CellText := TimeMsToString(NodeData.Range.StartTime);
    STOP_COL_INDEX: CellText := TimeMsToString(NodeData.Range.StopTime);
    STYLE_COL_INDEX: CellText := NodeData.Range.Style;
    TEXT_COL_INDEX: CellText := StringConvertCRLFToPipe(NodeData.Range.Text);
    VO_COL_INDEX: CellText := GetVOText(NodeData, False);
    OVERRIDE_COL_INDEX:
      begin
        if IsNoVOOverride(NodeData.Range.VOTextOverride) then
          CellText := NO_VO_COLUMN_TEXT
        else
          CellText := StringConvertCRLFToPipe(NodeData.Range.VOTextOverride);
      end;
  end;

  if GeneralJSPlugin.HasColumnCustomText(Column) then
  begin
    GetCurrentPreviousNextSubtitles(Node, CurrentSub, PreviousSub, NextSub);
    CellText := GeneralJSPlugin.GetColumnText(Column, CurrentSub, PreviousSub, NextSub);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  Msg : TCMMouseWheel;
  TargetControl : HWND;
begin
  if (WheelDelta = 0) then
  begin
    // When there is a lot of things to display the mouse driver seems to be going behind
    // and WheelDelta = 0, this is getting us in a stack overflow !
    Handled := True;
    Exit;
  end;
    
  // Recreate original CM_MOUSEWHEEL Message
  Msg.ShiftState := Shift;
  Msg.WheelDelta := WheelDelta;
  Msg.XPos := MousePos.X;
  Msg.YPos := MousePos.Y;

  // Find the control under the mouse pointer
  TargetControl := WindowFromPoint(MousePos);

  if (TargetControl = WAVDisplayer.Handle) then
  begin
    Handled := WAVDisplayer.Perform(CM_MOUSEWHEEL, TMessage(Msg).WParam,
      TMessage(Msg).LParam) <> 0;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TagHighlight(RichEdit : TTntRichEdit; TagIndex : Integer);
var savSelStart, savSelLength : Integer;
    i, j, eventMask, len : Integer;
    WordArray : TWideStringDynArray;
    WordColor : TColor;
    TextToSpell, AWord : WideString;
    Offset : Integer;
    SpellOk : Boolean;
    WordInfo : TWordInfo;
begin
  RichEdit.Tag := 0;
  savSelStart := RichEdit.SelStart;
  savSelLength := RichEdit.SelLength;

  TagSplit(RichEdit.Text, WordArray);

  eventMask := RichEdit.Perform(EM_SETEVENTMASK, 0, 0);

  RichEdit.Lines.BeginUpdate;

  RichEdit.SelectAll;
  // FIX: SetRESelectionColor ultimately needs a literal RGB value for the
  // RichEdit's native CHARFORMAT, which (like everywhere else this project
  // has hit this) resolves a system-color TColor like clWindowText through
  // the raw, non-styled GetSysColor - always plain black, regardless of
  // the active VCL Style. TagHighlight runs on every subtitle text edit
  // (this "reset to normal" call included), so any dark theme meant edited
  // text kept getting explicitly painted black by this exact line.
  // Resolving clWindowText/clGrayText through StyleServices first gives
  // the theme's actual equivalent instead.
  SetRESelectionColor(RichEdit, StyleServices.GetSystemColor(clWindowText));
  SetReUnderline(RichEdit, False);

  j := 0;
  for i:=0 to Length(WordArray)-1 do
  begin
    if (i = (TagIndex*2)+1) then
      WordColor := clRed
    else if (i mod 2) = 0 then
      WordColor := clWindowText
    else
      WordColor := StyleServices.GetSystemColor(clGrayText);

    len := Length(WordArray[i]);
    if (WordColor <> clWindowText) then
    begin
      // Richedit count line break as 1 character only
      SetRESelection(RichEdit, j, len - WideStringCount(WordArray[i], CRLF));
      SetRESelectionColor(RichEdit, WordColor);
    end
    else
    begin
      // Spellcheck
      if (MenuItemLiveSpellcheck.Checked and FSpellChecker.IsInitialized) then
      begin
        Offset := 1;
        TextToSpell := WordArray[i];
        while (Offset <= Length(TextToSpell)) do
        begin
          GetNextWordPos(Offset, TextToSpell, WordInfo);
          AWord := Copy(TextToSpell, WordInfo.Position, WordInfo.Length);

          SpellOk := ContainDigit(AWord) or IsUpperCase(AWord) or FSpellChecker.Spell(AWord);
          if (not SpellOk) then
          begin
            // FIX: same RichEdit-vs-WideString CRLF counting mismatch as
            // the tagged/colored branch above and the italics bug fixed a
            // few days ago - WordInfo.Position counts an embedded line
            // break inside this same tag-chunk as 2 characters (\r\n),
            // RichEdit counts it as 1. Left uncorrected, every misspelled
            // word after a line break within the same chunk gets
            // underlined 1 character too far right per line break already
            // passed - exactly the second-line offset being reported.
            SetRESelection(RichEdit, j + WordInfo.Position - 1 -
              WideStringCount(Copy(TextToSpell, 1, WordInfo.Position - 1), CRLF),
              WordInfo.Length);
            SetReUnderline(RichEdit, not SpellOk);
          end;

          Inc(Offset);
        end;
      end;
    end;

    // FIX: RichEdit counts a line break (CRLF) as a single character
    // position internally, while our WideString view of WordArray[i]
    // counts it as two characters (#13#10). The colored-segment branch
    // above already accounts for this (see "Richedit count line break as
    // 1 character only"), but this cumulative position tracker did not -
    // so after any line break, every subsequent selection (colored tag
    // or spell-check underline) was off by one character per line break
    // encountered so far, shifting underlines to the right on multi-line
    // subtitle text.
    Inc(j, len - WideStringCount(WordArray[i], CRLF));
  end;
  SetRESelection(RichEdit, savSelStart, savSelLength);

  RichEdit.Lines.EndUpdate;

  RichEdit.Perform(EM_SETEVENTMASK, 0, eventMask);

  RichEdit.Tag := 1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MemoSubtitleTextChange(Sender: TObject);
var NodeData, NodeDataPrevious: PTreeData;
    NeedUpdate : Boolean;
    HScrollMessage : TWMHScroll;
begin
  if Assigned(vtvSubsList.FocusedNode) and (MemoSubtitleText.Tag = 1) then
  begin

   NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);

   if (ConfigObject.AccentsAssistant And (CurrentProject.Dictionary = 'it_IT.dic') And MenuItemLiveSpellcheck.Checked And FSpellChecker.IsInitialized And not CurrentMemoSubtitleTextSelectionOn )  then
     begin
       if Assigned(vtvSubsList.GetPrevious(vtvSubsList.FocusedNode)) then
        begin
         NodeDataPrevious := vtvSubsList.GetNodeData(vtvSubsList.GetPrevious(vtvSubsList.FocusedNode));
         SmartUppercase(MemoSubtitleText, NodeDataPrevious.Range.Text);
        end
       else SmartUppercase(MemoSubtitleText, '');
     end;

    if (ConfigObject.AccentsAssistant And (CurrentProject.Dictionary = 'it_IT.dic') And MenuItemLiveSpellcheck.Checked And FSpellChecker.IsInitialized) then
      begin
        SmartAccents(MemoSubtitleText);
      end;

    g_WebRWSynchro.BeginWrite;
    try
      NodeData.Range.Text := MemoSubtitleText.Text;

      NeedUpdate := False;
      if (EnableExperimentalKaraoke = True) then
        NeedUpdate := NodeData.Range.UpdateSubTimeFromText(NodeData.Range.Text);

      vtvSubsList.RepaintNode(vtvSubsList.FocusedNode);
      if ConfigObject.SubtitlePreviewDelay > 0 then
        begin
          TimerSubtitlePreview.Interval := ConfigObject.SubtitlePreviewDelay;
          if TimerSubtitlePreview.Enabled = True then
          begin
            TimerSubtitlePreview.Enabled := False;
            TimerSubtitlePreview.Enabled := True;
          end
          else
          begin
            TimerSubtitlePreview.Enabled := True;
          end;
        end
      else CurrentProject.IsDirty := True;
    finally
      g_WebRWSynchro.EndWrite;
    end;

    if (NeedUpdate = True) then
    begin
      // FIX: this fired an IMMEDIATE (synchronous) redraw on every single
      // keystroke while editing subtitle text - the same fragile
      // AlphaBlend-based WAV redraw path already known to fail under fast,
      // repeated calls (see the "Out of system resources" investigation;
      // MouseMove dragging had the identical problem, already throttled
      // there). There's no need for the WAV display's range marker to
      // update synchronously character-by-character - queuing it via
      // Invalidate (like hover-only mouse updates elsewhere in
      // WAVDisplayerUnit.pas) still updates on every keystroke, just
      // without forcing a repaint faster than the screen can even show.
      WAVDisplayer.UpdateView([uvfRange], False);
    end;

    if (EnableExperimentalKaraoke = True) then
      TagHighlight(MemoSubtitleText, WAVDisplayer.KaraokeSelectedIndex);

    // FIX: MemoSubtitleText has WordWrap := False (see CustomMemo setup),
    // so a line longer than the visible width relies on RichEdit's own
    // auto-scroll-to-caret to stay usable while typing. That auto-scroll
    // is exactly the problem being fixed here - once a line is long enough
    // to scroll, the START of the line (often the most important part
    // while translating) gets pushed off the left edge and stays hidden
    // even after the user stops typing, until something else (like
    // switching to another subtitle and back) happens to reset it.
    //
    // Desired behavior (matches how the waveform's subtitle preview label
    // already displays long text): the left edge always stays pinned and
    // visible; if anything is hidden, it's the END of the line, not the
    // start. Forcing the horizontal scroll back to the left after every
    // change achieves exactly that, without touching WordWrap or any of
    // the line-counting logic elsewhere (UpdateLinesCounter, Find/Replace,
    // MemoSubtitleTextMouseDown) that depends on WordWrap staying False.
    //
    // Same TWMHScroll/Dispatch technique already used for MemoTextPipe's
    // vertical scrolling elsewhere in this unit (sb_LineDown/sb_LineUp),
    // just the horizontal counterpart (sb_Left) instead.
    HScrollMessage.Msg := WM_HScroll;
    HScrollMessage.ScrollCode := sb_Left;
    HScrollMessage.Pos := 0;
    MemoSubtitleText.Dispatch(HScrollMessage);

  end;
  if CurrentMemoSubtitleTextSelectionOn then CurrentMemoSubtitleTextSelectionOn := False;
  UpdateLinesCounter;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MemoSubtitleVOChange(Sender: TObject);
begin
  // Tag = 1 means this change came from the user typing, not from our own
  // programmatic Text assignments elsewhere (which always bracket
  // themselves with Tag := 0 / Tag := 1 -- same guard convention already
  // used for MemoSubtitleText).
  //
  // Write to FVOMemoNodeData (the subtitle UpdateMemoVO most recently
  // displayed here), NOT vtvSubsList.FocusedNode. Selecting a range in the
  // waveform can show/edit a different subtitle than whatever is currently
  // focused in the grid -- writing to FocusedNode in that case would save
  // the override onto the wrong subtitle.
  if Assigned(FVOMemoNodeData) and (MemoSubtitleVO.Tag = 1) then
  begin
    FVOMemoNodeData.Range.VOTextOverride := MemoSubtitleVO.Text;
    // New real text typed: it replaces whatever "No VO" was keeping aside.
    // (Typed spaces still mean "No VO", so the kept text stays.)
    if not IsNoVOOverride(MemoSubtitleVO.Text) then
      FVOMemoNodeData.Range.VOTextOverrideBeforeNoVO := '';
    if Assigned(FVOMemoNodeData.Range.Node) then
      vtvSubsList.RepaintNode(FVOMemoNodeData.Range.Node);
    CurrentProject.IsDirty := True;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MemoSubtitleTextSelectionChange(Sender: TObject);
//var TopTask : TUndoableTask;
begin

  if Length(MemoSubtitleText.SelText) > 0 then
  begin
    CurrentMemoSubtitleTextSelectionOn := True;
  end;

  UpdateLinesCounter;

  { TODO
  OutputDebugString(PChar(BoolToStr(TTntRichEditCustomUndo(MemoSubtitleText).HasTextChanged, True)));
  if (UndoStack.Count > 0) then
  begin
    TopTask := TUndoableTask(UndoStack.Peek);
    if (TopTask is TUndoableSubTextTask) then
    begin
      TUndoableTextTask(TUndoableSubTextTask(TopTask).GetSubTask).DisableMerge;
    end;
  end;}

end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateLinesCounter;
var s, StrippedText : WideString;
    i, CharCount, TotalCharCount, TotalCharCountWithCRLF, CPS : Integer;
    LineNo, LineStart, ColNo : Integer;
    NodeData: PTreeData;
    SubDuration : Integer;
    LineArray : TWideStringDynArray;
begin
  s := '';
  TotalCharCount := 0;
  TotalCharCountWithCRLF := 0;
  StrippedText := StripTagsKeepNL(MemoSubtitleText.Text);
  ExplodeW(CRLF, StrippedText, LineArray);

  for i := MemoSubtitleText.Perform(EM_GETFIRSTVISIBLELINE, 0, 0) to MemoSubtitleText.Lines.Count-1 do
  begin
    CharCount := Length(LineArray[i]);
    Inc(TotalCharCount, CharCount);
    s := s + IntToStr(CharCount) + CRLF;
  end;
  for i := MemoSubtitleText.Lines.Count to MemoSubtitleText.Perform(EM_GETLINECOUNT,0,0)-1 do
  begin
    s := s + '0' + CRLF;
  end;
  MemoLinesCounter.Text := Trim(s);

  // line return count for 2 chars
  if (MemoSubtitleText.Lines.Count > 0) then
    TotalCharCountWithCRLF := TotalCharCount + ((MemoSubtitleText.Lines.Count-1)*2);

  LineNo := MemoSubtitleText.Perform(EM_LINEFROMCHAR, Cardinal(-1), 0);
  LineStart := MemoSubtitleText.Perform(EM_LINEINDEX, LineNo, 0);
  ColNo := MemoSubtitleText.SelStart + MemoSubtitleText.SelLength - LineStart - LineNo + 1;

  s := 'Line: ' + IntToStr(LineNo+1) + ', Column: ' + IntToStr(ColNo);
  s := s + ' | Total: ' + IntToStr(TotalCharCount);
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    SubDuration := NodeData.Range.StopTime - NodeData.Range.StartTime;
    if (SubDuration > 0) then
      CPS := Round(TotalCharCountWithCRLF / (SubDuration / 1000))
    else
      CPS := -1;
    s := s + ', Char/s: ' + IntToStr(CPS);
  end;

  StatusBarPanel1.Caption := s;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveSubtitles(Filename: WideString; PreviousFilename : WideString;
  InUTF8 : Boolean; BackupOnly : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
var Ext, PreviousExt : WideString;
    BackupDstFilename : WideString;
    InternalTranslator : TTranslator;

  // Writes the file in the format given by its extension. False if the
  // extension isn't a supported subtitle format.
  function WriteSubtitleFile(UseUTF8 : Boolean) : Boolean;
  begin
    Result := True;
    if (Ext = '.srt') then
      SaveSubtitlesAsSRT(Filename, PreviousExt, UseUTF8, InternalTranslator, ExcludeUnselected)
    else if (Ext = '.ass') then
      SaveSubtitlesAsASS(Filename, PreviousExt, UseUTF8, InternalTranslator, ExcludeUnselected)
    else if (Ext = '.ssa') then
      SaveSubtitlesAsSSA(Filename, PreviousExt, UseUTF8, InternalTranslator, ExcludeUnselected)
    else if (Ext = '.cue') then
      SaveSubtitlesAsCUE(Filename, UseUTF8, ExcludeUnselected)
    else if (Ext = '.txt') then
      SaveSubtitlesAsTXT(Filename, PreviousExt, UseUTF8, ExcludeUnselected)
    else if (Ext = '.csv') then
      SaveSubtitlesAsCSV(Filename, PreviousExt, UseUTF8, ExcludeUnselected)
    else
      Result := False;
  end;

begin
  if (not BackupOnly) and WideFileExists(Filename) and ConfigObject.EnableBackup then
  begin
    CheckBackupDirectory;
    BackupDstFilename := g_BackupDirectory + WideChangeFileExt(WideExtractFileName(Filename), '.bak');
    WideCopyFile(Filename, BackupDstFilename, False);
  end;

  if not Assigned(Translator) then
  begin
    InternalTranslator := GetTranslatorCopyOriginalCommon;
  end
  else
  begin
    InternalTranslator := Translator;
  end;

  Ext := WideLowerCase(WideExtractFileExt(Filename));
  if BackupOnly and (Ext = '.bak') then
    Ext := WideLowerCase(WideExtractFileExt(CurrentProject.SubtitlesFile));
  PreviousExt := WideLowerCase(WideExtractFileExt(PreviousFilename));

  // FEATURE: ANSI safety net - EncodeSubtitleAnsi sets this flag while the
  // file is written if any string can't be stored in the ANSI code page.
  FAnsiSaveDataLoss := False;
  if not WriteSubtitleFile(InUTF8) then
  begin
    if Assigned(CurrentProject) and (Filename = CurrentProject.SubtitlesFile) then
      MessageBoxW(Handle, PWideChar(WideString('Cannot save the file "' + Filename +
        '". Please, specify a valid file extension in the "Project Properties" dialog ' +
        'under the "File" menu.')),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR)
    else
      MessageBoxW(Handle, PWideChar(WideString('Cannot save the file "' + Filename +
        '". Please, specify a valid file extension.')),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    Exit;
  end;

  // FEATURE: some characters didn't fit in ANSI - write the file again as
  // UTF-8 (nothing is lost) and tell the user, see ReportAnsiSaveFallback.
  if (not InUTF8) and FAnsiSaveDataLoss then
  begin
    WriteSubtitleFile(True);
    ReportAnsiSaveFallback(Filename, BackupOnly);
  end;

  // FIX: a Save As to another file (or Save selected as, Split subtitle)
  // marked the project as saved: closing it then lost the changes, which
  // were never written to the project's own file.
  if (not BackupOnly) and Assigned(CurrentProject) and
     SameText(Filename, CurrentProject.SubtitlesFile) then
  begin
    ApplyAutoBackupSettings; // Reset auto-backup timing
    // FIX: the text typed just before (less than SubtitlePreviewDelay ms)
    // is saved too: stop the timer that would mark the project as modified
    // again right after this save.
    TimerSubtitlePreview.Enabled := False;
    CurrentProject.IsDirty := False
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.vtvSubsListDblClick(Sender: TObject);
var NodeData: PTreeData;
begin
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    WAVDisplayer.ZoomAndSelectRange(NodeData.Range);
    if WAVDisplayer.IsPlaying then
      WAVDisplayer.AutoScrolling := False;
    if ShowingVideo and Assigned(Sender) and (not WAVDisplayer.IsPlaying) then
    begin
      ActionShowStartFrameExecute(nil);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateVideoRendererWindow;
begin
  if (CurrentProject.VideoPanelWidth > 0) then
  begin
    PanelVideo.Width := CurrentProject.VideoPanelWidth;
  end
  else if (VideoRenderer.VideoWidth > 0) and (VideoRenderer.VideoHeight > 0) then
  begin
    PanelVideo.Width := (VideoRenderer.VideoWidth * PanelVideo.Height) div VideoRenderer.VideoHeight;
  end;

  // Always settle back to 1/3 of the window width, regardless of the
  // video's native resolution or a previously remembered project width.
  EnforceVideoPanelWidth;

  if MenuItemDetachVideoWindow.Checked then
    VideoRenderer.SetDisplayWindow(DetachedVideoForm.Handle)
  else if FVideoInColumns then
  begin
    UpdateColumnsVideoWidth;
    UpdateColumnsVideoHost(True);
  end
  else
    VideoRenderer.SetDisplayWindow(PanelVideo.Handle);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ClearVideoSceneChange;
var SCArray : TIntegerDynArray;
begin
  SetLength(SCArray, 0);
  WAVDisplayer.SetSceneChangeList(SCArray);
  WAVDisplayer.UpdateView([uvfRange]);
  g_SceneChangeWrapper.SetSceneChangeList(SCArray);
end;

//------------------------------------------------------------------------------

const
  // FEATURE: the two methods, in the scene change messages.
  SCENE_METHODS_HELP = 'scenecut: to the frame, slower (about 2 minutes for a 45-minute episode). ' +
    'ffmpeg: faster, but it also marks some camera moves and flashes. ' +
    'The highlighted button is the method chosen in the Preferences.';

procedure TMainForm.LoadVideoSceneChange;
var SceneChangeFileName : WideString;
    SCArray :TIntegerDynArray;
    Unreliable : Boolean;
    UnreliableReason : WideString;
    VideoAtCheck : WideString;
    OldFile : Boolean;
    IntervalMs : Integer;
begin
  Unreliable := False;
  UnreliableReason := '';
  OldFile := False;
  // Check for a '.scenechange' file
  SceneChangeFileName := WideChangeFileExt(CurrentProject.VideoSource,
    '.scenechange');
  
  if WideFileExists(SceneChangeFileName) then
  begin
    LoadSceneChange(SceneChangeFileName, SCArray);
    // FIX: a .scenechange made earlier from the keyframes (by VSS 2,
    // Enhanced, Spirit or an earlier version of this one) was loaded without
    // any check: with WEB-DL keyframes every 2.002 s, all its markers are
    // false and the checks and fixes snap subtitles to them. Only the safe
    // test here (fixed interval, see HasFixedKeyframeInterval): real scene
    // changes are never evenly spaced.
    if HasFixedKeyframeInterval(SCArray, IntervalMs) then
    begin
      Unreliable := True;
      OldFile := True;
      UnreliableReason := 'are placed at fixed intervals (every ' +
        Format('%.3f', [IntervalMs / 1000], TFormatSettings.Invariant) + ' s)';
    end;
  end
  else
  begin
    // Extract scene change
    ShowStatusBarMessage('Extracting keyframes...');
    ExtractSceneChange(CurrentProject.VideoSource, SCArray);
    SaveSceneChange(SceneChangeFileName, SCArray);
    // FEATURE: only right after building them from the keyframes (i.e. once
    // per video - from then on the .scenechange file exists).
    Unreliable := AreKeyframesUnreliable(SCArray, UnreliableReason);
  end;

  WAVDisplayer.SetSceneChangeList(SCArray);
  WAVDisplayer.UpdateView([uvfRange]);
  g_SceneChangeWrapper.SetSceneChangeList(SCArray);

  // FEATURE: keyframes that don't follow shot changes (typical of WEB-DL:
  // streaming services place them at a fixed interval, or within fixed
  // min/max limits, whatever the picture - see AreKeyframesUnreliable) make
  // the markers above misleading - offer the precise extraction. Deferred
  // until the project has finished loading; skipped if another video got
  // loaded meanwhile.
  // FIX: the question is asked once per video - "No" is remembered in the
  // project (see RememberSceneChangeNo), else a file of keyframes the user
  // chose to keep would bring it back each time the project is opened.
  if Unreliable and CanExtractPreciseSceneChange(False) and
     (not WideSameText(CurrentProject.SceneChangeNoAsk, WideExtractFileName(CurrentProject.VideoSource))) then
  begin
    VideoAtCheck := CurrentProject.VideoSource;
    TThread.ForceQueue(nil,
      procedure
      var Msg : WideString;
          Method : Integer;
      begin
        if (not Assigned(CurrentProject)) or (CurrentProject.VideoSource <> VideoAtCheck) then
          Exit;
        if OldFile then
          Msg := 'The scene changes of this video (its .scenechange file, made earlier from the ' +
            'keyframes of the video, for example by another version of ' +
            'VisualSubSync) ' + UnreliableReason + ', so they do not follow shot changes. ' +
            'This is typical of WEB-DL releases. Extract precise scene changes now? This replaces ' +
            'that file, including any scene change added or deleted by hand.'
        else
          Msg := 'The keyframes of this video ' + UnreliableReason + ', so they do not follow shot changes. ' +
            'This is typical of WEB-DL releases. Extract precise scene changes now?';
        Msg := Msg + #13#10#13#10 + SCENE_METHODS_HELP + #13#10#13#10 +
          'You can also do it later from the "Extract precise scene changes..." command.';
        Method := AskSceneChangeMethod(Msg, 'Scene changes', 'No');
        if Method >= 0 then
          RunPreciseSceneChangeExtraction(Method)
        else
          RememberSceneChangeNo;
      end);
  end;
end;

//------------------------------------------------------------------------------

// FEATURE: True when (almost) all keyframes are evenly spaced, i.e. the
// encoder placed them at a fixed interval instead of at shot changes - see
// LoadVideoSceneChange. Needs enough keyframes for a safe conclusion; at
// least 90% of the gaps must be equal, within 2 ms (keyframe times are
// truncated to whole ms, so e.g. 2002 ms gaps show up as 2001/2002/2003).
function TMainForm.HasFixedKeyframeInterval(const SCArray : TIntegerDynArray; out IntervalMs : Integer) : Boolean;
const
  MIN_KEYFRAMES = 20;
  MATCH_RATIO = 0.9;
  TOLERANCE_MS = 2;
var i, j, GapCount, Matches, Candidate : Integer;
    Gaps : array of Integer;
begin
  Result := False;
  IntervalMs := 0;
  if Length(SCArray) < MIN_KEYFRAMES then
    Exit;
  GapCount := Length(SCArray) - 1;
  SetLength(Gaps, GapCount);
  for i := 0 to GapCount - 1 do
    Gaps[i] := SCArray[i + 1] - SCArray[i];
  for i := 0 to GapCount - 1 do
  begin
    Candidate := Gaps[i];
    if Candidate <= 0 then
      Continue;
    Matches := 0;
    for j := 0 to GapCount - 1 do
      if Abs(Gaps[j] - Candidate) <= TOLERANCE_MS then
        Inc(Matches);
    if Matches >= MATCH_RATIO * GapCount then
    begin
      IntervalMs := Candidate;
      Result := True;
      Exit;
    end;
    // Shortcut: at most 10% of the gaps can differ from the interval we
    // look for, so if it exists, one of the first 10% (+1) gaps is it -
    // no need to try every gap as a candidate.
    if (i > GapCount div 10) then
      Exit;
  end;
end;

//------------------------------------------------------------------------------

// FEATURE: True when the keyframes clearly don't follow shot changes, so
// scene changes built from them are misleading. Reason completes the
// sentence "The keyframes of this video ..." for the message. Two cases:
// 1. fixed interval (HasFixedKeyframeInterval) - e.g. AMZN/Netflix WEB-DL
//    with one keyframe every 2.002 s;
// 2. (almost) never less than 2 s apart - the encoder enforces a minimum
//    keyframe distance (e.g. AMZN HEVC: 2.5 s min, 5 s max), so any shot
//    change that comes sooner has no keyframe. A normal film or episode
//    always has many shots shorter than 2 s, so keyframes that follow shot
//    changes always include many gaps under 2 s. Needs more keyframes than
//    case 1 for a safe conclusion. Both cases only lead to a question the
//    user can decline, once per video.
function TMainForm.AreKeyframesUnreliable(const SCArray : TIntegerDynArray; out Reason : WideString) : Boolean;
const
  MIN_KEYFRAMES_FOR_MIN_GAP = 50;
  SHORT_GAP_MS = 2000;
  MAX_SHORT_GAP_RATIO = 0.02;
var IntervalMs, i, Gap, GapCount, ShortGaps, MinGap : Integer;
    FS : TFormatSettings;
begin
  Result := False;
  Reason := '';
  FS := TFormatSettings.Invariant;

  if HasFixedKeyframeInterval(SCArray, IntervalMs) then
  begin
    Reason := 'are placed at fixed intervals (every ' +
      Format('%.3f', [IntervalMs / 1000], FS) + ' s)';
    Result := True;
    Exit;
  end;

  if Length(SCArray) < MIN_KEYFRAMES_FOR_MIN_GAP then
    Exit;
  GapCount := 0;
  ShortGaps := 0;
  MinGap := MaxInt;
  for i := 0 to Length(SCArray) - 2 do
  begin
    Gap := SCArray[i + 1] - SCArray[i];
    if Gap <= 0 then
      Continue;
    Inc(GapCount);
    if Gap < SHORT_GAP_MS then
      Inc(ShortGaps);
    if Gap < MinGap then
      MinGap := Gap;
  end;
  if (GapCount > 0) and (ShortGaps < MAX_SHORT_GAP_RATIO * GapCount) then
  begin
    if ShortGaps = 0 then
      Reason := 'are never less than ' + Format('%.3f', [MinGap / 1000], FS) + ' s apart'
    else
      Reason := 'are almost never less than 2 s apart (' + IntToStr(ShortGaps) +
        ' of ' + IntToStr(GapCount) + ' gaps)';
    Result := True;
  end;
end;

//------------------------------------------------------------------------------

// FEATURE: adds "Extract precise scene changes..." to the waveform's
// right-click menu (after "Delete scene change") and to the main menu
// (right after "Show/Hide scene change", wherever that is). Created in code
// so main.dfm doesn't need editing.
procedure TMainForm.CreateExtractPreciseSCMenuItems;
var ParentItem : TMenuItem;
begin
  pmiExtractPreciseSC := TTntMenuItem.Create(WAVDisplayPopupMenu);
  pmiExtractPreciseSC.Caption := 'Extract precise scene changes...';
  pmiExtractPreciseSC.OnClick := ActionExtractPreciseSceneChangeClick;
  ParentItem := pmiDeleteSC.Parent;
  ParentItem.Insert(ParentItem.IndexOf(pmiDeleteSC) + 1, pmiExtractPreciseSC);

  // FEATURE: "Find scene change in selection" - waveform right-click only,
  // since it works on the waveform selection.
  pmiFindSCInSelection := TTntMenuItem.Create(WAVDisplayPopupMenu);
  pmiFindSCInSelection.Caption := 'Find scene change in selection';
  pmiFindSCInSelection.OnClick := ActionFindSceneChangeInSelectionClick;
  ParentItem.Insert(ParentItem.IndexOf(pmiExtractPreciseSC) + 1, pmiFindSCInSelection);

  MenuItemExtractPreciseSC := TTntMenuItem.Create(Self);
  MenuItemExtractPreciseSC.Caption := 'Extract precise scene changes...';
  MenuItemExtractPreciseSC.OnClick := ActionExtractPreciseSceneChangeClick;
  ParentItem := MenuItemShowHideSceneChange.Parent;
  ParentItem.Insert(ParentItem.IndexOf(MenuItemShowHideSceneChange) + 1, MenuItemExtractPreciseSC);
end;

//------------------------------------------------------------------------------

// Fork: two commands of the Checks menu, after a separator: the scene change
// detection (same as "Extract precise scene changes...", ffmpeg or
// scenecut as set in Preferences > WAV display) and the SDH cleaning of
// the VO.
procedure TMainForm.CreateChecksMenuItems;
var Sep : TTntMenuItem;
    ParentItem : TMenuItem;
begin
  Sep := TTntMenuItem.Create(Self);
  Sep.Caption := '-';
  SubMenuItemErrorChecking.Add(Sep);
  MenuItemChecksDetectSC := TTntMenuItem.Create(Self);
  MenuItemChecksDetectSC.Caption := 'Detect scene changes...';
  MenuItemChecksDetectSC.OnClick := ActionExtractPreciseSceneChangeClick;
  SubMenuItemErrorChecking.Add(MenuItemChecksDetectSC);
  MenuItemCleanSdhVO := TTntMenuItem.Create(Self);
  MenuItemCleanSdhVO.Caption := 'Clean the SDH of the VO...';
  MenuItemCleanSdhVO.OnClick := ActionCleanSdhVOClick;
  SubMenuItemErrorChecking.Add(MenuItemCleanSdhVO);
  // FEATURE: File > Current settings... (see GetCurrentSettings), under the
  // presets.
  MenuItemCurrentSettings := TTntMenuItem.Create(Self);
  MenuItemCurrentSettings.Caption := 'Current settings...';
  MenuItemCurrentSettings.OnClick := ActionCurrentSettingsClick;
  ParentItem := MenuItemLoadPresets.Parent;
  ParentItem.Insert(ParentItem.IndexOf(MenuItemLoadPresets) + 1, MenuItemCurrentSettings);
end;

// Fork: "Clean the SDH of the VO..." (see SdhCleanUnit). Writes <VO>.nosdh.srt next to the VO (the original is kept)
// and makes it the project's VO.
procedure TMainForm.ActionCleanSdhVOClick(Sender : TObject);
var i : Integer;
    Range : TSubtitleRange;
    Cues, Cleaned : TArray<TSdhCue>;
    Report : TSdhReport;
    Txt, OutName, Msg : WideString;
    SL : TStringList;
    KeepSongs : Boolean;
    Answer : Integer;
begin
  if (not Assigned(CurrentProject)) or (CurrentProject.SubtitlesVO = '') or
    (not WideFileExists(CurrentProject.SubtitlesVO)) or
    (WAVDisplayer.RangeListVO.Count = 0) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('Load a VO first: File > Project Properties..., or View > Show/Hide Reference VO.')),
      PWideChar(WideString('Clean the SDH of the VO')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  OutName := WideChangeFileExt(CurrentProject.SubtitlesVO, '') + '.nosdh.srt';
  if SameText(WideExtractFileName(CurrentProject.SubtitlesVO), WideExtractFileName(OutName)) or
    EndsText('.nosdh.srt', CurrentProject.SubtitlesVO) then
    OutName := CurrentProject.SubtitlesVO;
  Answer := MessageBoxW(Handle, PWideChar(WideString(
    'This removes from the VO what is written for the deaf and hard of hearing: ' +
    'sound descriptions, speaker names, song lyrics...' + #13#10#13#10 +
    'The cleaned VO is written to:' + #13#10 + OutName + #13#10 +
    'and becomes the project''s VO. The original file is kept.' + #13#10#13#10 +
    'Keep the song lyrics (lines with a music note)?' + #13#10 +
    'Yes: keep them   No: remove them   Cancel: do nothing')),
    PWideChar(WideString('Clean the SDH of the VO')),
    MB_YESNOCANCEL or MB_ICONQUESTION or MB_DEFBUTTON2);
  if Answer = IDCANCEL then
    Exit;
  KeepSongs := (Answer = IDYES);
  if WideFileExists(OutName) and not SameText(OutName, CurrentProject.SubtitlesVO) then
    if MessageBoxW(Handle, PWideChar(WideString(OutName + #13#10 + 'already exists. Replace it?')),
      PWideChar(WideString('Clean the SDH of the VO')), MB_YESNO or MB_ICONQUESTION) <> IDYES then
      Exit;

  SetLength(Cues, WAVDisplayer.RangeListVO.Count);
  for i := 0 to WAVDisplayer.RangeListVO.Count-1 do
  begin
    Range := TSubtitleRange(WAVDisplayer.RangeListVO[i]);
    Cues[i].Start := Range.StartTime;
    Cues[i].Stop := Range.StopTime;
    Txt := StringReplace(Range.Text, #13#10, #10, [rfReplaceAll]);
    Txt := StringReplace(Txt, #13, #10, [rfReplaceAll]);
    if Txt = '' then
      Cues[i].Lines := nil
    else
      Cues[i].Lines := String(Txt).Split([#10]);
  end;
  Cleaned := CleanSdhCues(Cues, KeepSongs, Report);

  SL := TStringList.Create;
  try
    for i := 0 to High(Cleaned) do
    begin
      SL.Add(IntToStr(i+1));
      SL.Add(TimeMsToString(Cleaned[i].Start, ',') + ' --> ' + TimeMsToString(Cleaned[i].Stop, ','));
      SL.Add(String.Join(#13#10, Cleaned[i].Lines));
      SL.Add('');
    end;
    try
      SL.SaveToFile(OutName, TEncoding.UTF8);
    except
      on E : Exception do
      begin
        MessageBoxW(Handle, PWideChar(WideString('Could not write ' + OutName + ':' + #13#10 + E.Message)),
          PWideChar(WideString('Clean the SDH of the VO')), MB_OK or MB_ICONERROR);
        Exit;
      end;
    end;
  finally
    SL.Free;
  end;

  if not SameText(CurrentProject.SubtitlesVO, OutName) then
  begin
    CurrentProject.SubtitlesVO := OutName;
    SaveProject(CurrentProject, True);
  end;
  LoadVO(CurrentProject.SubtitlesVO);

  Msg := Format('%d subtitles in the VO, %d kept, %d removed, %d changed.',
    [Report.Total, Report.Kept, Report.Removed, Report.Changed]);
  if Report.CapsSound then
    Msg := Msg + #13#10 + 'Sound effects in capitals without brackets (BBC style) were removed.';
  if Report.SpeakerChangeDashes then
    Msg := Msg + #13#10 + 'Dashes marked a new speaker: changed to dialogue dashes.';
  if Report.SecondSpeakerDashes > 0 then
    Msg := Msg + #13#10 + Format('%d dialogues got the dash of their first line.', [Report.SecondSpeakerDashes]);
  Msg := Msg + #13#10#13#10 + 'The VO is now:' + #13#10 + OutName;
  MessageBoxW(Handle, PWideChar(Msg), PWideChar(WideString('Clean the SDH of the VO')),
    MB_OK or MB_ICONINFORMATION);
end;

//------------------------------------------------------------------------------

// FEATURE: "No VO" override (Antonis, 27/10/2026). A translated on-screen
// sign/caption has no spoken VO, so the time-overlap VO shows a piece of a
// neighbouring line. A whitespace-only override (typed spaces, or the
// "No VO (sign/caption)" menu items) marks the subtitle as having no VO:
// empty VO field, "[No VO]" in the Override column, and Completion skips it
// (it already trims the source text and skips empty ones).
function TMainForm.IsNoVOOverride(const S : WideString) : Boolean;
begin
  Result := (S <> '') and (Trim(S) = '');
end;

procedure TMainForm.SetNoVOOverride(NodeData : PTreeData; NoVO : Boolean);
begin
  DiagLog('SetNoVOOverride');
  if not Assigned(NodeData) then
    Exit;
  if NoVO then
  begin
    // Keep the existing override (e.g. an English line typed by hand) so
    // un-marking brings it back. Already "No VO": keep what was kept.
    if not IsNoVOOverride(NodeData.Range.VOTextOverride) then
      NodeData.Range.VOTextOverrideBeforeNoVO := NodeData.Range.VOTextOverride;
    NodeData.Range.VOTextOverride := NO_VO_OVERRIDE_TEXT;
  end
  else
  begin
    // Back to the override kept aside, or to the computed VO if none.
    if IsNoVOOverride(NodeData.Range.VOTextOverride) then
      NodeData.Range.VOTextOverride := NodeData.Range.VOTextOverrideBeforeNoVO;
    NodeData.Range.VOTextOverrideBeforeNoVO := '';
  end;
  if Assigned(NodeData.Range.Node) then
    vtvSubsList.RepaintNode(NodeData.Range.Node);
  CurrentProject.IsDirty := True;
  // Refresh the VO field if it is showing this subtitle.
  if NodeData = FVOMemoNodeData then
    UpdateMemoVO(NodeData);
end;

// FEATURE: "Suggest Translation" (Antonis+Trias, 12/11/2026). Select text
// in the translation field, right-click, Suggest Translation: every EXACT
// (case-insensitive) match from Terminology, Nomenclature, Toponyms and the
// main memory, grouped by table; clicking one replaces the selection.
// "No match found" if there is none. Outer spaces/punctuation of the
// selection are ignored for the term tables ("Hum," finds "Hum", and only
// "Hum" is replaced). Within a table, the series selected in the TM panel
// comes first; the same translation found in several series is shown once.
// The item sits AFTER pmiMemoSubUndo, so MemoSubPopupMenuPopup's own
// "delete everything before Undo" spellcheck cleanup never touches it.
procedure TMainForm.CreateSuggestTranslationMenu;
var Sep : TTntMenuItem;
begin
  Sep := TTntMenuItem.Create(MemoSubPopupMenu);
  Sep.Caption := '-';
  MemoSubPopupMenu.Items.Add(Sep);
  pmiMemoSubSuggestTranslation := TTntMenuItem.Create(MemoSubPopupMenu);
  pmiMemoSubSuggestTranslation.Caption := 'Suggest Translation';
  MemoSubPopupMenu.Items.Add(pmiMemoSubSuggestTranslation);
end;

procedure TMainForm.RebuildSuggestTranslationMenu;
const
  KindHeaders : array[TTMSuggestionKind] of string =
    ('Terminology', 'Nomenclature', 'Toponyms', 'Translation Memory');
  MAX_CAPTION = 80;
var
  Sel, Raw, Core, CurrentSeries, Disp, Cap, Key : WideString;
  RawStart, RawEnd, CoreStart, CoreEnd, i, j, k, g : Integer;
  Found : TTMSuggestionArray;
  Kind : TTMSuggestionKind;
  GroupKeys, GroupSeries : TStringList;
  GroupIdx : array of Integer;  // group -> index into Found (first one seen)
  Order : array of Integer;
  OrderCount : Integer;
  mi : TTntMenuItem;
  AnyAdded : Boolean;

  function IsEdgeChar(C : WideChar) : Boolean;
  begin
    Result := (C <= ' ') or (Pos(C, '.,;:!?"''()[]{}-') > 0) or
      (C = #8211) or (C = #8212) or (C = #8230) or (C = #171) or (C = #187) or
      (C = #8216) or (C = #8217) or (C = #8220) or (C = #8221);
  end;

  function SeriesListHas(const List, Name : WideString) : Boolean;
  begin
    Result := (Name <> '') and (Pos(#10 + AnsiLowerCase(Name) + #10,
      #10 + AnsiLowerCase(List) + #10) > 0);
  end;

  procedure AddInfo(const ACaption : WideString);
  var m : TTntMenuItem;
  begin
    m := TTntMenuItem.Create(pmiMemoSubSuggestTranslation);
    m.AutoHotkeys := maManual;
    m.Caption := ACaption;
    m.Enabled := False;
    pmiMemoSubSuggestTranslation.Add(m);
  end;

  // "Translate with CrispASR..." -- always the last item (13/11/2026).
  procedure AddCrispASRItem(WithSeparator : Boolean);
  var m : TTntMenuItem;
  begin
    if WithSeparator then
    begin
      m := TTntMenuItem.Create(pmiMemoSubSuggestTranslation);
      m.Caption := '-';
      pmiMemoSubSuggestTranslation.Add(m);
    end;
    m := TTntMenuItem.Create(pmiMemoSubSuggestTranslation);
    m.AutoHotkeys := maManual;
    m.Caption := 'Translate with CrispASR' + #8230;
    m.OnClick := pmiCrispASRTranslateClick;
    pmiMemoSubSuggestTranslation.Add(m);
  end;

begin
  if not Assigned(pmiMemoSubSuggestTranslation) then
    Exit;
  pmiMemoSubSuggestTranslation.Clear; // frees the previous sub-items
  SetLength(FSuggestTexts, 0);
  SetLength(FSuggestUseCore, 0);

  FCrispSourceText := '';
  FCrispWholeSubtitle := False;
  FCrispFieldText := MemoSubtitleText.Text;
  Sel := MemoSubtitleText.SelText;
  if Trim(Sel) = '' then
  begin
    // Nothing selected (13/11/2026): no TM search; the submenu only offers
    // "Translate with CrispASR..." for the whole subtitle, and is greyed
    // only when the field is empty.
    FCrispWholeSubtitle := True;
    FCrispSourceText := FCrispFieldText;
    pmiMemoSubSuggestTranslation.Enabled := Trim(FCrispSourceText) <> '';
    if pmiMemoSubSuggestTranslation.Enabled then
      AddCrispASRItem(False);
    Exit;
  end;
  pmiMemoSubSuggestTranslation.Enabled := True;
  FSuggestSelStart := MemoSubtitleText.SelStart;

  // Raw = selection without outer spaces/line breaks; Core = Raw without
  // outer punctuation too. Offsets are measured inside the selection text.
  RawStart := 1;
  while (RawStart <= Length(Sel)) and (Sel[RawStart] <= ' ') do
    Inc(RawStart);
  RawEnd := Length(Sel);
  while (RawEnd >= RawStart) and (Sel[RawEnd] <= ' ') do
    Dec(RawEnd);
  CoreStart := RawStart;
  while (CoreStart <= RawEnd) and IsEdgeChar(Sel[CoreStart]) do
    Inc(CoreStart);
  CoreEnd := RawEnd;
  while (CoreEnd >= CoreStart) and IsEdgeChar(Sel[CoreEnd]) do
    Dec(CoreEnd);
  if CoreEnd < CoreStart then
  begin
    CoreStart := RawStart;
    CoreEnd := RawEnd;
  end;
  Raw := Copy(Sel, RawStart, RawEnd - RawStart + 1);
  Core := Copy(Sel, CoreStart, CoreEnd - CoreStart + 1);
  FSuggestRawOffset := RawStart - 1;
  FSuggestRawLength := RawEnd - RawStart + 1;
  FSuggestCoreOffset := CoreStart - 1;
  FSuggestCoreLength := CoreEnd - CoreStart + 1;
  FCrispSourceText := Raw; // CrispASR translates the trimmed selection

  try
    Found := TMFindExactSuggestions(GetTMDatabaseFilename, Raw, Core);
  except
    SetLength(Found, 0); // a database problem must never break the menu
  end;

  CurrentSeries := Trim(cbTMSeries.Text);
  AnyAdded := False;
  GroupKeys := TStringList.Create;
  GroupSeries := TStringList.Create;
  try
    // a capitalised and a lower-case translation are different suggestions -- don't merge them.
    GroupKeys.CaseSensitive := True;
    for Kind := Low(TTMSuggestionKind) to High(TTMSuggestionKind) do
    begin
      // Group identical suggestions of this table; collect their series.
      GroupKeys.Clear;
      GroupSeries.Clear;
      SetLength(GroupIdx, 0);
      for i := 0 to High(Found) do
      begin
        if Found[i].Kind <> Kind then
          Continue;
        Key := Found[i].TranslatedText + #1 + Found[i].Category + #1 +
          BoolToStr(Found[i].MatchedCore, True);
        g := GroupKeys.IndexOf(Key);
        if g < 0 then
        begin
          g := GroupKeys.Add(Key);
          GroupSeries.Add('');
          SetLength(GroupIdx, g + 1);
          GroupIdx[g] := i;
        end;
        if (Found[i].SeriesName <> '') and
           not SeriesListHas(GroupSeries[g], Found[i].SeriesName) then
        begin
          if GroupSeries[g] = '' then
            GroupSeries[g] := Found[i].SeriesName
          else
            GroupSeries[g] := GroupSeries[g] + #10 + Found[i].SeriesName;
        end;
      end;
      if GroupKeys.Count = 0 then
        Continue;

      // Current series first, then the rest, each in the order found.
      SetLength(Order, GroupKeys.Count);
      OrderCount := 0;
      for k := 0 to 1 do
        for g := 0 to GroupKeys.Count - 1 do
          if SeriesListHas(GroupSeries[g], CurrentSeries) = (k = 0) then
          begin
            Order[OrderCount] := g;
            Inc(OrderCount);
          end;

      AddInfo(KindHeaders[Kind]);
      for j := 0 to OrderCount - 1 do
      begin
        g := Order[j];
        i := GroupIdx[g];
        Disp := StringReplace(StringReplace(Found[i].TranslatedText, #13#10, ' | ',
          [rfReplaceAll]), #10, ' | ', [rfReplaceAll]);
        if Length(Disp) > MAX_CAPTION then
          Disp := Copy(Disp, 1, MAX_CAPTION) + #8230; // ...
        Cap := Disp;
        if (Kind = tskTerminology) and (Found[i].Category <> '') then
          Cap := Cap + ' ' + #8212 + ' ' + Found[i].Category;
        if GroupSeries[g] <> '' then
          Cap := Cap + ' (' + StringReplace(GroupSeries[g], #10, ', ', [rfReplaceAll]) + ')';

        k := Length(FSuggestTexts);
        SetLength(FSuggestTexts, k + 1);
        SetLength(FSuggestUseCore, k + 1);
        FSuggestTexts[k] := Found[i].TranslatedText;
        FSuggestUseCore[k] := Found[i].MatchedCore;

        mi := TTntMenuItem.Create(pmiMemoSubSuggestTranslation);
        mi.AutoHotkeys := maManual;
        mi.Caption := StringReplace(Cap, '&', '&&', [rfReplaceAll]);
        mi.Tag := k;
        mi.OnClick := pmiSuggestTranslationItemClick;
        pmiMemoSubSuggestTranslation.Add(mi);
        AnyAdded := True;
      end;
    end;
  finally
    GroupSeries.Free;
    GroupKeys.Free;
  end;

  if not AnyAdded then
    AddInfo('No match found');
  AddCrispASRItem(True);
end;

procedure TMainForm.pmiSuggestTranslationItemClick(Sender : TObject);
var Idx : Integer;
begin
  Idx := (Sender as TComponent).Tag;
  if (Idx < 0) or (Idx > High(FSuggestTexts)) then
    Exit;
  // Replace exactly the part that matched: the whole trimmed selection, or
  // only its core when the match ignored outer punctuation.
  if FSuggestUseCore[Idx] then
  begin
    MemoSubtitleText.SelStart := FSuggestSelStart + FSuggestCoreOffset;
    MemoSubtitleText.SelLength := FSuggestCoreLength;
  end
  else
  begin
    MemoSubtitleText.SelStart := FSuggestSelStart + FSuggestRawOffset;
    MemoSubtitleText.SelLength := FSuggestRawLength;
  end;
  MemoSubtitleText.SelText := FSuggestTexts[Idx];
  if Assigned(CurrentProject) then
    CurrentProject.IsDirty := True;
end;

// FEATURE: "Translate with CrispASR..." (Antonis+Trias, 12-13/11/2026).
// Translates what the menu captured -- the trimmed selection, or the whole
// subtitle when nothing was selected -- with CrispASR/MADLAD into the
// effective target language (GetTargetLanguage). Insert replaces exactly
// that: the trimmed selection, or the whole subtitle. The VO is never
// touched. A text that is no dialogue is translated as one line (the user
// breaks the line again in the window); each speaker of a dialogue is
// translated on its own line (see CrispASRTranslateFormUnit). See
// CrispASRUnit.pas.
procedure TMainForm.pmiCrispASRTranslateClick(Sender : TObject);
var
  Lang, Translation, IniFilename, AppDataSub : string;
  SelStart, SelLength : Integer;
  WholeSubtitle : Boolean;
begin
  if Trim(FCrispSourceText) = '' then
    Exit;
  // Keep the target range now; the window is modal, but be safe.
  WholeSubtitle := FCrispWholeSubtitle;
  SelStart := FSuggestSelStart + FSuggestRawOffset;
  SelLength := FSuggestRawLength;

  Lang := CrispLanguageCode(GetTargetLanguage);
  if Lang = '' then
  begin
    MessageBoxW(Handle, 'No target language is set. Set it in the project ' +
      'properties or in Preferences.', 'Translate with CrispASR',
      MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  if not CrispIsLanguageSupported(Lang) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('CrispASR MADLAD cannot ' +
      'translate to ''' + Lang + ''' - the model has no such language.')),
      'Translate with CrispASR', MB_OK or MB_ICONWARNING);
    Exit;
  end;

  IniFilename := GetIniFilename;
  // FIX (user data folder, 20/11/2026): CrispASR's own place for an
  // installed copy is %LOCALAPPDATA%\VisualSubSync_Baguette\CrispASR.
  AppDataSub := USER_DATA_FOLDER_NAME;
  if CrispFindFolder(IniFilename, AppDataSub) = '' then
    if not TCrispASRSettingsForm.Execute(IniFilename, AppDataSub, True) then
      Exit;

  if not TCrispASRTranslateForm.Execute(IniFilename, AppDataSub,
    FCrispSourceText, Lang, Translation) then
    Exit;

  // The field must still hold the same subtitle (e.g. playback did not move
  // to another one meanwhile); otherwise nothing is replaced and the
  // translation goes to the clipboard instead.
  if MemoSubtitleText.Text <> FCrispFieldText then
  begin
    Clipboard.AsText := Translation;
    MessageBoxW(Handle, 'The subtitle changed while translating, so the ' +
      'translation was not inserted. It has been copied to the clipboard.',
      'Translate with CrispASR', MB_OK or MB_ICONINFORMATION);
    Exit;
  end;

  if WholeSubtitle then
    MemoSubtitleText.SelectAll
  else
  begin
    MemoSubtitleText.SelStart := SelStart;
    MemoSubtitleText.SelLength := SelLength;
  end;
  MemoSubtitleText.SelText := Translation;
  if Assigned(CurrentProject) then
    CurrentProject.IsDirty := True;
end;

procedure TMainForm.CreateNoVOMenuItems;
var Sep : TTntMenuItem;
begin
  // VO field right-click menu (acts on the subtitle shown in the VO field).
  Sep := TTntMenuItem.Create(MemoSubtitleVOPopupMenu);
  Sep.Caption := '-';
  MemoSubtitleVOPopupMenu.Items.Add(Sep);
  pmiMemoSubtitleVONoVO := TTntMenuItem.Create(MemoSubtitleVOPopupMenu);
  pmiMemoSubtitleVONoVO.Caption := 'No VO (sign/caption)';
  pmiMemoSubtitleVONoVO.OnClick := pmiMemoSubtitleVONoVOClick;
  MemoSubtitleVOPopupMenu.Items.Add(pmiMemoSubtitleVONoVO);
  MemoSubtitleVOPopupMenu.OnPopup := MemoSubtitleVOPopupMenuPopup;

  // Subtitle list right-click menu (acts on all selected subtitles). The
  // checked state is set in the existing SubListPopupMenuPopup.
  Sep := TTntMenuItem.Create(SubListPopupMenu);
  Sep.Caption := '-';
  SubListPopupMenu.Items.Add(Sep);
  pmiSubListNoVO := TTntMenuItem.Create(SubListPopupMenu);
  pmiSubListNoVO.Caption := 'No VO (sign/caption)';
  pmiSubListNoVO.OnClick := pmiSubListNoVOClick;
  SubListPopupMenu.Items.Add(pmiSubListNoVO);
end;

procedure TMainForm.MemoSubtitleVOPopupMenuPopup(Sender : TObject);
begin
  DiagLog('VO right-click menu opening');
  pmiMemoSubtitleVONoVO.Enabled := Assigned(FVOMemoNodeData);
  pmiMemoSubtitleVONoVO.Checked := Assigned(FVOMemoNodeData) and
    IsNoVOOverride(FVOMemoNodeData.Range.VOTextOverride);
end;

procedure TMainForm.pmiMemoSubtitleVONoVOClick(Sender : TObject);
begin
  if not Assigned(FVOMemoNodeData) then
    Exit;
  // Toggle: on -> "No VO"; off -> back to the normal, computed VO.
  SetNoVOOverride(FVOMemoNodeData,
    not IsNoVOOverride(FVOMemoNodeData.Range.VOTextOverride));
end;

procedure TMainForm.pmiSubListNoVOClick(Sender : TObject);
var Node : PVirtualNode;
    NodeData : PTreeData;
    AllNoVO : Boolean;
begin
  if vtvSubsList.SelectedCount = 0 then
    Exit;
  // Same rule as the checked state: if every selected subtitle is already
  // "No VO", clear them all; otherwise mark them all.
  AllNoVO := True;
  Node := vtvSubsList.GetFirstSelected;
  while Assigned(Node) do
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    if not IsNoVOOverride(NodeData.Range.VOTextOverride) then
    begin
      AllNoVO := False;
      Break;
    end;
    Node := vtvSubsList.GetNextSelected(Node);
  end;

  Node := vtvSubsList.GetFirstSelected;
  while Assigned(Node) do
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    SetNoVOOverride(NodeData, not AllNoVO);
    Node := vtvSubsList.GetNextSelected(Node);
  end;
end;

// When the user deletes all of an override's text, the override is gone but
// the VO field stays empty (nothing re-reads the computed VO while typing).
// Refreshing on exit, not on every keystroke, so the user can still delete
// everything and type a fresh override without the computed VO popping in.
// Debug log (Preferences, see DebugLogUnit).
// Silent while the heap is fine; logs once when the 1-second check first
// finds it damaged (the crash itself may come later or never get logged).
procedure TMainForm.DiagHeapTimerTimer(Sender : TObject);
begin
  DiagHeapCheck;
end;

// Fork: every error message of the program also goes in the debug log
// (when it is on), with its code address; then it is shown as usual.
procedure TMainForm.DiagAppException(Sender : TObject; E : Exception);
begin
  DiagLogException(E, ExceptAddr);
  if Assigned(FDiagPrevOnException) then
    FDiagPrevOnException(Sender, E)
  else
    Application.ShowException(E);
end;

procedure TMainForm.DiagActionExecute(Action : TBasicAction; var Handled : Boolean);
begin
  if Assigned(Action) then
    DiagLog('Action: ' + Action.Name);
  if Assigned(FDiagPrevActionExecute) then
    FDiagPrevActionExecute(Action, Handled);
end;

procedure TMainForm.DiagActiveFormChange(Sender : TObject);
begin
  if Assigned(Screen.ActiveForm) then
    DiagLog('Active window: ' + Screen.ActiveForm.ClassName);
  if Assigned(FDiagPrevActiveFormChange) then
    FDiagPrevActiveFormChange(Sender);
end;

// FIX (10/11/2026): FVOMemoNodeData points INTO a vtvSubsList node. When
// that node is freed (Delete, Merge, Reload, a plugin, clearing the list...)
// the pointer was left dangling, and the next read of it (leaving the VO
// field, right-clicking it, typing in it) read freed memory -- an access
// violation in oleaut32.dll when clicking Terminology. Pointer comparison
// only, nothing is read through it here.
procedure TMainForm.vtvSubsListFreeNodeVO(Sender : TBaseVirtualTree; Node : PVirtualNode);
begin
  if Assigned(FVOMemoNodeData) and
     (Pointer(Sender.GetNodeData(Node)) = Pointer(FVOMemoNodeData)) then
  begin
    FVOMemoNodeData := nil;
    DiagLog('VO field subtitle freed -> pointer cleared');
  end;
end;

procedure TMainForm.MemoSubtitleVOExit(Sender : TObject);
var SavedText : WideString;
    SavedSelStart, SavedSelLength : Integer;
begin
  DiagLog('VO field: focus left');
  if csDestroying in ComponentState then
    Exit;
  if Assigned(FVOMemoNodeData) and (FVOMemoNodeData.Range.VOTextOverride = '') then
  begin
    // FIX: UpdateMemoVO rewrites the whole field, which dropped whatever the
    // user had marked in it - e.g. text marked for the Chat AI tab was gone
    // by the time that tab was clicked (clicking it is what makes the field
    // lose focus), so the whole VO was sent instead. When the rewrite leaves
    // the text exactly as it was (nothing was edited), the marking is put
    // back.
    SavedText := MemoSubtitleVO.Text;
    SavedSelStart := MemoSubtitleVO.SelStart;
    SavedSelLength := MemoSubtitleVO.SelLength;
    UpdateMemoVO(FVOMemoNodeData);
    if (SavedSelLength > 0) and (MemoSubtitleVO.Text = SavedText) then
    begin
      MemoSubtitleVO.SelStart := SavedSelStart;
      MemoSubtitleVO.SelLength := SavedSelLength;
    end;
  end;
end;

//------------------------------------------------------------------------------

// FEATURE: an open project with an existing video file, and ffmpeg present.
function TMainForm.CanExtractPreciseSceneChange(ShowMessages : Boolean) : Boolean;
begin
  Result := False;
  if (not Assigned(CurrentProject)) or (not WideFileExists(CurrentProject.VideoSource)) then
  begin
    if ShowMessages then
      MessageBoxW(Handle, PWideChar(WideString('Please open a project with a video file first.')),
        PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  if not FileExists(ExtractFileDir(ParamStr(0)) + '\mkvtoolnix\ffmpeg.exe') then
  begin
    if ShowMessages then
      MessageBoxW(Handle, PWideChar(WideString('ffmpeg.exe was not found in the "mkvtoolnix" folder of VisualSubSync.')),
        PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  Result := True;
end;

//------------------------------------------------------------------------------

// FEATURE: "Extract precise scene changes..." menu command.
procedure TMainForm.ActionExtractPreciseSceneChangeClick(Sender : TObject);
var Method : Integer;
begin
  if not CanExtractPreciseSceneChange(True) then
    Exit;
  // FEATURE: the detection method is chosen in the message (the one of the
  // Preferences is the default button).
  Method := AskSceneChangeMethod(
    'This will replace the current scene changes of this video, including any you added ' +
    'or deleted by hand, with precisely detected ones.' + #13#10#13#10 +
    SCENE_METHODS_HELP + #13#10#13#10 + 'Continue?',
    'Extract precise scene changes', 'Cancel');
  if Method < 0 then
    Exit;
  RunPreciseSceneChangeExtraction(Method);
end;

//------------------------------------------------------------------------------

// FEATURE: "Find scene change in selection" - see
// TProjectForm.FindSceneChangeInRange. Adds the most likely scene change
// inside the waveform selection (max FIND_SC_MAX_SELECTION_MS), with undo,
// like "Insert scene change"; nothing if one already exists there.
procedure TMainForm.ActionFindSceneChangeInSelectionClick(Sender : TObject);
var FoundMs : Integer;
    UndoableInsertSceneChange : TUndoableInsertSceneChange;
begin
  if not CanExtractPreciseSceneChange(True) then
    Exit;
  if WAVDisplayer.SelectionIsEmpty or
     (WAVDisplayer.Selection.StopTime - WAVDisplayer.Selection.StartTime > FIND_SC_MAX_SELECTION_MS) then
  begin
    MessageBoxW(Handle, PWideChar(WideString(
      'Please select a part of the waveform of at most ' + IntToStr(FIND_SC_MAX_SELECTION_MS div 1000) +
      ' seconds around the scene change you are looking for.')),
      PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;

  if not ProjectForm.FindSceneChangeInRange(CurrentProject.VideoSource,
    WAVDisplayer.Selection.StartTime, WAVDisplayer.Selection.StopTime, Handle, FoundMs) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('No scene change could be detected in the selection.')),
      PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;

  if g_SceneChangeWrapper.Contains(FoundMs, FoundMs) then
  begin
    ShowStatusBarMessage('Scene change already present at ' + TimeMsToString(FoundMs));
    Exit;
  end;

  UndoableInsertSceneChange := TUndoableInsertSceneChange.Create;
  UndoableInsertSceneChange.SetData(FoundMs);
  UndoableInsertSceneChange.DoTask;
  PushUndoableTask(UndoableInsertSceneChange);
  ShowStatusBarMessage('Scene change found at ' + TimeMsToString(FoundMs));
end;

//------------------------------------------------------------------------------

// FEATURE: runs the extraction (shared with new project creation, see
// TProjectForm.ExtractPreciseSceneChange) and loads the new markers.
// Method: 1 = scenecut, 0 = ffmpeg, -1 = the one of the Preferences.
procedure TMainForm.RunPreciseSceneChangeExtraction(Method : Integer);
begin
  if ProjectForm.ExtractPreciseSceneChange(CurrentProject.VideoSource, Handle, Method) then
    LoadVideoSceneChange;
end;

//------------------------------------------------------------------------------

// FEATURE: asks whether to extract precise scene changes, and with which
// method: 1 = scenecut, 0 = ffmpeg, -1 = no (NoCaption, Esc or closing the
// window). The method chosen in the Preferences is the default button.
function TMainForm.AskSceneChangeMethod(const Msg, Title, NoCaption : WideString) : Integer;
const
  GAP = 8;
var Dlg : TForm;
    Btn : array[0..2] of TButton;
    Caps : array[0..2] of string;
    Names : array[0..2] of string;
    i, Total, X : Integer;
    DefBtn : TMsgDlgBtn;
begin
  if ConfigObject.SceneDetectMethod = 1 then
    DefBtn := mbYes
  else
    DefBtn := mbNo;
  Dlg := CreateMessageDialog(Msg, mtConfirmation, [mbYes, mbNo, mbCancel], DefBtn);
  try
    Dlg.Caption := Title;
    Names[0] := 'Yes'; Names[1] := 'No'; Names[2] := 'Cancel';
    Caps[0] := 'scenecut (precise)'; Caps[1] := 'ffmpeg (fast)'; Caps[2] := NoCaption;
    Dlg.Canvas.Font := Dlg.Font;
    Total := 0;
    for i := 0 to 2 do
    begin
      Btn[i] := Dlg.FindComponent(Names[i]) as TButton;
      if not Assigned(Btn[i]) then
        Continue;
      Btn[i].Caption := Caps[i];
      if Btn[i].Width < Dlg.Canvas.TextWidth(Caps[i]) + 24 then
        Btn[i].Width := Dlg.Canvas.TextWidth(Caps[i]) + 24;
      Inc(Total, Btn[i].Width);
    end;
    Inc(Total, 2 * GAP);
    if Dlg.ClientWidth < Total + 2 * GAP then
      Dlg.ClientWidth := Total + 2 * GAP;
    X := (Dlg.ClientWidth - Total) div 2;
    for i := 0 to 2 do
      if Assigned(Btn[i]) then
      begin
        Btn[i].Left := X;
        Inc(X, Btn[i].Width + GAP);
      end;
    case Dlg.ShowModal of
      mrYes: Result := 1;
      mrNo: Result := 0;
    else
      Result := -1;
    end;
  finally
    Dlg.Free;
  end;
end;

//------------------------------------------------------------------------------

// FEATURE: "No" to the scene change question - remembered for this video in
// the project (written right away, so it holds even if the project is not
// saved), see LoadVideoSceneChange.
procedure TMainForm.RememberSceneChangeNo;
var Ini : TIniFile;
begin
  if not Assigned(CurrentProject) then
    Exit;
  CurrentProject.SceneChangeNoAsk := WideExtractFileName(CurrentProject.VideoSource);
  if WideFileExists(CurrentProject.Filename) then
  begin
    EnsureUnicodeIniFile(CurrentProject.Filename);
    Ini := TIniFile.Create(CurrentProject.Filename);
    try
      Ini.WriteString('VisualSubsync', 'SceneChangeNoAsk', CurrentProject.SceneChangeNoAsk);
    finally
      Ini.Free;
    end;
  end;
end;

//------------------------------------------------------------------------------
procedure TMainForm.LoadVideoInfo(VideoFilename : WideString);
var
  MediaInfoHandle : Cardinal;
begin
  if WideFileExists(VideoFilename) then
  begin
    if (MediaInfoDLL_Load('MediaInfo.dll')=True) then
    begin
      MediaInfoHandle := MediaInfo_New();
      MediaInfo_Open(MediaInfoHandle, @VideoFilename[1]);
      CurrentProject.VideoStreamCount := MediaInfo_Get(MediaInfoHandle, Stream_Video, 0, 'StreamCount', Info_Text, Info_Name);
      CurrentProject.VideoWidth := MediaInfo_Get(MediaInfoHandle, Stream_Video, 0, 'Width', Info_Text, Info_Name);
      CurrentProject.VideoHeight := MediaInfo_Get(MediaInfoHandle, Stream_Video, 0, 'Height', Info_Text, Info_Name);
      CurrentProject.VideoFrameRate := MediaInfo_Get(MediaInfoHandle, Stream_Video, 0, 'FrameRate/String', Info_Text, Info_Name);
      CurrentProject.VideoFormat := MediaInfo_Get(MediaInfoHandle, Stream_Video, 0, 'CodecID/Hint', Info_Text, Info_Name);
      CurrentProject.VideoCodecProfile := MediaInfo_Get(MediaInfoHandle, Stream_Video, 0, 'Codec_Profile', Info_Text, Info_Name);
      CurrentProject.AudioStreamCount := MediaInfo_Get(MediaInfoHandle, Stream_Audio, 0, 'StreamCount', Info_Text, Info_Name);
      CurrentProject.AudioFormat := MediaInfo_Get(MediaInfoHandle, Stream_Audio, CurrentProject.SelectedAudioTrackOnExtract - 1, 'Format', Info_Text, Info_Name);
      CurrentProject.AudioBitRate := MediaInfo_Get(MediaInfoHandle, Stream_Audio, 0, 'BitRate/String', Info_Text, Info_Name);
      CurrentProject.AudioSamplingRate := MediaInfo_Get(MediaInfoHandle, Stream_Audio, 0, 'SamplingRate/String', Info_Text, Info_Name);
      CurrentProject.MatroskaContainer := uppercase(MediaInfo_Get(MediaInfoHandle, Stream_General, 0, 'Format', Info_Text, Info_Name)) = 'MATROSKA';
      CurrentProject.AviContainer := uppercase(MediaInfo_Get(MediaInfoHandle, Stream_General, 0, 'Format', Info_Text, Info_Name)) = 'AVI';
      CurrentProject.Mp4Container := (uppercase(MediaInfo_Get(MediaInfoHandle, Stream_General, 0, 'Format', Info_Text, Info_Name)) = 'MPEG-4') OR
         (uppercase(MediaInfo_Get(MediaInfoHandle, Stream_General, 0, 'Format', Info_Text, Info_Name)) = 'QUICKTIME');
      CurrentProject.FlvContainer := uppercase(MediaInfo_Get(MediaInfoHandle, Stream_General, 0, 'Format', Info_Text, Info_Name)) = 'FLASH VIDEO';
      CurrentProject.MpegContainer := (uppercase(MediaInfo_Get(MediaInfoHandle, Stream_General, 0, 'Format', Info_Text, Info_Name)) = 'MPEG-PS') OR
         (uppercase(MediaInfo_Get(MediaInfoHandle, Stream_General, 0, 'Format', Info_Text, Info_Name)) = 'MPEG-TS');
      MediaInfo_Close(MediaInfoHandle);
    end;
  end
  else
  begin
    CurrentProject.VideoStreamCount := '';
    CurrentProject.VideoWidth := '';
    CurrentProject.VideoHeight := '';
    CurrentProject.VideoFrameRate := '';
    CurrentProject.VideoFormat := '';
    CurrentProject.VideoCodecProfile := '';
    CurrentProject.AudioStreamCount := '';
    CurrentProject.AudioFormat := '';
    CurrentProject.AudioBitRate := '';
    CurrentProject.AudioSamplingRate := '';
    CurrentProject.MatroskaContainer := False;
    CurrentProject.AviContainer := False;
    CurrentProject.Mp4Container := False;
    CurrentProject.FlvContainer := False;
    CurrentProject.MpegContainer := False;
  end;
end;


procedure TMainForm.LoadProject(Filename : WideString);
var
  CM : ICursorManager;
  LoadWAVOK : Boolean;
  Idx : Integer;
  DictName : WideString;
begin
  DiagLog('LoadProject: ' + Filename + '');
  if (not WideFileExists(Filename)) then
  begin
    MessageBoxW(Handle, PWideChar(WideFormat('The project file %s doesn''t exist.', [Filename])),
      PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    Exit;
  end;

  if not CheckSubtitlesAreSaved then
  begin
    Exit;
  end;
  CloseProject;

  g_WebRWSynchro.BeginWrite;
  CM := TCursorManager.Create(crHourGlass);
  try
    CurrentProject.LoadFromINIFile(Filename);

    // ----- analize file
    LoadVideoInfo(CurrentProject.VideoSource);

    // ----- Load waveform
    ShowStatusBarMessage('Loading waveform...');
    LoadWAVOK := False;
    if CurrentProject.WAVMode = pwmPeakOnly then
    begin
      if WideFileExists(CurrentProject.PeakFile) then
        LoadWAVOK := WAVDisplayer.LoadWAV(WideChangeFileExt(CurrentProject.PeakFile,'.wav'))
      else
      begin
        if WideFileExists(CurrentProject.WAVFile) then
        begin
          CurrentProject.WAVMode := pwmExternal;
          LoadWAVOK := WAVDisplayer.LoadWAV(CurrentProject.WAVFile);
          CurrentProject.IsDirty := True;
          // Show warning
          MessageBoxW(Handle, PWideChar(WideFormat(
          'Peak file %s hasn''t been found, project has been switched to "WAV file" mode', [CurrentProject.PeakFile])),
            PWideChar(WideString('Warning')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
        end
        else
        begin
          MessageBoxW(Handle, PWideChar(WideFormat('Can''t open peak file : %s',
            [CurrentProject.PeakFile])),
            PWideChar(WideString('Warning')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
        end;
      end;
    end
    else if CurrentProject.WAVMode = pwmExternal then
    begin
      if WideFileExists(CurrentProject.WAVFile) then
      begin
        LoadWAVOK := WAVDisplayer.LoadWAV(CurrentProject.WAVFile);
      end
      else
      begin
        if WideFileExists(CurrentProject.PeakFile) then
        begin
          CurrentProject.WAVMode := pwmPeakOnly;
          LoadWAVOK := WAVDisplayer.LoadWAV(WideChangeFileExt(CurrentProject.PeakFile,'.wav'));
          CurrentProject.IsDirty := True;
          // Show warning
          MessageBoxW(Handle, PWideChar(WideFormat(
          'WAV file %s hasn''t been found, project has been switched to "Peak file only" mode', [CurrentProject.WAVFile])),
            PWideChar(WideString('Warning')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
        end
        else if WideFileExists(WideChangeFileExt(CurrentProject.WAVFile,'.peak')) then
        begin
          CurrentProject.WAVMode := pwmPeakOnly;
          CurrentProject.PeakFile := WideChangeFileExt(CurrentProject.WAVFile,'.peak');
          LoadWAVOK := WAVDisplayer.LoadWAV(CurrentProject.WAVFile);
          CurrentProject.IsDirty := True;
        end
        else
        begin
          MessageBoxW(Handle, PWideChar(WideFormat('Can''t open WAV file : %s',
            [CurrentProject.WAVFile])),
            PWideChar(WideString('Warning')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
        end;
      end;
    end;
    // TODO : report invalid wav file error

    WAVDisplayer.Enabled := True;
    WAVDisplayer.VerticalScaling := CurrentProject.WAVDisplayerVerticalScaling;

    // ------ Load presets -----
    // Fork: built-in presets or the user's (preset manager). A project
    // without a preset uses the app settings, not the last preset's.
    // Before the subtitles and the VO: the preset may set the language,
    // whose code page reads a file that is not Unicode (Greek 1253...).
    if (CurrentProject.Presets <> '') and
      WideFileExists(PresetFilePath(CurrentProject.Presets)) then
      LoadPresetFile(PresetFilePath(CurrentProject.Presets))
    else
      ApplyAppSettingsNoPreset;

    // ----- Load subtitles
    ShowStatusBarMessage('Loading subtitles...');
    LoadSubtitles(CurrentProject.SubtitlesFile,CurrentProject.IsUTF8);

    // ----- Load VO text overrides (manual corrections) from the .override
    // sidecar file next to the working .srt, matched by StartTime_StopTime
    // key written at save time -----
    LoadVOOverridesFile(CurrentProject.SubtitlesFile);

    // ----- Load VO
    ShowStatusBarMessage('Loading reference VO/Other...');
    LoadVO(CurrentProject.SubtitlesVO);

    // ----- Load audio
    ShowStatusBarMessage('Loading audio file...');
    if not AudioOnlyRenderer.Open(CurrentProject.WAVFile, True) then
    begin
      if AudioOnlyRenderer.Open(CurrentProject.VideoSource, True) then
      begin
        AudioOnlyRenderer.KillVideo;
      end;
    end;
    if AudioOnlyRenderer.IsOpen then
      g_AudioGraphDebugInfo := AudioOnlyRenderer.GetFiltersAsString
    else
      g_AudioGraphDebugInfo := '';

    // ----- Load video
    ShowStatusBarMessage('Loading video file...');
    if VideoRenderer.Open(CurrentProject.VideoSource, False) then
    begin
      g_VideoGraphDebugInfo := VideoRenderer.GetFiltersAsString;
      if (CurrentProject.DetachedVideo <> MenuItemDetachVideoWindow.Checked) then
        ActionDetachVideoExecute(nil);
      if (CurrentProject.VideoInColumns <> FVideoInColumns) then
        SetVideoInColumns(CurrentProject.VideoInColumns);
      if (CurrentProject.ShowVideo <> ShowingVideo) then
        ActionShowHideVideoExecute(nil);
      UpdateVideoRendererWindow;
      VideoRenderer.SetSubtitleFilename(CurrentProject.SubtitlesFile);
      LoadVideoSceneChange;
      DetachedVideoForm.SetNormalPos(CurrentProject.VideoWindowNormalLeft,
        CurrentProject.VideoWindowNormalTop, CurrentProject.VideoWindowNormalWidth,
        CurrentProject.VideoWindowNormalHeight);
      g_VSSCoreWrapper.SetVideoWidth(VideoRenderer.VideoWidth);
      g_VSSCoreWrapper.SetVideoHeight(VideoRenderer.VideoHeight);
      if not ShowingSubs then
        ActionShowHideSubsExecute(nil);
    end
    else
    begin
      g_VSSCoreWrapper.SetVideoWidth(0);
      g_VSSCoreWrapper.SetVideoHeight(0);
    end;

    if ShowingVideo then
      begin
       WAVDisplayer.SetRenderer(VideoRenderer);
       MenuItemSetVideoResolution.Enabled := True;
      end
    else
      WAVDisplayer.SetRenderer(AudioOnlyRenderer);

    if ShowingVideo AND (CurrentProject.VideoStreamCount < '1') then
     ActionShowHideVideoExecute(self);

    if (not LoadWAVOK) then
    begin
      if VideoRenderer.IsOpen then
      begin
        // Extract duration form video
        WAVDisplayer.Length := VideoRenderer.GetDuration;
      end
      else
      begin
        if (WAVDisplayer.RangeList.Count > 0) then
        begin
          // Use last subtitle stop time + 1 minute
          WAVDisplayer.Length := WAVDisplayer.RangeList[
            WAVDisplayer.RangeList.Count - 1].StopTime + (1 * 60 * 1000);
        end
        else
        begin
          WAVDisplayer.Length := 5 * 60 * 1000; // 5 minutes by default it will be automatically adapted later
        end;
      end;
    end;

    // ----- Load script
    if WideFileExists(WideChangeFileExt(CurrentProject.Filename,'.vssscript')) then
    begin
      ShowStatusBarMessage('Loading script file...');
      MemoTextPipe.Lines.LoadFromFile(WideChangeFileExt(CurrentProject.Filename,'.vssscript'));
      // First go to bottom, so the line we want will be at the top
      MemoTextPipe.SelStart := Length(MemoTextPipe.Text);
      Perform(EM_SCROLLCARET, 0, 0);
      MemoTextPipe.SelStart := CurrentProject.TextPipePosition;
      Perform(EM_SCROLLCARET, 0, 0);
    end;

    // ----- Restore position ---
    if (CurrentProject.WAVDisplayerPositionStartMs <> -1) and
       (CurrentProject.WAVDisplayerPositionStopMs <> -1) then
    begin
      WAVDisplayer.ZoomRange(CurrentProject.WAVDisplayerPositionStartMs,
        CurrentProject.WAVDisplayerPositionStopMs);
    end
    else
    begin
      // Zoom in at beginning
      WAVDisplayer.ZoomRange(0,15000);
    end;

    if (CurrentProject.FocusedTimeMs <> -1) then
     begin
      Idx := WAVDisplayer.RangeList.FindInsertPos(CurrentProject.FocusedTimeMs, -1);
      SelectNodeAtIndex(Idx - 1);
     end
    else
     begin
      SelectNodeAtIndex(0);
     end;


    // ----- Load dictionary ---
    // Fork: after the preset, so the language is known. The project's
    // dictionary, unless it is for another language: then the one that
    // goes with the language (the preset's, else a default one).
    DictName := CurrentProject.Dictionary;
    if (GetTargetLanguage <> '') and
      not SameText(DictLanguageCode(DictName), GetTargetLanguage) and
      (DictionaryForLanguage(GetTargetLanguage) <> '') then
      DictName := DictionaryForLanguage(GetTargetLanguage);
    Idx := FSpellChecker.GetDictIdx(DictName);
    if (Idx <> -1) then
    begin
      LoadDict(Idx);
    end;

    UpdateVolume;
    EnableControl(True);

    CurrentProjectOnDirtyChange(nil);
  finally
    g_GlobalContext.WavAverageBytePerSecond := WAVDisplayer.GetWAVAverageBytePerSecond;
    g_WebRWSynchro.EndWrite;
    // Hide the video
    if (not VideoRenderer.IsOpen) and ShowingVideo then
        ActionShowHideVideo.Execute;
  end;

  TimerAutoScrollSub.Enabled := chkAutoScrollSub.Checked;
  WAVDisplayer.AutoScrolling := chkAutoScrollWAVDisp.Checked;

  WAVDisplayer.UpdateView([uvfPageSize]);
  MRUList.AddFile(CurrentProject.Filename);
  SyncDictionaryLanguagesToTarget;
  UpdateFixTyposMenuState;
  ShowStatusBarMessage('Project loaded.');
  UpdateTMCompletionStatus; // 14/11/2026

  PageControlMain.ActivePage := TabSheetSub;


end;

//------------------------------------------------------------------------------

procedure TMainForm.LoadVOOverridesFile(SrtFilename : WideString);
var
  OverrideFilename : WideString;
  IniFile : TMemIniFile;
  Keys : TStringList;
  i, j : Integer;
  UnderscorePos : Integer;
  WantedStart, WantedStop : Integer;
  OverrideSubRange : TSubtitleRange;
  Matched : Boolean;
  IsASSTarget : Boolean;
  OverrideValue : WideString;
begin
  if Trim(SrtFilename) = '' then
    Exit;

  // .override sidecar file: same base name as the working .srt, same
  // folder (e.g. 1.MyVideo.srt -> 1.MyVideo.override). Nothing to do if
  // this particular piece never had any override.
  OverrideFilename := WideChangeFileExt(SrtFilename, '.override');
  if not WideFileExists(OverrideFilename) then
    Exit;

  // .ass/.ssa only store centisecond precision (10ms steps), vs. .srt's
  // millisecond precision -- so a StartTime/StopTime that was just
  // loaded from an .ass/.ssa file is always already truncated down to a
  // multiple of 10, exactly as TimeMsToSSAString (MiscToolsUnit.pas)
  // writes it: `cs := ms div 10` truncates, it does not round to
  // nearest. A .override key saved while working in .srt won't be on
  // that grid, so it needs the identical truncation applied before
  // comparing -- anything else (rounding to nearest, a tolerance window)
  // would apply a DIFFERENT rule than the one that actually produced the
  // file, and could still miss or, worse, mismatch. Plain .srt-to-.srt
  // matching is untouched: exact equality, as before.
  //
  // BUG FIX (Antonis, 20/9/2026): this must reflect the format of
  // whatever's currently loaded into WAVDisplayer.RangeList -- i.e.
  // CurrentProject.SubtitlesFile -- NOT the SrtFilename parameter. They
  // are usually the same file, except in exactly the one case this fix
  // exists for: ActionSaveAsExecute calls LoadVOOverridesFile(OldSubtitlesFile)
  // to re-read the .srt's own sidecar, while CurrentProject.SubtitlesFile
  // has already been reassigned to the new .ass. Checking SrtFilename's
  // extension there always saw ".srt" and never truncated anything --
  // only the handful of entries that already happened to sit on a 10ms
  // boundary ever matched (237 real entries in, 4 survived).
  IsASSTarget := SameText(WideExtractFileExt(CurrentProject.SubtitlesFile), '.ass') or
                 SameText(WideExtractFileExt(CurrentProject.SubtitlesFile), '.ssa');

  // TMemIniFile with an explicit encoding, not TIniFile: TIniFile wraps the
  // old Win32 GetPrivateProfileString/WritePrivateProfileString API, which
  // only writes/reads Unicode reliably if the file already carries a UTF-16
  // BOM -- otherwise it silently falls back to ANSI. TMemIniFile is a pure
  // Delphi implementation where we control the encoding explicitly, so
  // reading and writing always agree.
  IniFile := TMemIniFile.Create(OverrideFilename, TEncoding.UTF8);
  try
    Keys := TStringList.Create;
    try
      IniFile.ReadSection('VOOverrides', Keys);
      for i := 0 to Keys.Count - 1 do
      begin
        UnderscorePos := Pos('_', Keys[i]);
        if UnderscorePos <= 0 then
          Continue;
        WantedStart := StrToIntDef(Copy(Keys[i], 1, UnderscorePos - 1), -1);
        WantedStop := StrToIntDef(Copy(Keys[i], UnderscorePos + 1,
          Length(Keys[i]) - UnderscorePos), -1);
        if (WantedStart < 0) or (WantedStop < 0) then
          Continue;

        if IsASSTarget then
        begin
          // Same truncation TimeMsToSSAString applies on write: floor to
          // the nearest 10ms. OverrideSubRange.StartTime/StopTime need no
          // equivalent adjustment -- they're already on that grid, having
          // just been parsed back from "H:MM:SS.cc".
          WantedStart := (WantedStart div 10) * 10;
          WantedStop := (WantedStop div 10) * 10;
        end;

        Matched := False;
        for j := 0 to WAVDisplayer.RangeList.Count - 1 do
        begin
          OverrideSubRange := TSubtitleRange(WAVDisplayer.RangeList[j]);
          if (OverrideSubRange.StartTime = WantedStart) and
             (OverrideSubRange.StopTime = WantedStop) then
          begin
            OverrideValue := IniFile.ReadString('VOOverrides', Keys[i], '');
            // "#NOVO#" alone, or "#NOVO#" followed by the override kept
            // aside before "No VO" was set (see SaveVOOverridesFile).
            if Copy(OverrideValue, 1, Length(NO_VO_OVERRIDE_MARKER)) = NO_VO_OVERRIDE_MARKER then
            begin
              OverrideSubRange.VOTextOverride := NO_VO_OVERRIDE_TEXT;
              OverrideSubRange.VOTextOverrideBeforeNoVO := StringConvertPipeToCRLF(
                Copy(OverrideValue, Length(NO_VO_OVERRIDE_MARKER) + 1, MaxInt));
            end
            else
              OverrideSubRange.VOTextOverride := StringConvertPipeToCRLF(OverrideValue);
            Matched := True;
            Break;
          end;
        end;
        // Matched = False just means this key's subtitle isn't part of
        // the just-inserted/just-loaded range (shouldn't normally happen
        // since each .override file belongs to exactly one .srt) -- the
        // entry is simply skipped, nothing else to do with it.
      end;
    finally
      Keys.Free;
    end;
  finally
    IniFile.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveVOOverridesFile(SrtFilename : WideString);
var
  OverrideFilename : WideString;
  IniFile : TMemIniFile;
  i : Integer;
  OverrideSubRange : TSubtitleRange;
  HasAnyOverride : Boolean;
begin
  if Trim(SrtFilename) = '' then
    Exit;

  OverrideFilename := WideChangeFileExt(SrtFilename, '.override');

  HasAnyOverride := False;
  for i := 0 to WAVDisplayer.RangeList.Count - 1 do
  begin
    OverrideSubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
    if OverrideSubRange.VOTextOverride <> '' then
    begin
      HasAnyOverride := True;
      Break;
    end;
  end;

  if not HasAnyOverride then
  begin
    // Nothing to save. If a .override file from an earlier session still
    // exists here (e.g. every override on this piece got cleared since),
    // remove it -- we never want to leave a stale/empty .override behind.
    if WideFileExists(OverrideFilename) then
      DeleteFile(OverrideFilename);
    Exit;
  end;

  // TMemIniFile with an explicit encoding, not TIniFile -- see the comment
  // in LoadVOOverridesFile. Pure Delphi implementation, we control the
  // encoding directly, so writing and reading always agree.
  IniFile := TMemIniFile.Create(OverrideFilename, TEncoding.UTF8);
  try
    // This file belongs to exactly one piece, so it's always safe to start
    // clean -- no other piece's data could ever be sharing it.
    IniFile.EraseSection('VOOverrides');
    for i := 0 to WAVDisplayer.RangeList.Count - 1 do
    begin
      OverrideSubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
      if IsNoVOOverride(OverrideSubRange.VOTextOverride) then
        IniFile.WriteString('VOOverrides',
          IntToStr(OverrideSubRange.StartTime) + '_' + IntToStr(OverrideSubRange.StopTime),
          NO_VO_OVERRIDE_MARKER +
          StringConvertCRLFToPipe(OverrideSubRange.VOTextOverrideBeforeNoVO))
      else if OverrideSubRange.VOTextOverride <> '' then
        IniFile.WriteString('VOOverrides',
          IntToStr(OverrideSubRange.StartTime) + '_' + IntToStr(OverrideSubRange.StopTime),
          StringConvertCRLFToPipe(OverrideSubRange.VOTextOverride));
    end;
    // Unlike TIniFile, TMemIniFile keeps everything in memory and only
    // writes to disk when explicitly told to -- easy to miss.
    IniFile.UpdateFile;
  finally
    IniFile.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveProject(Project : TVSSProject; SilentSave : Boolean);
var
  ProjectFileIni : TIniFile;
  NodeData : PTreeData;
  FocusedTimeMs : Integer;
begin
  if WideFileIsReadOnly(Project.Filename) then
  begin
    if not SilentSave then
    begin
      MessageBoxW(Handle, PWideChar(WideFormat('The project file %s can''t be saved because it''s in read only mode.', [Project.Filename])),
        PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
    end;
    Exit;
  end;

  // FIX: Unicode project file, so non-ANSI (e.g. Chinese/Japanese) file
  // names aren't saved as "?" - see EnsureUnicodeIniFile (MiscToolsUnit)
  EnsureUnicodeIniFile(Project.Filename);
  ProjectFileIni := TIniFile.Create(Project.Filename);
  ProjectFileIni.WriteString('VisualSubsync','VideoSource',
    WideMakeRelativePath(Project.Filename, Project.VideoSource));
  ProjectFileIni.WriteString('VisualSubsync','WAVFile',
    WideMakeRelativePath(Project.Filename, Project.WAVFile));
  ProjectFileIni.WriteString('VisualSubsync','PeakFile',
    WideMakeRelativePath(Project.Filename, Project.PeakFile));
  ProjectFileIni.WriteInteger('VisualSubsync','WAVMode', Ord(Project.WAVMode));
  ProjectFileIni.WriteString('VisualSubsync','SubtitlesFile',
    WideMakeRelativePath(Project.Filename, Project.SubtitlesFile));
  ProjectFileIni.WriteString('VisualSubsync','SubtitlesVO',
    WideMakeRelativePath(Project.Filename, Project.SubtitlesVO));

  if Length(Trim(MemoTextPipe.Text)) > 0 then
  begin
    MemoTextPipe.PlainText := False;
    MemoTextPipe.Lines.SaveToFile(WideChangeFileExt(Project.Filename,'.vssscript'));
    // Save cursor position
    ProjectFileIni.WriteInteger('VisualSubsync', 'TextPipePosition',
      MemoTextPipe.SelStart);
    ProjectFileIni.WriteString('VisualSubsync', 'TextPipeSource',
      WideMakeRelativePath(Project.Filename, Project.TextPipeSource));
  end;

  ProjectFileIni.WriteInteger('VisualSubsync','VideoPanelWidth', Project.VideoPanelWidth);
  ProjectFileIni.WriteInteger('VisualSubsync','VideoPanelHeight', Project.VideoPanelHeight);
  ProjectFileIni.WriteBool('VisualSubsync','ShowVideo', Project.ShowVideo);
  ProjectFileIni.WriteBool('VisualSubsync','ShowVO', Project.ShowVO);
  ProjectFileIni.WriteBool('VisualSubsync','DetachedVideo', Project.DetachedVideo);
  ProjectFileIni.WriteBool('VisualSubsync','VideoInColumns', Project.VideoInColumns);

  ProjectFileIni.WriteInteger('VisualSubsync','VideoWindowNormalLeft', DetachedVideoForm.NormalLeft);
  ProjectFileIni.WriteInteger('VisualSubsync','VideoWindowNormalTop', DetachedVideoForm.NormalTop);
  ProjectFileIni.WriteInteger('VisualSubsync','VideoWindowNormalWidth', DetachedVideoForm.NormalWidth);
  ProjectFileIni.WriteInteger('VisualSubsync','VideoWindowNormalHeight', DetachedVideoForm.NormalHeight);

  ProjectFileIni.WriteInteger('VisualSubsync', 'WAVDisplayerPositionStartMs', WAVDisplayer.Position);
  ProjectFileIni.WriteInteger('VisualSubsync', 'WAVDisplayerPositionStopMs', WAVDisplayer.Position + WAVDisplayer.PageSize);
  ProjectFileIni.WriteInteger('VisualSubsync', 'WAVDisplayerVerticalScaling', WAVDisplayer.VerticalScaling);

  FocusedTimeMs := -1;
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    FocusedTimeMs := NodeData.Range.StartTime + ((NodeData.Range.StopTime - NodeData.Range.StartTime) div 2);
  end;
  ProjectFileIni.WriteInteger('VisualSubsync', 'FocusedTimeMs', FocusedTimeMs);

  ProjectFileIni.WriteString('VisualSubsync', 'Dictionary', FSpellChecker.GetCurrentDictName);

  ProjectFileIni.WriteString('VisualSubsync','Presets', Project.Presets);
  ProjectFileIni.WriteString('VisualSubsync','TargetLanguage', Project.TargetLanguage);
  if Project.SceneChangeNoAsk <> '' then
    ProjectFileIni.WriteString('VisualSubsync','SceneChangeNoAsk', Project.SceneChangeNoAsk);

  ProjectFileIni.Free;

end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionZoomInExecute(Sender: TObject);
begin
  WAVDisplayer.ZoomIn;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionZoomOutExecute(Sender: TObject);
begin
  WAVDisplayer.ZoomOut;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionZoomSelectionExecute(Sender: TObject);
begin
  WAVDisplayer.ZoomRange(WAVDisplayer.Selection);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionZoomAllExecute(Sender: TObject);
begin
  WAVDisplayer.ZoomAll;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPlayExecute(Sender: TObject);
begin
  if IsTimingMode then
    PanelWAVDisplay.SetFocus;
  if ConfigObject.ForceWavDisplayPlayback = true then
  begin
    WAVDisplayer.AutoScrolling := True;
  end;
  UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
  if WAVDisplayer.SelectionIsEmpty then
  begin
    PlayingMode := pmtAll;
    if (LastCursorPositionOnPause>0) AND ConfigObject.ForceStopOnPausing then
     WAVDisplayer.PlayRange(LastCursorPositionOnPause,WAVDisplayer.Length)
    else
     WAVDisplayer.PlayRange(WAVDisplayer.GetCursorPos,WAVDisplayer.Length)
  end
  else
  begin
    PlayingMode := pmtSelection;
    if (LastCursorPositionOnPause>0) AND ConfigObject.ForceStopOnPausing then
      WAVDisplayer.PlayRange(LastCursorPositionOnPause,WAVDisplayer.Length)
    else
      WAVDisplayer.PlayRange(WAVDisplayer.Selection);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionStopExecute(Sender: TObject);
begin
  WAVDisplayer.Stop;
  if ConfigObject.ForceStopOnPausing then
   LastCursorPositionOnPause := 0;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionLoopExecute(Sender: TObject);
begin
  if IsTimingMode then
    PanelWAVDisplay.SetFocus;
  if ConfigObject.ForceWavDisplayPlayback = true then
  begin
    WAVDisplayer.AutoScrolling := True;
  end;
  UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
  if WAVDisplayer.SelectionIsEmpty then
  begin
    PlayingMode := pmtAll;
    WAVDisplayer.PlayRange(WAVDisplayer.GetCursorPos,WAVDisplayer.Length,True)
  end
  else
  begin
    PlayingMode := pmtSelection;
    WAVDisplayer.PlayRange(WAVDisplayer.Selection,True);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionExitExecute(Sender: TObject);
begin
  if CheckSubtitlesAreSaved then
  begin
    // FIX: Application.Terminate doesn't go through FormCloseQuery.
    SaveProjectStateSilently;
    SaveSettings;
    Application.Terminate;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionNewProjectExecute(Sender: TObject);
var
  ProjectFileIni : TIniFile;
  SubtitleFileIsUTF8 : Boolean;
  PresetVideoFile : WideString;
begin
  // Taken (and cleared) first, so it's never reused by a later New Project.
  PresetVideoFile := FNewProjectVideoFile;
  FNewProjectVideoFile := '';

  // First close current project
  if not CheckSubtitlesAreSaved then
  begin
    Exit;
  end;
  CloseProject;

  // New project
  ProjectForm.ConfigureInNewProjectMode;
  ProjectForm.chkSaveAsUTF8.Checked := Self.GetUTF8Default;
  // FEATURE: started from the right-click "Create new VSS project" -
  // the video is already filled in, as if chosen with its "..." button.
  if PresetVideoFile <> '' then
    ProjectForm.SetVideoFileForNewProject(PresetVideoFile);
  if (ProjectForm.ShowModal = mrOK) then
  begin
    // Create the project file
    // FIX: Unicode project file - see EnsureUnicodeIniFile (MiscToolsUnit)
    EnsureUnicodeIniFile(ProjectForm.EditProjectFilename.Text);
    ProjectFileIni := TIniFile.Create(ProjectForm.EditProjectFilename.Text);
    ProjectFileIni.WriteString('VisualSubsync','VideoSource',ProjectForm.EditVideoFilename.Text);
    ProjectFileIni.WriteString('VisualSubsync','WAVFile',ProjectForm.GetWAVFilename);
    ProjectFileIni.WriteString('VisualSubsync','PeakFile',ProjectForm.GetPeakFilename);
    ProjectFileIni.WriteInteger('VisualSubsync','WAVMode',Ord(ProjectForm.GetWAVMode));
    ProjectFileIni.WriteString('VisualSubsync','SubtitlesFile',ProjectForm.EditSubtitleFilename.Text);
    ProjectFileIni.WriteString('VisualSubsync','SubtitlesVO',ProjectForm.EditSubtitleVO.Text);
    ProjectFileIni.WriteBool('VisualSubsync','DetachedVideo',ConfigObject.EnableDetachedVideoForNewProject);
    ProjectFileIni.WriteBool('VisualSubsync','ShowVideo',ConfigObject.EnableShowVideoForNewProject);
    ProjectFileIni.WriteBool('VisualSubsync','ShowVO',WideFileExists(ProjectForm.EditSubtitleVO.Text));
    ProjectFileIni.WriteString('VisualSubsync','Dictionary',StartupDictionary);
    // Fork: a new project keeps the preset in use (else it would open with
    // the app settings, see LoadProject).
    if ConfigObject.PresetFile <> '' then
      ProjectFileIni.WriteString('VisualSubsync','Presets',ConfigObject.PresetFile);
    ProjectFileIni.WriteInteger('VisualSubsync','SelectedAudioTrackOnExtract',ProjectForm.SelectedAudioTrackOnExtract);
    if (ProjectForm.cbbTargetLanguage.ItemIndex >= 0) and (ProjectForm.cbbTargetLanguage.ItemIndex < SUPPORTED_LANGUAGES_COUNT) then
      ProjectFileIni.WriteString('VisualSubsync','TargetLanguage',SUPPORTED_LANGUAGES[ProjectForm.cbbTargetLanguage.ItemIndex].Code);

    ProjectFileIni.Free;

    // Load the project
    LoadProject(ProjectForm.EditProjectFilename.Text);
    // Right after loading, IsUTF8 holds the subtitle file's OWN encoding.
    SubtitleFileIsUTF8 := CurrentProject.IsUTF8;
    CurrentProject.IsUTF8 := ProjectForm.chkSaveAsUTF8.Checked;
    if (ProjectForm.cbbTargetLanguage.ItemIndex >= 0) and (ProjectForm.cbbTargetLanguage.ItemIndex < SUPPORTED_LANGUAGES_COUNT) then
      CurrentProject.TargetLanguage := SUPPORTED_LANGUAGES[ProjectForm.cbbTargetLanguage.ItemIndex].Code;
    SyncDictionaryLanguagesToTarget;
    UpdateFixTyposMenuState;

    // FIX (replaces the old "TODO : Maybe create an empty file to keep UTF8
    // info if we quit"): the "Save as UTF-8" choice made here is applied to
    // the file right away. The encoding isn't stored in the project file -
    // it comes from the subtitle file itself on every open (a loaded file
    // keeps its own encoding, see LoadSubtitles) - so without this, closing
    // a new project before any save left e.g. an ANSI file as ANSI, and the
    // choice was lost on the next open. Only when the file's encoding
    // differs from the choice, and only for a file that loaded subtitles
    // (never rewrites an empty/unreadable file). Done after the target
    // language is set, since an ANSI save uses its code page. Choosing ANSI
    // for a file with characters that don't fit falls back to UTF-8 with a
    // message, as with any save (see SaveSubtitles).
    if WideFileExists(CurrentProject.SubtitlesFile) and
       (WAVDisplayer.RangeList.Count > 0) and
       (SubtitleFileIsUTF8 <> CurrentProject.IsUTF8) then
    begin
      SaveSubtitles(CurrentProject.SubtitlesFile, '', CurrentProject.IsUTF8, False, nil, False);
    end;

    if ProjectForm.chkLaunchTraslateActionOnCreate.checked then
      ActionTranslationTemplateExecute(self);

  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowHideVideoExecute(Sender: TObject);
begin
  if (not VideoRenderer.IsOpen) and (not ShowingVideo) then
  begin
    ShowStatusBarMessage('Video file is not opened...');
    Exit;
  end;

  ShowingVideo := not ShowingVideo;
  UpdateShowHideVideoIcon;

  if MenuItemDetachVideoWindow.Checked then
  begin
    if ShowingVideo then
    begin
      UpdateDetachedVideoTopMost;
      ShowWindow(DetachedVideoForm.Handle, SW_SHOWNOACTIVATE); // Don't give focus
    end;
    DetachedVideoForm.Visible := ShowingVideo;
  end
  else if FVideoInColumns then
  begin
    ShowColumnsVideoPanel(ShowingVideo);
  end
  else
  begin
    PanelVideo.Visible := ShowingVideo;
    SplitterWAVDisplay_Video.Visible := ShowingVideo;
  end;

  if ShowingVideo then
  begin
    UpdateSubtitleForPreview(False);
    WAVDisplayer.SetRenderer(VideoRenderer);
    MenuItemSetVideoResolution.Enabled := True;
  end
  else
  begin
    WAVDisplayer.SetRenderer(AudioOnlyRenderer);
    MenuItemSetVideoResolution.Enabled := False;
  end;
  // "Set video resolution" only resizes the docked/detached video, it has
  // nothing to do while the video is locked with the columns.
  if FVideoInColumns then
    MenuItemSetVideoResolution.Enabled := False;
  WAVDisplayer.UpdateView([uvfPageSize]);

  // default : Resolution to 33% than original
  if PanelVideo.Width = 0 then
   begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 3;
     PanelVideo.Height := VideoRenderer.VideoHeight div 3;
     PanelTop.Height := VideoRenderer.VideoHeight div 3;
   end;

  if Assigned(CurrentProject) and (ShowingVideo <> CurrentProject.ShowVideo) then
  begin
    CurrentProject.ShowVideo := ShowingVideo;
    SaveProject(CurrentProject, True);
  end;
end;

//------------------------------------------------------------------------------

// Keeps the toolbar button's icon (green = video showing / red = hidden) in
// sync with ShowingVideo. Same reasoning as UpdateVideoAlwaysOnTopIcon: has
// to be called explicitly wherever ShowingVideo can change.
procedure TMainForm.UpdateShowHideVideoIcon;
begin
  if ShowingVideo then
  begin
    bttShowHideVideo.ImageName := 'show video';
    bttShowHideVideo.ImageIndex := 14;
  end
  else
  begin
    bttShowHideVideo.ImageName := 'hide video';
    bttShowHideVideo.ImageIndex := 15;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionOpenProjectExecute(Sender: TObject);
begin
  TntOpenDialog1.Filter := 'VSS project (*.vssprj)|*.VSSPRJ' + '|' +
    'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialog1);
  if TntOpenDialog1.Execute then
  begin
    Self.Repaint;
    LoadProject(TntOpenDialog1.FileName);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSaveExecute(Sender: TObject);
begin
  // Fork: no project open (closed): nothing to save to. Saving wrote the
  // project to an empty file name ("Unable to write to").
  if CurrentProject.Filename = '' then
    Exit;
  // Save subtitles
  if Trim(CurrentProject.SubtitlesFile) <> '' then
  begin
    if (not CurrentProject.IsUTF8) and DetectCharsetDataLoss then
    begin
      MessageBoxW(Handle, PWideChar(WideString(
        'Some characters in your subtitles (for example ' + #$266A + ') cannot be stored in ANSI. ' +
        'To keep them intact, the file will be saved as UTF-8 and will stay UTF-8 from now on.')),
        PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
      CurrentProject.IsUTF8 := True;
    end;
    SaveSubtitles(CurrentProject.SubtitlesFile, '', CurrentProject.IsUTF8, False, nil, False);
    SaveVOOverridesFile(CurrentProject.SubtitlesFile);
    if VideoRenderer.IsOpen then
      VideoRenderer.SetSubtitleFilename(CurrentProject.SubtitlesFile);
  end;
  SaveProject(CurrentProject, False);
end;

//------------------------------------------------------------------------------

// FIX: in Save As and Save selected as, a name typed without extension
// ("episode") was given the type's extension only after the dialog closed,
// so an "episode.srt" already there was replaced without the dialog asking.
// With a default extension the dialog adds the chosen type's extension
// itself, and asks before replacing a file.
function ExecuteSubtitleSaveDialog(Dlg : TTntSaveDialog) : Boolean;
begin
  Dlg.DefaultExt := 'srt';
  try
    Result := Dlg.Execute;
  finally
    Dlg.DefaultExt := '';
  end;
end;

procedure TMainForm.ActionSaveAsExecute(Sender: TObject);
var InputExt : WideString;
    NewExt : WideString;
    OldSubtitlesFile : WideString;
    //SourceFileOperationCancel : TSourceFileOperationCancel;
    //SEPathCommand : String; ConvertedSubFilePath : String;
begin
  TntSaveDialog1.Filter :=
    'SRT files (*.srt)|*.SRT' + '|' +
    'SRT files stripped of text (*.srt)|*.SRT' + '|' +
    'SSA files (*.ssa)|*.SSA' + '|' +
    'ASS files (*.ass)|*.ASS' + '|' +
    'CUE files (*.cue)|*.CUE' + '|' +
    'TXT files (*.txt)|*.TXT' + '|' +
    'CSV files (*.csv)|*.CSV' + '|' +
    'NetflixTimedText (*.dfxp)|*.DFXP' + '|' +
    'YouTubeSbv (*.sbv)|*.SBV' + '|' +
    'WebVTT (*.vtt)|*.VTT' + '|' +
    'All files (*.*)|*.*';

  TntSaveDialog1.FileName := ChangeFileExt(CurrentProject.SubtitlesFile,'');
  // Preselect format
  InputExt := WideLowerCase(WideExtractFileExt(CurrentProject.SubtitlesFile));
  if (InputExt = '.srt') then
    TntSaveDialog1.FilterIndex := 1
  else if (InputExt = '.ssa') then
    TntSaveDialog1.FilterIndex := 3
  else if (InputExt = '.ass') then
    TntSaveDialog1.FilterIndex := 4
  else if (InputExt = '.dfxp') then
    TntSaveDialog1.FilterIndex := 8
  else if (InputExt = '.sbv') then
    TntSaveDialog1.FilterIndex := 9
  else if (InputExt = '.vtt') then
    TntSaveDialog1.FilterIndex := 10
  else
    TntSaveDialog1.FilterIndex := 7;

  if ExecuteSubtitleSaveDialog(TntSaveDialog1) then
  begin
    // Force extension filter
    NewExt := '';
    case TntSaveDialog1.FilterIndex of
      1 : NewExt := '.srt';
      2 : NewExt := '.srt';
      3 : NewExt := '.ssa';
      4 : NewExt := '.ass';
      5 : NewExt := '.cue';
      6 : NewExt := '.txt';
      7 : NewExt := '.csv';
      8 : NewExt := '.dfxp';
      9 : NewExt := '.sbv';
      // FIX: WebVTT was saved with the .sbv extension (YouTube's).
      10 : NewExt := '.vtt';
    end;
    if (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.srt') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.ssa') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.ass') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.cue') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.txt') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.csv') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.dfxp') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.sbv') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.vtt')Then
       begin
        TntSaveDialog1.FileName := TntSaveDialog1.FileName + NewExt;
       end;
    if NewExt <> '' then
      TntSaveDialog1.FileName := WideChangeFileExt(TntSaveDialog1.FileName, NewExt);

    SaveSubtitlesInFormat(TntSaveDialog1.FileName, TntSaveDialog1.FilterIndex);

    if (TntSaveDialog1.FilterIndex >= 8) then exit;

    if MessageDlg('Do you want assign new subtitle to current project and reload it?', mtConfirmation,[mbYes,mbNo],0) = mrYes then
      begin
        OldSubtitlesFile := CurrentProject.SubtitlesFile;
        CurrentProject.SubtitlesFile := TntSaveDialog1.FileName;
        LoadSubtitles(CurrentProject.SubtitlesFile, CurrentProject.IsUTF8);
        // BUG FIX (Antonis+Trias, 20/9/2026): LoadSubtitles alone knows
        // nothing about the .override mechanism -- every range comes back
        // with an empty VOTextOverride, regardless of what existed before
        // this reload. Re-attach here from the file this reload started
        // from; LoadVOOverridesFile now also handles the .srt-to-.ass
        // precision mismatch on its own (see that function). Then
        // immediately persist under the NEW filename so the data is no
        // longer solely tied to the old file's sidecar going forward.
        LoadVOOverridesFile(OldSubtitlesFile);
        SaveVOOverridesFile(CurrentProject.SubtitlesFile);
        // BUG FIX (Antonis+Trias, 20/9/2026): LoadVOOverridesFile updates
        // TSubtitleRange.VOTextOverride in memory, but neither the
        // vtvSubsList grid's override column nor the MemoSubtitleVO
        // detail box repaint on their own -- both only redraw on their
        // own normal triggers (a cell being told to repaint, a selection
        // changing), neither of which fires here. LoadProject's own path
        // "gets away with" skipping this because it's followed by a lot
        // of other setup (opening video/audio, building the whole UI)
        // that repaints everything anyway; this path isn't. Without this,
        // the data is correct but the screen still shows it as empty.
        vtvSubsList.Invalidate;
        if Assigned(vtvSubsList.FocusedNode) then
          UpdateMemoVO(vtvSubsList.GetNodeData(vtvSubsList.FocusedNode));
        ActionSaveExecute(Sender);
        ActionReloadExecute(Sender);
      end;

  end;
end;

//------------------------------------------------------------------------------

function HasExtensionChanged(OldFilename, NewFilename : WideString) : Boolean;
var OldExt, NewExt : WideString;
    OldWithDummyExt, NewWithDummyExt : WideString;
begin
  Result := False;
  OldExt := WideLowerCase(WideExtractFileExt(OldFilename));
  NewExt := WideLowerCase(WideExtractFileExt(NewFilename));
  if (OldExt = NewExt) then
    Exit;

  OldWithDummyExt := WideChangeFileExt(OldFilename, '.dummy');
  NewWithDummyExt := WideChangeFileExt(NewFilename, '.dummy');
  Result := (OldWithDummyExt = NewWithDummyExt);
end;

procedure TMainForm.ActionProjectPropertiesExecute(Sender: TObject);
var ProjectHasChanged, VideoHasChanged, SubtitleFileHasChanged : Boolean;
    EncodingHasChanged : Boolean;
    PreviousSubtitlesFile : WideString;
    SceneChangeFileName : WideString;
    SCArray : TIntegerDynArray;
begin
  // TODO : test this more

  ProjectForm.ConfigureInModifyProjectMode(CurrentProject);
  if (ProjectForm.ShowModal = mrOK) then
  begin
    g_WebRWSynchro.BeginWrite;

    try
      // Check the thing that have changed and update
      VideoHasChanged := False;
      ProjectHasChanged := False;
      SubtitleFileHasChanged := False;


      if (CurrentProject.SubtitlesFile <> ProjectForm.EditSubtitleFilename.Text) then
      begin
        CheckSubtitlesAreSaved;

        // Check if it's a file format change
        if HasExtensionChanged(CurrentProject.SubtitlesFile, ProjectForm.EditSubtitleFilename.Text) then
        begin
          PreviousSubtitlesFile := CurrentProject.SubtitlesFile;
          CurrentProject.SubtitlesFile := ProjectForm.EditSubtitleFilename.Text;

          if not WideFileExists(CurrentProject.SubtitlesFile) then
          begin
            if (not CurrentProject.IsUTF8) and DetectCharsetDataLoss then
            begin
              MessageBoxW(Handle, PWideChar(WideString(
                'Some characters in your subtitles (for example ' + #$266A + ') cannot be stored in ANSI. ' +
                'To keep them intact, the file will be saved as UTF-8 and will stay UTF-8 from now on.')),
                PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
              CurrentProject.IsUTF8 := True;
            end;
            SaveSubtitles(CurrentProject.SubtitlesFile, PreviousSubtitlesFile,
              CurrentProject.IsUTF8, False, nil, False);
          end;
        end;

        CurrentProject.SubtitlesFile := ProjectForm.EditSubtitleFilename.Text;
        ErrorReportForm.Clear;
        LoadSubtitles(CurrentProject.SubtitlesFile, CurrentProject.IsUTF8);
        LoadVOOverridesFile(CurrentProject.SubtitlesFile);

        ProjectHasChanged := True;
        SubtitleFileHasChanged := True;
      end;

      if (CurrentProject.SubtitlesVO <> ProjectForm.EditSubtitleVO.Text) then
      begin
        CurrentProject.SubtitlesVO := ProjectForm.EditSubtitleVO.Text;
        LoadVO(CurrentProject.SubtitlesVO);
        ProjectHasChanged := True;
      end;

      if (CurrentProject.VideoSource <> ProjectForm.EditVideoFilename.Text) then
      begin
        CurrentProject.VideoSource := ProjectForm.EditVideoFilename.Text;
        LoadVideoInfo(CurrentProject.VideoSource);
        ProjectHasChanged := True;
        VideoHasChanged := True;
        if VideoRenderer.Open(CurrentProject.VideoSource, False) then
        begin
          g_VideoGraphDebugInfo := VideoRenderer.GetFiltersAsString;
          CurrentProject.VideoPanelWidth := 0;
          CurrentProject.VideoPanelHeight := 0;
          UpdateVideoRendererWindow;
          LoadVideoSceneChange;
          g_VSSCoreWrapper.SetVideoWidth(VideoRenderer.VideoWidth);
          g_VSSCoreWrapper.SetVideoHeight(VideoRenderer.VideoHeight);
        end
        else
        begin
          VideoRenderer.Close;
          g_VideoGraphDebugInfo := '';
          ClearVideoSceneChange;
          g_VSSCoreWrapper.SetVideoWidth(0);
          g_VSSCoreWrapper.SetVideoHeight(0);
        end;
        if not ShowingSubs then
          ActionShowHideSubsExecute(nil);
      end;

      if (CurrentProject.WAVMode <> ProjectForm.GetWAVMode) then
      begin
        CurrentProject.WAVMode := ProjectForm.GetWAVMode;
        if (CurrentProject.WAVMode = pwmExternal) then
        begin
          CurrentProject.WAVFile := ProjectForm.GetWAVFilename;
          WAVDisplayer.LoadWAV(CurrentProject.WAVFile);
          AudioOnlyRenderer.Open(CurrentProject.WAVFile, True);
        end
        else if (CurrentProject.WAVMode = pwmPeakOnly) then
        begin
          CurrentProject.PeakFile := ProjectForm.GetPeakFilename;
          WAVDisplayer.LoadWAV(ChangeFileExt(CurrentProject.PeakFile, '.wav'));
          if AudioOnlyRenderer.Open(CurrentProject.VideoSource, True) then
            AudioOnlyRenderer.KillVideo;
        end
        else
        begin
          WAVDisplayer.ClearPeakData;
        end;
        if AudioOnlyRenderer.IsOpen then
          g_AudioGraphDebugInfo := AudioOnlyRenderer.GetFiltersAsString;
        ProjectHasChanged := True;
      end;

      if (CurrentProject.WAVFile <> ProjectForm.GetWAVFilename) then
      begin
        CurrentProject.WAVFile := ProjectForm.GetWAVFilename;
        WAVDisplayer.LoadWAV(CurrentProject.WAVFile);
        if not AudioOnlyRenderer.Open(CurrentProject.WAVFile, True) then
        begin
          // Failed to load audio try to use video
          if AudioOnlyRenderer.Open(CurrentProject.VideoSource, True) then
            AudioOnlyRenderer.KillVideo
          else
            AudioOnlyRenderer.Close;
        end;
        ProjectHasChanged := True;
      end;

      if (CurrentProject.PeakFile <> ProjectForm.GetPeakFilename) then
      begin
        CurrentProject.PeakFile := ProjectForm.GetPeakFilename;
        WAVDisplayer.LoadWAV(ChangeFileExt(CurrentProject.PeakFile, '.wav'));
        ProjectHasChanged := True;
      end;

      if (CurrentProject.Filename <> ProjectForm.EditProjectFilename.Text) then
      begin
        CurrentProject.Filename := ProjectForm.EditProjectFilename.Text;
        ProjectHasChanged := True;
      end;

      EncodingHasChanged := False;
      if (CurrentProject.IsUTF8 <> ProjectForm.chkSaveAsUTF8.Checked) then
      begin
        CurrentProject.IsUTF8 := ProjectForm.chkSaveAsUTF8.Checked;
        ProjectHasChanged := True;
        EncodingHasChanged := True;
      end;

      if (ProjectForm.cbbTargetLanguage.ItemIndex >= 0) and
         (ProjectForm.cbbTargetLanguage.ItemIndex < SUPPORTED_LANGUAGES_COUNT) and
         (CurrentProject.TargetLanguage <> SUPPORTED_LANGUAGES[ProjectForm.cbbTargetLanguage.ItemIndex].Code) then
      begin
        CurrentProject.TargetLanguage := SUPPORTED_LANGUAGES[ProjectForm.cbbTargetLanguage.ItemIndex].Code;
        SyncDictionaryLanguagesToTarget;
        // FIX: the spellcheck dictionary follows the new language at once
        // (before, it stayed in the old language until the project was
        // opened again).
        SyncSpellDictionaryToLanguage(False);
        UpdateFixTyposMenuState;
        ProjectHasChanged := True;
      end;

      // FIX: a changed "Save as UTF-8" choice is applied to the subtitle file
      // right away (same reasoning as in ActionNewProjectExecute): the
      // encoding isn't stored in the project file but comes from the
      // subtitle file itself on every open, so a change that waited for the
      // next save was lost when closing without saving. Like a normal Save,
      // this also writes any unsaved edits. Done after the target language
      // is updated, since an ANSI save uses its code page; characters that
      // don't fit in ANSI fall back to UTF-8 with a message (SaveSubtitles).
      if EncodingHasChanged and WideFileExists(CurrentProject.SubtitlesFile) and
         (WAVDisplayer.RangeList.Count > 0) then
      begin
        SaveSubtitles(CurrentProject.SubtitlesFile, '', CurrentProject.IsUTF8, False, nil, False);
        SaveVOOverridesFile(CurrentProject.SubtitlesFile);
        SubtitleFileHasChanged := True; // refresh the video preview below
      end;

      if (ProjectHasChanged) then
      begin
        if AudioOnlyRenderer.IsOpen then
          g_AudioGraphDebugInfo := AudioOnlyRenderer.GetFiltersAsString
        else
          g_AudioGraphDebugInfo := '';

        SaveProject(CurrentProject, False);
      end;

      if (VideoHasChanged or SubtitleFileHasChanged) and (VideoRenderer.IsOpen) then
      begin
        VideoRenderer.SetSubtitleFilename(CurrentProject.SubtitlesFile);
      end;

      // Hide the video
      if (not VideoRenderer.IsOpen) and ShowingVideo then
      begin
          ActionShowHideVideo.Execute;
      end;
      g_GlobalContext.WavAverageBytePerSecond := WAVDisplayer.GetWAVAverageBytePerSecond;
      //update schene-change
      SceneChangeFileName := WideChangeFileExt(CurrentProject.VideoSource, '.scenechange');
      LoadSceneChange(SceneChangeFileName, SCArray);
      WAVDisplayer.SetSceneChangeList(SCArray);
      g_SceneChangeWrapper.SetSceneChangeList(SCArray);
    finally
      g_WebRWSynchro.EndWrite;
    end;

    // Update controls
    EnableControl(True);

    WAVDisplayer.UpdateView([uvfPageSize]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ResetFind;
begin
  SearchNodeIndex := -1;
  SearchPos := 1;
  // FIX: SearchPosVo was never reset anywhere in the file (only SearchPos
  // was), so it stayed at its default value of 0 forever. WideStringFind
  // treats a start position of 0 as invalid, so the VO search inside
  // SearchSubtitles silently failed on every attempt, regardless of the
  // "Disable VO search" checkbox state.
  SearchPosVo := 1;
  SearchItemPos := -1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ShowMatchingSubOnly(DisplayAll : Boolean);
var Node : PVirtualNode;
    NodeData : PTreeData;
    Match : Boolean;
    FindText : WideString;
    RegExpr : TRegExpr;
    MatchingCount : Integer;
    VoText : WideString;
begin
  FindText := FindForm.GetFindText;
  MatchingCount := 0;

  RegExpr := TRegExpr.Create;
  // FIX: only compile a regex pattern from FindText when regex search is
  // actually enabled - this used to run unconditionally, so a *plain*
  // (non-regex) Find text that happened to contain regex metacharacters
  // (parentheses, brackets, etc. - easy to hit in ordinary subtitle
  // dialogue) raised an exception right here. That exception interrupted
  // ShowMatchingSubOnly, which FindForm.FormClose calls - leaving
  // FindForm's internal Showing state stuck, so every subsequent Ctrl+F
  // silently did nothing (ActionFindExecute only shows the form when
  // not FindForm.Showing).
  if FindForm.UseRegExp then
  begin
    try
      RegExpr.Expression := FindText;
    except
      // An invalid pattern is a normal, expected possibility while the
      // user is still typing it - swallow it here rather than letting it
      // propagate and corrupt FindForm's state again. RegExpr.Exec below
      // simply won't match anything until a valid pattern is set.
    end;
  end;
  RegExpr.ModifierI := not FindForm.MatchCase;

  Node := vtvSubsList.GetFirst;
  while (Node <> nil) do
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    Match := True;
    if (Length(FindText) > 0) and (not DisplayAll) then
    begin
      if FindForm.UseRegExp then
      begin
        Match := RegExpr.Exec(NodeData.Range.Text);
      end
      else
      begin
        Match := WideStringFind(1, NodeData.Range.Text, FindText,
          not FindForm.MatchCase, FindForm.WholeWord) > 0;
      end;

      // Mirrors the VO handling already used by SearchSubtitles: only
      // considered when a VO track is loaded and the "Disable VO search"
      // checkbox isn't checked. A sub is kept visible if it matches on
      // either the main text OR the VO text - previously this filter
      // ignored VO entirely, so subs that only matched in the VO box were
      // silently hidden from the filtered list.
      if (not Match) and (CurrentProject.SubtitlesVO<>'') and
        (not FindForm.chkDisableVOSearch.Checked) then
      begin
        VoText := GetVOText(NodeData, False);
        if FindForm.UseRegExp then
        begin
          Match := RegExpr.Exec(VoText);
        end
        else
        begin
          Match := WideStringFind(1, VoText, FindText,
            not FindForm.MatchCase, FindForm.WholeWord) > 0;
        end;
      end;
    end;
    vtvSubsList.IsVisible[Node] := Match;
    if Match then Inc(MatchingCount);
    Node := vtvSubsList.GetNext(Node);
  end;
  RegExpr.Free;
  vtvSubsList.Repaint;
  if (not DisplayAll) then
    ShowStatusBarMessage(IntToStr(MatchingCount) + ' subtitle(s) match.');
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionFindExecute(Sender: TObject);
begin
  if not FindForm.Showing then
  begin
    // Keep the Find window always above the main form (like a proper
    // "floating" tool window), so it can no longer get hidden behind the
    // main window if the user clicks back on it - it looked/felt exactly
    // like the app had frozen, until found via Alt+Tab.
    FindForm.PopupParent := Self;
    // Setup mode: subs/memo
    if MemoTextPipe.Focused then
      SearchItem := @MemoTextPipe
    else
      SearchItem := nil;
    ResetFind;
    // FIX: double-click word selection in a RichEdit includes the trailing
    // space by default, which then confused Find/Replace when that
    // selection was sent straight in. Trim() here matches the same
    // fix already applied elsewhere for SelText (e.g. MemoTextPipe,
    // MemoSubtitleVO usages).
    if MemoSubtitleText.Focused then FindForm.SetFindText(Trim(MemoSubtitleText.SelText));
    if MemoSubtitleVO.Focused then FindForm.SetFindText(Trim(MemoSubtitleVO.SelText));
    FindForm.Show;
    FindForm.SetMemoMode(SearchItem <> nil);
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.SearchMemo(FindText : WideString) : Boolean;
var RegExp : TRegExpr;
    MatchLen : Integer;
begin
  Result := False;

  RegExp := TRegExpr.Create;
  RegExp.ModifierI := not FindForm.MatchCase;

  if (SearchItemPos <= 0) and (not FindForm.FromCursor) then
    SearchItemPos := 1
  else
    // FIX: same RichEdit-vs-WideString CRLF counting mismatch fixed
    // elsewhere (italics, spell-check underline) - SelStart/SelLength are
    // in RichEdit's own indexing (a line break = 1 character), while
    // SearchItem.Text below uses \r\n (2 characters) like the rest of
    // Delphi's WideString handling. EM_LINEFROMCHAR directly returns how
    // many line breaks precede a given RichEdit position, which is
    // exactly the correction needed to convert into a WideString-text
    // position.
    SearchItemPos := SearchItem.SelStart + 1 + SearchItem.SelLength +
      SearchItem.Perform(EM_LINEFROMCHAR, SearchItem.SelStart + SearchItem.SelLength, 0);

  if FindForm.UseRegExp then
  begin
    // FIX: only compile a regex pattern from FindText when regex search
    // is actually enabled - this used to run unconditionally at function
    // entry, so a *plain* (non-regex) Find text that happened to contain
    // regex metacharacters raised an exception before ever reaching this
    // check. See the matching fix/comment in ShowMatchingSubOnly for the
    // full explanation of the downstream FindForm state corruption this
    // caused.
    try
      RegExp.Expression := FindText;
    except
      // Invalid pattern while the user is still typing it - swallow it;
      // ExecPos below simply won't match anything.
    end;
    RegExp.InputString := SearchItem.Text;
    if RegExp.ExecPos(SearchItemPos) then
    begin
      SearchItemPos := RegExp.MatchPos[0];
      MatchLen := RegExp.MatchLen[0];
    end
    else
    begin
      SearchItemPos := -1;
      MatchLen := 0;
    end;
  end
  else
  begin
    SearchItemPos := WideStringFind(SearchItemPos, SearchItem.Text, FindText,
      not FindForm.MatchCase, FindForm.WholeWord);
    MatchLen := Length(FindText);
  end;

  if (SearchItemPos > 0) then
  begin
    // FIX: mirror of the correction above, opposite direction -
    // SearchItemPos here is a WideString-text position (CRLF = 2 chars);
    // SelStart/SelLength need RichEdit's own indexing (CRLF = 1 char).
    SearchItem.SelStart := SearchItemPos - 1 -
      WideStringCount(Copy(SearchItem.Text, 1, SearchItemPos - 1), CRLF);
    SearchItem.SelLength := MatchLen -
      WideStringCount(Copy(SearchItem.Text, SearchItemPos, MatchLen), CRLF);
    RegExp.Free;
    Result := True;
    Exit;
  end;

  RegExp.Free;
end;

//------------------------------------------------------------------------------

//------------------------------------------------------------------------------
// Clicking a row in the subtitle list while the Find window's "Show
// matching sub only" filter is active previously left Replace disabled -
// LastFindSucceded/bttReplace.Enabled only ever got set by an actual
// Find/Find Next, never by clicking a row directly, even though every row
// visible under that filter is, by definition, already a match. This
// finds and highlights the match within the given node's text (starting
// from the beginning of that node, not continuing from wherever the last
// Find/Next left off) and sets SearchNodeIndex so LastFindSucceded and
// Replace both work correctly afterwards.
//
// Deliberately a separate function rather than reusing SearchSubtitles'
// own per-node matching block: SearchSubtitles' SearchPos/SearchPosVo
// state is shared with sequential Find Next and the VO search, and this
// needed to search this one specific node from its own start regardless
// of that state, without disturbing it. VO search is intentionally not
// handled here - this only covers the main subtitle text.

function TMainForm.HighlightFindMatchOnNode(Node : PVirtualNode) : Boolean;
var NodeData : PTreeData;
    RegExp : TRegExpr;
    FindText : WideString;
    MatchPos, MatchLen : Integer;
begin
  Result := False;
  if (Node = nil) then Exit;

  FindText := FindForm.GetFindText;
  if Length(FindText) <= 0 then Exit;

  NodeData := vtvSubsList.GetNodeData(Node);
  MatchPos := 0;
  MatchLen := Length(FindText);

  if FindForm.UseRegExp then
  begin
    RegExp := TRegExpr.Create;
    try
      RegExp.ModifierI := not FindForm.MatchCase;
      RegExp.Expression := FindText;
      RegExp.InputString := NodeData.Range.Text;
      if RegExp.ExecPos(1) then
      begin
        MatchPos := RegExp.MatchPos[0];
        MatchLen := RegExp.MatchLen[0];
      end;
    finally
      RegExp.Free;
    end;
  end
  else
    MatchPos := WideStringFind(1, NodeData.Range.Text, FindText,
      not FindForm.MatchCase, FindForm.WholeWord);

  if (MatchPos <= 0) then Exit; // shouldn't happen under the matching-only filter, but stay safe

  // Same RichEdit-vs-WideString CRLF counting correction as SearchSubtitles.
  MemoSubtitleText.SelStart := MatchPos - 1 -
    WideStringCount(Copy(NodeData.Range.Text, 1, MatchPos - 1), CRLF);
  MemoSubtitleText.SelLength := MatchLen -
    WideStringCount(Copy(NodeData.Range.Text, MatchPos, MatchLen), CRLF);

  SearchNodeIndex := Node.Index;
  Result := True;
end;

//------------------------------------------------------------------------------

function TMainForm.SearchSubtitles(FindText : WideString) : Boolean;
var SearchNode : PVirtualNode;
    NodeData : PTreeData;
    RegExp : TRegExpr;
    MatchLen, MatchLenVo : Integer;
    VoText : String;
begin
  Result := False;

  RegExp := TRegExpr.Create;
  RegExp.ModifierI := not FindForm.MatchCase;
  // FIX: only compile a regex pattern from FindText when regex search is
  // actually enabled - see the matching fix/comment in ShowMatchingSubOnly
  // for the full explanation (this used to run unconditionally, so a
  // *plain* Find text containing regex metacharacters raised an exception
  // here on every "Find Next").
  if FindForm.UseRegExp then
  begin
    try
      RegExp.Expression := FindText;
    except
      // Invalid pattern while the user is still typing it - swallow it;
      // ExecPos below simply won't match anything.
    end;
  end;

  SearchNode := nil;
  if (SearchNodeIndex >= 0) and (SearchNodeIndex < WAVDisplayer.RangeList.Count) then
  begin
    SearchNode := TSubtitleRange(WAVDisplayer.RangeList[SearchNodeIndex]).Node;
  end;

  if FindForm.FromCursor then
  begin
    if SearchNode <> vtvSubsList.FocusedNode then
    begin
      SearchPos := 1;
      SearchPosVo := 1;
    end;
    SearchNode := vtvSubsList.FocusedNode;
  end;
  if (SearchNode = nil) then
  begin
    SearchNode := vtvSubsList.GetFirst;
  end;

  while (SearchNode <> nil) do
  begin
    SearchNodeIndex := SearchNode.Index;
    NodeData := vtvSubsList.GetNodeData(SearchNode);
    MatchLen := Length(FindText);
    MatchLenVo := Length(FindText);
    if FindForm.UseRegExp then
    begin
      RegExp.InputString := NodeData.Range.Text;
      if RegExp.ExecPos(SearchPos) then
      begin
        SearchPos := RegExp.MatchPos[0];
        MatchLen := RegExp.MatchLen[0];
      end else
        SearchPos := 0;
    end
    else
      SearchPos := WideStringFind(SearchPos, NodeData.Range.Text, FindText,
        not FindForm.MatchCase, FindForm.WholeWord);

    // FIX: VO search used to live only inside the plain-text branch above,
    // so turning on "Regular Expression" silently skipped VO search
    // entirely, regardless of the "Disable VO search" checkbox. Moved out
    // here so it runs the same way (regex or plain) as the main-text
    // search. Uses its own MatchLenVo rather than reusing MatchLen,
    // because a regex match can legitimately have a different length in
    // the VO text than in the main text - reusing MatchLen would
    // highlight the wrong number of characters in the VO box.
    if (CurrentProject.SubtitlesVO<>'') And Not FindForm.chkDisableVOSearch.Checked then
    begin
      VoText := GetVOText(NodeData,False);
      if FindForm.UseRegExp then
      begin
        RegExp.InputString := VoText;
        if RegExp.ExecPos(SearchPosVo) then
        begin
          SearchPosVo := RegExp.MatchPos[0];
          MatchLenVo := RegExp.MatchLen[0];
        end else
          SearchPosVo := 0;
      end
      else
        SearchPosVo := WideStringFind(SearchPosVo, VoText, FindText,
          not FindForm.MatchCase, FindForm.WholeWord);
    end
    else
    begin
      // FIX: SearchPos/SearchPosVo are form-level fields, not local to
      // this function, so they carry over between calls. Without this
      // explicit reset, a stale non-zero SearchPosVo left over from an
      // earlier search (VO enabled, or a previous loop iteration) made
      // the "SearchPos > 0 Or SearchPosVo > 0" check below think a VO
      // match existed even though VO search was skipped entirely -
      // triggering an incorrect, garbage selection in the VO box (seen
      // as a stray highlighted character) on every search while
      // "Disable VO search" was checked.
      SearchPosVo := 0;
    end;

    if (SearchPos > 0) Or (SearchPosVo > 0) then
    begin
      vtvSubsList.ScrollIntoView(SearchNode,True);
      vtvSubsList.FocusedNode := SearchNode;
      vtvSubsList.ClearSelection;
      vtvSubsList.Selected[SearchNode] := True;
      if SearchPos > 0 Then
       begin
        // FIX: same RichEdit-vs-WideString CRLF counting mismatch fixed in
        // SearchMemo/ReplaceAllTextMemo/TagHighlight - NodeData.Range.Text
        // counts a line break as 2 characters (\r\n), MemoSubtitleText's
        // own SelStart/SelLength count it as 1. Uncorrected, a match on
        // any line after the first gets highlighted 1 character too far
        // right per line break already passed.
        MemoSubtitleText.SelStart := SearchPos - 1 -
          WideStringCount(Copy(NodeData.Range.Text, 1, SearchPos - 1), CRLF);
        MemoSubtitleText.SelLength := MatchLen -
          WideStringCount(Copy(NodeData.Range.Text, SearchPos, MatchLen), CRLF);
       end;
      if SearchPosVo > 0 Then
       begin
        // FIX: this was searching from SearchPos, a position that only
        // makes sense within the main subtitle text (NodeData.Range.Text)
        // - an unrelated string. Re-locating the match within the live
        // MemoSubtitleVO.Text (which can differ slightly in formatting
        // from GetVOText's result) should start from that text's own
        // beginning instead.
        SearchPosVO := WideStringFind(1, MemoSubtitleVO.Text, FindText,
          not FindForm.MatchCase, FindForm.WholeWord);
        // Same fix as MemoSubtitleText above, for the VO/original text box.
        MemoSubtitleVO.SelStart := SearchPosVo - 1 -
          WideStringCount(Copy(MemoSubtitleVO.Text, 1, SearchPosVo - 1), CRLF);
        MemoSubtitleVO.SelLength := MatchLenVo -
          WideStringCount(Copy(MemoSubtitleVO.Text, SearchPosVo, MatchLenVo), CRLF);
       end;
      if SearchPos > 0 Then
        Inc(SearchPos, MatchLen);
      if SearchPosVo > 0 Then
        Inc(SearchPosVo, MatchLenVo);
      RegExp.Free;
      Result := True;
      Exit;
    end;
    SearchNode := vtvSubsList.GetNext(SearchNode);
    SearchPos := 1;
    SearchPosVo := 1;
  end;
  RegExp.Free;
  SearchNodeIndex := -1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionFindNextExecute(Sender: TObject);
var FindText : WideString;
    IsFound : Boolean;
begin
  FindText := FindForm.GetFindText;
  if Length(FindText) <= 0 then
    Exit;

  if Assigned(SearchItem) then
  begin
    IsFound := SearchMemo(FindText);
  end
  else
  begin
    IsFound := SearchSubtitles(FindText);
  end;
  
  if (not IsFound) then
  begin
    ShowStatusBarMessage('No more items.');
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.ReplaceAllTextMemo(FindText : WideString) : Integer;
var RegExpr : TRegExpr;
    ReplaceFlags : TReplaceFlags;
    TotalReplaceCount : Integer;
begin
  TotalReplaceCount := 0;

  RegExpr := TRegExpr.Create;
  RegExpr.ModifierI := (not FindForm.MatchCase);
  RegExpr.ModifierG := True;

  if (SearchItemPos <= 0) and (not FindForm.FromCursor) then
    SearchItemPos := 1
  else
    // FIX: same RichEdit-vs-WideString CRLF counting mismatch fixed in
    // SearchMemo - see the comment there for the full explanation.
    SearchItemPos := SearchItem.SelStart + 1 + SearchItem.SelLength +
      SearchItem.Perform(EM_LINEFROMCHAR, SearchItem.SelStart + SearchItem.SelLength, 0);

  g_WebRWSynchro.BeginWrite;
  try
    if FindForm.UseRegExp then
    begin
      // FIX: only compile a regex pattern from FindText when regex search
      // is actually enabled - see the matching fix/comment in
      // ShowMatchingSubOnly for the full explanation (this used to run
      // unconditionally at function entry, so a *plain* Find text
      // containing regex metacharacters raised an exception before ever
      // reaching this check).
      try
        RegExpr.Expression := FindText;
      except
        // Invalid pattern while the user is still typing it - swallow it;
        // Replace below simply won't match/replace anything.
      end;
      SearchItem.Text :=
        Copy(SearchItem.Text, 1, SearchItemPos - 1)
        + RegExpr.Replace(
          Copy(SearchItem.Text,
            SearchItemPos,
            Length(SearchItem.Text) - SearchItemPos + 1),
          FindForm.GetReplaceText,
          True);
      TotalReplaceCount := TotalReplaceCount + RegExpr.ReplaceCount;
    end
    else
    begin
      ReplaceFlags := [rfReplaceAll];
      if (not FindForm.MatchCase) then
        Include(ReplaceFlags, rfIgnoreCase);
      TotalReplaceCount := TotalReplaceCount + WideStringCount(
        Copy(SearchItem.Text,
          SearchItemPos,
          Length(SearchItem.Text) - SearchItemPos + 1),
        FindForm.GetFindText,
        not FindForm.MatchCase,
        FindForm.WholeWord);
      SearchItem.Text :=
        Copy(SearchItem.Text, 1, SearchItemPos - 1)
        + StringReplaceWholeWord(
          Copy(SearchItem.Text,
            SearchItemPos,
            Length(SearchItem.Text) - SearchItemPos + 1),
          FindForm.GetFindText,
          FindForm.GetReplaceText,
          ReplaceFlags,
          FindForm.WholeWord);
    end;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  RegExpr.Free;

  if (TotalReplaceCount > 0) then
    CurrentProject.IsDirty := True;

  Result := TotalReplaceCount;
end;

//------------------------------------------------------------------------------

function TMainForm.ReplaceAllTextSubs(FindText : WideString) : Integer;
var Node : PVirtualNode;
    NodeData : PTreeData;
    RegExpr : TRegExpr;
    ReplaceFlags : TReplaceFlags;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
    NewText : WideString;
    SubRange : TSubtitleRange;
    TotalReplaceCount : Integer;
begin
  TotalReplaceCount := 0;

  RegExpr := TRegExpr.Create;
  RegExpr.ModifierI := (not FindForm.MatchCase);
  RegExpr.ModifierG := True;
  // FIX: only compile a regex pattern from FindText when regex search is
  // actually enabled - see the matching fix/comment in ShowMatchingSubOnly
  // for the full explanation (this used to run unconditionally, so a
  // *plain* Find text containing regex metacharacters raised an exception
  // before "Replace All" ever got to process a single subtitle).
  if FindForm.UseRegExp then
  begin
    try
      RegExpr.Expression := FindText;
    except
      // Invalid pattern while the user is still typing it - swallow it;
      // Replace below simply won't match/replace anything.
    end;
  end;

  if FindForm.FromCursor then
    Node := vtvSubsList.FocusedNode
  else
    Node := vtvSubsList.GetFirst;

  MultiChangeTask := TUndoableMultiChangeTask.Create;

  g_WebRWSynchro.BeginWrite;
  try
    while (Node <> nil) do
    begin
      NodeData := vtvSubsList.GetNodeData(Node);
      SubRange := NodeData.Range;
      if FindForm.UseRegExp then
      begin
        NewText := RegExpr.Replace(NodeData.Range.Text, FindForm.GetReplaceText, True);
        TotalReplaceCount := TotalReplaceCount + RegExpr.ReplaceCount;
      end
      else
      begin
        ReplaceFlags := [rfReplaceAll];
        if (not FindForm.MatchCase) then
          Include(ReplaceFlags, rfIgnoreCase);
        TotalReplaceCount := TotalReplaceCount + WideStringCount(
          NodeData.Range.Text, FindForm.GetFindText, not FindForm.MatchCase,
          FindForm.WholeWord);
        NewText := StringReplaceWholeWord(NodeData.Range.Text, FindForm.GetFindText,
          FindForm.GetReplaceText, ReplaceFlags, FindForm.WholeWord);
      end;
      ChangeSubData := TChangeSubData.Create(Node.Index);
      ChangeSubData.OldText := SubRange.Text;
      ChangeSubData.NewText := NewText;
      MultiChangeTask.AddData(ChangeSubData);
      NodeData.Range.Text := NewText;
      Node := vtvSubsList.GetNext(Node);
    end;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  RegExpr.Free;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
  Result := TotalReplaceCount;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ReplaceAllText;
var TotalReplaceCount : Integer;
    FindText : WideString;
begin
  FindText := FindForm.GetFindText;
  if Length(FindText) <= 0 then
    Exit;

  if Assigned(SearchItem) then
  begin
    TotalReplaceCount := ReplaceAllTextMemo(FindText);
  end
  else
  begin
    TotalReplaceCount := ReplaceAllTextSubs(FindText);
  end;

  ShowStatusBarMessage(IntToStr(TotalReplaceCount) + ' item(s) replaced.');
end;

//------------------------------------------------------------------------------

procedure TMainForm.ReplaceTextMemo;
var SelStart : Integer;
    NewText : WideString;
    RegExp : TRegExpr;
begin
  // Save selection start position
  SelStart := SearchItem.SelStart;

  if FindForm.UseRegExp then
  begin
    RegExp := TRegExpr.Create;
    RegExp.ModifierI := (not FindForm.MatchCase);
    RegExp.Expression := FindForm.GetFindText;
    NewText := RegExp.Replace(SearchItem.SelText, FindForm.GetReplaceText, True);
    RegExp.Free;
  end
  else
  begin
    NewText := FindForm.GetReplaceText;
  end;

  SearchItem.SelText := NewText;

  // Restaure selection
  SearchItem.SelStart := SelStart;
  SearchItem.SelLength := Length(NewText);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ReplaceTextSubs;
var SelStart : Integer;
    NewText : WideString;
    RegExp : TRegExpr;
begin
  // Save selection start position
  SelStart := MemoSubtitleText.SelStart;

  TTntRichEditCustomUndo(MemoSubtitleText).SaveSelectionInfo;

  if FindForm.UseRegExp then
  begin
    RegExp := TRegExpr.Create;
    RegExp.ModifierI := (not FindForm.MatchCase);
    RegExp.Expression := FindForm.GetFindText;
    NewText := RegExp.Replace(MemoSubtitleText.SelText, FindForm.GetReplaceText, True);
    RegExp.Free;
  end
  else
  begin
    NewText := FindForm.GetReplaceText;
  end;

  MemoSubtitleText.SelText := NewText;
  
  // Restaure selection
  MemoSubtitleText.SelStart := SelStart;
  MemoSubtitleText.SelLength := Length(NewText);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ReplaceText;
begin
  if not LastFindSucceded then
    Exit;

  if Assigned(SearchItem) then
  begin
    ReplaceTextMemo;
  end
  else
  begin
    ReplaceTextSubs;
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.LastFindSucceded : Boolean;
begin
  if Assigned(SearchItem) then
    Result := (SearchItemPos > 0)
  else
  Result := (SearchNodeIndex <> -1);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowErrorReportExecute(Sender: TObject);
begin
  // Same fix as the Find window: keep it always above the main form so it
  // can't get hidden behind it and look like the app has frozen.
  ErrorReportForm.PopupParent := Self;
  ErrorReportForm.Visible := not ErrorReportForm.Visible;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionDelayExecute(Sender: TObject);
var DelayInMs : Integer;
    DelayShiftType : TDelayShiftType;
    Node : PVirtualNode; NodeData : PTreeData;
    UndoableDelayTask : TUndoableDelayTask;
begin
  DelayForm := TDelayForm.Create(nil);

  // Prefill the dialog
  // FEATURE: the window remembers the last range used ("All subtitles" or
  // "All subtitles from cursor to end", saved in the ini). "Selected
  // subtitles" is not remembered: it still follows the selection, as
  // before - preselected whenever several subtitles are selected. "From
  // cursor" starts at the focused subtitle in the list, shown as "(from
  // #N)"; with no focused subtitle it would move nothing, so it's disabled
  // and "All subtitles" is used instead. The shift type is remembered too;
  // Delay/Advance isn't, since the direction changes from one shift to
  // the next and a remembered one could easily go unnoticed.
  if Assigned(vtvSubsList.FocusedNode) then
    DelayForm.SetFromCursorStart(vtvSubsList.FocusedNode.Index + 1)
  else
    DelayForm.SetFromCursorStart(0);
  if (FDelayLastShiftType >= Ord(Low(TDelayShiftType))) and
     (FDelayLastShiftType <= Ord(High(TDelayShiftType))) then
    DelayForm.SetDelayShiftType(TDelayShiftType(FDelayLastShiftType));
  if (vtvSubsList.SelectedCount > 1) then
  begin
    DelayForm.SetDelayApplyToType(dattSelected);
  end
  else if (FDelayLastApplyTo = Ord(dattFromCursor)) and Assigned(vtvSubsList.FocusedNode) then
  begin
    DelayForm.SetDelayApplyToType(dattFromCursor);
  end
  else if (FDelayLastApplyTo = Ord(dattAll)) or
          (FDelayLastApplyTo = Ord(dattFromCursor)) then
  begin
    DelayForm.SetDelayApplyToType(dattAll);
  end;
  if not WAVDisplayer.SelectionIsEmpty then
  begin
    DelayForm.SetDelayInMS(WAVDisplayer.Selection.StopTime -
      WAVDisplayer.Selection.StartTime);
  end;

  if DelayForm.ShowModal = mrOk then
  begin
    DelayInMs := DelayForm.GetDelayInMs;

    // FEATURE: remember the choices for next time (see "Prefill" above).
    if DelayForm.GetDelayApplyToType in [dattAll, dattFromCursor] then
      FDelayLastApplyTo := Ord(DelayForm.GetDelayApplyToType);
    FDelayLastShiftType := Ord(DelayForm.GetDelayShiftType);

    Node := vtvSubsList.FocusedNode;
    NodeData := vtvSubsList.GetNodeData(Node);

    DelayShiftType := DelayForm.GetDelayShiftType;

    UndoableDelayTask := TUndoableDelayTask.Create;
    UndoableDelayTask.SetDelayInMs(DelayInMs);
    UndoableDelayTask.SetDelayShiftType(DelayShiftType);

    case DelayForm.GetDelayApplyToType of
      dattAll: // All subtitles
        begin
          UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
          Node := vtvSubsList.GetFirst;
          while Assigned(Node) do
          begin
            UndoableDelayTask.AddSubtitleIndex(Node.Index);
            Node := vtvSubsList.GetNext(Node);
          end;
        end;
      dattSelected: // Selected subs
        begin
          UndoableDelayTask.SetCapacity(vtvSubsList.SelectedCount);
          Node := vtvSubsList.GetFirstSelected;
          while Assigned(Node) do
          begin
            UndoableDelayTask.AddSubtitleIndex(Node.Index);
            Node := vtvSubsList.GetNextSelected(Node);
          end;
        end;
      dattFromCursor: // From focused subs to end
        begin
          Node := vtvSubsList.FocusedNode;
          if Assigned(Node) then
          begin
            UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount - Node.Index);
          end;
          while Assigned(Node) do
          begin
            UndoableDelayTask.AddSubtitleIndex(Node.Index);
            Node := vtvSubsList.GetNext(Node);
          end;
        end;
    end;

    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);

    Node := vtvSubsList.GetFirst;
    if Assigned(Node) then
     begin
       NodeData := vtvSubsList.GetNodeData(Node);
       if NodeData.Range.StartTime < 0 then
        begin
         ActionUndoExecute(self);
         MessageDlg('Subtitle with negative start time are not allowed (An undo Ctrl+Z has been applied)', mtWarning, [MbOk], 0);
         Exit;
        end;
     end;

  end;
  DelayForm.Free;
  DelayForm := nil;
end;

//------------------------------------------------------------------------------

procedure TMainForm.pmiSubListDeleteClick(Sender: TObject);
var Node : PVirtualNode;
    UndoableDeleteTask : TUndoableDeleteTask;
begin
  UndoableDeleteTask := TUndoableDeleteTask.Create;
  UndoableDeleteTask.SetCapacity(vtvSubsList.SelectedCount);
  Node := vtvSubsList.GetFirstSelected;
  while Assigned(Node) do
  begin
    UndoableDeleteTask.AddSubtitleIndex(Node.Index);
    Node := vtvSubsList.GetNextSelected(Node);
  end;
  UndoableDeleteTask.DoTask;
  PushUndoableTask(UndoableDeleteTask);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionMergeExecute(Sender: TObject);
begin
  Merge(mtNormal, mrSelected);
end;

//------------------------------------------------------------------------------

procedure TMainForm.Merge(MergeType : TMergeType; MergeRange : TMergeRange);
var UndoableMergeTask : TUndoableMergeTask;
    Node, NodePrevious, NodeNext : PVirtualNode;
    SubRange : TSubtitleRange;
begin
  UndoableMergeTask := TUndoableMergeTask.Create;
  UndoableMergeTask.SetData(-1, MergeType);

  if (MergeRange = mrSelected) then
  begin
    UndoableMergeTask.SetCapacity(vtvSubsList.SelectedCount);
    Node := vtvSubsList.GetFirstSelected;
    while Assigned(Node) do
    begin
      UndoableMergeTask.AddSubtitleIndex(Node.Index);
      Node := vtvSubsList.GetNextSelected(Node);
    end;
  end
  else if (MergeRange = mrWithPrevious) then
  begin
    Node := vtvSubsList.GetFirstSelected;
    NodePrevious := vtvSubsList.GetPrevious(Node);
    UndoableMergeTask.SetCapacity(2);
    UndoableMergeTask.AddSubtitleIndex(NodePrevious.Index);
    UndoableMergeTask.AddSubtitleIndex(Node.Index);
  end
  else if (MergeRange = mrWithNext) then
  begin
    Node := vtvSubsList.GetFirstSelected;
    NodeNext := vtvSubsList.GetNext(Node);
    UndoableMergeTask.SetCapacity(2);
    UndoableMergeTask.AddSubtitleIndex(Node.Index);
    UndoableMergeTask.AddSubtitleIndex(NodeNext.Index);
  end;

  if Assigned(WAVDisplayer.SelectedRange) then
  begin
    SubRange := TSubtitleRange(WAVDisplayer.SelectedRange);
    if vtvSubsList.Selected[SubRange.Node] then
    begin
      UndoableMergeTask.SetData(SubRange.Node.Index, MergeType);
    end;
  end;

  UndoableMergeTask.DoTask;
  PushUndoableTask(UndoableMergeTask);

  WAVDisplayer.UpdateView([uvfRange,uvfSelection]);
  vtvSubsList.Repaint;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ClearWAVSelection;
begin
  if Assigned(WAVDisplayer.SelectedRange) then
    WAVDisplayer.SelectedRange := nil;
  WAVDisplayer.ClearSelection;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SubListPopupMenuPopup(Sender: TObject);
var JSPEnum : TJavaScriptPluginEnumerator;
    JPlugin : TJavaScriptPlugin;
    JSPluginInfo : TJSPluginInfo;
    pmiFixErrorEnabled : Boolean;
    NoVONode : PVirtualNode;
    NoVONodeData : PTreeData;
    AllNoVO : Boolean;
begin
  // FEATURE: "No VO" - checked only when every selected subtitle is
  // already marked "No VO" (clicking it then clears them all).
  if Assigned(pmiSubListNoVO) then
  begin
    AllNoVO := (vtvSubsList.SelectedCount > 0);
    NoVONode := vtvSubsList.GetFirstSelected;
    while AllNoVO and Assigned(NoVONode) do
    begin
      NoVONodeData := vtvSubsList.GetNodeData(NoVONode);
      if not IsNoVOOverride(NoVONodeData.Range.VOTextOverride) then
        AllNoVO := False;
      NoVONode := vtvSubsList.GetNextSelected(NoVONode);
    end;
    pmiSubListNoVO.Enabled := (vtvSubsList.SelectedCount > 0);
    pmiSubListNoVO.Checked := AllNoVO;
  end;

  pmiSubListDelete.Enabled := (vtvSubsList.SelectedCount > 0);
  pmiSubListMerge.Enabled := (vtvSubsList.SelectedCount > 1);
  pmiSaveSelectedAs.Enabled := (vtvSubsList.SelectedCount > 1);

  pmiFixErrorEnabled := False;
  if (vtvSubsList.SelectedCount > 0) then
  begin
    JSPEnum := TJavaScriptPluginEnumerator.Create(g_PluginPath);
    JSPEnum.OnJSPluginError := LogForm.LogMsg;
    JSPEnum.Reset;
    while (not pmiFixErrorEnabled) and JSPEnum.GetNext(JPlugin) do
    begin
      JSPluginInfo := ConfigObject.GetJSPluginInfoByName(JPlugin.Name);
      // FIX: Italian-only (ITASA) plugins do not count on non-Italian projects
      pmiFixErrorEnabled := pmiFixErrorEnabled or ((Assigned(JSPluginInfo) and
        (JSPluginInfo.Enabled = True)) and JPlugin.CanFixError and
        IsPluginAllowedForProject(JPlugin.Filename));
      FreeAndNil(JPlugin);
    end;
    JSPEnum.Free;
  end;
  pmiFixError.Enabled := pmiFixErrorEnabled;
end;

//------------------------------------------------------------------------------

function TMainForm.CheckSubtitlesAreSaved : Boolean;
var res : Integer;
begin
  Result := True;
  if CurrentProject.IsDirty then
  begin
    // Ask to save the subtitles
    res := MessageBoxW(Handle, PWideChar(WideFormat(
    'The subtitle file "%s" has changed, do you want to save it before closing ?',
      [CurrentProject.SubtitlesFile])),
      PWideChar(WideString('Warning')),
      MB_YESNOCANCEL or MB_ICONWARNING or MB_TOPMOST);
    if (res = IDYES) then
    begin
      SaveSubtitles(CurrentProject.SubtitlesFile, '', CurrentProject.IsUTF8, False, nil, False);
      SaveVOOverridesFile(CurrentProject.SubtitlesFile);
      SaveProject(CurrentProject, False);
      if CurrentProject.IsDirty then
        Result := False;
    end
    else if(res = IDCANCEL) then
      Result := False
  end;
end;

//------------------------------------------------------------------------------

// Toolbar shortcut for the same setting already available in Preferences.
// AllowAllUp+GroupIndex make this speed button behave as an independent
// on/off toggle rather than a momentary click; Down reflects the current
// state at a glance without needing a tooltip. Single source of truth:
// this just flips ConfigObject.VideoAlwaysOnTop and calls the same
// UpdateDetachedVideoTopMost that Preferences already uses, so the two
// controls can never disagree with each other.
//------------------------------------------------------------------------------

procedure TMainForm.bttVideoAlwaysOnTopClick(Sender: TObject);
begin
  ConfigObject.VideoAlwaysOnTop := bttVideoAlwaysOnTop.Down;
  UpdateDetachedVideoTopMost;
  UpdateVideoAlwaysOnTopIcon;
end;

//------------------------------------------------------------------------------

// Keeps the toolbar button's icon (green = always on top / red = not) in
// sync with ConfigObject.VideoAlwaysOnTop. VirtualImageList doesn't offer
// an automatic two-state Glyph like the old system, so this has to be
// called explicitly everywhere bttVideoAlwaysOnTop.Down can change.
procedure TMainForm.UpdateVideoAlwaysOnTopIcon;
begin
  if bttVideoAlwaysOnTop.Down then
  begin
    bttVideoAlwaysOnTop.ImageName := 'always on top';
    bttVideoAlwaysOnTop.ImageIndex := 12;
  end
  else
  begin
    bttVideoAlwaysOnTop.ImageName := 'not always on top';
    bttVideoAlwaysOnTop.ImageIndex := 13;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateDetachedVideoTopMost;
var
  OnOneOfTheFourTabs, WantTopMost : Boolean;
begin
  // Only relevant when the video is in detached (not embedded) mode.
  // Safe to call even if DetachedVideoForm is currently hidden.
  if not MenuItemDetachVideoWindow.Checked then
    Exit;

  OnOneOfTheFourTabs :=
    (PageControlMain.ActivePage = TabSheetWordReference) or
    (PageControlMain.ActivePage = TabSheetGlosbe) or
    (Assigned(TabSheetMerriamWebster) and (PageControlMain.ActivePage = TabSheetMerriamWebster)) or
    (PageControlMain.ActivePage = TabSheetChatAPI) or
    (PageControlMain.ActivePage = TabSheetChatAI);

  // On the subtitles tab (or any other tab besides the 4 below), the video
  // always stays visible/on top, regardless of the checkbox - that's the
  // main tab for actually watching the video while working. The checkbox
  // only matters on the 4 tabs, where it competes for screen space with
  // the browser: checked = video wins, unchecked = browser wins.
  WantTopMost := (not OnOneOfTheFourTabs) or ConfigObject.VideoAlwaysOnTop;

  // We deliberately never touch DetachedVideoForm.FormStyle here. Changing
  // FormStyle forces Windows to destroy and recreate the window handle
  // (RecreateWnd), which can drop the video window anywhere in the
  // system-wide z-order. SetWindowPos never touches the handle, so the
  // window always stays put, just moved up or down the z-order.
  if DetachedVideoForm.HandleAllocated then
  begin
    if WantTopMost then
      SetWindowPos(DetachedVideoForm.Handle, HWND_TOPMOST, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE)
    else
      // Explicitly place the video directly behind the main VSS window
      // (the one hosting PageControlMain / the 4 tabs) - hidden only where
      // it visually overlaps VSS itself.
      SetWindowPos(DetachedVideoForm.Handle, Self.Handle, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
  end;
end;

//------------------------------------------------------------------------------

// Keeps the browser panel width identical across all 4 tabs (WordReference /
// Glosbe / Chat API / Chat AI), whichever one the user resizes.
procedure TMainForm.SyncBrowserPanelWidth(NewWidth : Integer);
begin
  PanelWordReferenceHalf.Width := NewWidth;
  PanelGlosbeHalf.Width := NewWidth;
  PanelChatAPIHalf.Width := NewWidth;
  PanelChatAIHalf.Width := NewWidth;
  if Assigned(PanelMerriamWebsterHalf) then
    PanelMerriamWebsterHalf.Width := NewWidth;
end;

procedure TMainForm.SplitterWordReferenceHalfMoved(Sender: TObject);
begin
  SyncBrowserPanelWidth(PanelWordReferenceHalf.Width);
end;

procedure TMainForm.SplitterGlosbeHalfMoved(Sender: TObject);
begin
  SyncBrowserPanelWidth(PanelGlosbeHalf.Width);
end;

procedure TMainForm.SplitterChatAPIHalfMoved(Sender: TObject);
begin
  SyncBrowserPanelWidth(PanelChatAPIHalf.Width);
end;

procedure TMainForm.SplitterChatAIHalfMoved(Sender: TObject);
begin
  SyncBrowserPanelWidth(PanelChatAIHalf.Width);
end;

//------------------------------------------------------------------------------

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := CheckSubtitlesAreSaved;
  if CanClose then
  begin
    SaveProjectStateSilently;
    SaveSettings;
  end;
end;

//------------------------------------------------------------------------------

// FIX: the .vssprj (focused subtitle, waveform position, panel/window
// layout) used to be written only by Save, or when closing with unsaved
// changes and answering Yes - so after just browsing the list, reopening
// the project went back to wherever it was at the last save. Called when
// the project is closed (CloseProject - also covers opening another
// project, New project and Reload) and when VSS exits. SaveProject only
// writes the project file (and the .vssscript); the subtitle file itself
// is never touched here, so answering No to "save changes" still leaves
// it as it was. Silent: a read-only project file is simply skipped.
// CloseProject clears CurrentProject.Filename, so with no project open
// (or a second close in a row) nothing is written.
procedure TMainForm.SaveProjectStateSilently;
begin
  if (CurrentProject.Filename <> '') and WideFileExists(CurrentProject.Filename) then
  begin
    try
      SaveProject(CurrentProject, True);
    except
      // Never block closing because of this.
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayPopupMenuPopup(Sender: TObject);
begin
  pmiWAVDispAddSubtitle.Enabled := not WAVDisplayer.SelectionIsEmpty;
  pmiWAVDispSetSubtitleTime.Enabled := (not WAVDisplayer.SelectionIsEmpty) and
    Assigned(vtvSubsList.FocusedNode);

  pmiWAVDispDeleteRange.Enabled := WAVDisplayer.RangeList.GetRangeIdxAt(
    WAVDisplayer.GetCursorPos) <> -1;
  pmiWAVDispSplitAtCursor.Enabled := pmiWAVDispDeleteRange.Enabled;
  pmiInsertKaraokeMarker.Enabled := pmiWAVDispDeleteRange.Enabled;
  pmiDeleteSC.Enabled := (not WAVDisplayer.SelectionIsEmpty);
  // FIX: was "WAVDisplayer.SelectionIsEmpty", so "Insert scene change" was
  // greyed out whenever anything was selected - which is almost always,
  // since clicking a subtitle selects its range. The insert itself
  // (ActionInsertSceneChangeExecute) only uses the cursor position and
  // already ignores a duplicate, and its keyboard shortcut always worked
  // with a selection too, so the menu item is now always available.
  pmiInsertSC.Enabled := True;
  if Assigned(pmiExtractPreciseSC) then
    pmiExtractPreciseSC.Enabled := CanExtractPreciseSceneChange(False);
  if Assigned(pmiFindSCInSelection) then
    pmiFindSCInSelection.Enabled := (not WAVDisplayer.SelectionIsEmpty) and
      (WAVDisplayer.Selection.StopTime - WAVDisplayer.Selection.StartTime <= FIND_SC_MAX_SELECTION_MS) and
      CanExtractPreciseSceneChange(False);
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemAboutClick(Sender: TObject);
var
  AboutForm: TAboutForm;
begin
  AboutForm := TAboutForm.Create(nil);
  AboutForm.ShowModal;
  AboutForm.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SelectNode(Node : PVirtualNode);
begin
  if Assigned(Node) then
  begin
    vtvSubsList.FocusedNode := Node;
    vtvSubsList.ClearSelection;
    vtvSubsList.Selected[Node] := True;
    vtvSubsList.ScrollIntoView(Node,True);
    vtvSubsListDblClick(nil);
    vtvSubsList.Repaint;

    // FIX: see TimerWavRedrawRetryTimer - a subtitle jump (unlike
    // continuous playback, which effectively gets many redraw attempts per
    // second for free from the play cursor timer, or mouse movement, which
    // gets one on every move) only naturally gets a single redraw here.
    // That one redraw is also heavier than most (ZoomRange changes both
    // position and page size, so much more of the waveform has to be
    // recomputed/repainted than a typical cursor-only update), making it
    // more likely to occasionally need a second try. A short burst of a
    // few quick follow-up redraws approximates the "many chances" quality
    // playback gets naturally, instead of a single one-shot retry.
    // Toggling Enabled restarts the burst cleanly even if a previous
    // SelectNode's burst hasn't finished yet (rapid repeated Next/Prev).
    TimerWavRedrawRetry.Enabled := False;
    TimerWavRedrawRetryCount := 3;
    TimerWavRedrawRetry.Enabled := True;
  end;
end;

//------------------------------------------------------------------------------

// One-shot safety net: re-triggers a full waveform redraw shortly after a
// subtitle jump (SelectNode), mimicking the "extra chance" that continuous
// playback or mouse movement already gets for free from whatever redraw
// happens next. Cheap and harmless if the first redraw was already fine.
// Short burst of follow-up waveform redraws after a subtitle jump
// (SelectNode) - see the FIX comment there for why one shot wasn't always
// enough. Cheap and harmless if the very first redraw was already fine;
// each firing is a full, ordinary redraw, nothing accumulates.
procedure TMainForm.TimerWavRedrawRetryTimer(Sender: TObject);
begin
  Dec(TimerWavRedrawRetryCount);
  if TimerWavRedrawRetryCount <= 0 then
    TimerWavRedrawRetry.Enabled := False;
  WAVDisplayer.UpdateView([uvfCursor, uvfSelection, uvfRange, uvfPosition,
    uvfPageSize, uvfPlayCursor]);
end;

//------------------------------------------------------------------------------

// Short burst of follow-up refocus attempts after a theme change or a
// subtitle list swap - both recreate vtvSubsList's window, which drops
// its focused node/selection. See ApplyTheme for why one attempt (even
// deferred via ForceQueue) wasn't always enough, specifically when
// switching to the unstyled default "Windows" look.
// FIX: this used to re-sort the list as well, to undo the reversal the
// tree's own re-sort caused. That root cause is now fixed in
// FullSortTreeAndSubList/vtvSubsListCompareNodes, so only the refocus
// is left. (Name kept to avoid touching more code than needed.)
procedure TMainForm.TimerThemeSortRetryTimer(Sender: TObject);
begin
  Dec(TimerThemeSortRetryCount);
  if TimerThemeSortRetryCount <= 0 then
    TimerThemeSortRetry.Enabled := False;
  if Assigned(FThemeSortPreservedRange) and Assigned(FThemeSortPreservedRange.Node) then
  begin
    vtvSubsList.FocusedNode := FThemeSortPreservedRange.Node;
    vtvSubsList.ClearSelection;
    vtvSubsList.Selected[FThemeSortPreservedRange.Node] := True;
    vtvSubsList.ScrollIntoView(FThemeSortPreservedRange.Node, True);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SelectNextSub;
var CurrentNode, NextNode : PVirtualNode;
begin
  if Assigned(WAVDisplayer.KaraokeSelectedRange) then
  begin
    WAVDisplayer.SelectNextKaraoke;
  end
  else
  begin
    if Assigned(vtvSubsList.FocusedNode) then
      CurrentNode := vtvSubsList.FocusedNode
    else
      CurrentNode := vtvSubsList.GetFirst;

    if Assigned(CurrentNode) then
    begin
      ActionStop.Execute;
      NextNode := vtvSubsList.GetNext(CurrentNode);
      if Assigned(NextNode) then
        SelectNode(NextNode)
      else
        SelectNode(CurrentNode);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionNextSubExecute(Sender: TObject);
begin
  SelectNextSub;
  if (vtvSubsList.RootNodeCount > 0) then
  begin
    ActionPlay.Execute;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SelectPreviousSub;
var CurrentNode, PreviousNode : PVirtualNode;
begin
  if Assigned(WAVDisplayer.KaraokeSelectedRange) then
  begin
    WAVDisplayer.SelectPreviousKaraoke;
  end
  else
  begin
    if Assigned(vtvSubsList.FocusedNode) then
      CurrentNode := vtvSubsList.FocusedNode
    else
      CurrentNode := vtvSubsList.GetFirst;

    if Assigned(CurrentNode) then
    begin
      ActionStop.Execute;
      PreviousNode := vtvSubsList.GetPrevious(CurrentNode);
      if Assigned(PreviousNode) then
        SelectNode(PreviousNode)
      else
        SelectNode(CurrentNode);
    end;
  end;
end;
//------------------------------------------------------------------------------

procedure TMainForm.ActionPreviousSubExecute(Sender: TObject);
begin
  SelectPreviousSub;
  if (vtvSubsList.RootNodeCount > 0) then
  begin
    ActionPlay.Execute;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.FullSortTreeAndSubList;
begin
  g_WebRWSynchro.BeginWrite;
  try
    WAVDisplayer.RangeList.FullSort;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  // FIX: sdAscending, together with the corrected sign in
  // vtvSubsListCompareNodes below. CompareRanges returns 1 when R1 starts
  // EARLIER (the convention the RangeList binary search relies on), so the
  // tree used to compare "backwards" and sort sdDescending to compensate.
  // That only worked when WE sorted: whenever VirtualStringTree re-sorted
  // on its own (RecreateWnd after a style change or a swap, EndUpdate after
  // many selection changes, ...) the list came out reversed, which needed
  // a separate workaround for every trigger. With a normal comparison and
  // an ascending sort, any re-sort by the tree gives the right order.
  vtvSubsList.Sort(nil, 0, sdAscending, False);
end;

//------------------------------------------------------------------------------

procedure TMainForm.vtvSubsListCompareNodes(Sender: TBaseVirtualTree;
  Node1, Node2: PVirtualNode; Column: TColumnIndex; var Result: Integer);
var Data1, Data2: PTreeData;
begin
  Data1 := Sender.GetNodeData(Node1);
  Data2 := Sender.GetNodeData(Node2);
  // FIX: negated - see FullSortTreeAndSubList. Same pattern as
  // CompareRangesFullsort in WAVDisplayerUnit.pas.
  Result := -CompareRangesTotal(Data1.Range,Data2.Range);
end;

//------------------------------------------------------------------------------

procedure TMainForm.chkAutoScrollSubClick(Sender: TObject);
begin
  TimerAutoScrollSub.Enabled := chkAutoScrollSub.Checked;
  OldAutoScrollIdx := -1;
  ConfigObject.AutoScrollSubtitles := chkAutoScrollSub.Checked;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TimerAutoScrollSubTimer(Sender: TObject);
var Idx : Integer;
    Node : PVirtualNode;
    SubRange : TSubtitleRange;
begin

  if WAVDisplayer.IsPlaying then
  begin
    Idx := WAVDisplayer.RangeList.GetRangeIdxAt(WAVDisplayer.GetPlayCursorPos);
    if (Idx <> OldAutoScrollIdx) then
    begin
      if (Idx <> -1) then
      begin
        if not ConfigObject.ShowSpecialTagSubs And
         (copy(TSubtitleRange(WAVDisplayer.RangeList[Idx]).Text,1,1) = '{') And
         (pos('}',TSubtitleRange(WAVDisplayer.RangeList[Idx]).Text) > -1) then
         begin
          OldAutoScrollIdx := Idx;
          Exit;
         end;
        SubRange := TSubtitleRange(WAVDisplayer.RangeList[Idx]);
        Node := SubRange.Node;
        vtvSubsList.ScrollIntoView(Node,True);
        // Needed if subtitle node is already the focused node
        if (MemoSubtitleText.Text = '') then
        begin
          vtvSubsList.FocusedNode := nil;
        end;
        vtvSubsList.FocusedNode := Node;
        vtvSubsList.ClearSelection;
        vtvSubsList.Selected[Node] := True;
      end
      else
      begin
        MemoSubtitleText.Tag := 0;
        TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := True;
        MemoSubtitleText.Text := '';
        TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := False;
        MemoSubtitleVO.Tag := 0;
        MemoSubtitleVO.Text := '';
        MemoSubtitleVO.Tag := 1;
        FVOMemoNodeData := nil;
      end;
      OldAutoScrollIdx := Idx;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionGotoExecute(Sender: TObject);
var Idx : integer;
    i : integer;
    GotoPositionMs : Integer;
    SubRange : TSubtitleRange;
begin
  GotoForm := TGotoForm.Create(nil);
  if GotoForm.ShowModal = mrOk then
  begin
    SubRange := nil;
    if GotoForm.rbGotoLine.Checked then
    begin
      Idx := StrToIntDef(GotoForm.EditLine.Text, 0) - 1;
      Constrain(Idx, 0, WAVDisplayer.RangeList.Count-1);
      SubRange := TSubtitleRange(WAVDisplayer.RangeList[Idx]);
    end
    else if GotoForm.rbGotoTime.Checked then
    begin
      GotoPositionMs := TimeStringToMs(GotoForm.MaskEditTime.EditText);
      if (WAVDisplayer.RangeList.Count > 0) then
      begin
        for i:=0 to WAVDisplayer.RangeList.Count-1 do
        begin
          if ( ((WAVDisplayer.RangeList[i].StartTime <= GotoPositionMs) and
            (WAVDisplayer.RangeList[i].StopTime >= GotoPositionMs)) or
            (WAVDisplayer.RangeList[i].StartTime >= GotoPositionMs)) then
          begin
            SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
            Break;
          end;
        end;
        if not Assigned(SubRange) then
        begin
          SubRange := TSubtitleRange(WAVDisplayer.RangeList[WAVDisplayer.RangeList.Count-1]);
        end;
      end
      else
      begin
        // Display 20s centered on cursor
        WAVDisplayer.ZoomCenteredOn(GotoPositionMs,20000);
      end;
      WAVDisplayer.SetCursorPos(GotoPositionMs);
    end;
    if Assigned(SubRange) then
    begin
      SelectNode(SubRange.Node);
    end;
  end;
  GotoForm.Free;
  GotoForm := nil;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SelectNodeFromTimestamps(Start, Stop : Integer);
var i : integer;
    SubRange : TSubtitleRange;
begin
  SubRange := nil;
  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    if (WAVDisplayer.RangeList[i].StartTime = Start) and
      (WAVDisplayer.RangeList[i].StopTime = Stop) then
    begin
      SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
      Break;
    end;
  end;
  if Assigned(SubRange) then
  begin
    SelectNode(SubRange.Node);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SelectNodeAtIndex(Index : Integer);
var SubRange : TSubtitleRange;
begin
  if (Index >= 0) and (Index < WAVDisplayer.RangeList.Count) then
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[Index]);
    SelectNode(SubRange.Node);
  end
end;

//------------------------------------------------------------------------------

procedure TMainForm.StartStopServer(Stop : Boolean);
begin
  if Stop then
  begin
    if Assigned(Server) then
    begin
      Server.Free;
      Server := nil;
    end;
    MenuItemStopWebServer.Checked := True;
  end
  else
  begin
    if not Assigned(Server) then
    begin
      Server := THTTPServer.Create(ServerRootDir,ConfigObject.ServerPort);
      Server.EnableCompression := ConfigObject.EnableCompression;
      Server.Start;
    end;
    MenuItemStartWebServer.Checked := True;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemStartWebServerClick(Sender: TObject);
begin
  StartStopServer;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemStopWebServerClick(Sender: TObject);
begin
  StartStopServer(True);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ShowPreferences(TabSheet : TTntTabSheet);
var OldSwapState : Boolean;
    IniFile : TIniFile;
    OldSubListFont, OldSubTextFont : string;
    PrefFormResult: Integer;
    PrefBefore : TMemIniFile;

begin
  OldSwapState := ConfigObject.SwapSubtitlesList;
  OldSubListFont := ConfigObject.SubListFont;
  OldSubTextFont := ConfigObject.SubTextFont;
  PreferencesFormInstance.LoadConfig(ConfigObject);
  if (TabSheet <> nil) then
    PreferencesFormInstance.PageControlPreferences.ActivePage := TabSheet;

  if (not PrefFormInitialized) then
  begin
    IniFile := TIniFile.Create(GetIniFilename);
    LoadFormPosition(IniFile, PreferencesFormInstance);
    IniFile.Free;
    PrefFormInitialized := True;
  end;

  PreferencesFormInstance.ChkUseInternalFilters.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.ChkEnableLavAudioMixing.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.ChkUseReclockAudioRenderer.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.LabelMessagePlaybackAvailable.Visible := ActionClose.Enabled;
  PreferencesFormInstance.EditSubVideoFont.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.TrackBarTransparencySubVideo.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.UpDownSubVideoOutline.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.EditOutlineSubVideoFont.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.ShapeSubVideoOutline.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.TrackBarTransparencyOutline.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.UpDownSubVideoShadow.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.EditShadowSubVideoFont.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.ShapeSubVideoShadow.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.TrackBarTransparencyShadow.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.ButtonDefaultSubtitlesVideo.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.bttSubVideoFont.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.ChkUseInternalFiltersClick(nil);
  PreferencesFormInstance.ChkDoNotUseInternalFiltersOnCreateProjectClick(nil);
  PreferencesFormInstance.ChkFlippedPicture.Enabled := not ActionClose.Enabled;
  PreferencesFormInstance.ChkFlippedSubtitles.Enabled := not ActionClose.Enabled;

  {$IFDEF enhanced}
  if IsUniversalAppEnviroment = True then
  begin
    PreferencesFormInstance.chkAssociateExtVSSPRJ.Enabled := False;
    PreferencesFormInstance.chkAssociateExtSRT.Enabled := False;
    PreferencesFormInstance.chkAssociateExtSSA.Enabled := False;
    PreferencesFormInstance.chkAssociateExtASS.Enabled := False;
    PreferencesFormInstance.chkVideoContextMenu.Enabled := False;
  end;
  {$ENDIF}

  PrefFormResult := PreferencesFormInstance.ShowModal;
  if PrefFormResult = mrOk then
  begin
    // Fork: what is changed here becomes the app's setting, also when the
    // active preset sets it.
    PrefBefore := ConfigObject.Snapshot;
    try
      PreferencesFormInstance.SaveConfig(ConfigObject);
      ConfigObject.KeepChangesAsAppSettings(PrefBefore);
      // The "Spirit / VSS 2 / Enhanced..." button, for settings the active
      // preset sets: the app's values, the preset's stay in use.
      ConfigObject.SetAppValues(PreferencesFormInstance.HabitAppValues);
    finally
      PrefBefore.Free;
    end;
    ApplyAIWebsiteTab;
    DiagSetEnabled(ConfigObject.DebugLog, g_UserDataPath,
      ApplicationName + ' ' + AppVersionText);
    SyncDictionaryLanguagesToTarget;
    // FIX: same when the program's language changed (it is the one in use
    // when neither the preset nor the project sets one).
    SyncSpellDictionaryToLanguage(False);
    UpdateFixTyposMenuState;
    UpdateDetachedVideoTopMost;
    // Keep the toolbar toggle in sync if the setting was just changed
    // from Preferences instead of the toolbar button itself.
    bttVideoAlwaysOnTop.Down := ConfigObject.VideoAlwaysOnTop;
    UpdateVideoAlwaysOnTopIcon;
    // force saving preference data
    IniFile := TIniFile.Create(GetIniFilename);
    ConfigObject.SaveAppSettings(IniFile); // Fork: not the active preset's
    IniFile.Free;
    // ****************************
    if Assigned(Server) then
      Server.EnableCompression := ConfigObject.EnableCompression;
    if(ConfigObject.SwapSubtitlesList <> OldSwapState) then
      Self.SwapSubList;
    MemoSubtitleText.Enabled := MemoLinesCounter.Enabled and
      ((not ConfigObject.DisableSubtitleEdition) or IsNormalMode);
    MemoSubtitleVO.Enabled := MemoLinesCounter.Enabled and
      ((not ConfigObject.DisableSubtitleEdition) or IsNormalMode);
    SetShortcut(IsTimingMode);
    ApplyMouseSettings;
    ApplyAutoBackupSettings;
    if (ConfigObject.SubListFont <> OldSubListFont) or (ConfigObject.SubTextFont <> OldSubTextFont) then
    begin
      ApplyFontSettings;
    end;
    ApplyMiscSettings;
  end
  else if PrefFormResult = mrCancel then
  begin
    //restore old colors when 'Cancel' is pressed
    ConfigObject.WavColors := ConfigObject.WavColorsTemp;
    WAVDisplayer.UpdateColors;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.AutoFitSubsListColumns;
begin
  // Column widths are always exactly what the user set or what was loaded
  // from the .ini (see InitVTV) -- no dynamic auto-sizing is applied here
  // anymore. Kept as a named procedure since it's called from several
  // places after column visibility changes, to force a header redraw.
  vtvSubsList.Invalidate;
end;


//------------------------------------------------------------------------------

procedure TMainForm.ApplyFontSettings;
var DC : HDC;
    MLCanvas : TCanvas;
    TxtWidth : Integer;
    Node : PVirtualNode;
    TmpText : WideString;
    TmpSelStart, TmpSelLen, TmpTag : Integer;
    TmpTextVO : WideString;
begin
  // Update subtitle list font
  String2Font(ConfigObject.SubListFont, vtvSubsList.Font);
  AutoFitSubsListColumns;
  vtvSubsList.Canvas.Font.Assign(vtvSubsList.Font);
  // Update subtitle node height
  vtvSubsList.DefaultNodeHeight := Round(vtvSubsList.Canvas.TextHeight('Tj') * 1.1);
  vtvSubsList.BeginUpdate;
  Node := vtvSubsList.GetFirst;
  while Assigned(Node) do
  begin
    vtvSubsList.NodeHeight[Node] := vtvSubsList.DefaultNodeHeight;
    Node := vtvSubsList.GetNext(Node);
  end;
  vtvSubsList.EndUpdate;

  SuggestionForm.vtvSuggestionsLst.Font.Name := vtvSubsList.Font.Name;
  SuggestionForm.vtvSuggestionsLst.Canvas.Font.Name := vtvSubsList.Font.Name;
  SuggestionForm.MemoSuggPreview.Font.Name := vtvSubsList.Font.Name;
  SuggestionForm.UpdateFonts;


  // Workaround to apply font
  TmpTextVO := MemoSubtitleVO.Text;
  MemoSubtitleVO.Tag := 0;
  MemoSubtitleVO.Clear;
  TmpTag := MemoSubtitleText.Tag;
  MemoSubtitleText.Tag := 0;
  TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := True;
  TmpText := MemoSubtitleText.Text;
  TmpSelStart := MemoSubtitleText.SelStart;
  TmpSelLen := MemoSubtitleText.SelLength;
  MemoSubtitleText.Clear;

  String2Font(ConfigObject.SubTextFont, MemoSubtitleText.Font);
  // FIX: ConfigObject.SubTextFont defaults to '...,clWindowText' - that
  // semantic system color, once parsed into a literal Font.Color value,
  // gets painted by GDI/RichEdit using the raw (non-styled) system color,
  // which resolves to plain black regardless of the active VCL Style.
  // Newly typed/edited text used this Font.Color directly, which is why
  // it specifically showed up black against a dark theme even though text
  // already on screen (painted through a different, style-aware path)
  // looked fine. Resolving it through StyleServices first gives the
  // theme's actual equivalent instead. Only touches the semantic default -
  // a genuinely custom color the user picked via the Font dialog is left
  // alone.
  if MemoSubtitleText.Font.Color = clWindowText then
    MemoSubtitleText.Font.Color := StyleServices.GetSystemColor(clWindowText);
  MemoLinesCounter.Font.Assign(MemoSubtitleText.Font);
  MemoSubtitleVO.Font.Assign(MemoSubtitleText.Font);

  MemoSubtitleText.Text := TmpText;
  MemoSubtitleText.SelStart := TmpSelStart;
  MemoSubtitleText.SelLength := TmpSelLen;
  TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := False;
  MemoSubtitleText.Tag := TmpTag;
  MemoSubtitleVO.Text := TmpTextVO;
  MemoSubtitleVO.Tag := 1;

  
  // Update line counter size so we have at least 3 digit
  DC := GetDC(MemoLinesCounter.Handle);
  if(DC <> 0) then
  begin
    MLCanvas := TCanvas.Create;
    MLCanvas.Font.Assign(MemoLinesCounter.Font);
    MLCanvas.Handle := DC;
    TxtWidth := MLCanvas.TextWidth('000');
    MLCanvas.Free;
    ReleaseDC(0,DC);
    MemoLinesCounter.Width := TxtWidth + 2*4;
  end;

  // TODO ? : status bar
  // Adjust status bar panel size for people using bigger fonts
  //StatusBarPanel1.Assign(TntStatusBar1.Font);
  //StatusBarPanel1.Width :=  TntStatusBar1.Canvas.TextWidth(
  //  'Line: 99, Column: 999 | Total: 999, Char/s: 99');
end;

//------------------------------------------------------------------------------

procedure TMainForm.ApplyAutoBackupSettings;
begin
  TimerAutoBackup.Enabled := False;
  TimerAutoBackup.Interval := ConfigObject.AutoBackupEvery * 60 * 1000;
  TimerAutoBackup.Enabled := (ConfigObject.AutoBackupEvery > 0);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPreferencesExecute(Sender: TObject);
begin
  ShowPreferences(nil);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionErrorPreferencesExecute(Sender: TObject);
begin
  ShowPreferences(PreferencesFormInstance.tsErrorChecking);
end;

//------------------------------------------------------------------------------

procedure TMainForm.CloseProject;
var EmptyArray : TIntegerDynArray;
begin
  DiagLog('CloseProject');
  TimerAutoScrollSub.Enabled := False;
  // FIX: remember the focused subtitle / waveform position before the
  // list is cleared - see SaveProjectStateSilently.
  SaveProjectStateSilently;
  SetLength(EmptyArray, 0);

  g_WebRWSynchro.BeginWrite;
  try
    SuggestionForm.Clear;
    ErrorReportForm.Clear;
    vtvSubsList.Clear;

    WAVDisplayer.ClearRangeList;
    WAVDisplayer.ClearRangeListVO;
    WAVDisplayer.Enabled := False;
    WAVDisplayer.Close;
    WAVDisplayer.Invalidate;
    WAVDisplayer.VerticalScaling := 100;
    WAVDisplayer.SetSceneChangeList(EmptyArray);
    MenuItemSetVideoResolution.Enabled := False;

    CurrentProject.Filename := '';
    CurrentProject.VideoSource := '';
    CurrentProject.WAVFile := '';
    CurrentProject.PeakFile := '';
    CurrentProject.SubtitlesFile := '';
    CurrentProject.SubtitlesVO := '';
    // FIX: the closed project's preset stayed attached to the empty project.
    CurrentProject.Presets := '';
    // Fork: and its settings stayed in use: back to the app settings.
    if ConfigObject.PresetFile <> '' then
      ApplyAppSettingsNoPreset;
    CurrentProject.IsDirty := False;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  UpdateTMCompletionStatus; // no project: clears the TM status (14/11/2026)
    
  Self.Caption := ApplicationName + ' ' + AppVersionText;
  MemoLinesCounter.Text := '';
  StatusBarPanel1.Caption := '';
  TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := True;
  MemoSubtitleText.Text := '';
  TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := False;
  MemoSubtitleVO.Tag := 0;
  MemoSubtitleVO.Text := '';
  MemoSubtitleVO.Tag := 1;
  FVOMemoNodeData := nil;

  EnableControl(False);
  cbStyles.Clear;
  EnableStyleControls(False);
  TurnOffVO;

  AudioOnlyRenderer.Close;
  VideoRenderer.Close;
  g_VideoGraphDebugInfo := '';
  g_WavExtractorGraphDebugInfo := '';
  g_AudioGraphDebugInfo := '';

  g_VSSCoreWrapper.SetVideoWidth(0);
  g_VSSCoreWrapper.SetVideoHeight(0);

  if Assigned(SilentZoneForm) then
    SilentZoneForm.Clear;

  ClearStack(RedoStack);
  ClearStack(UndoStack);
  ActionUndo.Enabled := False;
  ActionRedo.Enabled := False;
  ResynchToolForm.Clear;
  ComboBoxSilentZone.Items.Clear;

end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionCloseExecute(Sender: TObject);
begin
  if CheckSubtitlesAreSaved then
  begin
    CloseProject;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowSuggestionsExecute(Sender: TObject);
begin
  SuggestionForm.PopupParent := Self;
  SuggestionForm.Visible := not SuggestionForm.Visible;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemHelpIndexClick(Sender: TObject);
var HelpFilename : WideString;
begin
  HelpFilename := WideExtractFilePath(TntApplication.ExeName);
  HelpFilename := WideIncludeTrailingBackslash(HelpFilename);
  HelpFilename := HelpFilename + 'help\index.html';
  ShellExecute(0, 'open', PWideChar(HelpFilename), nil, nil, SW_SHOWNORMAL);
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemHelpIndexWAVDisplayControlClick(
  Sender: TObject);
var HelpFilename : WideString;
begin
  HelpFilename := WideExtractFilePath(TntApplication.ExeName);
  HelpFilename := WideIncludeTrailingBackslash(HelpFilename);
  HelpFilename := HelpFilename + 'help\wavdisplaycontrol.html';
  ShellExecute(0, 'open', PWideChar(HelpFilename), nil, nil, SW_SHOWNORMAL);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionInsertTextFileExecute(Sender: TObject);
var
  Line, Ext: WideString;
  LastRange, NewRange : TRange;
  StartTime : Integer;
  Node: PVirtualNode;
  NodeData: PTreeData;
  HaveNewSub : Boolean;
  Source : TTntStringList;
  I, LineIndex, SubCountBefore, fidx : Integer;
  UndoableMultiAddTask : TUndoableMultiAddTask;
  SRTParser : TSRTParser;
  SubList : TList;
  SRTSub : TSRTSubtitle;
begin

  TntOpenDialog1.Filter := 'Text files|*.TXT' + '|' +
    'Subtitle files (*.srt)|*.SRT' + '|' +
    'All files (*.*)|*.*';
  TntOpenDialog1.FilterIndex := 2;
  TntOpenDialog1.Options := TntOpenDialog1.Options + [ofAllowMultiSelect];
  SetOpenDialogPath(TntOpenDialog1);
  if not TntOpenDialog1.Execute then
  begin
    TntOpenDialog1.Options := TntOpenDialog1.Options - [ofAllowMultiSelect];
    Exit;
  end;
  TntOpenDialog1.Options := TntOpenDialog1.Options - [ofAllowMultiSelect];

  Source := nil;

  g_WebRWSynchro.BeginWrite;
  try
    for fidx := 0 to TntOpenDialog1.Files.Count-1 do
    begin
      TntOpenDialog1.FileName := TntOpenDialog1.Files[fidx];

      // TODO : insert SSA/ASS file
      Ext := WideLowerCase(WideExtractFileExt(TntOpenDialog1.FileName));
      if (Ext = '.srt') then
      begin
        SubList := TList.Create;
        SRTParser := TSRTParser.Create;
        SRTParser.Load(TntOpenDialog1.FileName, GetEffectiveLanguageInfo.ANSICodepage);
        for i := 0 to SRTParser.GetCount-1 do
        begin
          SRTSub := SRTParser.GetAt(i);
          NewRange := SubRangeFactory.CreateRangeSS(SRTSub.Start, SRTSub.Stop);
          TSubtitleRange(NewRange).Text := SRTSub.Text;
          NewRange.UpdateSubTimeFromText(TSubtitleRange(NewRange).Text);
          SubList.Add(NewRange);
        end;
        SRTParser.Free;

        if (SubList.Count > 0) then
        begin
          UndoableMultiAddTask := TUndoableMultiAddTask.Create;
          UndoableMultiAddTask.SetData(SubList);
          UndoableMultiAddTask.DoTask;
          PushUndoableTask(UndoableMultiAddTask);
          CurrentProject.IsDirty := True;

          // If this piece (e.g. 2.MyVideo.srt, from a translator's own
          // project) has a matching 2.MyVideo.override sidecar file next
          // to it, pull its overrides onto the subtitles we just inserted.
          // Silently does nothing if no such file exists -- most pieces
          // won't have one.
          LoadVOOverridesFile(TntOpenDialog1.FileName);
        end;
        FreeAndNil(SubList);
      end
      else
      begin
        HaveNewSub := False;
        Source := MyTTntStringList.Create;
        Source.LoadFromFile(TntOpenDialog1.FileName);

        // Get start time for the first new subtitle
        if (WAVDisplayer.RangeList.Count > 0) then
        begin
          LastRange := WAVDisplayer.RangeList[WAVDisplayer.RangeList.Count-1];
          StartTime := LastRange.StopTime + 2000;
        end
        else
          StartTime := 99 * 60 * 60 * 1000;

        SubCountBefore := WAVDisplayer.RangeList.Count;
        for LineIndex := 0 to Source.Count-1 do
        begin
          Line := Source[LineIndex];

          NewRange := SubRangeFactory.CreateRangeSS(StartTime, StartTime+1000);
          TSubtitleRange(NewRange).Text := Line;
          WAVDisplayer.RangeList.AddAtEnd(NewRange);
          Node := vtvSubsList.AddChild(nil);
          NodeData := vtvSubsList.GetNodeData(Node);
          NodeData.Range := TSubtitleRange(NewRange);
          TSubtitleRange(NewRange).Node := Node;

          Inc(StartTime, 2000);
          HaveNewSub := True;
        end;

        if HaveNewSub then
        begin
          CurrentProject.IsDirty := True;
          UndoableMultiAddTask := TUndoableMultiAddTask.Create;
          UndoableMultiAddTask.SetCapacity(Source.Count);
          for I := SubCountBefore to (SubCountBefore + Source.Count - 1) do
          begin
            UndoableMultiAddTask.AddSubtitleIndex(I);
          end;
          // this is a lazy task so don't "do" the task now
          PushUndoableTask(UndoableMultiAddTask);
        end;
        FreeAndNil(Source);
      end;

    end;

  finally
    g_WebRWSynchro.EndWrite;
  end;
  
  UpdateDurationWithSubOnly;
  WAVDisplayer.UpdateView([uvfRange]);
  vtvSubsList.Repaint;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SwapSubList(SwapSizeAlso : Boolean);
var SavHeight, SavHeight2 : Integer;
    PreservedRange : TSubtitleRange;
    PreservedNodeData : PTreeData;
begin
  // FIX: reparenting vtvSubsList below (Parent := PanelMiddle/PanelBottom)
  // recreates the tree's window, the same way a style change does (see
  // ApplyTheme), which drops its focused node/selection. The existing
  // TimerThemeSortRetry burst restores focus/selection after the
  // reparenting settles. (The list order itself is no longer affected -
  // see FullSortTreeAndSubList.)
  PreservedRange := nil;
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    PreservedNodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    if Assigned(PreservedNodeData) then
      PreservedRange := PreservedNodeData.Range;
  end;

  if Swapped then
  begin
    SavHeight := vtvSubsList.Height;
    SavHeight2 := MemoLinesCounter.Height;

    vtvSubsList.Parent := PanelMiddle;
    MemoLinesCounter.Parent := PanelBottom;
    MemoSubtitleText.Parent := PanelBottom;
    MemoSubtitleVO.Parent := PanelBottom;
    SplitterSubtitleVO.Parent := PanelBottom;

    PanelBottom.Align := alBottom;
    Splitter1.Align := alBottom;
    PanelMiddle.Align := alClient;
    if(SwapSizeAlso) then
      PanelBottom.Height := SavHeight2;
    StatusBarMainPanel.Top := MaxInt; // make sure status bar stay at bottom
  end
  else
  begin
    SavHeight := vtvSubsList.Height;
    SavHeight2 := MemoLinesCounter.Height;

    vtvSubsList.Parent := PanelBottom;
    MemoLinesCounter.Parent := PanelMiddle;
    MemoSubtitleText.Parent := PanelMiddle;
    MemoSubtitleVO.Parent := PanelMiddle;
    SplitterSubtitleVO.Parent := PanelMiddle;

    PanelMiddle.Align := alTop;
    Splitter1.Align := alTop;
    PanelBottom.Align := alClient;

    if(SwapSizeAlso) then
      PanelMiddle.Height := PanelMiddle.Height - SavHeight + SavHeight2;
    Splitter1.Top := MaxInt;
  end;

  // FEATURE: "Lock video window with columns" - the video panel and its
  // divider always stay next to the list. (Moving them destroys/re-creates
  // the panel's window - TColumnsVideoPanel takes care of the video.)
  if Assigned(PanelVideoColumns) then
  begin
    PanelVideoColumns.Parent := vtvSubsList.Parent;
    SplitterVideoColumns.Parent := vtvSubsList.Parent;
    if SplitterVideoColumns.Visible then
      SplitterVideoColumns.Left := PanelVideoColumns.Left - 1;
    UpdateColumnsVideoWidth;
    UpdateColumnsVideoHost(False);
  end;

  Swapped := not Swapped;

  FThemeSortPreservedRange := PreservedRange;
  TimerThemeSortRetry.Enabled := False;
  TimerThemeSortRetryCount := 4;
  TimerThemeSortRetry.Enabled := True;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionClearSelectionExecute(Sender: TObject);
begin
  WAVDisplayer.ClearSelection;
end;

//------------------------------------------------------------------------------

procedure TMainForm.Splitter1CanResize(Sender: TObject;
  var NewSize: Integer; var Accept: Boolean);
begin
  if (Swapped) then
  begin
    Accept := (NewSize > PanelMiddle.Constraints.MinHeight) and
      ((PanelBottom.Height + PanelMiddle.Height - NewSize) > PanelBottom.Constraints.MinHeight);
  end
  else
  begin
    Accept := ((PanelMiddle.Height + PanelBottom.Height - NewSize) > PanelMiddle.Constraints.MinHeight) and
      (NewSize > PanelBottom.Constraints.MinHeight);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.bttWorkingModeClick(Sender: TObject);
begin
  ActionToggleTimingMode.Execute;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SetShortcut(TimingMode : Boolean);
var i : integer;
    HLID : THotkeyListItemData;
begin
  for i:=0 to ConfigObject.ListHotkeys.Count-1 do
  begin
    HLID := ConfigObject.ListHotkeys[i];
    if TimingMode then
      HLID.Action.ShortCut := HLID.TimingShortCut
    else
      HLID.Action.ShortCut := HLID.NormalShortCut
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionLoopSelStartExecute(Sender: TObject);
begin
  if not WAVDisplayer.SelectionIsEmpty then
  begin
    if IsTimingMode then
      PanelWAVDisplay.SetFocus;
    UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
    PlayingMode := pmtSelectionStart;
    WAVDisplayer.PlayRange(WAVDisplayer.Selection.StartTime,
      Min(WAVDisplayer.Selection.StartTime + StartEndPlayingDuration, WAVDisplayer.Selection.StopTime),
      True);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionLoopSelEndExecute(Sender: TObject);
begin
  if not WAVDisplayer.SelectionIsEmpty then
  begin
    if IsTimingMode then
      PanelWAVDisplay.SetFocus;
    UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
    PlayingMode := pmtSelectionEnd;
    WAVDisplayer.PlayRange(
      Max(WAVDisplayer.Selection.StartTime, WAVDisplayer.Selection.StopTime - StartEndPlayingDuration),
      WAVDisplayer.Selection.StopTime,
      True);
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.AddSubtitle(StartTime, StopTime : Integer; Text : WideString; UpdateDisplay : Boolean) : PVirtualNode;
var NewRange, SiblingRange : TRange;
    NewNode, SiblingNode: PVirtualNode;
    NodeData: PTreeData;
    InsertPos : Integer;
begin
  NewRange := SubRangeFactory.CreateRangeSS(StartTime, StopTime);
  InsertPos := WAVDisplayer.RangeList.FindInsertPos(NewRange);
  if (InsertPos >= WAVDisplayer.RangeList.Count) then
  begin
    NewNode := vtvSubsList.AddChild(nil);
  end
  else
  begin
    SiblingRange := WAVDisplayer.RangeList[InsertPos];
    SiblingNode := TSubtitleRange(SiblingRange).Node;
    NewNode := vtvSubsList.InsertNode(SiblingNode, amInsertBefore);
  end;
  NodeData := vtvSubsList.GetNodeData(NewNode);
  NodeData.Range := TSubtitleRange(NewRange);
  TSubtitleRange(NewRange).Node := NewNode;
  if Length(Text) > 0 then
  begin
    TSubtitleRange(NewRange).Text := Text;
  end;
  // TODO improvement : use the previously calculated InsertPos
  WAVDisplayer.AddRange(NewRange, UpdateDisplay);

  // Update SearchNodeIndex (TODO : SearchPos)
  if (SearchNodeIndex >= NewNode.Index) then
    Inc(SearchNodeIndex);

  UpdateDurationWithSubOnly;
  
  FullSortTreeAndSubList;

  Result := NewNode;
end;

//------------------------------------------------------------------------------

function TMainForm.AddSubtitle(SubRange : TSubtitleRange; UpdateDisplay : Boolean) : PVirtualNode;
var NewRange : TSubtitleRange;
    NewNode: PVirtualNode;
    NodeData: PTreeData;
begin
  NewNode := AddSubtitle(SubRange.StartTime, SubRange.StopTime, '', UpdateDisplay);
  NodeData := vtvSubsList.GetNodeData(NewNode);
  NewRange := TSubtitleRange(NodeData.Range);
  NewRange.Assign(SubRange);
  Result := NewNode;
end;

//------------------------------------------------------------------------------

procedure TMainForm.FocusNodeAt(Index : Integer);
var SubRange : TSubtitleRange;
    Node : PVirtualNode;
begin
  SubRange := TSubtitleRange(WAVDisplayer.RangeList[Index]);
  Node := SubRange.Node;
  FocusNode(Node, False);
end;

//------------------------------------------------------------------------------

procedure TMainForm.FocusNode(Node : PVirtualNode; WAVDisplaySelect : Boolean);
var NodeData : PTreeData;
begin
  if (not vtvSubsList.IsVisible[Node]) then
  begin
    vtvSubsList.ScrollIntoView(Node, True);
  end;
  vtvSubsList.FocusedNode := Node;
  vtvSubsList.ClearSelection;
  vtvSubsList.Selected[Node] := True;
  vtvSubsList.Repaint;

  if WAVDisplaySelect and (WAVDisplayer.SelMode = smCoolEdit) then
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    WAVDisplayer.SelectedRange := NodeData.Range;
  end;

  UpdateStylesComboboxFromSelection;
end;

//------------------------------------------------------------------------------

function TMainForm.AddSubtitle(StartTime, StopTime : Integer; Text : WideString;
  UpdateDisplay : Boolean; AutoSelect : Boolean) : PVirtualNode;
var NewNode : PVirtualNode;
begin
  g_WebRWSynchro.BeginWrite;
  try
    NewNode := AddSubtitle(StartTime, StopTime, Text, UpdateDisplay);
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  FocusNode(NewNode, AutoSelect);

  Result := NewNode;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionAddSubtitleExecute(Sender: TObject);
var UndoableAddTask : TUndoableAddTask;
begin
  // Fork: after File > Close the action stayed enabled; a subtitle could
  // be added with no project (then Save failed).
  if CurrentProject.Filename = '' then
    Exit;
  UndoableAddTask := TUndoableAddTask.Create;
  UndoableAddTask.SetTime(WAVDisplayer.Selection.StartTime,
    WAVDisplayer.Selection.StopTime);
  UndoableAddTask.SetAutoSelect(True);
  UndoableAddTask.SetText(ConfigObject.CustomText);
  UndoableAddTask.DoTask;
  PushUndoableTask(UndoableAddTask);

  if IsNormalMode and MemoSubtitleText.Enabled then
    MemoSubtitleText.SetFocus;

  // Adjust column size when adding the first subtitle
  if vtvSubsList.RootNodeCount = 1 then
  begin
    AutoFitSubsListColumns;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetSubtitleTimeExecute(Sender: TObject);
var NodeData : PTreeData;
    FocusedNode : PVirtualNode;
    SelDuration : Integer;
    UndoableSetTimeTask : TUndoableSetTimeTask;
begin
  if WAVDisplayer.SelectionIsEmpty then
    Exit;
  SelDuration := WAVDisplayer.Selection.StopTime - WAVDisplayer.Selection.StartTime;
  if (SelDuration < 100) then
    Exit;
  FocusedNode := vtvSubsList.FocusedNode;
  if Assigned(FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(FocusedNode);
    UndoableSetTimeTask := TUndoableSetTimeTask.Create;
    UndoableSetTimeTask.SetData(FocusedNode.Index,
      NodeData.Range.StartTime, NodeData.Range.StopTime,
      WAVDisplayer.Selection.StartTime, WAVDisplayer.Selection.StopTime);
    UndoableSetTimeTask.DoTask;
    PushUndoableTask(UndoableSetTimeTask);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetPlaybackRate70Execute(Sender: TObject);
begin
  VideoRenderer.SetRate(70);
  AudioOnlyRenderer.SetRate(70);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetPlaybackRate60Execute(Sender: TObject);
begin
  VideoRenderer.SetRate(60);
  AudioOnlyRenderer.SetRate(60);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetPlaybackRate80Execute(Sender: TObject);
begin
  VideoRenderer.SetRate(80);
  AudioOnlyRenderer.SetRate(80);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetPlaybackRate90Execute(Sender: TObject);
begin
  VideoRenderer.SetRate(90);
  AudioOnlyRenderer.SetRate(90);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetPlaybackRate100Execute(Sender: TObject);
begin
  VideoRenderer.SetRate(100);
  AudioOnlyRenderer.SetRate(100);
end;

//------------------------------------------------------------------------------

procedure TMainForm.OffsetCurrentSubtitleStartTime(Offset : Integer);
var NodeData : PTreeData;
    R : TRange;
    bStart, bStop, OldTime : Integer;
    Idx : Integer;
    UndoableDelayTask : TUndoableDelayTask;
begin
  if Assigned(WAVDisplayer.KaraokeSelectedRange) then
  begin
    R := WAVDisplayer.KaraokeSelectedRange;
    Idx := (WAVDisplayer.KaraokeSelectedIndex - 1);
    if (Idx >= 0) then
    begin
      // Calcul bounds
      if (Idx = 0) then
        bStart := R.StartTime + 10
      else
        bStart := R.SubTime[Idx-1] + 10;

      if (Idx < Length(R.SubTime)-1) then
        bStop := R.SubTime[Idx+1] - 10
      else
        bStop := R.StopTime - 10;

      OldTime := R.SubTime[Idx];
      R.SubTime[Idx] := R.SubTime[Idx] + Offset;
      Constrain(R.SubTime[Idx], bStart, bStop);
      WAVDisplayer.Selection.StartTime := R.SubTime[Idx];
      // FIX: same fix as MemoSubtitleTextChange/MouseMove - this can be
      // called rapidly via key-repeat if the shortcut that drives it is
      // held down, and Immediate defaults to True. See the "Out of
      // system resources" investigation.
      WAVDisplayer.UpdateView([uvfRange], False);
      WAVDisplayer1KaraokeChanged(WAVDisplayer, R, Idx, OldTime);
      WAVDisplayer1SelectionChange(WAVDisplayer);
      Exit;
    end;
  end;

  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    if(NodeData.Range.StartTime + Offset < NodeData.Range.StopTime) then
    begin
      UndoableDelayTask := TUndoableDelayTask.Create;
      UndoableDelayTask.SetDelayInMs(Offset);
      UndoableDelayTask.SetDelayShiftType(dstStartTimeOnly);
      UndoableDelayTask.SetCapacity(1);
      UndoableDelayTask.AddSubtitleIndex(vtvSubsList.FocusedNode.Index);
      UndoableDelayTask.DoTask;
      PushUndoableTask(UndoableDelayTask);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OffsetCurrentSubtitleStopTime(Offset : Integer);
var NodeData : PTreeData;
    R : TRange;
    bStart, bStop, OldTime : Integer;
    Idx : Integer;
    UndoableDelayTask : TUndoableDelayTask;
begin
  if Assigned(WAVDisplayer.KaraokeSelectedRange) then
  begin
    R := WAVDisplayer.KaraokeSelectedRange;
    Idx := WAVDisplayer.KaraokeSelectedIndex;
    if (Idx < Length(R.SubTime)) then
    begin
      // Calcul bounds
      if (Idx = 0) then
        bStart := R.StartTime + 10
      else
        bStart := R.SubTime[Idx-1] + 10;

      if (Idx < Length(R.SubTime)-1) then
        bStop := R.SubTime[Idx+1] - 10
      else
        bStop := R.StopTime - 10;

      OldTime := R.SubTime[Idx];
      R.SubTime[Idx] := R.SubTime[Idx] + Offset;
      Constrain(R.SubTime[Idx], bStart, bStop);
      WAVDisplayer.Selection.StopTime := R.SubTime[Idx];
      // FIX: same fix as above (OffsetCurrentSubtitleStartTime) and as
      // MemoSubtitleTextChange/MouseMove.
      WAVDisplayer.UpdateView([uvfRange], False);
      WAVDisplayer1KaraokeChanged(WAVDisplayer, R, Idx, OldTime);
      WAVDisplayer1SelectionChange(WAVDisplayer);
      Exit;
    end;
  end;

  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    if(NodeData.Range.StopTime + Offset > NodeData.Range.StartTime) then
    begin
      UndoableDelayTask := TUndoableDelayTask.Create;
      UndoableDelayTask.SetDelayInMs(Offset);
      UndoableDelayTask.SetDelayShiftType(dstStopTimeOnly);
      UndoableDelayTask.SetCapacity(1);
      UndoableDelayTask.AddSubtitleIndex(vtvSubsList.FocusedNode.Index);
      UndoableDelayTask.DoTask;
      PushUndoableTask(UndoableDelayTask);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStartPlus100Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStartTime(100);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStartMinus100Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStartTime(-100);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStopPlus100Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStopTime(100);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStopMinus100Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStopTime(-100);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStartPlus10Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStartTime(10);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStartMinus10Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStartTime(-10);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStopPlus10Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStopTime(10);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShiftStopMinus10Execute(Sender: TObject);
begin
  OffsetCurrentSubtitleStopTime(-10);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionZoomVerticalExecute(Sender: TObject);
begin
  if (VerticalScalingForm = nil) then
    VerticalScalingForm := TVerticalScalingForm.Create(Self,WAVDisplayer);
  VerticalScalingForm.PopupParent := Self;
  VerticalScalingForm.Visible := not VerticalScalingForm.Visible;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowHideTextPipeExecute(Sender: TObject);
begin
  SplitterMemoTextPipe.Visible := not SplitterMemoTextPipe.Visible;
  MemoTextPipe.Visible := not MemoTextPipe.Visible;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionLoadTextPipeExecute(Sender: TObject);
  const
    INDEX_STRIPPED : Integer = 4;
  var
    SRTParser : TSRTParser;
    SRTSub : TSRTSubtitle;
    i : Integer;
    StrippedLines : TTntStringList;
begin
  TntOpenDialog1.Filter :=
    'Text files (*.txt)|*.TXT' + '|' +
    'RTF files (*.rtf)|*.RTF' + '|' +
    'Subtitle files (*.srt)|*.SRT' + '|' +
    'Subtitle files stripped of timings (*.srt)|*.SRT' + '|' +
    'All files (*.*)|*.*';
  SetOpenDialogPath(TntOpenDialog1);
  if TntOpenDialog1.Execute then
  begin
    MemoTextPipe.Clear;
    if TntOpenDialog1.FilterIndex = INDEX_STRIPPED then
    begin
      SRTParser := TSRTParser.Create;
      SRTParser.Load(TntOpenDialog1.Filename, GetEffectiveLanguageInfo.ANSICodepage);
      StrippedLines := TTntStringList.Create;
      for i := 0 to SRTParser.GetCount-1 do
      begin
        SRTSub := SRTParser.GetAt(i);
        StrippedLines.Add(SRTSub.Text);
      end;
      MemoTextPipe.Lines.AddStrings(StrippedLines);
      MemoTextPipe.SelStart := 0;
      MemoTextPipe.SelLength := 0;
      FreeAndNil(SRTParser);
      FreeAndNil(StrippedLines);
    end
    else
    begin
      MemoTextPipe.Lines.LoadFromFile(TntOpenDialog1.FileName);
    end;

    CurrentProject.TextPipeSource := TntOpenDialog1.FileName;
    SaveProject(CurrentProject, True);

    if (MemoTextPipe.Visible = False) then
      ActionShowHideTextPipe.Execute;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionClearTextPipeExecute(Sender: TObject);
begin
  MemoTextPipe.Clear;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSaveTextPipeAsExecute(Sender: TObject);
begin
  TntSaveDialog1.Filter := 'Text file (*.txt)|*.TXT|RTF file (*.rtf)|*.RTF';
  TntSaveDialog1.FileName := CurrentProject.TextPipeSource;
  if TntSaveDialog1.Execute then
  begin
    if TntSaveDialog1.FilterIndex = 1 then
      MemoTextPipe.PlainText := True
    else if TntSaveDialog1.FilterIndex = 2 then
      MemoTextPipe.PlainText := False;
    MemoTextPipe.Lines.SaveToFile(TntSaveDialog1.FileName);
    MemoTextPipe.PlainText := False;
    CurrentProject.TextPipeSource := TntSaveDialog1.FileName;
    SaveProject(CurrentProject, True);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionAddSubFromPipeExecute(Sender: TObject);
var UndoableAddTask : TUndoableAddTask;
    UndoablePipeTask : TUndoableTask;
    UndoableCompositeTask : TUndoableCompositeTask;
begin
  if (MemoTextPipe.SelLength > 0) and (not WAVDisplayer.SelectionIsEmpty) then
  begin
    UndoableCompositeTask := TUndoableCompositeTask.Create;

    // Add subtitle part
    UndoableAddTask := TUndoableAddTask.Create;
    UndoableAddTask.SetTime(WAVDisplayer.Selection.StartTime,
      WAVDisplayer.Selection.StopTime);
    UndoableAddTask.SetText(Trim(MemoTextPipe.SelText));
    UndoableAddTask.SetAutoSelect(True);

    // Pipe part
    UndoablePipeTask := ColorizeOrDeleteTextPipe;

    UndoableCompositeTask.AddTask(UndoableAddTask);
    UndoableCompositeTask.AddTask(UndoablePipeTask);

    UndoableCompositeTask.DoTask;
    PushUndoableTask(UndoableCompositeTask);
    if IsNormalMode and MemoSubtitleText.Enabled then
      MemoSubtitleText.SetFocus;
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.ColorizeOrDeleteTextPipe : TUndoableTask;
var ActionType : Integer;
    NewColor : TColor;
    UndoablePipeTask : TUndoablePipeTask;
begin
  NewColor := $003333FF;
  ActionType := 0;  
  UndoablePipeTask := TUndoablePipeTask.Create;
  if pmiAutoColorizeText.Checked then
  begin
    ActionType := 0;
    if (Assigned(vtvSubsList.FocusedNode)) and
       ((vtvSubsList.AbsoluteIndex(vtvSubsList.FocusedNode) mod 2) <> 0) then
      NewColor := $00FF8000;
  end
  else if pmiAutoDeleteText.Checked then
  begin
    ActionType := 1;
  end
  else if pmiAutoDeleteAllTextBefore.Checked then
  begin
    ActionType := 2;
  end;
  UndoablePipeTask.SetData(ActionType, MemoTextPipe, NewColor);
  Result := UndoablePipeTask;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MemoTextPipePopupMenuPopup(Sender: TObject);
begin
  pmiAddAsSubtitle.Enabled := (MemoTextPipe.SelLength > 0) and
    (not WAVDisplayer.SelectionIsEmpty);
  pmiReplaceSubtitleFromPipe.Enabled := (MemoTextPipe.SelLength > 0) and
    (vtvSubsList.FocusedNode <> nil);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionReplaceFromPipeExecute(Sender: TObject);
var NextNode : PVirtualNode;
begin
  if (MemoTextPipe.SelLength > 0) and (vtvSubsList.FocusedNode <> nil) then
  begin
    TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := True;
    MemoSubtitleText.Text := Trim(MemoTextPipe.SelText);
    TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := False;
    ColorizeOrDeleteTextPipe;
    // Go to next subtitle
    NextNode := vtvSubsList.GetNext(vtvSubsList.FocusedNode);
    if Assigned(NextNode) then
      SelectNode(NextNode);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ApplyMouseSettings;
begin
  WAVDisplayer.WheelTimeScroll := ConfigObject.MouseWheelTimeScrollModifier;
  WAVDisplayer.WheelVZoom := ConfigObject.MouseWheelVZoomModifier;
  WAVDisplayer.WheelHZoom := ConfigObject.MouseWheelHZoomModifier;
  if IsTimingMode then
  begin
    // Timing mode
    if ConfigObject.MouseEnableSSATimingMode then
      WAVDisplayer.SelMode := smSSA
    else
      WAVDisplayer.SelMode := smCoolEdit;
  end;
  WAVDisplayer.SnappingEnabled := ConfigObject.EnableMouseSnapping;
  WAVDisplayer.EnableMouseAntiOverlapping := ConfigObject.EnableMouseAntiOverlapping;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TimerAutoBackupTimer(Sender: TObject);
var BackupDstFilename : WideString;
begin
  if ActionSave.Enabled then
  begin
    CheckBackupDirectory;
    BackupDstFilename := g_BackupDirectory +
      WideChangeFileExt(WideExtractFileName(CurrentProject.SubtitlesFile), '.bak');
    SaveSubtitles(BackupDstFilename, '', CurrentProject.IsUTF8, True, nil, False);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionDetachVideoExecute(Sender: TObject);
begin
  // FEATURE: "Lock video window with columns" - Detach (menu, or double
  // click on the video) while the video is locked with the columns: leave
  // that mode first, then detach as usual below. The project is saved at
  // the end of this routine (DetachedVideo changes), with VideoInColumns
  // already False.
  if FVideoInColumns and (not MenuItemDetachVideoWindow.Checked) then
  begin
    FVideoInColumns := False;
    ShowColumnsVideoPanel(False);
    vtvSubsList.Constraints.MinWidth := FSubsListMinWidth;
    UpdateVideoInColumnsMenus;
    MenuItemSetVideoResolution.Enabled := ShowingVideo and VideoRenderer.IsOpen;
    if Assigned(CurrentProject) then
      CurrentProject.VideoInColumns := False;
  end;

  if MenuItemDetachVideoWindow.Checked then
  begin
    DetachedVideoForm.Visible := False;
    if VideoRenderer.IsOpen then
      VideoRenderer.SetDisplayWindow(PanelVideo.Handle);
    PanelVideo.Visible := ShowingVideo;
    SplitterWAVDisplay_Video.Visible := ShowingVideo;
  end
  else
  begin
    PanelVideo.Visible := False;
    SplitterWAVDisplay_Video.Visible := False;
    if VideoRenderer.IsOpen then
      VideoRenderer.SetDisplayWindow(DetachedVideoForm.Handle);
    if ShowingVideo then
    begin
      UpdateDetachedVideoTopMost;
      ShowWindow(DetachedVideoForm.Handle, SW_SHOWNOACTIVATE); // Don't give focus
    end;
    DetachedVideoForm.Caption := Caption;  
    DetachedVideoForm.Visible := ShowingVideo;
    // Workaround to missing resize event bug => force repaint
    WAVDisplayer.UpdateView([uvfPageSize]);
  end;
  MenuItemDetachVideoWindow.Checked := not MenuItemDetachVideoWindow.Checked;

  if Assigned(CurrentProject) and (MenuItemDetachVideoWindow.Checked <> CurrentProject.DetachedVideo) then
  begin
    CurrentProject.DetachedVideo := MenuItemDetachVideoWindow.Checked;
    SaveProject(CurrentProject, True);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionCheckErrorsExecute(Sender: TObject);
var JSPEnum : TJavaScriptPluginEnumerator;
    JPlugin : TJavaScriptPlugin;
    SubRangeCurrent, SubRangePrevious, SubRangeNext : TSubtitleRange;
    i : Integer;
    Start, ExecTime : Cardinal;
    ResultMsg, Msg : WideString;
    JSPluginInfo : TJSPluginInfo;
    CM : ICursorManager;
begin
  CM := TCursorManager.Create(crHourGlass);

  LogForm.Clear;
  LogForm.SilentLogMsg('Starting error checking :');

  ErrorReportForm.Clear;
  Start := GetTickCount;  
  ErrorReportForm.vtvErrorList.BeginUpdate;

  JSPEnum := TJavaScriptPluginEnumerator.Create(g_PluginPath);
  JSPEnum.OnJSPluginError := LogForm.LogMsg;
  JSPEnum.Reset;
  g_WebRWSynchro.BeginWrite; // Should not be needed cause we only read for error checking, but we never know
  try
    while JSPEnum.GetNext(JPlugin) do
    begin
      JSPluginInfo := ConfigObject.GetJSPluginInfoByName(JPlugin.Name);
      if Assigned(JSPluginInfo) and (JSPluginInfo.Enabled = False) then
      begin
        FreeAndNil(JPlugin);
        Continue;
      end;
      // FIX: language-specific plugins (ITASA, file name 'itasa_*.js') are
      // written for Italian text only. On a non-Italian project they flag
      // every subtitle and their "fix" corrupts the text, so they are
      // skipped here even when ticked in Preferences > Error checking.
      if not IsPluginAllowedForProject(JPlugin.Filename) then
      begin
        FreeAndNil(JPlugin);
        Continue;
      end;

      ApplyPluginParams(JPlugin);

      for i := 0 to WAVDisplayer.RangeList.Count-1 do
      begin
        SubRangeCurrent := TSubtitleRange(WAVDisplayer.RangeList[i]);

        if (i > 0) then
          SubRangePrevious := TSubtitleRange(WAVDisplayer.RangeList[i-1])
        else
          SubRangePrevious := nil;

        if (i < WAVDisplayer.RangeList.Count-1) then
          SubRangeNext := TSubtitleRange(WAVDisplayer.RangeList[i+1])
        else
          SubRangeNext := nil;

        ResultMsg := JPlugin.HasError(SubRangeCurrent, SubRangePrevious, SubRangeNext);
        if (ResultMsg <> '') then
        begin
          ErrorReportForm.AddError(SubRangeCurrent, JSColorToTColor(JPlugin.Color),
            JPlugin.Msg, ResultMsg, JPlugin.Filename, JPlugin.Name);
        end;
        if JPlugin.FatalError then
          Break;
      end;
      FreeAndNil(JPlugin);
    end;
    JSPEnum.Free;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  ExecTime := GetTickCount - Start;

  ErrorReportForm.vtvErrorList.EndUpdate;
  if (ErrorReportForm.vtvErrorList.TotalCount > 0) then
  begin
    // Same fix as the Find window - see ActionShowErrorReportExecute.
    ErrorReportForm.PopupParent := Self;
    ErrorReportForm.Visible := True;
    Msg := Format('%d error(s) found', [ErrorReportForm.vtvErrorList.TotalCount]);
  end
  else
    Msg := 'No error found';
  Msg := Msg + Format(' (in %d ms).', [ExecTime]);
  ErrorReportForm.TntStatusBar1.Panels[0].Text := Msg;
  LogForm.SilentLogMsg(Msg);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowHideLogsExecute(Sender: TObject);
begin
  LogForm.PopupParent := Self;
  LogForm.Visible := not LogForm.Visible;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionFixSelectedErrorsExecute(Sender: TObject);
begin
  ErrorReportForm.FixSelectedErrors;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionFixErrorMainExecute(Sender: TObject);
var JSPEnum : TJavaScriptPluginEnumerator;
    JPlugin : TJavaScriptPlugin;
    JSPluginInfo : TJSPluginInfo;
    i : integer;
    ResultMsg : WideString;
    SubRangeCurrent, SubRangePrevious, SubRangeNext : TSubtitleRange;
    NodeData : PTreeData;
    Node : PVirtualNode;
    DeleteTask : TUndoableDeleteTask;
    Composite : TUndoableCompositeTask;
begin
  if not Assigned(vtvSubsList.FocusedNode) then
    Exit;

  UndoableMultiChangeTask := TUndoableMultiChangeTask.Create;
  JSPEnum := TJavaScriptPluginEnumerator.Create(g_PluginPath);
  JSPEnum.OnJSPluginError := LogForm.LogMsg;
  JSPEnum.Reset;

  // FIX: the deletions asked by a fix (CurrentSub.Delete = true, the lone
  // interjections of the French style check) were only done by the fixes of
  // the error list. Fixing the selected subtitles left them in place.
  if not Assigned(g_JSDeleteRequests) then
    g_JSDeleteRequests := TList.Create;
  g_JSDeleteRequests.Clear;
  g_JSDeleteAllowed := True;

  g_WebRWSynchro.BeginWrite;
  try
    while JSPEnum.GetNext(JPlugin) do
    begin
      JSPluginInfo := ConfigObject.GetJSPluginInfoByName(JPlugin.Name);
      if Assigned(JSPluginInfo) and (JSPluginInfo.Enabled = False) then
      begin
        FreeAndNil(JPlugin);
        Continue;
      end;
      // FIX: language-specific plugins (ITASA, file name 'itasa_*.js') are
      // written for Italian text only. On a non-Italian project they flag
      // every subtitle and their "fix" corrupts the text, so they are
      // skipped here even when ticked in Preferences > Error checking.
      if not IsPluginAllowedForProject(JPlugin.Filename) then
      begin
        FreeAndNil(JPlugin);
        Continue;
      end;

      ApplyPluginParams(JPlugin);
      // Install handler to fill UndoableMultiChangeTask
      JPlugin.OnSubtitleChangeStart := OnSubtitleRangeJSWrapperChangeStart;
      JPlugin.OnSubtitleChangeStop := OnSubtitleRangeJSWrapperChangeStop;
      JPlugin.OnSubtitleChangeText := OnSubtitleRangeJSWrapperChangeText;

      vtvSubsList.SelectionLocked := True;
      Node := vtvSubsList.GetFirstSelected;
      while Assigned(Node) do
      begin
        NodeData := vtvSubsList.GetNodeData(Node);

        SubRangeCurrent := NodeData.Range;
        i := WAVDisplayer.RangeList.IndexOf(NodeData.Range);

        if (i > 0) then
          SubRangePrevious := TSubtitleRange(WAVDisplayer.RangeList[i-1])
        else
          SubRangePrevious := nil;

        if (i < WAVDisplayer.RangeList.Count-1) then
          SubRangeNext := TSubtitleRange(WAVDisplayer.RangeList[i+1])
        else
          SubRangeNext := nil;

        ResultMsg := JPlugin.HasError(SubRangeCurrent, SubRangePrevious, SubRangeNext);
        if (ResultMsg <> '') then
        begin
          JPlugin.FixError(SubRangeCurrent, SubRangePrevious, SubRangeNext);
        end;

        try
          //TODO: find a better solution in case a node has been deleted.
          Node := vtvSubsList.GetNextSelected(Node);
        except
          Node := vtvSubsList.GetFirstSelected;
        end;
      end;
      
      vtvSubsList.SelectionLocked := False;
      FreeAndNil(JPlugin);
    end;
    JSPEnum.Free;
  finally
    g_JSDeleteAllowed := False;
    g_WebRWSynchro.EndWrite;
  end;

  DeleteTask := FixErrorDeleteTask;

  vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
  vtvSubsList.Repaint;
  WAVDisplayer.UpdateView([uvfSelection, uvfRange]);

  if Assigned(DeleteTask) then
  begin
    // One undo step for the changes and the deletions (see FixErrorInList).
    if (UndoableMultiChangeTask.GetCount > 0) then
    begin
      Composite := TUndoableCompositeTask.Create;
      Composite.AddTask(UndoableMultiChangeTask);
      Composite.AddTask(DeleteTask);
      UndoableMultiChangeTask := nil;
      PushUndoableTask(Composite);
    end
    else
    begin
      FreeAndNil(UndoableMultiChangeTask);
      PushUndoableTask(DeleteTask);
    end;
    CurrentProject.IsDirty := True;
  end
  else if (UndoableMultiChangeTask.GetCount > 0) then
  begin
    SortAfterJSChange(UndoableMultiChangeTask);
    PushUndoableTask(UndoableMultiChangeTask);
    // Do not free the task, it's on the stack now
    UndoableMultiChangeTask := nil;
    CurrentProject.IsDirty := True;
  end
  else
  begin
    FreeAndNil(UndoableMultiChangeTask);
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.CanFixError(PluginFilename : WideString) : Boolean;
var JSPEnum : TJavaScriptPluginEnumerator;
    JPlugin : TJavaScriptPlugin;
    JSPluginInfo : TJSPluginInfo;
begin
  Result := False;
  JSPEnum := TJavaScriptPluginEnumerator.Create(g_PluginPath);
  JSPEnum.OnJSPluginError := LogForm.LogMsg;
  JSPEnum.Reset;
  JPlugin := JSPEnum.GetPluginByFilename(PluginFilename);
  if Assigned(JPlugin) then
  begin
    JSPluginInfo := ConfigObject.GetJSPluginInfoByName(JPlugin.Name);
    // FIX: Italian-only (ITASA) plugins cannot fix on non-Italian projects
    Result := Assigned(JSPluginInfo) and (JSPluginInfo.Enabled = True) and
      JPlugin.CanFixError and IsPluginAllowedForProject(JPlugin.Filename);
    FreeAndNil(JPlugin);
  end;
  JSPEnum.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.vtvSubsListFocusChanged(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex);
var NodeData: PTreeData;
begin
  if (Node <> nil) then
  begin
    NodeData := Sender.GetNodeData(Node);
    MemoSubtitleText.Tag := 0;
    TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := True;
    MemoSubtitleText.Text := NodeData.Range.Text;
    TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := False;
    MemoSubtitleText.Tag := 1;
    if (WAVDisplayer.KaraokeSelectedRange = NodeData.Range) then
      TagHighlight(MemoSubtitleText, WAVDisplayer.KaraokeSelectedIndex)
    else
      TagHighlight(MemoSubtitleText, -1);
    UpdateMemoVO(NodeData);
    // Update styles combobox
    UpdateStylesComboboxFromSelection;
    CallJSOnSelectedSubtitle;
    // FIX: clicking a row in the filtered "Show matching sub only" list
    // used to leave Replace disabled even though the row is, by
    // definition, a match - see HighlightFindMatchOnNode above.
    if FindForm.Visible and FindForm.chkMatchingOnly.Enabled and
       FindForm.chkMatchingOnly.Checked then
    begin
      if HighlightFindMatchOnNode(Node) then
      begin
        FindForm.bttReplace.Enabled := True;
        FindForm.bttReplaceFind.Enabled := True;
      end;
    end;
  end
  else
  begin
    MemoSubtitleText.Tag := 0;
    TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := True;
    MemoSubtitleText.Text := '';
    TTntRichEditCustomUndo(MemoSubtitleText).UndoDisabled := False;
    MemoSubtitleVO.Tag := 0;
    MemoSubtitleVO.Text := '';
    MemoSubtitleVO.Tag := 1;
    FVOMemoNodeData := nil;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnSubtitleRangeJSWrapperChangeStart(Sender : TSubtitleRangeJSWrapper;
    SubtitleRange : TSubtitleRange; NewValue : Integer);
var ChangeSubData : TChangeSubData;
begin
  if Assigned(UndoableMultiChangeTask) then
  begin
    ChangeSubData := UndoableMultiChangeTask.GetData(SubtitleRange.Node.Index);
    if not Assigned(ChangeSubData) then
    begin
      ChangeSubData := TChangeSubData.Create(SubtitleRange.Node.Index);
      UndoableMultiChangeTask.AddData(ChangeSubData);
    end;
    ChangeSubData.OldStart := SubtitleRange.StartTime;
    ChangeSubData.NewStart := NewValue;
    // Subtitle match current selection, update selection accordingly
    if (SubtitleRange = WavDisplayer.SelectedRange) then
    begin
      WavDisplayer.Selection.StartTime := NewValue;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnSubtitleRangeJSWrapperChangeStop(Sender : TSubtitleRangeJSWrapper;
    SubtitleRange : TSubtitleRange; NewValue : Integer);
var ChangeSubData : TChangeSubData;
begin
  if Assigned(UndoableMultiChangeTask) then
  begin
    ChangeSubData := UndoableMultiChangeTask.GetData(SubtitleRange.Node.Index);
    if not Assigned(ChangeSubData) then
    begin
      ChangeSubData := TChangeSubData.Create(SubtitleRange.Node.Index);
      UndoableMultiChangeTask.AddData(ChangeSubData);
    end;
    ChangeSubData.OldStop := SubtitleRange.StopTime;
    ChangeSubData.NewStop := NewValue;
    // Subtitle match current selection, update selection accordingly
    if (SubtitleRange = WavDisplayer.SelectedRange) then
    begin
      WavDisplayer.Selection.StopTime := NewValue;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnSubtitleRangeJSWrapperChangeText(Sender : TSubtitleRangeJSWrapper;
    SubtitleRange : TSubtitleRange; NewValue : WideString);
var ChangeSubData : TChangeSubData;
begin
  if Assigned(UndoableMultiChangeTask) then
  begin
    ChangeSubData := UndoableMultiChangeTask.GetData(SubtitleRange.Node.Index);
    if not Assigned(ChangeSubData) then
    begin
      ChangeSubData := TChangeSubData.Create(SubtitleRange.Node.Index);
      UndoableMultiChangeTask.AddData(ChangeSubData);
    end;
    ChangeSubData.OldText := SubtitleRange.Text;
    ChangeSubData.NewText := NewValue;
  end;
end;

//------------------------------------------------------------------------------

// Fork: subtitles a fix asked to delete (CurrentSub.Delete = true, e.g. a
// subtitle made only of an interjection, Style check). Asks first, listing
// them; on Yes, deletes them and returns the (already done) delete task, to
// be pushed in the same undo step as the other fixes. nil when nothing is
// deleted (none asked, or No).
function TMainForm.FixErrorDeleteTask : TUndoableDeleteTask;
var Idx : array of Integer;
    n, i, j, k, t : Integer;
    Dup : Boolean;
    R : TSubtitleRange;
    Lst, Q : WideString;
begin
  Result := nil;
  if (not Assigned(g_JSDeleteRequests)) or (g_JSDeleteRequests.Count = 0) then
    Exit;
  SetLength(Idx, g_JSDeleteRequests.Count);
  n := 0;
  for i := 0 to g_JSDeleteRequests.Count-1 do
  begin
    k := WAVDisplayer.RangeList.IndexOf(TRange(g_JSDeleteRequests[i]));
    Dup := False;
    for j := 0 to n-1 do
      if Idx[j] = k then Dup := True;
    if (k >= 0) and not Dup then
    begin
      // insertion in ascending order (DeleteSubtitles wants them sorted)
      j := n;
      while (j > 0) and (Idx[j-1] > k) do
      begin
        Idx[j] := Idx[j-1];
        Dec(j);
      end;
      Idx[j] := k;
      Inc(n);
    end;
  end;
  g_JSDeleteRequests.Clear;
  if n = 0 then
    Exit;
  Lst := '';
  for i := 0 to n-1 do
  begin
    if i = 15 then
    begin
      Lst := Lst + Format('... and %d more', [n - 15]) + #13#10;
      Break;
    end;
    R := TSubtitleRange(WAVDisplayer.RangeList[Idx[i]]);
    Lst := Lst + Format('#%d  %s  ', [Idx[i] + 1, TimeMsToString(R.StartTime)]) +
      StringReplace(R.Text, #13#10, ' / ', [rfReplaceAll]) + #13#10;
  end;
  Q := Format('The fixes ask to delete %d subtitle(s):', [n]) + #13#10#13#10 +
    Lst + #13#10 + 'Delete them? (Undo brings them back.)';
  if MessageBoxW(Handle, PWideChar(Q), 'Fix error', MB_YESNO or MB_ICONQUESTION) <> IDYES then
    Exit;
  Result := TUndoableDeleteTask.Create;
  Result.SetCapacity(n);
  for t := 0 to n-1 do
    Result.AddSubtitleIndex(Idx[t]);
  Result.DoTask;
end;

//------------------------------------------------------------------------------

procedure TMainForm.FixErrorInList(ErrorList : TList);
var NodeData : PErrorTreeData;
    JSPEnum : TJavaScriptPluginEnumerator;
    JPlugin : TJavaScriptPlugin;
    JSPluginInfo : TJSPluginInfo;
    JSPluginMap : DHashMap;
    Iter : DIterator;
    SubRangeCurrent, SubRangePrevious, SubRangeNext : TSubtitleRange;
    i, j : Integer;
    Start, ExecTime : Cardinal;
    FixedCount : Cardinal;
    Msg : WideString;
    DeleteTask : TUndoableDeleteTask;
    Composite : TUndoableCompositeTask;
begin
  Start := GetTickCount;
  FixedCount := 0;
  
  UndoableMultiChangeTask := TUndoableMultiChangeTask.Create;
  JSPEnum := TJavaScriptPluginEnumerator.Create(g_PluginPath);
  JSPEnum.OnJSPluginError := LogForm.LogMsg;
  JSPEnum.Reset;
  JSPluginMap := DHashMap.Create;

  // Fork: deletions asked by a fix (CurrentSub.Delete = true), done below.
  if not Assigned(g_JSDeleteRequests) then
    g_JSDeleteRequests := TList.Create;
  g_JSDeleteRequests.Clear;
  g_JSDeleteAllowed := True;

  g_WebRWSynchro.BeginWrite;
  try
    for j := 0 to ErrorList.Count-1 do
    begin
      NodeData := ErrorList[j];
      Iter := JSPluginMap.locate([NodeData.Filename]);
      if atEnd(Iter) then
      begin
        JPlugin := JSPEnum.GetPluginByFilename(NodeData.Filename);
        if Assigned(JPlugin) then
        begin
          JSPluginInfo := ConfigObject.GetJSPluginInfoByName(JPlugin.Name);
          // FIX: Italian-only (ITASA) plugins cannot fix on non-Italian projects
          if Assigned(JSPluginInfo) and (JSPluginInfo.Enabled = True) and
            IsPluginAllowedForProject(JPlugin.Filename) then
          begin
            ApplyPluginParams(JPlugin);
            // Install handler to fill UndoableMultiChangeTask
            JPlugin.OnSubtitleChangeStart := OnSubtitleRangeJSWrapperChangeStart;
            JPlugin.OnSubtitleChangeStop := OnSubtitleRangeJSWrapperChangeStop;
            JPlugin.OnSubtitleChangeText := OnSubtitleRangeJSWrapperChangeText;
          end
          else
          begin
            FreeAndNil(JPlugin);
          end;
        end;
        JSPluginMap.putPair([NodeData.Filename, JPlugin]);
      end
      else
      begin
        JPlugin := TJavaScriptPlugin(getObject(Iter));
      end;

      if Assigned(JPlugin) then
      begin
        SubRangeCurrent := NodeData.Range;
        i := WAVDisplayer.RangeList.IndexOf(NodeData.Range);

        if (i > 0) then
          SubRangePrevious := TSubtitleRange(WAVDisplayer.RangeList[i-1])
        else
          SubRangePrevious := nil;

        if (i < WAVDisplayer.RangeList.Count-1) then
          SubRangeNext := TSubtitleRange(WAVDisplayer.RangeList[i+1])
        else
          SubRangeNext := nil;

        JPlugin.FixError(SubRangeCurrent, SubRangePrevious, SubRangeNext);
        Inc(FixedCount);
      end;
    end;
  finally
    g_JSDeleteAllowed := False;
    g_WebRWSynchro.EndWrite;
    JSPEnum.Free;
    FreeAndClear(JSPluginMap);
  end;

  ExecTime := GetTickCount - Start;

  DeleteTask := FixErrorDeleteTask;

  vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
  vtvSubsList.Repaint;
  WAVDisplayer.UpdateView([uvfSelection, uvfRange]);

  if Assigned(DeleteTask) then
  begin
    // The text / time changes and the deletions are one undo step. Undo
    // restores the subtitles first, then the changes (their indexes are the
    // ones from before the deletion); redo does it the other way round.
    if (UndoableMultiChangeTask.GetCount > 0) then
    begin
      Composite := TUndoableCompositeTask.Create;
      Composite.AddTask(UndoableMultiChangeTask);
      Composite.AddTask(DeleteTask);
      UndoableMultiChangeTask := nil;
      PushUndoableTask(Composite);
    end
    else
    begin
      FreeAndNil(UndoableMultiChangeTask);
      PushUndoableTask(DeleteTask);
    end;
    CurrentProject.IsDirty := True;
  end
  else if (UndoableMultiChangeTask.GetCount > 0) then
  begin
    SortAfterJSChange(UndoableMultiChangeTask);
    PushUndoableTask(UndoableMultiChangeTask);
    // Do not free the task, it's on the stack now
    UndoableMultiChangeTask := nil;
    CurrentProject.IsDirty := True;
  end
  else
  begin
    FreeAndNil(UndoableMultiChangeTask);
  end;

  Msg := Format('%d error(s) fixed (in %d ms).', [FixedCount, ExecTime]);
  if Assigned(DeleteTask) then
    Msg := Msg + Format(' %d subtitle(s) deleted.', [DeleteTask.Count]);
  ErrorReportForm.TntStatusBar1.Panels[0].Text := Msg;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TntFormActivate(Sender: TObject);
begin
  FormHasBeenActivated := True;
end;

//------------------------------------------------------------------------------
procedure TMainForm.MemoSubtitleTextMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Pt : TPoint;
    CharIndex, LineIndex : Integer;
begin
  if FormHasBeenActivated then
  begin
    Pt := Point(X, Y);
    CharIndex := MemoSubtitleText.Perform(Messages.EM_CHARFROMPOS, 0, Integer(@Pt));
    LineIndex := MemoSubtitleText.Perform(EM_LINEFROMCHAR, CharIndex, 0);
    MemoSubtitleText.SelStart := CharIndex + LineIndex;
    FormHasBeenActivated := False;
  end;
  inherited;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionStartSubExecute(Sender: TObject);
begin
  if WAVDisplayer.IsPlaying then
  begin
    StartSubtitleTime := WAVDisplayer.GetPlayCursorPos;
  end
  else
    StartSubtitleTime := -1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionStopSubExecute(Sender: TObject);
begin
  if WAVDisplayer.IsPlaying and (StartSubtitleTime <> -1) and
    (WAVDisplayer.GetPlayCursorPos > (StartSubtitleTime + 400)) then
  begin
    AddSubtitle(StartSubtitleTime, WAVDisplayer.GetPlayCursorPos, '', True, False);
    StartSubtitleTime := -1;
  end
  else
    StartSubtitleTime := -1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionStopAndStartSubExecute(Sender: TObject);
begin
  if WAVDisplayer.IsPlaying and (StartSubtitleTime <> -1) and
    (WAVDisplayer.GetPlayCursorPos > (StartSubtitleTime + 400)) then
  begin
    AddSubtitle(StartSubtitleTime, WAVDisplayer.GetPlayCursorPos, '', True, False);
    StartSubtitleTime := WAVDisplayer.GetPlayCursorPos + 1;
  end
  else
    StartSubtitleTime := -1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TntFormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  // subtitle dynamic creation (toggle mode) in timing mode only
  if IsTimingMode and (Key = VK_SPACE) and
    (ConfigObject.EnableToggleCreation = True) and
    (WAVDisplayer.IsPlaying = True) then
  begin
    if (ToggleStartSubtitleTime = -1) then
    begin
      ToggleStartSubtitleTime := WAVDisplayer.GetPlayCursorPos;
      if ConfigObject.SpaceKeyModifyTiming then
      begin
        SetSubtitleStartTime(True);
      end;
    end;
    Key := 0;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TntFormKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  // subtitle dynamic creation (toggle mode) in timing mode only
  if IsTimingMode and (Key = VK_SPACE) and
    (ConfigObject.EnableToggleCreation = True) and
    (WAVDisplayer.IsPlaying = True) then
  begin
    if (ToggleStartSubtitleTime <> -1) then
    begin
      if ConfigObject.SpaceKeyModifyTiming then
      begin
        SetFocusedSubtitleStopTime(True, True);
      end
      else
      begin
        if (WAVDisplayer.GetPlayCursorPos > (ToggleStartSubtitleTime + 400)) then
        begin
          AddSubtitle(ToggleStartSubtitleTime, WAVDisplayer.GetPlayCursorPos, '', True, False);
        end;
      end;
      ToggleStartSubtitleTime := -1;
    end;
    Key := 0;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1StartPlaying(Sender: TObject);
begin
  if (ConfigObject.AutoSaveWhenPlaying = True) then
    ActionSave.Execute;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionInsertKaraokeMarkerExecute(Sender: TObject);
var Idx : Integer;
    SubRange : TSubtitleRange;
begin
  Idx := WAVDisplayer.RangeList.GetRangeIdxAt(WAVDisplayer.GetCursorPos);
  if (Idx <> -1) then
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[Idx]);
    SubRange.AddSubTime(WAVDisplayer.GetCursorPos);
    vtvSubsList.Repaint;
    CurrentProject.IsDirty := True;
  end;
end;

//------------------------------------------------------------------------------

// Split on white space and on '/' that is used to separate sylables
procedure WhiteSpaceSplit(const Text : WideString; var WordArray : TWideStringDynArray);
var i, j : Integer;
begin
  SetLength(WordArray, 0);
  j := 1;
  for i:=1 to Length(Text) do
  begin
    if (Text[i] = ' ') or (Text[i] = #10) or (Text[i] = '/') then
    begin
      SetLength(WordArray, Length(WordArray)+1);
      WordArray[Length(WordArray)-1] := StringReplace(
        Copy(Text, j, i-j+1),
        '/',
        '',
        [rfReplaceAll]);
      j := (i + 1);
    end;
  end;
  if (Length(Text) > 0) then
  begin
    SetLength(WordArray, Length(WordArray)+1);
    WordArray[Length(WordArray)-1] := Copy(Text, j, Length(Text)-j+1);
  end;
end;

// -----

function KaraLen(const Text : WideString) : Integer;
var i : Integer;
begin
  Result := 0;
  for i:=1 to Length(Text) do
    if (Text[i] <> #13) and (Text[i] <> #10) then
      Inc(Result);
end;

// -----

procedure CreateKaraoke(SubRange : TSubtitleRange);
var WordArray : TWideStringDynArray;
    i, j, total : Integer;
    s : WideString;
    tpl : Double; // time per letter
begin
  tpl := (SubRange.StopTime - SubRange.StartTime) /
    KaraLen(StringReplace(SubRange.Text, '/', '', [rfReplaceAll]));
  WhiteSpaceSplit(SubRange.Text, WordArray);

  SubRange.ClearSubTimes;

  // Recreate string with karaoke timing
  s :='';
  total := 0;
  if Length(WordArray) > 0 then
  begin
    for i:=0 to Length(WordArray)-1 do
    begin
      j := Round(tpl * KaraLen(WordArray[i]) / 10);
      total := total + j;
      if (i < Length(WordArray)-1) then
        SubRange.AddSubTime(SubRange.StartTime + (total*10));
      s := s + WideFormat('{\k%d}%s', [j, WordArray[i]]);
    end;
  end;

  // total should match duration (but we work in ms :] ?)

  SubRange.Text := s;
end;

// -----

procedure TMainForm.pmiCreateKaraokeClick(Sender: TObject);
var Node : PVirtualNode;
    NodeData: PTreeData;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
    SubtitleRange : TSubtitleRange;
begin
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  g_WebRWSynchro.BeginWrite;
  try
    Node := vtvSubsList.GetFirstSelected;
    while Assigned(Node) do
    begin
      NodeData := vtvSubsList.GetNodeData(Node);
      SubtitleRange := NodeData.Range;
      ChangeSubData := TChangeSubData.Create(Node.Index);
      ChangeSubData.OldText := SubtitleRange.Text;
      ChangeSubData.OldSubTime := SubtitleRange.SubTime;
      CreateKaraoke(SubtitleRange);
      ChangeSubData.NewText := SubtitleRange.Text;
      ChangeSubData.NewSubTime := SubtitleRange.SubTime;
      MultiChangeTask.AddData(ChangeSubData);
      Node := vtvSubsList.GetNextSelected(Node);
    end;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

//------------------------------------------------------------------------------

procedure ClearKaraoke(SubRange : TSubtitleRange);
var WordArray : TWideStringDynArray;
    TimeArray : TIntegerDynArray;
    CleanedText : WideString;
    i : Integer;
begin
  CleanedText := '';
  KaraSplit(SubRange.Text, WordArray, TimeArray);
  for i:=0 to Length(WordArray)-1 do
  begin
    CleanedText := CleanedText + WordArray[i];
  end;
  SubRange.Text := CleanedText;
  SubRange.ClearSubTimes;
end;

// -----

procedure TMainForm.pmiClearKaraokeClick(Sender: TObject);
var
  Node : PVirtualNode;
  NodeData: PTreeData;
  MultiChangeTask : TUndoableMultiChangeTask;
  ChangeSubData : TChangeSubData;
  SubtitleRange : TSubtitleRange;
begin
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  g_WebRWSynchro.BeginWrite;
  try
    Node := vtvSubsList.GetFirstSelected;
    while Assigned(Node) do
    begin
      NodeData := vtvSubsList.GetNodeData(Node);
      SubtitleRange := NodeData.Range;
      ChangeSubData := TChangeSubData.Create(Node.Index);
      ChangeSubData.OldText := SubtitleRange.Text;
      ChangeSubData.OldSubTime := SubtitleRange.SubTime;
      ClearKaraoke(NodeData.Range);
      ChangeSubData.NewText := SubtitleRange.Text;
      ChangeSubData.NewSubTime := SubtitleRange.SubTime;
      MultiChangeTask.AddData(ChangeSubData);
      Node := vtvSubsList.GetNextSelected(Node);
    end;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

//------------------------------------------------------------------------------

function CalculateNewTextFromSubTime(SubRange : TSubtitleRange) : WideString;
var WordArray : TWideStringDynArray;
    TimeArray : TIntegerDynArray;
    i, AccuTime : Integer;
begin
  Result := SubRange.Text;
  if Length(SubRange.SubTime) <= 0 then
    Exit;
  KaraSplit2(SubRange.Text, WordArray, TimeArray);
  if (Length(SubRange.SubTime) <> (Length(TimeArray) - 1)) then
    Exit;
  AccuTime := SubRange.StartTime;
  for i := Low(SubRange.SubTime) to High(SubRange.SubTime) do
  begin
    TimeArray[i] := Round((SubRange.SubTime[i] - AccuTime) / 10);
    AccuTime := AccuTime + (TimeArray[i] * 10);
  end;
  TimeArray[High(TimeArray)] := Round((SubRange.StopTime - AccuTime) / 10);

  Result := WordArray[0];
  for i := Low(TimeArray) to High(TimeArray) do
  begin
    Result := Result + IntToStr(TimeArray[i]) + WordArray[i + 1];
  end;
end;

procedure TMainForm.WAVDisplayer1KaraokeChanged(Sender: TObject; Range : TRange;
  SubTimeIndex, OldTime : Integer);
var SubRange : TSubtitleRange;
    NewText : WideString;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
begin
  g_WebRWSynchro.BeginWrite;
  try
    SubRange := Range as TSubtitleRange;
    NewText := CalculateNewTextFromSubTime(SubRange);
    if (NewText <> SubRange.Text) then
    begin
      if (SubTimeIndex <> -1) then
      begin
        MultiChangeTask := TUndoableMultiChangeTask.Create;
        ChangeSubData := TChangeSubData.Create(SubRange.Node.Index);
        ChangeSubData.OldSubTime := SubRange.SubTime;
        ChangeSubData.OldSubTime[SubTimeIndex] := OldTime;
        ChangeSubData.OldText := SubRange.Text;
        ChangeSubData.NewSubTime := SubRange.SubTime;
        ChangeSubData.NewText := NewText;
        MultiChangeTask.AddData(ChangeSubData);
        PushUndoableTask(MultiChangeTask);
      end;

      SubRange.Text := NewText;
      CurrentProject.IsDirty := True;
    end;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  WAVDisplayer.UpdateView([uvfRange]);
  vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
  vtvSubsList.Repaint;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowStartFrameExecute(Sender: TObject);
var NodeData: PTreeData;
    Fps : Double;
    FrameNumber : Double;
    FrameLen : Double;
    StartTimeFrame : Integer;
begin
  if Assigned(VideoRenderer) and Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);

    StartTimeFrame := NodeData.Range.StartTime;

    // Get the video fps from VSFilter
    Fps := VideoRenderer.GetVSFilterFPS;
    if (FPS > 0) then
    begin
      // Calculate the frame duration in s
      FrameLen := (1000.0 / Fps);
      // Calculate the fame number
      FrameNumber := Ceil(StartTimeFrame / FrameLen);
      // DirectShow add a 1 frame delay ???
      FrameNumber := FrameNumber + 1;
      // Convert framenumber back in ms
      StartTimeFrame := Ceil(FrameNumber * FrameLen);
    end;

    UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
    // Finally show the image
    VideoRenderer.ShowImageAt(StartTimeFrame);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowStopFrameExecute(Sender: TObject);
var NodeData: PTreeData;
    Fps : Double;
    FrameNumber : Double;
    FrameLen : Double;
    StopTimeFrame : Integer;
begin
  if Assigned(VideoRenderer) and Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);

    StopTimeFrame := NodeData.Range.StopTime;

    // Get the video fps from VSFilter
    Fps := VideoRenderer.GetVSFilterFPS;
    if (FPS > 0) then
    begin
      // Calculate the frame duration in s
      FrameLen := (1000.0 / Fps);
      // Calculate the fame number
      FrameNumber := Ceil(StopTimeFrame / FrameLen);
      // Don't add the one frame delay we want to see the last frame with subtitle
      // FrameNumber := FrameNumber + 1;
      // Convert framenumber back in ms
      StopTimeFrame := Ceil(FrameNumber * FrameLen);
    end;

    UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
    // Finally show the image
    VideoRenderer.ShowImageAt(StopTimeFrame);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowFrameAtCursorExecute(Sender: TObject);
begin
  if Assigned(VideoRenderer) then
  begin
    UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
    VideoRenderer.ShowImageAt(WAVDisplayer.GetCursorPos);
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.DetectCharsetDataLoss : Boolean;
var i : integer;
    Subrange : TSubtitleRange;
    CodePage : Cardinal;
begin
  // FIX: checks against the code page the file will actually be WRITTEN
  // with (the project's target language one, see GetSubtitleAnsiCodePage),
  // not the Windows system one - otherwise the check and the save could
  // disagree on non-Greek Windows.
  Result := False;
  CodePage := GetSubtitleAnsiCodePage;
  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
    if not CanBeStoredInCodePage(SubRange.Text, CodePage) then
    begin
      Result := True;
      Break;
    end;
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.GetSubtitleAnsiCodePage : Cardinal;
begin
  Result := GetEffectiveLanguageInfo.ANSICodepage;
  if Result = 0 then
    Result := GetACP;
end;

//------------------------------------------------------------------------------

// FEATURE: used by every subtitle writer (SRT, SSA, ASS, TXT, CSV) for its
// ANSI branch, instead of WC2MB(S) with the system code page. Besides
// encoding, it flags FAnsiSaveDataLoss as soon as any written string loses
// characters (e.g. a music note, an emoji, or Greek text in a project whose
// target language is Italian). SaveSubtitles then rewrites the file as
// UTF-8, so an ANSI save can never end up with "?" in place of characters.
// Checking the strings actually written (rather than just the subtitle
// texts beforehand) also covers headers, footers, styles and translator
// output.
function TMainForm.EncodeSubtitleAnsi(const S : WideString) : AnsiString;
var CodePage : Cardinal;
begin
  CodePage := GetSubtitleAnsiCodePage;
  Result := WC2MB(S, CodePage);
  if (not FAnsiSaveDataLoss) and (MB2WC(Result, CodePage) <> S) then
    FAnsiSaveDataLoss := True;
end;

//------------------------------------------------------------------------------

// FEATURE: tells the user when an ANSI save had to fall back to UTF-8, so
// the encoding is never changed silently:
// - the project's own subtitle file: a message, and the project stays
//   UTF-8 from now on (so it appears only once);
// - any other file the user saves himself (Save selected as, Split, ...):
//   a message, at most once every few seconds, since Split saves many
//   parts in a row;
// - background saves (backup, auto-backup, video preview temp file): no
//   popup in the middle of work - a line in the Log window instead.
// Every case is also written to the Log window.
procedure TMainForm.ReportAnsiSaveFallback(const Filename : WideString; BackupOnly : Boolean);
const
  ANSI_FALLBACK_NOTICE_INTERVAL_MS = 3000;
var IsProjectFile : Boolean;
begin
  // Background saves of the same file (e.g. the video preview temp file,
  // rewritten on every edit) are logged once, not on every save.
  if (not BackupOnly) or (Filename <> FLastAnsiFallbackLoggedFile) then
    LogForm.SilentLogMsg('Saved as UTF-8 instead of ANSI (some characters cannot be stored in ANSI): ' + Filename);
  FLastAnsiFallbackLoggedFile := Filename;
  if BackupOnly then
    Exit;

  IsProjectFile := Assigned(CurrentProject) and
    (WideCompareText(Filename, CurrentProject.SubtitlesFile) = 0);
  if IsProjectFile then
  begin
    CurrentProject.IsUTF8 := True;
    MessageBoxW(Handle, PWideChar(WideString(
      'Some characters in your subtitles (for example ' + #$266A + ') cannot be stored in ANSI. ' +
      'To keep them intact, the file has been saved as UTF-8 and will stay UTF-8 from now on.')),
      PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
  end
  else if (GetTickCount - FLastAnsiFallbackNoticeTick > ANSI_FALLBACK_NOTICE_INTERVAL_MS) then
  begin
    MessageBoxW(Handle, PWideChar(WideString(
      'Some characters cannot be stored in ANSI, so this file was saved as UTF-8 to keep them intact:' +
      #13#10 + Filename)),
      PWideChar(WideString('Information')), MB_OK or MB_ICONINFORMATION or MB_TOPMOST);
    FLastAnsiFallbackNoticeTick := GetTickCount;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveSubtitlesAsSRT(Filename, PreviousExt: WideString; InUTF8 : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
var i : integer;
    Subrange : TSubtitleRange;
    FS : TTntFileStream;
    ConvertFunc : function(Src : WideString) : WideString;
    SubText : WideString;

    // FIX (Delphi 12.1 port): 's'/'str' was 'string' (UnicodeString, 2
    // bytes/char), but Stream.Write(s[1], Length(s)) treats Length(s) as
    // a raw BYTE count - writing only half the actual buffer, truncating
    // the text and corrupting/dropping the trailing #13#10 line ending
    // (producing stray Mac-style lone-CR line endings in saved files).
    // AnsiString makes Length(s) correctly mean byte count again.
    procedure WriteStringLnStream(s : AnsiString; Stream : TStream);
    begin
      s := s + #13#10;
      Stream.Write(s[1],Length(s));
    end;

    function IsSelected(StartTime, StopTime : Integer): Boolean;
    var Cursor : PVirtualNode; NodeData : PTreeData; Selected : Boolean;
    begin
      Selected := False;
      Cursor := vtvSubsList.GetFirstSelected;
      while (Cursor <> nil) do
        begin
          NodeData := vtvSubsList.GetNodeData(Cursor);
          if (NodeData.Range.StartTime = StartTime) And (NodeData.Range.StopTime = StopTime) then
            begin
              Selected := True;
              Break;
            end;
          Cursor := vtvSubsList.GetNextSelected(Cursor);
        end;

        Result := Selected;
    end;

begin
  FS := TTntFileStream.Create(Filename, fmCreate);
  if InUTF8 then
  begin
    FS.Write(UTF8BOM[0],Length(UTF8BOM));
  end;

  if (PreviousExt = '.ass') or (PreviousExt = '.ssa') then
    ConvertFunc := @ConvertSSAToSRT
  else
    ConvertFunc := @ConvertNull;

  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);

    if ExcludeUnselected = True then
      if Not IsSelected(SubRange.StartTime, SubRange.StopTime) then Continue;

    WriteStringLnStream(IntToStr(i+1), FS);
    WriteStringLnStream(TimeMsToString(SubRange.StartTime,',') + ' --> ' +
      TimeMsToString(SubRange.StopTime,','), FS);
    SubText := Translator.Translate(Subrange.Text);
    SubText := ConvertFunc(SubText);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(SubText), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(SubText), FS);
    WriteStringLnStream('', FS);
  end;
  FS.Free;
end;

//------------------------------------------------------------------------------

// FIX: the "Comment:" lines of [Events] (notes, lines commented out in
// Aegisub) were dropped when a .ass / .ssa was saved. They are written back
// as they were, at the top of [Events]. Only their first field changes
// between the two formats: "Marked=0" (SSA) <-> a layer (ASS).
function SSACommentLines(const Comments : WideString; ToSSA : Boolean) : WideString;
var Lines : TStringList;
    i, p : Integer;
    Body, First : WideString;
begin
  Result := '';
  Lines := TStringList.Create;
  try
    Lines.Text := Comments;
    for i := 0 to Lines.Count-1 do
    begin
      Body := TrimLeft(Copy(Lines[i], Length('Comment:') + 1, MaxInt));
      p := Pos(',', Body);
      if (p = 0) then
        Continue;
      First := Copy(Body, 1, p - 1);
      if ToSSA and not StartsText('Marked=', Trim(First)) then
        First := 'Marked=0'
      else if (not ToSSA) and StartsText('Marked=', Trim(First)) then
        First := '0';
      if (Result <> '') then
        Result := Result + #13#10;
      Result := Result + 'Comment: ' + First + Copy(Body, p, MaxInt);
    end;
  finally
    Lines.Free;
  end;
end;

procedure TMainForm.SaveSubtitlesAsSSA(Filename, PreviousExt: WideString; InUTF8 : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
var i : integer;
    Subrange : TSubtitleRange;
    FS : TTntFileStream;
    s, SubText : WideString;
    style : TSSAStyle;
    ConvertFunc : function(Src : WideString) : WideString;
    
    // FIX (Delphi 12.1 port): 's'/'str' was 'string' (UnicodeString, 2
    // bytes/char), but Stream.Write(s[1], Length(s)) treats Length(s) as
    // a raw BYTE count - writing only half the actual buffer, truncating
    // the text and corrupting/dropping the trailing #13#10 line ending
    // (producing stray Mac-style lone-CR line endings in saved files).
    // AnsiString makes Length(s) correctly mean byte count again.
    procedure WriteStringLnStream(str : AnsiString; Stream : TStream);
    begin
      str := str + #13#10;
      Stream.Write(str[1], Length(str));
    end;

begin
  // Write BOM if any
  FS := TTntFileStream.Create(Filename, fmCreate);
  if InUTF8 then
  begin
    FS.Write(UTF8BOM[0],Length(UTF8BOM));
  end;

  if (PreviousExt = '.srt') then
    ConvertFunc := @ConvertSRTToSSA
  else
    ConvertFunc := @ConvertNull;

  // Write Header
  WriteStringLnStream('[Script Info]', FS);
  WriteStringLnStream('; Written by VisualSubSync ' + AppVersionText, FS);
  if (SubtitleFileHeader = '') then
  begin
    WriteStringLnStream('Title: <untitled>', FS);
    WriteStringLnStream('Original Script: <unknown>', FS);
    WriteStringLnStream('ScriptType: v4.00', FS);
    if VideoRenderer.IsOpen and (VideoRenderer.VideoWidth > 0) and (VideoRenderer.VideoHeight > 0) then
    begin
      WriteStringLnStream(Format('PlayResX: %d',[VideoRenderer.VideoWidth]), FS);
      WriteStringLnStream(Format('PlayResY: %d',[VideoRenderer.VideoHeight]), FS);
    end;
    WriteStringLnStream('PlayDepth: 0', FS);
    WriteStringLnStream('Timer: 100.0', FS);
  end
  else
  begin
    // Make sure to write "ScriptType: v4.00"
    s := ReplaceRegExpr('ScriptType: v4\.00\+?', SubtitleFileHeader,
      'ScriptType: v4.00');
    s := Trim(s);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(s), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(s), FS);
  end;

  // Write Styles
  WriteStringLnStream('', FS);
  WriteStringLnStream('[v4 Styles]', FS);
  WriteStringLnStream('Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, TertiaryColour, BackColour, Bold, Italic, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, AlphaLevel, Encoding', FS);
  for i:=0 to StyleFormInstance.GetCount-1 do
  begin
    style := StyleFormInstance.GetStyleAt(i);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(style.getAsSSA), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(style.getAsSSA), FS);
  end;

  WriteStringLnStream('', FS);
  WriteStringLnStream('[Events]', FS);
  WriteStringLnStream('Format: Marked, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text', FS);
  // FIX: the "Comment:" lines of the loaded file (see SSACommentLines)
  s := SSACommentLines(SubtitleFileComments, True);
  if (s <> '') and (not ExcludeUnselected) then
  begin
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(s), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(s), FS);
  end;

  //Dialogue: Marked=0,0:00:05.00,0:00:07.00,*Default,,0000,0000,0000,,toto tata

  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
    s := Format('Dialogue: %s,%s,%s,%s,%s,%s,%s,%s,%s,',
      [SubRange.Marked, TimeMsToSSAString(SubRange.StartTime),
       TimeMsToSSAString(SubRange.StopTime), SubRange.Style, SubRange.Actor,
       Subrange.LeftMarg, Subrange.RightMarg, SubRange.VertMarg, Subrange.Effect]);

    SubText := Translator.Translate(Subrange.Text);
    SubText := ConvertFunc(SubText);

    s := s + StringReplace(SubText, CRLF, '\N', [rfReplaceAll]);

    if InUTF8 then
      WriteStringLnStream(UTF8Encode(s), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(s), FS);
  end;

  if (SubtitleFileFooter <> '') then
  begin
    WriteStringLnStream('', FS);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(Trim(SubtitleFileFooter)), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(Trim(SubtitleFileFooter)), FS);
  end;
  
  FS.Free;
end;

//------------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// Manual "opaque box" export feature.
//
// The native ASS BorderStyle 3 (opaque box) is documented as inconsistent/
// buggy across players, especially for multi-line subtitles where the lines
// have different widths - the box does not reliably follow the widest line.
// Instead, for every style using BorderStyle=3, SaveSubtitlesAsASS below
// writes a "_NoBox" companion style (BorderStyle 1, Outline/Shadow = 0) and
// exports each subtitle as TWO Dialogue lines: a manually positioned \p1
// rectangle (measured from the actual rendered text, so it always spans the
// widest line) drawn first/behind, and the real text on the "_NoBox"
// companion drawn second/on top. This bypasses the native mechanism
// entirely - the player just fills a shape we hand it.
//
// Synthetic lines are tagged with SSA_BOX_LINE_EFFECT_MARKER in the Effect
// field so LoadASS/LoadVOSubs can recognise and skip them on load (they are
// regenerated fresh on every export - never real, editable subtitles).
// SSA_BOX_LINE_EFFECT_MARKER itself is declared near the top of this unit's
// implementation section (LoadASS/LoadVOSubs, above, need it too).
// -----------------------------------------------------------------------------

type
  TBoxStyleInfo = record
    StyleName  : WideString;
    FontName   : WideString;
    FontSize   : Integer;
    Bold       : Boolean;
    Italic     : Boolean;
    Padding    : Integer;      // the style's "Outline" field, reused as box padding
    BackColour : WideString;   // raw ASS colour, e.g. &H00000000
    Alignment  : Integer;
    MarginL, MarginR, MarginV : Integer;
  end;
  TBoxStyleInfoArray = array of TBoxStyleInfo;

// Splits a "Style: Name,Font,...,Encoding" line (as produced by
// TSSAStyle.getAsASS) into its 23 individual fields.
procedure ParseASSStyleFields(const AStyleLine : WideString; AFields : TStringList);
var
  s : WideString;
begin
  s := AStyleLine;
  if Copy(s, 1, 7) = 'Style: ' then
    Delete(s, 1, 7);
  AFields.StrictDelimiter := True;
  AFields.Delimiter := ',';
  AFields.DelimitedText := s;
end;

// Splits an ASS colour ("&HAABBGGRR&" or "&HBBGGRR&") into its alpha byte
// and BGR part, both as plain hex strings, for use inside override tags.
procedure ExtractBGRAndAlphaFromASSColour(const AColour : WideString;
  out ABGRHex, AAlphaHex : WideString);
var
  Hex : WideString;
begin
  Hex := StringReplace(AColour, '&H', '', [rfIgnoreCase]);
  Hex := StringReplace(Hex, '&', '', [rfReplaceAll]);
  if Length(Hex) >= 8 then
  begin
    AAlphaHex := Copy(Hex, 1, 2);
    ABGRHex := Copy(Hex, 3, 6);
  end
  else
  begin
    AAlphaHex := '00';
    ABGRHex := Hex;
  end;
end;

// Measures the actual ink of a (possibly multi-line) block of text in
// pixels, by painting it to an offscreen bitmap and scanning for non-black
// pixels. Font-metric formulas (ascent/descent/internal leading) proved
// fragile for multi-line, mixed-script (Greek/Latin) text - pixel-scanning
// is what actually matches what gets rendered.
// NOTE: FontSize must already be in pixels (ASS Fontsize), passed straight
// into Font.Height as a negative value - never Font.Size, which is in
// DPI-dependent points.
procedure MeasureTextBlockPixels(const AFontName : WideString; AFontSize : Integer;
  ABold, AItalic : Boolean; ALines : TStrings; out ABlockWidth, ABlockHeight : Integer);
var
  Bmp : TBitmap;
  i, x, y, LineHeight, ScanW, ScanH, LW : Integer;
  MinX, MaxX, MinY, MaxY : Integer;
  Row : PByteArray;
  AnyInk : Boolean;
  FStyle : TFontStyles;
begin
  FStyle := [];
  if ABold then FStyle := FStyle + [fsBold];
  if AItalic then FStyle := FStyle + [fsItalic];

  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;

    // Cheap first pass just to query GDI metrics (line height, per-line width).
    Bmp.Width := 1;
    Bmp.Height := 1;
    Bmp.Canvas.Font.Name := AFontName;
    Bmp.Canvas.Font.Height := -AFontSize; // pixel-exact, NOT Font.Size (points)
    Bmp.Canvas.Font.Style := FStyle;
    LineHeight := Bmp.Canvas.TextHeight('Ag');

    ScanW := 50;
    for i := 0 to ALines.Count - 1 do
    begin
      LW := Bmp.Canvas.TextWidth(ALines[i]);
      if LW + 50 > ScanW then
        ScanW := LW + 50;
    end;
    ScanH := LineHeight * Max(1, ALines.Count) + 20;

    // Real-size canvas: paint the text, then pixel-scan for actual ink.
    Bmp.Width := ScanW;
    Bmp.Height := ScanH;
    Bmp.Canvas.Font.Name := AFontName;
    Bmp.Canvas.Font.Height := -AFontSize;
    Bmp.Canvas.Font.Style := FStyle;
    Bmp.Canvas.Font.Color := clWhite;
    Bmp.Canvas.Brush.Color := clBlack;
    Bmp.Canvas.FillRect(Rect(0, 0, ScanW, ScanH));

    for i := 0 to ALines.Count - 1 do
      Bmp.Canvas.TextOut(0, i * LineHeight, ALines[i]);

    MinX := ScanW; MaxX := -1; MinY := ScanH; MaxY := -1;
    AnyInk := False;
    for y := 0 to ScanH - 1 do
    begin
      Row := Bmp.ScanLine[y];
      for x := 0 to ScanW - 1 do
      begin
        if (Row[x*3] > 12) or (Row[x*3+1] > 12) or (Row[x*3+2] > 12) then
        begin
          AnyInk := True;
          if x < MinX then MinX := x;
          if x > MaxX then MaxX := x;
          if y < MinY then MinY := y;
          if y > MaxY then MaxY := y;
        end;
      end;
    end;

    if AnyInk then
    begin
      ABlockWidth := MaxX - MinX + 1;
      ABlockHeight := MaxY - MinY + 1;
    end
    else
    begin
      ABlockWidth := 0;
      ABlockHeight := LineHeight * Max(1, ALines.Count);
    end;
  finally
    Bmp.Free;
  end;
end;

// Works out the top-left corner and size of the box rectangle in script
// (PlayResX/PlayResY) coordinates, honouring the style's ASS alignment
// (1-9, numpad layout) and margins the same way a real renderer would.
procedure ComputeBoxRect(AAlignment, APlayResX, APlayResY,
  AMarginL, AMarginR, AMarginV, AContentWidth, AContentHeight, APadding : Integer;
  out ABoxLeft, ABoxTop, ABoxWidth, ABoxHeight : Integer);
var
  HAlign, VAlign : Integer; // H: 1=left 2=center 3=right / V: 1=bottom 2=middle 3=top
begin
  ABoxWidth := AContentWidth + 2 * APadding;
  ABoxHeight := AContentHeight + 2 * APadding;

  case (AAlignment - 1) mod 3 of
    0: HAlign := 1;
    2: HAlign := 3;
  else
    HAlign := 2;
  end;

  case (AAlignment - 1) div 3 of
    1: VAlign := 2;
    2: VAlign := 3;
  else
    VAlign := 1;
  end;

  case HAlign of
    1: ABoxLeft := AMarginL;
    3: ABoxLeft := APlayResX - AMarginR - ABoxWidth;
  else
    ABoxLeft := AMarginL + ((APlayResX - AMarginL - AMarginR) - ABoxWidth) div 2;
  end;

  case VAlign of
    3: ABoxTop := AMarginV;
    2: ABoxTop := (APlayResY - ABoxHeight) div 2;
  else
    ABoxTop := APlayResY - AMarginV - ABoxHeight;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveSubtitlesAsASS(Filename, PreviousExt: WideString; InUTF8 : Boolean; Translator : TTranslator; ExcludeUnselected : Boolean);
var i, j : integer;
    Subrange : TSubtitleRange;
    FS : TTntFileStream;
    s, SubText : WideString;
    style : TSSAStyle;
    ConvertFunc : function(Src : WideString) : WideString;

    // -- opaque box feature locals --
    BoxStyles : TBoxStyleInfoArray;
    Fields : TStringList;
    Lines : TStringList;
    StyleLine, NoBoxStyleLine : WideString;
    ExportPlayResX, ExportPlayResY : Integer;
    BoxIdx : Integer;
    BlockWidth, BlockHeight : Integer;
    EffMarginL, EffMarginR, EffMarginV : Integer;
    BoxLeft, BoxTop, BoxW, BoxH : Integer;
    BGRHex, AlphaHex : WideString;
    BoxOverride, BoxShape : WideString;

    // FIX (Delphi 12.1 port): 's'/'str' was 'string' (UnicodeString, 2
    // bytes/char), but Stream.Write(s[1], Length(s)) treats Length(s) as
    // a raw BYTE count - writing only half the actual buffer, truncating
    // the text and corrupting/dropping the trailing #13#10 line ending
    // (producing stray Mac-style lone-CR line endings in saved files).
    // AnsiString makes Length(s) correctly mean byte count again.
    procedure WriteStringLnStream(str : AnsiString; Stream : TStream);
    begin
      str := str + #13#10;
      Stream.Write(str[1], Length(str));
    end;
begin
  // Write BOM if any
  FS := TTntFileStream.Create(Filename, fmCreate);
  if InUTF8 then
  begin
    FS.Write(UTF8BOM[0],Length(UTF8BOM));
  end;

  if (PreviousExt = '.srt') then
    ConvertFunc := @ConvertSRTToSSA
  else
    ConvertFunc := @ConvertNull;

  // Write Header
  WriteStringLnStream('[Script Info]', FS);
  WriteStringLnStream('; Written by VisualSubSync ' + AppVersionText, FS);

  // Fallback resolution, used only if nothing better is found below - the
  // box math needs SOME PlayResX/PlayResY to anchor against.
  ExportPlayResX := 1920;
  ExportPlayResY := 1080;
  if VideoRenderer.IsOpen and (VideoRenderer.VideoWidth > 0) and (VideoRenderer.VideoHeight > 0) then
  begin
    ExportPlayResX := VideoRenderer.VideoWidth;
    ExportPlayResY := VideoRenderer.VideoHeight;
  end;

  if (SubtitleFileHeader = '') then
  begin
    WriteStringLnStream('Title: <untitled>', FS);
    WriteStringLnStream('Original Script: <unknown>', FS);
    WriteStringLnStream('ScriptType: v4.00+', FS);
    if VideoRenderer.IsOpen and (VideoRenderer.VideoWidth > 0) and (VideoRenderer.VideoHeight > 0) then
    begin
      WriteStringLnStream(Format('PlayResX: %d',[VideoRenderer.VideoWidth]), FS);
      WriteStringLnStream(Format('PlayResY: %d',[VideoRenderer.VideoHeight]), FS);
    end;
    WriteStringLnStream('PlayDepth: 0', FS);
    WriteStringLnStream('Timer: 100.0', FS);
    WriteStringLnStream('WrapStyle: 0', FS);
  end
  else
  begin
    // If the loaded/original header already specifies PlayResX/Y, that is
    // the authoritative value (it is what actually gets written below) -
    // use it for the box math instead of the VideoRenderer fallback.
    // (Plain line-by-line scan rather than a cross-line regex - '.' does
    // not match line breaks by default, which would make a multi-line
    // regex over the whole header unreliable.)
    Lines := TStringList.Create;
    try
      Lines.Text := SubtitleFileHeader;
      for j := 0 to Lines.Count - 1 do
      begin
        s := Trim(Lines[j]);
        if StartsText('PlayResX:', s) then
          ExportPlayResX := StrToIntDef(Trim(Copy(s, Length('PlayResX:') + 1, MaxInt)), ExportPlayResX)
        else if StartsText('PlayResY:', s) then
          ExportPlayResY := StrToIntDef(Trim(Copy(s, Length('PlayResY:') + 1, MaxInt)), ExportPlayResY);
      end;
    finally
      Lines.Free;
    end;

    // Make sure to write "ScriptType: v4.00+"
    s := ReplaceRegExpr('ScriptType: v4\.00\+?', SubtitleFileHeader,
      'ScriptType: v4.00+');
    s := Trim(s);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(s), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(s), FS);
  end;

  // Write Styles
  WriteStringLnStream('', FS);
  WriteStringLnStream('[v4+ Styles]', FS);
  WriteStringLnStream('Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic,  Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding', FS);

  SetLength(BoxStyles, 0);
  Fields := TStringList.Create;
  try
    for i:=0 to StyleFormInstance.GetCount-1 do
    begin
      style := StyleFormInstance.GetStyleAt(i);
      StyleLine := style.getAsASS;
      if InUTF8 then
        WriteStringLnStream(UTF8Encode(StyleLine), FS)
      else
        WriteStringLnStream(EncodeSubtitleAnsi(StyleLine), FS);

      ParseASSStyleFields(StyleLine, Fields);
      // Field 15 = BorderStyle. 3 = native opaque box, the one we replace.
      if (Fields.Count > 21) and (StrToIntDef(Fields[15], 1) = 3) then
      begin
        // Remember this style's box parameters (from the ORIGINAL field
        // values) for the Events loop below.
        SetLength(BoxStyles, Length(BoxStyles) + 1);
        with BoxStyles[High(BoxStyles)] do
        begin
          StyleName  := Fields[0];
          FontName   := Fields[1];
          FontSize   := StrToIntDef(Fields[2], 72);
          Bold       := Fields[7] <> '0';
          Italic     := Fields[8] <> '0';
          Padding    := StrToIntDef(Fields[16], 0); // "Outline" reused as box padding
          BackColour := Fields[6];
          Alignment  := StrToIntDef(Fields[18], 2);
          MarginL    := StrToIntDef(Fields[19], 0);
          MarginR    := StrToIntDef(Fields[20], 0);
          MarginV    := StrToIntDef(Fields[21], 0);
        end;

        // Write the matching "_NoBox" companion: same look, but BorderStyle
        // 1 with Outline/Shadow zeroed - the real subtitle text is drawn on
        // THIS style, sitting on top of our manually-drawn box.
        Fields[0]  := Fields[0] + NoBoxStyleSuffix;
        Fields[15] := '1';
        Fields[16] := '0';
        Fields[17] := '0';
        Fields.StrictDelimiter := True;
        Fields.Delimiter := ',';
        NoBoxStyleLine := 'Style: ' + Fields.DelimitedText;
        if InUTF8 then
          WriteStringLnStream(UTF8Encode(NoBoxStyleLine), FS)
        else
          WriteStringLnStream(EncodeSubtitleAnsi(NoBoxStyleLine), FS);
      end;
    end;
  finally
    Fields.Free;
  end;

  WriteStringLnStream('', FS);
  WriteStringLnStream('[Events]', FS);
  WriteStringLnStream('Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text', FS);
  // FIX: the "Comment:" lines of the loaded file (see SSACommentLines)
  s := SSACommentLines(SubtitleFileComments, False);
  if (s <> '') and (not ExcludeUnselected) then
  begin
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(s), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(s), FS);
  end;

  Lines := TStringList.Create;
  try
    for i:=0 to WAVDisplayer.RangeList.Count-1 do
    begin
      SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);

      SubText := Translator.Translate(Subrange.Text);
      SubText := ConvertFunc(SubText);

      BoxIdx := -1;
      for j := 0 to High(BoxStyles) do
        if SameText(BoxStyles[j].StyleName, SubRange.Style) then
        begin
          BoxIdx := j;
          Break;
        end;

      if BoxIdx >= 0 then
      begin
        // --- Manually-drawn box, replacing native BorderStyle 3 ---
        Lines.Clear;
        Lines.Text := SubText; // splits into separate lines on CRLF

        MeasureTextBlockPixels(BoxStyles[BoxIdx].FontName, BoxStyles[BoxIdx].FontSize,
          BoxStyles[BoxIdx].Bold, BoxStyles[BoxIdx].Italic, Lines,
          BlockWidth, BlockHeight);

        EffMarginL := StrToIntDef(SubRange.LeftMarg, 0);
        if EffMarginL = 0 then EffMarginL := BoxStyles[BoxIdx].MarginL;
        EffMarginR := StrToIntDef(SubRange.RightMarg, 0);
        if EffMarginR = 0 then EffMarginR := BoxStyles[BoxIdx].MarginR;
        EffMarginV := StrToIntDef(SubRange.VertMarg, 0);
        if EffMarginV = 0 then EffMarginV := BoxStyles[BoxIdx].MarginV;

        ComputeBoxRect(BoxStyles[BoxIdx].Alignment, ExportPlayResX, ExportPlayResY,
          EffMarginL, EffMarginR, EffMarginV, BlockWidth, BlockHeight,
          BoxStyles[BoxIdx].Padding, BoxLeft, BoxTop, BoxW, BoxH);

        ExtractBGRAndAlphaFromASSColour(BoxStyles[BoxIdx].BackColour, BGRHex, AlphaHex);

        // \an7 (top-left anchor) + \pos pins the drawing's own (0,0) origin
        // exactly at the box's top-left corner, regardless of the style's
        // own alignment - avoids any ambiguity about where \p1 draws from.
        BoxOverride := Format('{\an7\pos(%d,%d)\p1\c&H%s&', [BoxLeft, BoxTop, BGRHex]);
        if AlphaHex <> '00' then
          BoxOverride := BoxOverride + Format('\alpha&H%s&', [AlphaHex]);
        BoxOverride := BoxOverride + '}';

        BoxShape := Format('m 0 0 l %d 0 l %d %d l 0 %d', [BoxW, BoxW, BoxH, BoxH]);

        s := Format('Dialogue: %s,%s,%s,%s,%s,0000,0000,0000,%s,',
          [SubRange.Layer, TimeMsToSSAString(SubRange.StartTime),
           TimeMsToSSAString(SubRange.StopTime), SubRange.Style, SubRange.Actor,
           SSA_BOX_LINE_EFFECT_MARKER]);
        s := s + BoxOverride + BoxShape + '{\p0}';

        if InUTF8 then
          WriteStringLnStream(UTF8Encode(s), FS)
        else
          WriteStringLnStream(EncodeSubtitleAnsi(s), FS);

        // --- The real text, on the "_NoBox" companion style ---
        s := Format('Dialogue: %s,%s,%s,%s,%s,%s,%s,%s,%s,',
          [SubRange.Layer, TimeMsToSSAString(SubRange.StartTime),
           TimeMsToSSAString(SubRange.StopTime), SubRange.Style + NoBoxStyleSuffix,
           SubRange.Actor, Subrange.LeftMarg, Subrange.RightMarg, SubRange.VertMarg,
           Subrange.Effect]);
        s := s + StringReplace(SubText, CRLF, '\N', [rfReplaceAll]);

        if InUTF8 then
          WriteStringLnStream(UTF8Encode(s), FS)
        else
          WriteStringLnStream(EncodeSubtitleAnsi(s), FS);
      end
      else
      begin
        // Regular style (no opaque box) - unchanged, single Dialogue line.
        s := Format('Dialogue: %s,%s,%s,%s,%s,%s,%s,%s,%s,',
          [SubRange.Layer, TimeMsToSSAString(SubRange.StartTime),
           TimeMsToSSAString(SubRange.StopTime), SubRange.Style,SubRange.Actor,
           Subrange.LeftMarg, Subrange.RightMarg, SubRange.VertMarg, Subrange.Effect]);

        s := s + StringReplace(SubText, CRLF, '\N', [rfReplaceAll]);

        if InUTF8 then
          WriteStringLnStream(UTF8Encode(s), FS)
        else
          WriteStringLnStream(EncodeSubtitleAnsi(s), FS);
      end;
    end;
  finally
    Lines.Free;
  end;
  
  if (SubtitleFileFooter <> '') then
  begin
    WriteStringLnStream('', FS);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(Trim(SubtitleFileFooter)), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(Trim(SubtitleFileFooter)), FS);
  end;

  FS.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1SelectedKaraokeRange(Sender: TObject;
  Range : TRange);
var Node : PVirtualNode;
begin
  if Assigned(Range) then
  begin
    Node := TSubtitleRange(Range).Node;
    vtvSubsList.ScrollIntoView(Node, True);
    vtvSubsList.FocusedNode := Node;
    vtvSubsList.ClearSelection;
    vtvSubsList.Selected[Node] := True;
  end;
  TagHighlight(MemoSubtitleText,WAVDisplayer.KaraokeSelectedIndex);
end;

//------------------------------------------------------------------------------

type
  TAccessCanvas = class(TCanvas);

procedure WideCanvasDrawText(Canvas: TCanvas; Rect: TRect;
  const Text: WideString; AllowLineBreak : Boolean = False; AlignBottom : Boolean = True);
var
  Options: Cardinal;
  OriginalRectBottom, OriginalRectRight, BottomDiff : Integer;
begin
  with TAccessCanvas(Canvas) do begin
    Changing;
    RequiredState([csHandleValid, csFontValid, csBrushValid]);
    Options := DT_END_ELLIPSIS or DT_NOPREFIX or DT_EDITCONTROL;
    if AllowLineBreak then
      Options := Options or DT_WORDBREAK;
    if AlignBottom then
    begin
      OriginalRectBottom := Rect.Bottom;
      OriginalRectRight := Rect.Right;
      Windows.DrawTextW(Handle, PWideChar(Text), Length(Text), Rect, Options or DT_CALCRECT);
      BottomDiff := OriginalRectBottom - Rect.Bottom;
      if (BottomDiff > 0) then
        OffsetRect(Rect, 0, BottomDiff)
      else
        Rect.Bottom := OriginalRectBottom;
      Rect.Right := OriginalRectRight;
    end;
    Windows.DrawTextW(Handle, PWideChar(Text), Length(Text), Rect, Options);
    Changed;
  end;
end;

procedure TMainForm.WAVDisplayer1CustomDrawRange(Sender: TObject;
  ACanvas: TCanvas; Range : TRange; Rect : TRect);
//var RectShadow : TRect;
const MINIMAL_SPACE : Integer = 25;
      TEXT_MARGINS : Integer = 5;
var WAVZoneHeight : Integer;
    AlignBottom : Boolean;
begin
  if (not ConfigObject.ShowTextInWAVDisplay) then
    Exit;
  if not ConfigObject.ShowSpecialTagSubs AND
     (copy(TSubtitleRange(Range).Text,1,1) = '{') And (pos('}',TSubtitleRange(Range).Text) > -1) then
   Exit;
  if Length(Range.SubTime) > 0 then
  begin
    // TODO : karaoke support
  end
  else
  begin
    InflateRect(Rect, -TEXT_MARGINS, -TEXT_MARGINS);
    if (Rect.Right - Rect.Left) > MINIMAL_SPACE then
    begin
      ACanvas.Font.Assign(MemoSubtitleText.Font);

      WAVZoneHeight := WAVDisplayer.Height - WAVDisplayer.RulerHeight;
      AlignBottom := (Rect.Top > WAVZoneHeight div 2);

      {RectShadow.Top := Rect.Top + 1;
      RectShadow.Bottom := Rect.Bottom + 1;
      RectShadow.Left := Rect.Left + 1;
      RectShadow.Right := Rect.Right + 1;
      ACanvas.Font.Color := ChangeColorLuminance(ACanvas.Pen.Color, 0.25);
      WideCanvasDrawText(ACanvas, RectShadow, TSubtitleRange(Range).Text, False, AlignBottom);}

      ACanvas.Font.Color := ACanvas.Pen.Color;
      WideCanvasDrawText(ACanvas, Rect, TSubtitleRange(Range).Text, False, AlignBottom);

    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionExportToWAVExecute(Sender: TObject);
var
  SelectedDir: string;
  WAVFile : TWAVFile;
  Node : PVirtualNode;
  NodeData: PTreeData;
  Filename : string;
  FS : TFileStream;
  PP : TPageProcessor;
  DummyEnvVars : TStringList;
  CM : ICursorManager;
  //SelectedSubList : TRangeList;
begin
  if Trim(CurrentProject.WAVFile) = '' then
  begin
    MessageBoxW(Handle,
      PWideChar(WideString('You need to create a project with a WAV file')),
      PWideChar(WideString('Warning')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
  end
  else
  begin
    if SelectDirectory('Select the folder where to place wav files', '', SelectedDir) = True then
    begin
      SelectedDir := IncludeTrailingPathDelimiter(SelectedDir);
      WAVFile := TWAVFile.Create;
      if WAVFile.Open(CurrentProject.WAVFile) then
      begin
        CM := TCursorManager.Create(crHourGlass);
        ShowStatusBarMessage('Exporting to wav files, please wait...');
        {
        if (vtvSubsList.SelectedCount > 1) then
        begin
          SelectedSubList := TRangeList.Create;
          Node := vtvSubsList.GetFirstSelected
        end else begin
          SelectedSubList := nil;}
          Node := vtvSubsList.GetFirst;{
        end;
        }
        
        while (Node <> nil) do
        begin
          NodeData := vtvSubsList.GetNodeData(Node);
          Filename := Format('%s%6.6d.wav', [SelectedDir, Node.Index+1]);
          FS := TFileStream.Create(Filename, fmCreate);
          WAVFile.ExtractToStream(NodeData.Range.StartTime,
            NodeData.Range.StopTime, FS);
          FS.Free;
          {if (vtvSubsList.SelectedCount > 1) then
          begin
            SelectedSubList.Add(NodeData.Range);
            Node := vtvSubsList.GetNextSelected(Node);
          end else begin}
            Node := vtvSubsList.GetNext(Node);
          {end;}
        end;

        {if (vtvSubsList.SelectedCount > 1) then
        begin
          g_GlobalContext.SubList := SelectedSubList;
        end;}

        PP := TPageProcessor.Create;
        DummyEnvVars := TStringList.Create;
        FS := TFileStream.Create(SelectedDir + 'index_wav.html', fmCreate);
        PP.ProcessPage(ServerRootDir + 'index_wav_export.shtml', FS, DummyEnvVars);
        PP.Free;
        FS.Free;
        DummyEnvVars.Free;

        {if (vtvSubsList.SelectedCount > 1) then
        begin
          // Restore complete sub list
          g_GlobalContext.SubList := WAVDisplayer.RangeList;
          SelectedSubList.Free;
        end;}
      end;
      WAVFile.Free;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPlaySelStartExecute(Sender: TObject);
begin
  if not WAVDisplayer.SelectionIsEmpty then
  begin
    UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
    PlayingMode := pmtSelectionStart;
    WAVDisplayer.PlayRange(WAVDisplayer.Selection.StartTime,
      Min(WAVDisplayer.Selection.StartTime + StartEndPlayingDuration, WAVDisplayer.Selection.StopTime));
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPlaySelEndExecute(Sender: TObject);
begin
  if not WAVDisplayer.SelectionIsEmpty then
  begin
    UpdateSubtitleForPreview(VideoPreviewNeedSubtitleUpdate);
    PlayingMode := pmtSelectionEnd;
    WAVDisplayer.PlayRange(
      Max(WAVDisplayer.Selection.StartTime, WAVDisplayer.Selection.StopTime - StartEndPlayingDuration),
      WAVDisplayer.Selection.StopTime);
  end;
end;
//------------------------------------------------------------------------------

procedure TMainForm.ActionPlaceKaraokeCursorsAtEndExecute(Sender: TObject);
var NodeData: PTreeData;
    SubRange : TSubtitleRange;
    i, CompressedStart : Integer;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
const CompressedDuration : Integer = 100;
begin
  // Compress karaoke cursors at end of subtitle
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    SubRange := NodeData.Range;
    CompressedStart := SubRange.StopTime - (Length(SubRange.SubTime) * CompressedDuration);
    if (CompressedStart > SubRange.StartTime) then
    begin
      MultiChangeTask := TUndoableMultiChangeTask.Create;
      ChangeSubData := TChangeSubData.Create(vtvSubsList.FocusedNode.Index);
      MultiChangeTask.AddData(ChangeSubData);
      ChangeSubData.OldText := SubRange.Text;
      ChangeSubData.OldSubTime := SubRange.SubTime;
      try
        g_WebRWSynchro.BeginWrite;
        for i := Low(SubRange.SubTime) to High(SubRange.SubTime) do
        begin
          SubRange.SubTime[i] := CompressedStart + (CompressedDuration * i);
        end;
        SubRange.Text := CalculateNewTextFromSubTime(SubRange);
      finally
        g_WebRWSynchro.EndWrite;
      end;
      if (ChangeSubData.OldText <> SubRange.Text) then
      begin
        ChangeSubData.NewText := SubRange.Text;
        ChangeSubData.NewSubTime := SubRange.SubTime;
        PushUndoableTask(MultiChangeTask);
        CurrentProject.IsDirty := True;
        WAVDisplayer.UpdateView([uvfRange]);
        vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
        vtvSubsList.Repaint;
      end
      else
      begin
        FreeAndNil(MultiChangeTask);
      end;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPlayToEndExecute(Sender: TObject);
begin
  if IsTimingMode then
    PanelWAVDisplay.SetFocus;
  if ConfigObject.ForceWavDisplayPlayback = true then
  begin
    WAVDisplayer.AutoScrolling := True;
  end;
  if WAVDisplayer.SelectionIsEmpty then
  begin
    PlayingMode := pmtAll;
    WAVDisplayer.PlayRange(WAVDisplayer.GetCursorPos,WAVDisplayer.Length)
  end
  else
  begin
    PlayingMode := pmtSelection;
    WAVDisplayer.PlayRange(WAVDisplayer.Selection.StartTime,WAVDisplayer.Length);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPlay1sBeforeExecute(Sender: TObject);
var NodeData: PTreeData;
begin
  if (not WAVDisplayer.SelectionIsEmpty) then
  begin
    PlayingMode := pmtSelection;
    WAVDisplayer.PlayRange(
      Max(WAVDisplayer.Selection.StartTime - 1000, 0),
      WAVDisplayer.Selection.StopTime);
  end
  else if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    PlayingMode := pmtSelection;
    WAVDisplayer.PlayRange(
      Max(NodeData.Range.StartTime - 1000, 0),
      NodeData.Range.StopTime)
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPlay1sBeforeToEndExecute(Sender: TObject);
var NodeData: PTreeData;
begin
  if (not WAVDisplayer.SelectionIsEmpty) then
  begin
    PlayingMode := pmtSelection;
    WAVDisplayer.PlayRange(
      Max(WAVDisplayer.Selection.StartTime - 1000, 0),
      WAVDisplayer.Length);
  end
  else if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    PlayingMode := pmtSelection;
    WAVDisplayer.PlayRange(
      Max(NodeData.Range.StartTime - 1000, 0),
      WAVDisplayer.Length)
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSelectNextSubExecute(Sender: TObject);
begin
  SelectNextSub;
  if MemoSubtitleText.Focused then
    MemoSubtitleText.SelectAll;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSelectPreviousSubExecute(Sender: TObject);
begin
  SelectPreviousSub;
  if MemoSubtitleText.Focused then
    MemoSubtitleText.SelectAll;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveSubtitlesAsCUE(Filename: WideString; InUTF8 : Boolean; ExcludeUnselected : Boolean);
var i : integer;
    SubRange : TSubtitleRange;
    FS : TTntFileStream;
    SubText : WideString;

    // FIX (Delphi 12.1 port): 's'/'str' was 'string' (UnicodeString, 2
    // bytes/char), but Stream.Write(s[1], Length(s)) treats Length(s) as
    // a raw BYTE count - writing only half the actual buffer, truncating
    // the text and corrupting/dropping the trailing #13#10 line ending
    // (producing stray Mac-style lone-CR line endings in saved files).
    // AnsiString makes Length(s) correctly mean byte count again.
    procedure WriteStringLnStream(str : AnsiString; Stream : TStream);
    begin
      str := str + #13#10;
      Stream.Write(str[1], Length(str));
    end;
begin
  FS := TTntFileStream.Create(Filename, fmCreate);
  // FIX: the titles were always written in ANSI, so the characters it has
  // not (a music note...) became "?". UTF-8 like the other formats when the
  // subtitles are in UTF-8.
  if InUTF8 then
    FS.Write(UTF8BOM[0], Length(UTF8BOM));

  WriteStringLnStream('FILE "YourFileHere.wav" WAVE', FS);
  WriteStringLnStream('  PERFORMER "Performer Here"',FS);
  WriteStringLnStream('  TRACK 01 AUDIO', FS);
  WriteStringLnStream('    INDEX 01 00:00:00', FS);

  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
    SubText := Subrange.Text;
    // Remove line breaks
    SubText := StringReplace(SubText, ' ' + CRLF + ' ', ' ', [rfReplaceAll]);
    SubText := StringReplace(SubText, ' ' + CRLF, ' ', [rfReplaceAll]);
    SubText := StringReplace(SubText, CRLF + ' ', ' ', [rfReplaceAll]);
    SubText := StringReplace(SubText, CRLF, ' ', [rfReplaceAll]);
    // FIX: a '"' in the text ended the title early.
    SubText := StringReplace(SubText, '"', '''', [rfReplaceAll]);

    WriteStringLnStream(Format('  TRACK %2.2d AUDIO', [i*2+2]), FS);
    WriteStringLnStream(Format('    INDEX 01 %s', [TimeMsToCUE(SubRange.StartTime)]), FS);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(Format('    TITLE "%s"', [SubText])), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(Format('    TITLE "%s"', [SubText])), FS);
    
    WriteStringLnStream(Format('  TRACK %2.2d AUDIO', [i*2+3]), FS);
    WriteStringLnStream(Format('    INDEX 01 %s', [TimeMsToCUE(SubRange.StopTime)]), FS);
  end;
  FS.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.PanelVideoResize(Sender: TObject);
begin
  if Assigned(CurrentProject) and PanelVideo.Enabled and
    (CurrentProject.VideoPanelWidth <> PanelVideo.Width)
    then
  begin
    CurrentProject.VideoPanelWidth := PanelVideo.Width;
    CurrentProject.VideoPanelHeight := PanelVideo.Height;
    SaveProject(CurrentProject, True);
  end;
end;

//------------------------------------------------------------------------------
// Keeps the video preview panel at a fixed proportion (1/3) of the main
// window's width, regardless of the video's own native resolution. This
// intentionally overrides the various video-resolution-based zoom % menu
// commands and the per-project remembered width, so the layout stays
// predictable across window sizes and video files.

procedure TMainForm.EnforceVideoPanelWidth;
begin
  if PanelVideo.Visible then
    PanelVideo.Width := ClientWidth div 3;

  // NOTE: WordReference / Glosbe / Chat API / Chat AI panel widths are
  // intentionally NOT enforced here anymore. They're now user-resizable
  // via a splitter (kept in sync across all 4 tabs and persisted to ini -
  // see SyncBrowserPanelWidth). Forcing them back to ClientWidth div 2 on
  // every resize silently wiped out the user's chosen width any time the
  // main window resized, including on startup when the saved window
  // position/size gets restored - making the setting look like it never
  // persisted at all.

  // Same for Urban Dictionary.
  if Assigned(PanelUrbanDictionaryHalf) then
    PanelUrbanDictionaryHalf.Width := ClientWidth div 2;
end;

procedure TMainForm.FormResize(Sender: TObject);
begin
  EnforceVideoPanelWidth;
  // FEATURE: "Lock video window with columns" - re-applies the dictionary /
  // AI tabs' layout (EnforceVideoPanelWidth just reset Urban's width).
  UpdateColumnsVideoHost(False);
end;

//------------------------------------------------------------------------------
// WordReference.com's own page layout puts ads in <td id="rightcolumn">
// on the right of the actual definition content, eating into the limited
// width of this tab. Confirmed via browser inspection on 2026-07-18.
// Hiding it directly by id is precise and lightweight; if WordReference
// ever restructures their page, this will simply stop having an effect
// (fail silently) rather than break anything. The "See also" sidebar
// (<td id="leftcolumn">) is left visible -- with the ads gone there's
// enough room for it to be genuinely useful instead of wasted space.

procedure TMainForm.EdgeBrowserWordReferenceNavigationCompleted(Sender: TCustomEdgeBrowser;
  IsSuccess: Boolean; WebErrorStatus: TOleEnum);
begin
  if IsSuccess then
  begin
    EdgeBrowserWordReference.ExecuteScript(
      'var el2 = document.getElementById(''rightcolumn''); if (el2) el2.style.display = ''none'';');
    HideCommonAdBanners(EdgeBrowserWordReference);
    InjectUniformScrollbarCSS(EdgeBrowserWordReference);
  end;
end;

//------------------------------------------------------------------------------
// Different sites style (or don't style) their own scrollbars, so the AI
// Assistant/Word Reference browser tabs looked visually inconsistent with
// each other. This forces the same slim, modern-looking scrollbar
// everywhere, purely cosmetic. Uses the standard WebKit/Chromium
// scrollbar pseudo-elements, supported since WebView2 is Chromium-based.

procedure TMainForm.InjectUniformScrollbarCSS(Browser: TCustomEdgeBrowser);
begin
  Browser.ExecuteScript(
    '(function(){' +
    '  var style = document.createElement(''style'');' +
    '  style.textContent = ' +
    '    ''::-webkit-scrollbar{width:10px;height:10px}'' + ' +
    '    ''::-webkit-scrollbar-track{background:transparent}'' + ' +
    '    ''::-webkit-scrollbar-thumb{background:#c1c1c1;border-radius:5px;' +
    '      border:2px solid transparent;background-clip:content-box}'' + ' +
    '    ''::-webkit-scrollbar-thumb:hover{background:#a8a8a8;background-clip:content-box}'';' +
    '  document.head.appendChild(style);' +
    '})();');
end;

//------------------------------------------------------------------------------
// Best-effort, NOT site-specific ad hider -- unlike the WordReference
// "rightcolumn" fix above (or below), this was not confirmed against any
// particular site's real DOM via browser inspection; wordreference.com
// blocks automated fetching outright, and glosbe.com's markup wasn't
// inspectable well enough to pin down its actual ad container. So instead
// this recognises the *general shape* ads tend to have: iframes loaded
// from well-known ad-network domains, elements carrying an "ad"/"ads"/
// "advert"/"sponsor"/"banner" id or class token (matched with token
// boundaries, e.g. ''top-ad-banner'' matches but ''header''/''gradient''/
// ''load'' do not), and Google's own "adsbygoogle" <ins> tag. Runs once
// immediately, then again via MutationObserver for a few seconds to also
// catch ad slots that get swapped in after the initial page paint (common
// with rotating banner ads). This will not be perfect, and a false
// positive (hiding something that only coincidentally matches) is
// possible, if rare. If it misses something, the reliable fix is a
// confirmed, page-specific selector like the WordReference one -- send an
// Inspect Element screenshot of the ad block and it can be added directly.

procedure TMainForm.HideCommonAdBanners(Browser: TCustomEdgeBrowser);
begin
  if not Assigned(Browser) then Exit;
  Browser.ExecuteScript(
    '(function(){' +
    '  var AD_TOKEN_RE = /(^|[-_])(ads?|advert|sponsor|banner)([-_]|$)/i;' +
    '  var AD_HOST_RE = /doubleclick\.net|googlesyndication\.com|adnxs\.com|criteo\.com|' +
    'taboola\.com|outbrain\.com|amazon-adsystem\.com|media\.net|pubmatic\.com|' +
    'rubiconproject\.com|casalemedia\.com|adsafeprotected\.com/i;' +
    '  function looksLikeAd(el) {' +
    '    if (!el || el.nodeType !== 1) return false;' +
    '    if (el.tagName === ''INS'' && (el.className || '''').indexOf(''adsbygoogle'') !== -1) return true;' +
    '    if (el.id && (AD_TOKEN_RE.test(el.id) || el.id.indexOf(''div-gpt-ad'') === 0)) return true;' +
    '    if (el.className && typeof el.className === ''string'') {' +
    '      var classes = el.className.split(/\s+/);' +
    '      for (var i = 0; i < classes.length; i++) { if (AD_TOKEN_RE.test(classes[i])) return true; }' +
    '    }' +
    '    if (el.tagName === ''IFRAME'' && el.src && AD_HOST_RE.test(el.src)) return true;' +
    '    return false;' +
    '  }' +
    '  function sweep(root) {' +
    '    var all = root.querySelectorAll(''div, section, aside, iframe, ins'');' +
    '    for (var i = 0; i < all.length; i++) { if (looksLikeAd(all[i])) all[i].style.display = ''none''; }' +
    '  }' +
    '  sweep(document);' +
    '  if (document.body) {' +
    '    var observer = new MutationObserver(function(){ sweep(document); });' +
    '    observer.observe(document.body, { childList: true, subtree: true });' +
    '    setTimeout(function(){ observer.disconnect(); }, 8000);' +
    '  }' +
    '})();');
end;

//------------------------------------------------------------------------------
// Real, network-level ad blocking for the WordReference/Glosbe tabs.
// HideCommonAdBanners above only hides ad elements with CSS *after* the
// page has already fetched them - by then WebView2's Chromium engine has
// already loaded each cross-origin ad iframe, and each one gets its own
// separate msedgewebview2.exe renderer process (Chromium site isolation).
// Testing showed these processes accumulating steadily over a session and
// never being released - the leading suspect for the "Out of system
// resources" investigation. Blocking the request itself, before it's ever
// sent, means that renderer process never gets created in the first place.
//
// Per WebView2's docs, filters must be registered with
// AddWebResourceRequestedFilter before the browser's first navigation, so
// this is called from the *CreateWebViewCompleted handlers below, before
// the first Navigate call.
//
// This list mirrors the ad-network hosts already recognised by
// HideCommonAdBanners's AD_HOST_RE, plus wildcarding for the full URL.
// If a new ad network shows up in testing, add its host here (not just to
// HideCommonAdBanners - the two lists are intentionally separate: this one
// blocks at the network level for known hosts, HideCommonAdBanners is a
// looser, best-effort visual fallback for anything this list misses).

const
  AdBlockHostFilters: array[0..10] of string = (
    '*doubleclick.net/*',
    '*googlesyndication.com/*',
    '*adnxs.com/*',
    '*criteo.com/*',
    '*taboola.com/*',
    '*outbrain.com/*',
    '*amazon-adsystem.com/*',
    '*media.net/*',
    '*pubmatic.com/*',
    '*rubiconproject.com/*',
    '*casalemedia.com/*'
  );

procedure TMainForm.RegisterAdBlockFilters(Browser: TCustomEdgeBrowser);
var
  I: Integer;
begin
  if not Assigned(Browser) or not Assigned(Browser.DefaultInterface) then Exit;
  for I := Low(AdBlockHostFilters) to High(AdBlockHostFilters) do
    Browser.AddWebResourceRequestedFilter(AdBlockHostFilters[I], COREWEBVIEW2_WEB_RESOURCE_CONTEXT_ALL);
  Browser.OnWebResourceRequested := EdgeBrowserAdBlockResourceRequested;
end;

// Because a filter was registered for each host above, WebView2 only ever
// raises this event for requests that already matched one of them - so
// there's no need to re-check the URL here, every request that reaches
// this handler is one we want blocked. Responding with an empty 403
// instead of leaving Args.Response unset is what actually stops the
// request; an unset Response lets it continue normally.

procedure TMainForm.EdgeBrowserAdBlockResourceRequested(Sender: TCustomEdgeBrowser;
  Args: TWebResourceRequestedEventArgs);
var
  Response: ICoreWebView2WebResourceResponse;
begin
  if not Assigned(Sender) or not Assigned(Sender.EnvironmentInterface) then Exit;
  if Succeeded(Sender.EnvironmentInterface.CreateWebResourceResponse(
       nil, 403, PWideChar(WideString('Blocked')), PWideChar(WideString('')), Response)) then
    Args.ArgsInterface.Set_Response(Response);
end;

//------------------------------------------------------------------------------
// TEdgeBrowser needs its WebView2 environment created (async) before
// Navigate is reliable. NavigateWordReference below is the single entry
// point every caller should use; it creates the WebView the first time
// it's needed and just navigates directly on every call after that.

procedure TMainForm.EdgeBrowserWordReferenceCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
begin
  if AResult = S_OK then
  begin
    RegisterAdBlockFilters(EdgeBrowserWordReference);
    EdgeBrowserWordReference.Navigate(FWordReferencePendingURL);
  end
  else
    MessageBoxW(Handle,
      PWideChar(WideString(
        'Could not start the embedded browser (WebView2) for Word Reference. ' +
        'Make sure the "Microsoft Edge WebView2 Runtime" is installed.')),
      PWideChar(WideString('Word Reference')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
end;

//------------------------------------------------------------------------------
// Blocks pop-ups/new windows requested by page content (typically ads via
// window.open() or target="_blank" links) instead of letting WebView2 spawn
// a whole separate browser window/process for them. Each blocked request
// would otherwise start its own additional msedgewebview2.exe process tree
// and GDI/USER window objects, silently accumulating over a long editing
// session - a suspected contributor to the "Out of system resources"
// investigation, since these popups are invisible and don't show up as
// extra VSS-owned GDI/USER objects when checked directly.

procedure TMainForm.EdgeBrowserWordReferenceNewWindowRequested(Sender: TCustomEdgeBrowser;
  Args: TNewWindowRequestedEventArgs);
begin
  Args.ArgsInterface.Set_Handled(1);
end;

//------------------------------------------------------------------------------
// Glosbe (glosbe.com) tab -- same shared-panel/single-browser approach as
// Word Reference above. No ad-blocking tweak here: unlike WordReference's
// "rightcolumn" fix, this hasn't been confirmed against Glosbe's actual
// page structure via browser inspection yet. If Glosbe's layout turns out
// to need similar cleanup, inspect the live page the same way and add an
// ExecuteScript call here, mirroring EdgeBrowserWordReferenceNavigationCompleted.

procedure TMainForm.EdgeBrowserGlosbeNavigationCompleted(Sender: TCustomEdgeBrowser;
  IsSuccess: Boolean; WebErrorStatus: TOleEnum);
begin
  if IsSuccess then
  begin
    HideCommonAdBanners(EdgeBrowserGlosbe);
    InjectUniformScrollbarCSS(EdgeBrowserGlosbe);
  end;
end;

// Same pop-up/new-window block as EdgeBrowserWordReferenceNewWindowRequested
// above - see that comment for the full rationale.
procedure TMainForm.EdgeBrowserGlosbeNewWindowRequested(Sender: TCustomEdgeBrowser;
  Args: TNewWindowRequestedEventArgs);
begin
  Args.ArgsInterface.Set_Handled(1);
end;

procedure TMainForm.EdgeBrowserGlosbeCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
begin
  if AResult = S_OK then
  begin
    RegisterAdBlockFilters(EdgeBrowserGlosbe);
    EdgeBrowserGlosbe.Navigate(FGlosbePendingURL);
  end
  else
    MessageBoxW(Handle,
      PWideChar(WideString(
        'Could not start the embedded browser (WebView2) for Glosbe. ' +
        'Make sure the "Microsoft Edge WebView2 Runtime" is installed.')),
      PWideChar(WideString('Glosbe')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
end;

procedure TMainForm.NavigateGlosbe(const URL: WideString);
begin
  FGlosbePendingURL := URL;
  if EdgeBrowserGlosbe.WebViewCreated then
    EdgeBrowserGlosbe.Navigate(URL)
  else
    EdgeBrowserGlosbe.CreateWebView;
end;

//------------------------------------------------------------------------------
// FEATURE: Merriam-Webster (merriam-webster.com) tab - an English
// monolingual dictionary (meanings, idioms, examples; the thesaurus is one
// click away inside the page). Same shared-panel/single-browser approach,
// pop-up block and ad blocking as the Glosbe tab above. Created in code
// rather than in main.dfm; its browser copies Glosbe's browser settings
// (same user data folder, so cookie consent etc. is shared). Enabled in
// Preferences > Dictionary ("Include Merriam-Webster", off by default).

procedure TMainForm.CreateMerriamWebsterTab;
begin
  TabSheetMerriamWebster := TTabSheet.Create(Self);
  TabSheetMerriamWebster.PageControl := PageControlMain;
  TabSheetMerriamWebster.Caption := 'Merriam-Webster';
  TabSheetMerriamWebster.TabVisible := False;
  TabSheetMerriamWebster.PageIndex := TabSheetUrbanDictionary.PageIndex + 1;

  PanelMerriamWebsterHalf := TPanel.Create(Self);
  PanelMerriamWebsterHalf.Parent := TabSheetMerriamWebster;
  PanelMerriamWebsterHalf.Align := alLeft;
  PanelMerriamWebsterHalf.BevelOuter := bvNone;
  PanelMerriamWebsterHalf.Caption := '';
  PanelMerriamWebsterHalf.ShowCaption := False;
  PanelMerriamWebsterHalf.Width := PanelGlosbeHalf.Width;

  // Same look as the other tabs' dividers (.dfm).
  SplitterMerriamWebsterHalf := TSplitter.Create(Self);
  SplitterMerriamWebsterHalf.Parent := TabSheetMerriamWebster;
  SplitterMerriamWebsterHalf.Align := alLeft;
  SplitterMerriamWebsterHalf.Left := PanelMerriamWebsterHalf.Left + PanelMerriamWebsterHalf.Width + 1;
  SplitterMerriamWebsterHalf.Width := 4;
  SplitterMerriamWebsterHalf.AutoSnap := False;
  SplitterMerriamWebsterHalf.ParentColor := False;
  SplitterMerriamWebsterHalf.Color := clSilver;
  SplitterMerriamWebsterHalf.MinSize := 300;
  SplitterMerriamWebsterHalf.ResizeStyle := rsUpdate;
  SplitterMerriamWebsterHalf.OnMoved := SplitterMerriamWebsterHalfMoved;

  EdgeBrowserMerriamWebster := TEdgeBrowser.Create(Self);
  EdgeBrowserMerriamWebster.AllowSingleSignOnUsingOSPrimaryAccount :=
    EdgeBrowserGlosbe.AllowSingleSignOnUsingOSPrimaryAccount;
  EdgeBrowserMerriamWebster.TargetCompatibleBrowserVersion :=
    EdgeBrowserGlosbe.TargetCompatibleBrowserVersion;
  EdgeBrowserMerriamWebster.UserDataFolder := EdgeBrowserGlosbe.UserDataFolder;
  EdgeBrowserMerriamWebster.Parent := PanelMerriamWebsterHalf;
  EdgeBrowserMerriamWebster.Align := alClient;
  EdgeBrowserMerriamWebster.OnCreateWebViewCompleted := EdgeBrowserMerriamWebsterCreateWebViewCompleted;
  EdgeBrowserMerriamWebster.OnNavigationCompleted := EdgeBrowserMerriamWebsterNavigationCompleted;
  EdgeBrowserMerriamWebster.OnNewWindowRequested := EdgeBrowserMerriamWebsterNewWindowRequested;
end;

procedure TMainForm.NavigateMerriamWebster(const Word : WideString);
var URL : WideString;
begin
  URL := 'https://www.merriam-webster.com/dictionary/' +
    StringReplace(Trim(LowerCase(Word)), ' ', '%20', [rfReplaceAll]);
  FMerriamWebsterPendingURL := URL;
  if EdgeBrowserMerriamWebster.WebViewCreated then
    EdgeBrowserMerriamWebster.Navigate(URL)
  else
    EdgeBrowserMerriamWebster.CreateWebView;
end;

procedure TMainForm.EdgeBrowserMerriamWebsterCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
begin
  if AResult = S_OK then
  begin
    RegisterAdBlockFilters(EdgeBrowserMerriamWebster);
    EdgeBrowserMerriamWebster.Navigate(FMerriamWebsterPendingURL);
  end
  else
    MessageBoxW(Handle,
      PWideChar(WideString(
        'Could not start the embedded browser (WebView2) for Merriam-Webster. ' +
        'Make sure the "Microsoft Edge WebView2 Runtime" is installed.')),
      PWideChar(WideString('Merriam-Webster')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
end;

procedure TMainForm.EdgeBrowserMerriamWebsterNavigationCompleted(Sender: TCustomEdgeBrowser;
  IsSuccess: Boolean; WebErrorStatus: TOleEnum);
begin
  if IsSuccess then
  begin
    HideCommonAdBanners(EdgeBrowserMerriamWebster);
    InjectUniformScrollbarCSS(EdgeBrowserMerriamWebster);
  end;
end;

// Same pop-up/new-window block as the Word Reference / Glosbe tabs.
procedure TMainForm.EdgeBrowserMerriamWebsterNewWindowRequested(Sender: TCustomEdgeBrowser;
  Args: TNewWindowRequestedEventArgs);
begin
  Args.ArgsInterface.Set_Handled(1);
end;

procedure TMainForm.SplitterMerriamWebsterHalfMoved(Sender: TObject);
begin
  SyncBrowserPanelWidth(PanelMerriamWebsterHalf.Width);
end;

//------------------------------------------------------------------------------

procedure TMainForm.NavigateWordReference(const URL: WideString);
begin
  FWordReferencePendingURL := URL;
  if EdgeBrowserWordReference.WebViewCreated then
    EdgeBrowserWordReference.Navigate(URL)
  else
    EdgeBrowserWordReference.CreateWebView;
end;

//------------------------------------------------------------------------------

procedure TMainForm.PanelVideoDblClick(Sender: TObject);
begin
  ActionDetachVideo.Execute;
end;

//------------------------------------------------------------------------------
// FEATURE: "Align VO to the cursor" - the same as "Align entries to the
// cursor" (ActionDelaySynchToCursor), but for the VO: click a point on the
// waveform, select a subtitle in the list, then this command. The first VO
// that belongs to that subtitle (the same one the VO field shows first) and
// every later VO move so that it starts at the cursor. The VO file itself
// is rewritten at once (user's choice): only the times change, everything
// else in the file stays byte-for-byte the same (encoding, text, ASS styles
// and fields). Undo/Redo: TUndoableVOShiftTask. The only place where VSS
// ever changes the VO.
// UI: the "Align entries" button in Quick & Smart Delay is split in two -
// "SUBS" (the existing one) and "VO" (same icon, same look).

// SUBS / VO buttons: the text sits this many px lower, the icon stays where
// it was. The gap between icon and text grows by this (Spacing), and the
// icon keeps the same number of its empty rows on top - with icon + text
// centred, the two cancel out for the icon and only the text moves down.
// Icon pixels aren't DPI-scaled, so neither is this.
const
  DELAY_BUTTON_TEXT_DROP = 2;

// Returns a copy of Source without the fully transparent (clFuchsia) rows
// above and below its drawing - used for the SUBS / VO button icons.
// KeepTopRows of the empty rows above are kept (at most as many as exist).
function CropTransparentRows(Source : TBitmap; KeepTopRows : Integer = 0) : TBitmap;
var
  x, y, FirstRow, LastRow : Integer;
  RowEmpty : Boolean;
begin
  Result := TBitmap.Create;
  FirstRow := -1;
  LastRow := -1;
  for y := 0 to Source.Height - 1 do
  begin
    RowEmpty := True;
    for x := 0 to Source.Width - 1 do
      if Source.Canvas.Pixels[x, y] <> clFuchsia then
      begin
        RowEmpty := False;
        Break;
      end;
    if not RowEmpty then
    begin
      if FirstRow = -1 then
        FirstRow := y;
      LastRow := y;
    end;
  end;
  if FirstRow = -1 then
  begin
    Result.Assign(Source); // nothing drawn - leave it as it is
    Exit;
  end;
  FirstRow := Max(0, FirstRow - KeepTopRows);
  Result.PixelFormat := Source.PixelFormat;
  Result.SetSize(Source.Width, LastRow - FirstRow + 1);
  Result.Canvas.CopyRect(Rect(0, 0, Result.Width, Result.Height), Source.Canvas,
    Rect(0, FirstRow, Source.Width, LastRow + 1));
end;

procedure TMainForm.CreateAlignVOControls;
var
  Gap, NewWidth, TopShift, ExtraHeight, Grow, SidePad, LeftEdge, RightEdge : Integer;
  PairCenter, CheckWidth, RefWidth : Integer;
  Cropped, MeasureBmp : TBitmap;
  Item : TTntMenuItem;

  // Pixels at 100% -> pixels at the current scale. Reference: the 48 px
  // wide button from the .dfm (already DPI-scaled), taken in RefWidth
  // before its width is changed below.
  function Scale(Pixels : Integer) : Integer;
  begin
    Result := MulDiv(Pixels, RefWidth, 48);
  end;

begin
  RefWidth := bttFastSmartWavCursor.Width;
  ActionAlignVOToCursor := TTntAction.Create(Self);
  ActionAlignVOToCursor.Name := 'ActionAlignVOToCursor'; // hotkeys are saved by name
  ActionAlignVOToCursor.Tag := 1;                         // => listed in Hotkeys
  ActionAlignVOToCursor.Category := 'Subtitles';
  ActionAlignVOToCursor.Caption := 'Shift all VO from current to cursor';
  ActionAlignVOToCursor.Hint :=
    'Align the VO to the cursor: the VO of the selected subtitle'#13#10 +
    'and all the following VO start at the cursor.'#13#10 +
    'The VO file is saved at once (Undo: Ctrl+Z).';
  ActionAlignVOToCursor.OnExecute := ActionAlignVOToCursorExecute;
  ActionAlignVOToCursor.ActionList := TntActionList1;

  // Menu: right after "Shift all subtitles from current to cursor".
  if Assigned(MenuItemSynchToCursor.Parent) then
  begin
    Item := TTntMenuItem.Create(Self);
    Item.GroupIndex := MenuItemSynchToCursor.GroupIndex;
    Item.Action := ActionAlignVOToCursor;
    MenuItemSynchToCursor.Parent.Insert(
      MenuItemSynchToCursor.Parent.IndexOf(MenuItemSynchToCursor) + 1, Item);
  end;

  // Split the existing 48 px button into two side-by-side buttons, SUBS and
  // VO, of exactly the same size. "SUBS" didn't fit in 27 px, so the whole
  // panel grows 12 px instead of squeezing the other buttons: the
  // "Positive shift delay" group (and its label) moves 12 px right, and so
  // does the Translation Memory panel on the right, keeping its gap. The
  // 8 shift buttons keep their size. Everything is DPI-scaled (Scale).
  Grow := Scale(12);
  PageQuickSmartSilentZonePanels.Width := PageQuickSmartSilentZonePanels.Width + Grow;
  PanelTMTools.Left := PanelTMTools.Left + Grow;
  LabelFastShiftDelayPositive.Left := LabelFastShiftDelayPositive.Left + Grow;
  bttFastMore100ms.Left := bttFastMore100ms.Left + Grow;
  bttFastMore200ms.Left := bttFastMore200ms.Left + Grow;
  bttFastMore50ms.Left := bttFastMore50ms.Left + Grow;
  bttFastMore10ms.Left := bttFastMore10ms.Left + Grow;

  // SUBS + VO fill the space between the two groups, 4 px from each.
  Gap := Max(1, Scale(2));
  SidePad := Scale(4);
  LeftEdge := bttFastLess100ms.Left + bttFastLess100ms.Width + SidePad;
  RightEdge := bttFastMore100ms.Left - SidePad;
  NewWidth := (RightEdge - LeftEdge - Gap) div 2;
  // The buttons grow 3 px (1 up, 2 down - the "All subs" checkbox below
  // still keeps a 2 px gap), so icon + text have some room.
  TopShift := Scale(1);
  ExtraHeight := Scale(3);

  // Same font for both (bold, smaller than the form's: 8/11 of it), and
  // both captions in capitals ("SUBS", "VO") so they look alike.
  bttFastSmartWavCursor.Left := LeftEdge;
  bttFastSmartWavCursor.Top := bttFastSmartWavCursor.Top - TopShift;
  bttFastSmartWavCursor.Height := bttFastSmartWavCursor.Height + ExtraHeight;
  bttFastSmartWavCursor.Width := NewWidth;
  bttFastSmartWavCursor.Caption := 'SUBS';
  bttFastSmartWavCursor.Layout := blGlyphTop;
  bttFastSmartWavCursor.Spacing := DELAY_BUTTON_TEXT_DROP;
  bttFastSmartWavCursor.Margin := -1;
  bttFastSmartWavCursor.Font.Style := [fsBold];
  bttFastSmartWavCursor.Font.Height := MulDiv(bttFastSmartWavCursor.Font.Height, 8, 11);

  bttFastSmartWavCursorVO := TSpeedButton.Create(Self);
  bttFastSmartWavCursorVO.Parent := bttFastSmartWavCursor.Parent;
  bttFastSmartWavCursorVO.SetBounds(bttFastSmartWavCursor.Left + NewWidth + Gap,
    bttFastSmartWavCursor.Top, NewWidth, bttFastSmartWavCursor.Height);
  bttFastSmartWavCursorVO.Action := ActionAlignVOToCursor;
  bttFastSmartWavCursorVO.Caption := 'VO';
  bttFastSmartWavCursorVO.ShowHint := True;
  bttFastSmartWavCursorVO.Layout := blGlyphTop;
  bttFastSmartWavCursorVO.Spacing := DELAY_BUTTON_TEXT_DROP;
  bttFastSmartWavCursorVO.Margin := -1;
  bttFastSmartWavCursorVO.Font.Assign(bttFastSmartWavCursor.Font);

  // The 16x16 icon has 3 empty rows above and 3 below its lines, and those
  // empty rows pushed the text down onto the bottom edge. Both buttons get
  // the icon without them (see CropTransparentRows), so - centred - icon
  // and text sit higher, with room below the text. The untouched 16x16
  // icon is kept first in FDelayIconOriginal: SetDelayIconForTheme needs it
  // for ImageList1 (which must stay 16x16) and crops its own copies for the
  // two buttons.
  if not Assigned(FDelayIconOriginal) then
  begin
    FDelayIconOriginal := TBitmap.Create;
    FDelayIconOriginal.Assign(bttFastSmartWavCursor.Glyph);
  end;
  Cropped := CropTransparentRows(bttFastSmartWavCursor.Glyph, DELAY_BUTTON_TEXT_DROP);
  try
    bttFastSmartWavCursor.Glyph.Assign(Cropped);
    bttFastSmartWavCursorVO.Glyph.Assign(Cropped);
  finally
    Cropped.Free;
  end;

  // "All subs" (box + text, as one) centred under the SUBS + VO pair. Its
  // width is made to fit the text exactly: box (13 px) + gap (4 px) + text.
  MeasureBmp := TBitmap.Create;
  try
    MeasureBmp.Canvas.Font.Assign(chkFastSmartWavCursor.Font);
    CheckWidth := Scale(17) + MeasureBmp.Canvas.TextWidth(chkFastSmartWavCursor.Caption) + Scale(2);
  finally
    MeasureBmp.Free;
  end;
  PairCenter := (bttFastSmartWavCursor.Left +
    bttFastSmartWavCursorVO.Left + bttFastSmartWavCursorVO.Width) div 2;
  chkFastSmartWavCursor.SetBounds(PairCenter - CheckWidth div 2,
    chkFastSmartWavCursor.Top, CheckWidth, chkFastSmartWavCursor.Height);

  // FIX: EnableControl(False) runs at startup BEFORE this button exists,
  // so VO came up enabled while the rest of the panel was greyed out.
  // Start from the same state as SUBS (EnableControl keeps both in step
  // from now on).
  ActionAlignVOToCursor.Enabled := bttFastSmartWavCursor.Enabled;
  bttFastSmartWavCursorVO.Enabled := bttFastSmartWavCursor.Enabled;
end;
//------------------------------------------------------------------------------

procedure TMainForm.ActionAlignVOToCursorExecute(Sender : TObject);
var
  NodeData : PTreeData;
  i, FirstVO, CursorPos, VOStart, DelayMs : Integer;
  OldBytes, NewBytes : TBytes;
  ErrorMsg : WideString;
  Task : TUndoableVOShiftTask;
begin
  if not Assigned(vtvSubsList.FocusedNode) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('Please select a subtitle in the list first.')),
      PWideChar(WideString('Align VO to the cursor')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;
  if (CurrentProject.SubtitlesVO = '') or (not WideFileExists(CurrentProject.SubtitlesVO)) or
     (WAVDisplayer.RangeListVO.Count = 0) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('No VO file is loaded in this project.')),
      PWideChar(WideString('Align VO to the cursor')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;

  // The first VO that belongs to the selected subtitle - the same rule the
  // VO field uses (GetVOText: first VO ending at/after the subtitle start).
  NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
  FirstVO := -1;
  for i := 0 to WAVDisplayer.RangeListVO.Count - 1 do
    if (WAVDisplayer.RangeListVO[i].StopTime >= NodeData.Range.StartTime) then
    begin
      FirstVO := i;
      Break;
    end;
  if (FirstVO = -1) then
  begin
    MessageBoxW(Handle, PWideChar(WideString('There is no VO at or after the selected subtitle.')),
      PWideChar(WideString('Align VO to the cursor')), MB_OK or MB_ICONINFORMATION);
    Exit;
  end;

  VOStart := WAVDisplayer.RangeListVO[FirstVO].StartTime;
  CursorPos := WAVDisplayer.GetCursorPos;
  DelayMs := CursorPos - VOStart;
  if (DelayMs = 0) then
    Exit;

  if not BuildShiftedVOFile(CurrentProject.SubtitlesVO, VOStart, DelayMs,
    OldBytes, NewBytes, ErrorMsg) then
  begin
    MessageBoxW(Handle, PWideChar(ErrorMsg),
      PWideChar(WideString('Align VO to the cursor')), MB_OK or MB_ICONWARNING);
    Exit;
  end;

  Task := TUndoableVOShiftTask.Create(CurrentProject.SubtitlesVO, OldBytes, NewBytes);
  Task.DoTask;
  if Task.Succeeded then
    PushUndoableTask(Task)
  else
    Task.Free;
end;

//------------------------------------------------------------------------------

// Builds the shifted VO file: every VO entry starting at or after
// FromTimeMs is moved by DelayMs (start and end). Works on the file's own
// text, line by line, changing only the time stamps - so nothing else in
// the file changes. 8-bit files (ANSI, UTF-8 with or without BOM) are
// handled byte by byte (times are plain ASCII); UTF-16 files (with BOM)
// are decoded and encoded back the same way.
function TMainForm.BuildShiftedVOFile(const Filename : WideString; FromTimeMs, DelayMs : Integer;
  out OldBytes, NewBytes : TBytes; out ErrorMsg : WideString) : Boolean;
type
  TVOFileKind = (vfkSRT, vfkSSA);
var
  FS : TFileStream;
  Kind : TVOFileKind;
  Encoding : TEncoding;
  PreambleLen, i, j, P, LineStart, ShiftedCount : Integer;
  S, Line, Ending, OutText, Section : string;
  Fields : TStringList;
  StartField, EndField : Integer;
  NegativeFound : Boolean;

  // --- 8-bit <-> string, one char per byte (exact round trip)
  function BytesToRawString(const B : TBytes; From : Integer) : string;
  var k : Integer;
  begin
    SetLength(Result, Length(B) - From);
    for k := From to Length(B) - 1 do
      Result[k - From + 1] := Char(B[k]);
  end;

  function RawStringToBytes(const Str : string) : TBytes;
  var k : Integer;
  begin
    SetLength(Result, Length(Str));
    for k := 1 to Length(Str) do
      Result[k - 1] := Byte(Ord(Str[k]));
  end;

  // --- SRT time "hh:mm:ss,mmm" (or '.'); Ms = -1 if not a time
  function ParseSRTTime(const T : string; out Sep : Char) : Integer;
  var a, b, c, d, k, n : Integer;
      Parts : array[0..3] of string;
  begin
    Result := -1;
    Sep := ',';
    n := 0;
    Parts[0] := ''; Parts[1] := ''; Parts[2] := ''; Parts[3] := '';
    for k := 1 to Length(T) do
    begin
      if CharInSet(T[k], ['0'..'9']) then
        Parts[n] := Parts[n] + T[k]
      else if (T[k] = ':') and (n < 2) then
        Inc(n)
      else if CharInSet(T[k], [',', '.']) and (n = 2) then
      begin
        Sep := T[k];
        Inc(n);
      end
      else
        Exit;
    end;
    if (n <> 3) or (Parts[0] = '') or (Parts[1] = '') or (Parts[2] = '') or (Parts[3] = '') then
      Exit;
    if (Length(Parts[0]) > 4) or (Length(Parts[1]) > 2) or (Length(Parts[2]) > 2) then
      Exit;
    a := StrToIntDef(Parts[0], -1); b := StrToIntDef(Parts[1], -1);
    c := StrToIntDef(Parts[2], -1);
    d := StrToIntDef(Copy(Parts[3], 1, 3), -1);
    if (a < 0) or (b < 0) or (c < 0) or (d < 0) then
      Exit;
    // fraction: "5" = 500 ms, "50" = 500 ms, "500" = 500 ms
    case Length(Parts[3]) of
      1 : d := d * 100;
      2 : d := d * 10;
    end;
    Result := ((a * 60 + b) * 60 + c) * 1000 + d;
  end;

  function FormatSRTTime(Ms : Integer; Sep : Char) : string;
  begin
    Result := Format('%.2d:%.2d:%.2d%s%.3d',
      [Ms div 3600000, (Ms div 60000) mod 60, (Ms div 1000) mod 60, Sep, Ms mod 1000]);
  end;

  // --- SSA/ASS time "h:mm:ss.cc"; -1 if not a time
  function ParseSSATime(const T : string) : Integer;
  var Dummy : Char;
      Ms : Integer;
  begin
    // Same shape as SRT, with '.' and centiseconds - reuse the parser.
    Ms := ParseSRTTime(Trim(T), Dummy);
    Result := Ms;
  end;

  function FormatSSATime(Ms : Integer) : string;
  var Cs : Integer;
  begin
    Cs := (Ms + 5) div 10; // to centiseconds
    Result := Format('%d:%.2d:%.2d.%.2d',
      [Cs div 360000, (Cs div 6000) mod 60, (Cs div 100) mod 60, Cs mod 100]);
  end;

  // Replaces the trimmed content of a field, keeping its spaces around.
  function ReplaceTrimmed(const Field, NewValue : string) : string;
  var L, R : Integer;
  begin
    L := 1;
    while (L <= Length(Field)) and (Field[L] = ' ') do Inc(L);
    R := Length(Field);
    while (R >= L) and (Field[R] = ' ') do Dec(R);
    Result := Copy(Field, 1, L - 1) + NewValue + Copy(Field, R + 1, MaxInt);
  end;

  // SRT: "start --> stop [anything after]". Returns the new line, or the
  // same line when it isn't a time line / isn't shifted.
  function ShiftSRTLine(const L : string) : string;
  var Arrow, k, StartMs, StopMs : Integer;
      LeftPart, RightPart, Tok, Rest : string;
      Sep1, Sep2 : Char;
  begin
    Result := L;
    Arrow := Pos('-->', L);
    if (Arrow = 0) then
      Exit;
    LeftPart := Copy(L, 1, Arrow - 1);
    RightPart := Copy(L, Arrow + 3, MaxInt);
    StartMs := ParseSRTTime(Trim(LeftPart), Sep1);
    // first token of the right part = stop time, the rest is kept as is
    k := 1;
    while (k <= Length(RightPart)) and (RightPart[k] = ' ') do Inc(k);
    Tok := '';
    while (k <= Length(RightPart)) and (RightPart[k] <> ' ') do
    begin
      Tok := Tok + RightPart[k];
      Inc(k);
    end;
    Rest := Copy(RightPart, k, MaxInt);
    StopMs := ParseSRTTime(Tok, Sep2);
    if (StartMs < 0) or (StopMs < 0) or (StartMs < FromTimeMs) then
      Exit;
    if (StartMs + DelayMs < 0) then
    begin
      NegativeFound := True;
      raise Exception.Create('negative');
    end;
    Result := ReplaceTrimmed(LeftPart, FormatSRTTime(StartMs + DelayMs, Sep1)) + '-->' +
      Copy(RightPart, 1, Length(RightPart) - Length(Rest) - Length(Tok)) +
      FormatSRTTime(StopMs + DelayMs, Sep2) + Rest;
    Inc(ShiftedCount);
  end;

  // SSA/ASS: "Dialogue: field,field,..." - only the Start/End fields.
  function ShiftSSALine(const L : string) : string;
  var Body : string;
      Parts : TStringList;
      k, c, Need, StartMs, StopMs : Integer;
      Last : string;
  begin
    Result := L;
    if not StartsText('Dialogue:', L) then
      Exit;
    Body := Copy(L, Length('Dialogue:') + 1, MaxInt);
    Need := Max(StartField, EndField) + 1;
    Parts := TStringList.Create;
    try
      // split only the first Need fields; the rest (incl. Text, which may
      // hold commas) stays untouched in Last
      Last := Body;
      for c := 1 to Need do
      begin
        k := Pos(',', Last);
        if (k = 0) then
          Exit; // malformed line: leave it alone
        Parts.Add(Copy(Last, 1, k - 1));
        Delete(Last, 1, k);
      end;
      StartMs := ParseSSATime(Parts[StartField]);
      StopMs := ParseSSATime(Parts[EndField]);
      if (StartMs < 0) or (StopMs < 0) or (StartMs < FromTimeMs) then
        Exit;
      if (StartMs + DelayMs < 0) then
      begin
        NegativeFound := True;
        raise Exception.Create('negative');
      end;
      Parts[StartField] := ReplaceTrimmed(Parts[StartField], FormatSSATime(StartMs + DelayMs));
      Parts[EndField] := ReplaceTrimmed(Parts[EndField], FormatSSATime(StopMs + DelayMs));
      Result := 'Dialogue:';
      for c := 0 to Parts.Count - 1 do
        Result := Result + Parts[c] + ',';
      Result := Result + Last;
      Inc(ShiftedCount);
    finally
      Parts.Free;
    end;
  end;

begin
  Result := False;
  ErrorMsg := '';
  SetLength(OldBytes, 0);
  SetLength(NewBytes, 0);
  ShiftedCount := 0;
  NegativeFound := False;

  if SameText(WideExtractFileExt(Filename), '.srt') then
    Kind := vfkSRT
  else if SameText(WideExtractFileExt(Filename), '.ass') or
          SameText(WideExtractFileExt(Filename), '.ssa') then
    Kind := vfkSSA
  else
  begin
    ErrorMsg := 'Only SRT, ASS and SSA VO files can be shifted.';
    Exit;
  end;

  try
    FS := TFileStream.Create(Filename, fmOpenRead or fmShareDenyWrite);
    try
      SetLength(OldBytes, FS.Size);
      if (FS.Size > 0) then
        FS.ReadBuffer(OldBytes[0], FS.Size);
    finally
      FS.Free;
    end;
  except
    on E : Exception do
    begin
      ErrorMsg := 'Could not read the VO file:'#13#10 + Filename + #13#10#13#10 + E.Message;
      Exit;
    end;
  end;

  // Encoding: UTF-16 (with BOM) is decoded; everything else is handled
  // one byte = one char, which keeps ANSI/UTF-8 bytes exactly as they are.
  Encoding := nil;
  PreambleLen := 0;
  if (Length(OldBytes) >= 2) and (OldBytes[0] = $FF) and (OldBytes[1] = $FE) then
    Encoding := TEncoding.Unicode
  else if (Length(OldBytes) >= 2) and (OldBytes[0] = $FE) and (OldBytes[1] = $FF) then
    Encoding := TEncoding.BigEndianUnicode;
  if Assigned(Encoding) then
  begin
    PreambleLen := 2;
    S := Encoding.GetString(OldBytes, 2, Length(OldBytes) - 2);
  end
  else
    S := BytesToRawString(OldBytes, 0);

  // Default ASS/SSA field positions, overridden by the [Events] Format line.
  StartField := 1;
  EndField := 2;
  Section := '';

  OutText := '';
  try
    LineStart := 1;
    while (LineStart <= Length(S)) do
    begin
      P := LineStart;
      while (P <= Length(S)) and (S[P] <> #10) do Inc(P);
      // P = position of #10 (or past the end)
      Line := Copy(S, LineStart, P - LineStart);
      Ending := '';
      if (Length(Line) > 0) and (Line[Length(Line)] = #13) then
      begin
        Delete(Line, Length(Line), 1);
        Ending := #13;
      end;
      if (P <= Length(S)) then
        Ending := Ending + #10;

      if (Kind = vfkSRT) then
        Line := ShiftSRTLine(Line)
      else
      begin
        if StartsText('[', Trim(Line)) then
          Section := LowerCase(Trim(Line))
        else if (Section = '[events]') and StartsText('Format:', Trim(Line)) then
        begin
          Fields := TStringList.Create;
          try
            Fields.StrictDelimiter := True;
            Fields.Delimiter := ',';
            Fields.DelimitedText := Copy(Trim(Line), Length('Format:') + 1, MaxInt);
            for j := 0 to Fields.Count - 1 do
            begin
              if SameText(Trim(Fields[j]), 'Start') then StartField := j;
              if SameText(Trim(Fields[j]), 'End') then EndField := j;
            end;
          finally
            Fields.Free;
          end;
        end
        else if (Section = '[events]') then
          Line := ShiftSSALine(Line);
      end;

      OutText := OutText + Line + Ending;
      LineStart := P + 1;
    end;
  except
    on E : Exception do
    begin
      if NegativeFound then
        ErrorMsg := 'The VO can''t be moved that far back: a VO line would start before 0:00:00.'
      else
        ErrorMsg := 'Could not process the VO file:'#13#10 + Filename + #13#10#13#10 + E.Message;
      Exit;
    end;
  end;

  if (ShiftedCount = 0) then
  begin
    ErrorMsg := 'No VO line to move was found in the VO file.';
    Exit;
  end;

  if Assigned(Encoding) then
  begin
    NewBytes := Encoding.GetBytes(OutText);
    SetLength(NewBytes, Length(NewBytes) + PreambleLen);
    Move(NewBytes[0], NewBytes[PreambleLen], Length(NewBytes) - PreambleLen);
    NewBytes[0] := OldBytes[0];
    NewBytes[1] := OldBytes[1];
  end
  else
    NewBytes := RawStringToBytes(OutText);

  Result := True;
end;

//------------------------------------------------------------------------------

// Writes the VO file and reloads the VO. Refuses (with a message) when the
// file on disk is no longer what VSS expects - e.g. it was edited outside
// VSS since - so an Undo/Redo never overwrites someone else's changes.
function TMainForm.WriteVOFileBytes(const Filename : WideString;
  const ExpectedBytes, NewBytes : TBytes) : Boolean;
var
  FS : TFileStream;
  Current : TBytes;
  Same : Boolean;
begin
  Result := False;
  try
    FS := TFileStream.Create(Filename, fmOpenRead or fmShareDenyWrite);
    try
      SetLength(Current, FS.Size);
      if (FS.Size > 0) then
        FS.ReadBuffer(Current[0], FS.Size);
    finally
      FS.Free;
    end;
    Same := (Length(Current) = Length(ExpectedBytes)) and
      ((Length(Current) = 0) or CompareMem(@Current[0], @ExpectedBytes[0], Length(Current)));
    if not Same then
    begin
      MessageBoxW(Handle, PWideChar(WideString(
        'The VO file was changed outside VisualSubSync, so it was not modified:'#13#10 + Filename)),
        PWideChar(WideString('Align VO to the cursor')), MB_OK or MB_ICONWARNING);
      Exit;
    end;

    FS := TFileStream.Create(Filename, fmCreate);
    try
      if (Length(NewBytes) > 0) then
        FS.WriteBuffer(NewBytes[0], Length(NewBytes));
    finally
      FS.Free;
    end;
  except
    on E : Exception do
    begin
      MessageBoxW(Handle, PWideChar(WideString(
        'Could not save the VO file:'#13#10 + Filename + #13#10#13#10 + E.Message)),
        PWideChar(WideString('Align VO to the cursor')), MB_OK or MB_ICONWARNING);
      Exit;
    end;
  end;

  // Reload the VO from the file just written (waveform, VO column, VO field).
  LoadVO(Filename);
  WAVDisplayer.UpdateView([uvfRange]);
  Result := True;
end;

//------------------------------------------------------------------------------
// FEATURE: "Lock video window with columns".
// A third place for the video, next to the two that already existed (docked
// right of the waveform = PanelVideo, and detached = DetachedVideoForm):
// inside the main window, right of the subtitle list, at the list's height.
// - Its own panel + divider, created here in code, always live in whichever
//   panel currently holds vtvSubsList, so they follow the list on "Swap
//   subtitles list" (see SwapSubList).
// - Width rules (GetColumnsVideoWidthRange): the video is between 1/4 and
//   1/2 of the row, and it also takes any empty space right of the last
//   visible column (this last rule wins over the 1/2 limit).
// - Divider position: global, ini [Windows] ColumnsVideoPanel_Width.
//   The mode itself: per project, VideoInColumns in the project file
//   (missing in old projects => False => the video is where it always was).
// - Switched from the View menu, the video's right-click menu (docked,
//   columns and detached video) and LoadProject. Double click on the video
//   still means Detach, as it always did.

procedure TMainForm.CreateVideoInColumnsControls;
var ColumnsPanel : TColumnsVideoPanel;
    ViewMenu : TMenuItem;
begin
  FVideoInColumns := False;
  FSubsListMinWidth := vtvSubsList.Constraints.MinWidth;

  // Hidden helper window (not a VCL control, so VCL never re-creates it).
  // The video waits here while the columns panel's window is re-created.
  FVideoParkingWnd := Classes.AllocateHWnd(nil);

  ColumnsPanel := TColumnsVideoPanel.Create(Self);
  ColumnsPanel.Visible := False;
  ColumnsPanel.Align := alRight;
  ColumnsPanel.Width := 200;
  ColumnsPanel.BevelOuter := bvNone;
  ColumnsPanel.Caption := '';
  ColumnsPanel.ShowCaption := False;
  // Same look as PanelVideo (.dfm): black, not touched by the VCL Styles.
  ColumnsPanel.Color := clBlack;
  ColumnsPanel.ParentBackground := False;
  ColumnsPanel.FullRepaint := False;
  ColumnsPanel.StyleElements := [];
  ColumnsPanel.OnDblClick := PanelVideoDblClick;
  ColumnsPanel.OnBeforeDestroyWnd := PanelVideoColumnsBeforeDestroyWnd;
  ColumnsPanel.OnAfterCreateWnd := PanelVideoColumnsAfterCreateWnd;
  ColumnsPanel.Parent := vtvSubsList.Parent;
  PanelVideoColumns := ColumnsPanel;

  // Same look as SplitterWAVDisplay_Video (.dfm).
  SplitterVideoColumns := TSplitter.Create(Self);
  SplitterVideoColumns.Visible := False;
  SplitterVideoColumns.Align := alRight;
  SplitterVideoColumns.Width := SplitterWAVDisplay_Video.Width;
  SplitterVideoColumns.AutoSnap := False;
  SplitterVideoColumns.MinSize := 30;
  SplitterVideoColumns.ResizeStyle := rsUpdate;
  SplitterVideoColumns.ParentColor := False;
  SplitterVideoColumns.Color := SplitterWAVDisplay_Video.Color;
  SplitterVideoColumns.OnCanResize := SplitterVideoColumnsCanResize;
  SplitterVideoColumns.OnMoved := SplitterVideoColumnsMoved;
  SplitterVideoColumns.Parent := vtvSubsList.Parent;

  // Right-click menu of the video, docked or locked with the columns
  // (the detached window has its own, see DetachedVideoFormUnit).
  VideoPanelsPopupMenu := TTntPopupMenu.Create(Self);
  VideoPanelsPopupMenu.OnPopup := VideoPanelsPopupMenuPopup;
  pmiVideoPanelsLockInColumns := TTntMenuItem.Create(VideoPanelsPopupMenu);
  pmiVideoPanelsLockInColumns.Caption := 'Lock video window with columns';
  pmiVideoPanelsLockInColumns.OnClick := MenuItemVideoInColumnsClick;
  VideoPanelsPopupMenu.Items.Add(pmiVideoPanelsLockInColumns);
  PanelVideo.PopupMenu := VideoPanelsPopupMenu;
  PanelVideoColumns.PopupMenu := VideoPanelsPopupMenu;

  // View menu, right after "Detach video window". Same GroupIndex as that
  // item, so the menu's GroupIndex order check is always satisfied.
  MenuItemVideoInColumns := TTntMenuItem.Create(Self);
  MenuItemVideoInColumns.Caption := 'Lock video window with columns';
  MenuItemVideoInColumns.GroupIndex := MenuItemDetachVideoWindow.GroupIndex;
  MenuItemVideoInColumns.OnClick := MenuItemVideoInColumnsClick;
  ViewMenu := MenuItemDetachVideoWindow.Parent;
  if Assigned(ViewMenu) then
    ViewMenu.Insert(ViewMenu.IndexOf(MenuItemDetachVideoWindow) + 1, MenuItemVideoInColumns);

  // Recompute the video's width whenever the room around the list changes.
  PanelMiddle.OnResize := SubsListParentResize;
  PanelBottom.OnResize := SubsListParentResize;
  vtvSubsList.OnColumnResize := vtvSubsListColumnResize;
  // Size/position of the video changed => same in the dictionary / AI tabs.
  PanelVideoColumns.OnResize := PanelVideoColumnsResize;

  CreateTabVideoPanels;

  UpdateVideoInColumnsMenus;
end;

//------------------------------------------------------------------------------
// FEATURE: "Lock video window with columns" - the video in the dictionary /
// AI tabs. Those tabs have the dictionary/AI on the left and an empty right
// part (Urban Dictionary: no divider). Each one gets its own video panel,
// placed at exactly the same position and size as the video next to the
// list, so switching tabs doesn't move or resize the video at all. The left
// part reaches the main tab's divider, and the tab's own divider can't be
// dragged meanwhile (the main tab decides). The user's own browser width is
// put back when the mode ends - see RestoreTabsVideoLayout.
// TheFreeDictionary (full width, no longer offered in Preferences) is left
// as it is: no video there.

procedure TMainForm.CreateTabVideoPanels;
var i, j : Integer;
    TabPanel : TColumnsVideoPanel;
begin
  FTabVideoSheets[0] := TabSheetWordReference;
  FTabVideoLeftPanels[0] := PanelWordReferenceHalf;
  FTabVideoSheets[1] := TabSheetGlosbe;
  FTabVideoLeftPanels[1] := PanelGlosbeHalf;
  FTabVideoSheets[2] := TabSheetUrbanDictionary;
  FTabVideoLeftPanels[2] := PanelUrbanDictionaryHalf;
  FTabVideoSheets[3] := TabSheetChatAPI;
  FTabVideoLeftPanels[3] := PanelChatAPIHalf;
  FTabVideoSheets[4] := TabSheetChatAI;
  FTabVideoLeftPanels[4] := PanelChatAIHalf;
  FTabVideoSheets[5] := TabSheetMerriamWebster;
  FTabVideoLeftPanels[5] := PanelMerriamWebsterHalf;

  for i := 0 to High(FTabVideoSheets) do
  begin
    // The tabs' dividers have no field in TMainForm - find them in the tab.
    FTabVideoSplitters[i] := nil;
    for j := 0 to FTabVideoSheets[i].ControlCount - 1 do
      if (FTabVideoSheets[i].Controls[j] is TSplitter) then
      begin
        FTabVideoSplitters[i] := TSplitter(FTabVideoSheets[i].Controls[j]);
        Break;
      end;

    TabPanel := TColumnsVideoPanel.Create(Self);
    TabPanel.Visible := False;
    TabPanel.Align := alNone;
    TabPanel.SetBounds(0, 0, 200, 150);
    TabPanel.BevelOuter := bvNone;
    TabPanel.Caption := '';
    TabPanel.ShowCaption := False;
    TabPanel.Color := clBlack;
    TabPanel.ParentBackground := False;
    TabPanel.FullRepaint := False;
    TabPanel.StyleElements := [];
    TabPanel.OnDblClick := PanelVideoDblClick;
    TabPanel.PopupMenu := VideoPanelsPopupMenu;
    TabPanel.OnBeforeDestroyWnd := PanelVideoColumnsBeforeDestroyWnd;
    TabPanel.OnAfterCreateWnd := PanelVideoColumnsAfterCreateWnd;
    TabPanel.Parent := FTabVideoSheets[i];
    FTabVideoPanels[i] := TabPanel;
  end;
  FTabsVideoLayoutApplied := False;
end;

//------------------------------------------------------------------------------

// Where the video next to the list is, in TabSheetSub's coordinates. All the
// tab sheets of PageControlMain share the same area, so the same rectangle
// puts the video at the same place on screen in any tab. (PanelMiddle and
// PanelBottom have no bevel/border, so Left/Top add up directly.)
function TMainForm.GetColumnsVideoRectInTab : TRect;
var Ctrl : TControl;
    X, Y : Integer;
begin
  X := PanelVideoColumns.Left;
  Y := PanelVideoColumns.Top;
  Ctrl := PanelVideoColumns.Parent;
  while Assigned(Ctrl) and (Ctrl <> TabSheetSub) do
  begin
    Inc(X, Ctrl.Left);
    Inc(Y, Ctrl.Top);
    Ctrl := Ctrl.Parent;
  end;
  Result := Rect(X, Y, X + PanelVideoColumns.Width, Y + PanelVideoColumns.Height);
end;

//------------------------------------------------------------------------------

// Central place that decides where the video goes while it is locked with
// the columns: next to the list (Subtitle tab and any other tab), or the
// video panel of the dictionary / AI tab that is open. Also lays those tabs
// out. Safe to call any time, in any mode.
// ForceHandle = False: only (re)bind to a panel whose window already exists
// (used from resize events, where creating a window could interfere with a
// re-parenting in progress - TColumnsVideoPanel's hook binds it later).
procedure TMainForm.UpdateColumnsVideoHost(ForceHandle : Boolean);
var i, LeftWidth, GapWidth : Integer;
    R : TRect;
    Host : TPanel;
begin
  // FIX: resize events still arrive while the main window is being
  // destroyed (on exit), after FormDestroy has freed VideoRenderer and
  // while these panels are being freed - nothing to lay out then.
  if (csDestroying in ComponentState) or (not Assigned(VideoRenderer)) or
     (not Assigned(PanelVideoColumns)) then
    Exit;

  if FVideoInColumns and PanelVideoColumns.Visible then
  begin
    if not FTabsVideoLayoutApplied then
    begin
      FSavedBrowserPanelWidth := PanelGlosbeHalf.Width;
      FTabsVideoLayoutApplied := True;
    end;
    R := GetColumnsVideoRectInTab;
    for i := 0 to High(FTabVideoPanels) do
    begin
      if Assigned(FTabVideoSplitters[i]) then
      begin
        GapWidth := FTabVideoSplitters[i].Width;
        FTabVideoSplitters[i].Enabled := False; // the main tab decides
      end
      else
        GapWidth := SplitterVideoColumns.Width;
      LeftWidth := R.Left - GapWidth;
      if (LeftWidth < 0) then
        LeftWidth := 0;
      if (FTabVideoLeftPanels[i].Width <> LeftWidth) then
        FTabVideoLeftPanels[i].Width := LeftWidth;
      FTabVideoPanels[i].BoundsRect := R;
      FTabVideoPanels[i].Visible := True;
    end;
  end
  else
    RestoreTabsVideoLayout;

  if not FVideoInColumns then
  begin
    FVideoBoundPanel := nil;
    FColumnsVideoWnd := 0; // the video is somewhere else now
    Exit;
  end;

  Host := PanelVideoColumns;
  if PanelVideoColumns.Visible then
    for i := 0 to High(FTabVideoSheets) do
      if (PageControlMain.ActivePage = FTabVideoSheets[i]) then
        Host := FTabVideoPanels[i];

  FVideoBoundPanel := Host;
  if VideoRenderer.IsOpen and (ForceHandle or Host.HandleAllocated) then
    BindColumnsVideoWindow(Host.Handle);
end;

//------------------------------------------------------------------------------

// FIX: moving the video to another window (another tab, Swap, theme change)
// goes through TDShowRenderer.SetDisplayWindow, which hides the video first
// and lets DirectShow show it again only when playback starts/resumes. With
// the video stopped (the usual case when switching tabs) it stayed hidden:
// all black. So when the window really changes and the video is stopped,
// the current frame is drawn again, at the very same time position - the
// same ShowImageAt that "Show frame at cursor" uses. Playing/paused video
// isn't touched (SetDisplayWindow already resumes it, which shows it).
procedure TMainForm.BindColumnsVideoWindow(Wnd : HWND);
var RedrawFrame : Boolean;
begin
  if (Wnd = 0) or (not VideoRenderer.IsOpen) then
    Exit;
  RedrawFrame := (Wnd <> FColumnsVideoWnd) and (Wnd <> FVideoParkingWnd) and
    (not VideoRenderer.IsPlaying) and (not VideoRenderer.IsPaused);
  VideoRenderer.SetDisplayWindow(Wnd);
  FColumnsVideoWnd := Wnd;
  if RedrawFrame then
    VideoRenderer.ShowImageAt(VideoRenderer.GetPosition);
end;

//------------------------------------------------------------------------------

procedure TMainForm.RestoreTabsVideoLayout;
var i : Integer;
begin
  if not FTabsVideoLayoutApplied then
    Exit;
  FTabsVideoLayoutApplied := False;
  for i := 0 to High(FTabVideoPanels) do
  begin
    FTabVideoPanels[i].Visible := False;
    if Assigned(FTabVideoSplitters[i]) then
      FTabVideoSplitters[i].Enabled := True;
  end;
  // The user's own widths, exactly as before (see SyncBrowserPanelWidth and
  // EnforceVideoPanelWidth).
  SyncBrowserPanelWidth(FSavedBrowserPanelWidth);
  PanelUrbanDictionaryHalf.Width := ClientWidth div 2;
end;

//------------------------------------------------------------------------------

procedure TMainForm.PanelVideoColumnsResize(Sender : TObject);
begin
  UpdateColumnsVideoHost(False);
end;

//------------------------------------------------------------------------------

procedure TMainForm.SetVideoInColumns(Enable : Boolean);
var ProjectChanged : Boolean;
begin
  if (Enable = FVideoInColumns) then
    Exit;

  ProjectChanged := False;
  if Enable then
  begin
    FVideoInColumns := True;
    // The list's own minimum (FormCreate) would fight the 1/2 rule on
    // smaller windows - GetColumnsVideoWidthRange keeps the list wide enough.
    vtvSubsList.Constraints.MinWidth := 0;
    PanelVideo.Visible := False;
    SplitterWAVDisplay_Video.Visible := False;
    ShowColumnsVideoPanel(ShowingVideo);
    UpdateColumnsVideoHost(True);
    // Coming from "detached": close the detached window (without showing
    // the docked video in between).
    if MenuItemDetachVideoWindow.Checked then
    begin
      DetachedVideoForm.Visible := False;
      MenuItemDetachVideoWindow.Checked := False;
      if Assigned(CurrentProject) and CurrentProject.DetachedVideo then
      begin
        CurrentProject.DetachedVideo := False;
        ProjectChanged := True;
      end;
    end;
    MenuItemSetVideoResolution.Enabled := False;
  end
  else
  begin
    FVideoInColumns := False;
    // Back to "docked right of the waveform", exactly as before.
    if VideoRenderer.IsOpen then
      VideoRenderer.SetDisplayWindow(PanelVideo.Handle);
    ShowColumnsVideoPanel(False);
    vtvSubsList.Constraints.MinWidth := FSubsListMinWidth;
    PanelVideo.Visible := ShowingVideo;
    SplitterWAVDisplay_Video.Visible := ShowingVideo;
    EnforceVideoPanelWidth;
    MenuItemSetVideoResolution.Enabled := ShowingVideo and VideoRenderer.IsOpen;
  end;
  // Same workaround as ActionDetachVideoExecute (missing resize event).
  WAVDisplayer.UpdateView([uvfPageSize]);
  UpdateVideoInColumnsMenus;

  if Assigned(CurrentProject) and (CurrentProject.VideoInColumns <> FVideoInColumns) then
  begin
    CurrentProject.VideoInColumns := FVideoInColumns;
    ProjectChanged := True;
  end;
  if ProjectChanged then
    SaveProject(CurrentProject, True);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ShowColumnsVideoPanel(Show : Boolean);
begin
  if Show then
  begin
    PanelVideoColumns.Visible := True;
    UpdateColumnsVideoWidth;
    // The divider must sit LEFT of the panel (both are alRight).
    SplitterVideoColumns.Visible := True;
    SplitterVideoColumns.Left := PanelVideoColumns.Left - 1;
  end
  else
  begin
    SplitterVideoColumns.Visible := False;
    PanelVideoColumns.Visible := False;
  end;
  UpdateColumnsVideoHost(False);
end;

//------------------------------------------------------------------------------

// Allowed width of the video panel, for the current size of the row and
// the current columns:
// - at least 1/4 and at most 1/2 of the row (so the list keeps at least 1/2),
// - but never narrower than the empty space right of the last visible
//   column: the divider can't go past the end of the columns, the video
//   takes that space instead (this wins over the 1/2 limit).
procedure TMainForm.GetColumnsVideoWidthRange(out MinWidth, MaxWidth : Integer);
var RowWidth, ColumnsWidth, EmptySpaceWidth, i : Integer;
begin
  RowWidth := PanelVideoColumns.Parent.ClientWidth - SplitterVideoColumns.Width;
  if (RowWidth < 0) then
    RowWidth := 0;
  MinWidth := RowWidth div 4;
  MaxWidth := RowWidth div 2;

  ColumnsWidth := 0;
  for i := 0 to vtvSubsList.Header.Columns.Count - 1 do
    if (coVisible in vtvSubsList.Header.Columns[i].Options) then
      Inc(ColumnsWidth, vtvSubsList.Header.Columns[i].Width);
  // + the list's own border and vertical scrollbar
  Inc(ColumnsWidth, vtvSubsList.Width - vtvSubsList.ClientWidth);

  EmptySpaceWidth := RowWidth - ColumnsWidth;
  if (EmptySpaceWidth > MinWidth) then
    MinWidth := EmptySpaceWidth;
  if (MaxWidth < MinWidth) then
    MaxWidth := MinWidth;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateColumnsVideoWidth;
var MinWidth, MaxWidth, NewWidth : Integer;
begin
  // FIX: same as UpdateColumnsVideoHost - never while closing.
  if (csDestroying in ComponentState) or (not Assigned(VideoRenderer)) then
    Exit;
  if (not FVideoInColumns) or (not Assigned(PanelVideoColumns)) or
     (not PanelVideoColumns.Visible) or (PanelVideoColumns.Parent = nil) then
    Exit;

  GetColumnsVideoWidthRange(MinWidth, MaxWidth);
  NewWidth := FColumnsVideoWidth;
  if (NewWidth <= 0) then
    NewWidth := (PanelVideoColumns.Parent.ClientWidth - SplitterVideoColumns.Width) div 3;
  if (NewWidth < MinWidth) then
    NewWidth := MinWidth;
  if (NewWidth > MaxWidth) then
    NewWidth := MaxWidth;
  if (PanelVideoColumns.Width <> NewWidth) then
    PanelVideoColumns.Width := NewWidth;
  if SplitterVideoColumns.Visible then
    SplitterVideoColumns.Left := PanelVideoColumns.Left - 1;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateVideoInColumnsMenus;
begin
  if Assigned(MenuItemVideoInColumns) then
    MenuItemVideoInColumns.Checked := FVideoInColumns;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemVideoInColumnsClick(Sender : TObject);
begin
  SetVideoInColumns(not FVideoInColumns);
end;

//------------------------------------------------------------------------------

procedure TMainForm.VideoPanelsPopupMenuPopup(Sender : TObject);
begin
  pmiVideoPanelsLockInColumns.Checked := FVideoInColumns;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SplitterVideoColumnsCanResize(Sender : TObject;
  var NewSize : Integer; var Accept : Boolean);
var MinWidth, MaxWidth : Integer;
begin
  GetColumnsVideoWidthRange(MinWidth, MaxWidth);
  if (NewSize < MinWidth) then
    NewSize := MinWidth;
  if (NewSize > MaxWidth) then
    NewSize := MaxWidth;
  Accept := True;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SplitterVideoColumnsMoved(Sender : TObject);
begin
  // Only a real drag by the user changes the remembered position.
  FColumnsVideoWidth := PanelVideoColumns.Width;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SubsListParentResize(Sender : TObject);
begin
  if (csDestroying in ComponentState) then
    Exit;
  if FVideoInColumns and Assigned(PanelVideoColumns) and
     (Sender = PanelVideoColumns.Parent) then
    UpdateColumnsVideoWidth;
end;

//------------------------------------------------------------------------------

procedure TMainForm.vtvSubsListColumnResize(Sender : TVTHeader; Column : TColumnIndex);
begin
  UpdateColumnsVideoWidth;
end;

//------------------------------------------------------------------------------

// The columns panel's window is about to be destroyed (re-parenting or theme
// change): move the video to the hidden helper window first, otherwise it
// would be destroyed together with the panel's window.
procedure TMainForm.PanelVideoColumnsBeforeDestroyWnd(Sender : TObject);
begin
  if (csDestroying in ComponentState) or (not Assigned(VideoRenderer)) then
    Exit;
  // Only the panel the video is in right now (next to the list, or the
  // dictionary / AI tab's one) matters.
  if FVideoInColumns and (Sender = FVideoBoundPanel) and
     VideoRenderer.IsOpen and (FVideoParkingWnd <> 0) then
    BindColumnsVideoWindow(FVideoParkingWnd);
end;

// ...and its new window exists: bring the video back. Queued, so the
// re-parenting / theme change finishes first. (If the panel is hidden its
// window may only be created when it is shown again - this runs then.)
procedure TMainForm.PanelVideoColumnsAfterCreateWnd(Sender : TObject);
var Panel : TPanel;
begin
  if (csDestroying in ComponentState) then
    Exit;
  Panel := Sender as TPanel;
  TThread.ForceQueue(nil,
    procedure
    begin
      if (not (csDestroying in ComponentState)) and Assigned(VideoRenderer) and
         FVideoInColumns and (Panel = FVideoBoundPanel) and
         VideoRenderer.IsOpen and Panel.HandleAllocated then
        BindColumnsVideoWindow(Panel.Handle);
    end);
end;

//------------------------------------------------------------------------------

procedure TMainForm.SetSubtitleStartTime(SetStopTime : Boolean);
var NodeData : PTreeData;
    NewStartTime : Integer;
    DurationTarget : Integer;
    PreviousNode : PVirtualNode;
    PreviousNodeData : PTreeData;
    AutofixOverlapping : Boolean;
    MinDurationBetweenSub : Integer;
begin
  if not Assigned(vtvSubsList.FocusedNode) then
    Exit;

  try
    g_WebRWSynchro.BeginWrite;
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    if WAVDisplayer.IsPlaying then
      NewStartTime := WAVDisplayer.GetPlayCursorPos
    else
      NewStartTime := WAVDisplayer.GetCursorPos;

    // Autofix overlapping and ensure blank between subtitles
    PreviousNode := vtvSubsList.GetPrevious(vtvSubsList.FocusedNode);
    AutofixOverlapping := (ConfigObject.SpaceKeyBlankBetweenSubtitles > 0);
    if AutofixOverlapping and Assigned(PreviousNode) then
    begin
      PreviousNodeData := vtvSubsList.GetNodeData(PreviousNode);
      // Fork: not when the previous subtitle would end before it starts (the
      // cursor before its start: the subtitle is moved back past it, and the
      // sort below puts it in its place). Before, the previous one ended up
      // backwards (from VSS 2).
      if ((PreviousNodeData.Range.StopTime >= NewStartTime) or
         ((NewStartTime - PreviousNodeData.Range.StopTime) < ConfigObject.SpaceKeyBlankBetweenSubtitles)) and
         (NewStartTime - ConfigObject.SpaceKeyBlankBetweenSubtitles > PreviousNodeData.Range.StartTime) then
      begin
        if (PreviousNodeData.Range.StopTime >= NewStartTime) then
        begin
          MinDurationBetweenSub := ConfigObject.SpaceKeyBlankBetweenSubtitles;
          PreviousNodeData.Range.StopTime := NewStartTime - (MinDurationBetweenSub div 2);
          NewStartTime := PreviousNodeData.Range.StopTime + MinDurationBetweenSub;
        end
        else
        begin
          MinDurationBetweenSub := ConfigObject.SpaceKeyBlankBetweenSubtitles -
            (NewStartTime - PreviousNodeData.Range.StopTime);
          PreviousNodeData.Range.StopTime := PreviousNodeData.Range.StopTime - (MinDurationBetweenSub div 2);
          NewStartTime := PreviousNodeData.Range.StopTime + ConfigObject.SpaceKeyBlankBetweenSubtitles;
        end;
      end;
    end;

    NodeData.Range.StartTime := NewStartTime;
    // Fix stop time to be superior to start time
    if (NewStartTime > NodeData.Range.StopTime) then
    begin
      NodeData.Range.StopTime := NewStartTime + 100;
    end;

    if (SetStopTime) then
    begin
      // Set stop time based on CPS target
      DurationTarget := Round((Length(StripTags(NodeData.Range.Text)) / ConfigObject.SpaceKeyCPSTarget) * 1000);
      NodeData.Range.StopTime := NewStartTime + Max(DurationTarget,
        ConfigObject.SpaceKeyMinimalDuration);
    end;
    FullSortTreeAndSubList; // lazy me :) but well it's fast enough
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  WAVDisplayer.UpdateView([uvfRange]);
  vtvSubsList.Repaint;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetSubtitleStartTimeExecute(Sender: TObject);
begin
  SetSubtitleStartTime(False);
end;

//------------------------------------------------------------------------------

procedure TMainForm.SetFocusedSubtitleStopTime(Advance: Boolean; KeepStopIfSuperiorToCPSTarget : Boolean);
var NodeData : PTreeData;
    NewStopTime, NewStopCPS, NewDuration : Integer;
    UpdateStop : Boolean;
begin
  if not Assigned(vtvSubsList.FocusedNode) then
  begin
    Exit;
  end;

  NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);

  if WAVDisplayer.IsPlaying then
  begin
    NewStopTime := WAVDisplayer.GetPlayCursorPos;
    // When the system is slow the play cursor can hang for a while and NewStopTime can be
    // strictly equal to the previous StartTime.
    // The method would normally abort in this case (NewDuration <= 0) but we don't want that in timing mode.
    if (NewStopTime = NodeData.Range.StartTime) then
    begin
      Inc(NewStopTime);
    end;
  end
  else
    NewStopTime := WAVDisplayer.GetCursorPos;

  NewDuration := NewStopTime - NodeData.Range.StartTime;

  if (NewDuration <= 0) then
  begin
    Exit;
  end;

  UpdateStop := True;
  if KeepStopIfSuperiorToCPSTarget then
  begin
    NewStopCPS := Round(Length(StripTags(NodeData.Range.Text)) / NewDuration * 1000.0);
    if (NewStopCPS > ConfigObject.SpaceKeyCPSTarget) or
      (NewDuration <= ConfigObject.SpaceKeyMinimalDuration) then
    begin
      UpdateStop := False;
    end;
  end;

  if UpdateStop then
  begin
    try
      g_WebRWSynchro.BeginWrite;
      NodeData.Range.StopTime := NewStopTime;
      CurrentProject.IsDirty := True;
    finally
      g_WebRWSynchro.EndWrite;
    end;
  end;

  if Advance then
  begin
    AdvanceToNextSubtitleAfterFocus;
  end;
  
  UpdateDurationWithSubOnly;
  WAVDisplayer.UpdateView([uvfRange]);
  vtvSubsList.Repaint;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetSubtitleStopTimeExecute(Sender: TObject);
begin
  SetFocusedSubtitleStopTime(False, False);
end;

//------------------------------------------------------------------------------

procedure TMainForm.AdvanceToNextSubtitleAfterFocus;
var
  NextNodeToFocus : PVirtualNode;
begin
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NextNodeToFocus := vtvSubsList.GetNext(vtvSubsList.FocusedNode);
    if Assigned(NextNodeToFocus) then
    begin
      vtvSubsList.FocusedNode := NextNodeToFocus;
      vtvSubsList.ClearSelection;
      vtvSubsList.Selected[NextNodeToFocus] := True;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetSubtitleStopTimeAndGoToNextExecute(Sender: TObject);
begin
  SetFocusedSubtitleStopTime(True, False);
end;

//------------------------------------------------------------------------------

// -----------------------------------------------------------------------------

// Fills cbTheme and the View > Theme submenu from whatever VCL Styles were
// actually embedded in the exe (Project Options > Application > Appearance).
// Reading TStyleManager.StyleNames rather than hardcoding a list means this
// keeps working automatically whether 1 style or 6 are checked there - no
// code change needed either way. Called once from FormCreate.
// Friendly, short names shown in the toolbar/menu instead of the actual
// VCL Style names those controls carry internally. Only the 4 styles the
// team actually kept get a friendly entry; anything else (if a build ever
// embeds extra styles) just falls through and shows its real name
// unchanged, rather than needing every possible style name listed here.
function TMainForm.GetThemeDisplayName(const RealName : WideString) : WideString;
begin
  if SameText(RealName, 'Windows') then
    Result := 'Default'
  else if SameText(RealName, 'Windows10 Dark') then
    Result := 'Dark'
  else if SameText(RealName, 'Windows10 SlateGray') then
    Result := 'Slate Gray'
  else if SameText(RealName, 'Amethyst Kamri') then
    Result := 'Amethyst'
  else
    Result := RealName;
end;

// -----------------------------------------------------------------------------

// Reverse of GetThemeDisplayName - translates what's actually shown in
// cbTheme/MenuItemTheme back to the real style name TStyleManager.
// TrySetStyle and ConfigObject.ApplicationTheme need. Same
// falls-through-unchanged safety net for anything not in the 4-name map.
function TMainForm.GetThemeRealName(const DisplayName : WideString) : WideString;
begin
  if SameText(DisplayName, 'Default') then
    Result := 'Windows'
  else if SameText(DisplayName, 'Dark') then
    Result := 'Windows10 Dark'
  else if SameText(DisplayName, 'Slate Gray') then
    Result := 'Windows10 SlateGray'
  else if SameText(DisplayName, 'Amethyst') then
    Result := 'Amethyst Kamri'
  else
    Result := DisplayName;
end;

// -----------------------------------------------------------------------------

procedure TMainForm.PopulateThemeControls;
var
  i : Integer;
  StyleName : String;
  MenuItem : TTntMenuItem;
begin
  cbTheme.Items.Clear;
  MenuItemTheme.Clear;
  for i := 0 to Length(TStyleManager.StyleNames) - 1 do
  begin
    StyleName := TStyleManager.StyleNames[i];
    cbTheme.Items.Add(GetThemeDisplayName(StyleName));

    MenuItem := TTntMenuItem.Create(Self);
    MenuItem.Caption := GetThemeDisplayName(StyleName);
    MenuItem.RadioItem := True;
    MenuItem.GroupIndex := 1;
    MenuItem.OnClick := MenuItemThemeClick;
    MenuItemTheme.Add(MenuItem);
  end;
end;

// -----------------------------------------------------------------------------

// Central place that actually switches the theme, keeping the toolbar combo
// and the View menu checkmarks in sync no matter which of the two the user
// used to trigger the change. Also updates ConfigObject so the choice is
// there the next time SaveIni runs (LoadSettings applies the saved value
// back through here at startup, same pattern as VideoAlwaysOnTop above).
// -----------------------------------------------------------------------------

// TEMP/FEATURE: ImageList1 index 20 (ActionDelaySynchToCursor /
// ActionDelay - "Align entries to the cursor" and related toolbar icons)
// predates the VirtualImageList/ImageCollection icon system and is a
// classic magenta-keyed TImageList bitmap, hand-made white for visibility
// on dark themes only - it disappears against light-theme toolbars.
// Unlike the VirtualImageList icons (used exactly as provided, no
// recoloring), this one genuinely needs to flip with the theme, so this
// derives a black version at runtime instead of requiring a second
// hand-made asset.
//
// FIX (follow-up): recoloring ImageList1 alone had no visible effect -
// bttFastSmartWavCursor (the actual "Align entries to the cursor" quick
// button on the Desynch Tools panel) has its own Glyph bitmap set
// directly in the .dfm, completely overriding whatever ActionList/
// ImageList1 would otherwise supply via the Action's ImageIndex. Its raw
// pixel data uses the same magenta-as-transparent convention as
// ImageList1, so the same recolor logic applies - it just needs to be
// applied to this bitmap directly, not just to ImageList1.
procedure TMainForm.SetDelayIconForTheme(DarkTheme : Boolean);

  // Returns a black-on-transparent copy of Source (magenta-masked),
  // for use against light themes.
  function BuildBlackVersion(Source : TBitmap) : TBitmap;
  var x, y : Integer;
  begin
    Result := TBitmap.Create;
    Result.Assign(Source);
    for y := 0 to Result.Height - 1 do
      for x := 0 to Result.Width - 1 do
        if Result.Canvas.Pixels[x, y] <> clFuchsia then
          Result.Canvas.Pixels[x, y] := clBlack;
  end;

  // The SUBS / VO buttons show the icon without its empty top/bottom
  // rows (see CreateAlignVOControls); ImageList1 keeps the full 16x16.
  procedure SetDelayButtonsGlyph(Source : TBitmap);
  var Cropped : TBitmap;
  begin
    Cropped := CropTransparentRows(Source, DELAY_BUTTON_TEXT_DROP);
    try
      bttFastSmartWavCursor.Glyph.Assign(Cropped);
      if Assigned(bttFastSmartWavCursorVO) then
        bttFastSmartWavCursorVO.Glyph.Assign(Cropped);
    finally
      Cropped.Free;
    end;
  end;

var
  BlackBmp : TBitmap;
begin
  if not Assigned(FDelayIconOriginal) then
  begin
    // Capture the icon exactly as it ships (white), the very first time -
    // every later call derives from this untouched copy, never from
    // whatever ImageList1/the button's Glyph was last swapped to.
    FDelayIconOriginal := TBitmap.Create;
    FDelayIconOriginal.Assign(bttFastSmartWavCursor.Glyph);
  end;

  if DarkTheme then
  begin
    // Dark theme: the icon's original white already works as intended.
    ImageList1.ReplaceMasked(20, FDelayIconOriginal, clFuchsia);
    SetDelayButtonsGlyph(FDelayIconOriginal);
    Exit;
  end;

  // Light theme: turn every non-transparent (non-fuchsia) pixel black
  // instead of white, so the icon stays visible against a light toolbar.
  // This is a flat swap, not a true invert - fine for this icon's
  // simple, non-antialiased line art.
  BlackBmp := BuildBlackVersion(FDelayIconOriginal);
  try
    ImageList1.ReplaceMasked(20, BlackBmp, clFuchsia);
    SetDelayButtonsGlyph(BlackBmp);
  finally
    BlackBmp.Free;
  end;
end;

// -----------------------------------------------------------------------------

procedure TMainForm.ApplyTheme(const AStyleName : WideString);
var
  i : Integer;
  TextColor : TColor;
  HighlightColor : TColor;
  Luminance : Integer;
  StyleApplied : Boolean;
  PreservedRange : TSubtitleRange;
  PreservedNodeData : PTreeData;
begin
  // FIX: the RecreateWnd cascade a style switch triggers across every
  // control (see the sort-order FIX further below) also drops
  // vtvSubsList's FocusedNode/selection entirely. Node pointers aren't
  // safe to hold onto across that cascade, but the TSubtitleRange object
  // each node points to is a perfectly ordinary Delphi object untouched
  // by any of this - captured here, and used to re-find and refocus the
  // right node once things settle back down.
  PreservedRange := nil;
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    PreservedNodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    if Assigned(PreservedNodeData) then
      PreservedRange := PreservedNodeData.Range;
  end;

  // FIX: TrySetStyle is documented to return False rather than raise when
  // the named style isn't currently registered/embedded - but a "Style 'X'
  // not found" error dialog was still reaching the user, meaning some
  // internal exception wasn't being fully swallowed. Most likely trigger:
  // ConfigObject.ApplicationTheme (saved from a previous session/build)
  // naming a style that isn't checked in the current build's Project
  // Options > Appearance list anymore - cbTheme/MenuItemTheme only ever
  // list what's actually embedded *now*, so this can only happen via the
  // saved ini value, not by picking an entry that's currently visible.
  // Wrapping the call ourselves guarantees a failed/renamed/removed style
  // can never surface as an error dialog, regardless of the exact cause.
  StyleApplied := False;
  try
    StyleApplied := TStyleManager.TrySetStyle(AStyleName);
  except
    on E: Exception do
      StyleApplied := False;
  end;
  if not StyleApplied then
    Exit;

  ConfigObject.ApplicationTheme := AStyleName;
  cbTheme.ItemIndex := cbTheme.Items.IndexOf(GetThemeDisplayName(AStyleName));

  // Same accelerator issue as MenuItemThemeClick above: Caption includes
  // an auto-inserted "&", so it has to be stripped before comparing
  // against the clean AStyleName, or the correct radio item would never
  // end up checked.
  for i := 0 to MenuItemTheme.Count - 1 do
    MenuItemTheme.Items[i].Checked :=
      (StripHotkey(MenuItemTheme.Items[i].Caption) = GetThemeDisplayName(AStyleName));

  // plCursorPos has StyleElements := [] (see FormCreate) so nothing else
  // touches its background - set it explicitly here instead, matching
  // the general panel/toolbar chrome color of whichever style just became
  // active (clBtnFace is what an unstyled TPanel defaults to, so this is
  // the same "neutral panel background" look, just theme-correct).
  plCursorPos.Color := StyleServices.GetSystemColor(clBtnFace);
  // Same reasoning for the digits themselves - Font.Color is still the
  // .dfm's literal clWindowText, which StyleElements := [] now means
  // nothing resolves through the theme automatically. Without this, the
  // background fix above just made the (still theme-blind, effectively
  // always-dark) digits invisible against a properly dark background
  // instead of merely hard to read against the old, wrongly-light one.
  plCursorPos.Font.Color := StyleServices.GetSystemColor(clWindowText);
  plCursorPos.Invalidate;

  // Re-resolves MemoSubtitleText/MemoSubtitleVO's clWindowText-default
  // font color against whichever style just became active - without this,
  // switching theme live (no restart) would leave that color stuck at
  // whatever it resolved to the last time ApplyFontSettings ran.
  ApplyFontSettings;

  // FIX: vtvSubsList.Colors.UnfocusedSelectionColor was hardcoded in the
  // .dfm to clGradientInactiveCaption. Two earlier attempts at this still
  // left it too light in dark themes: StyleServices.GetSystemColor of that
  // same semantic color is still "washed out" by design in most dark VCL
  // Styles, and lightening clWindow's resolved color wasn't reliable
  // either - some dark styles keep clWindow (their "surface"/edit-control
  // color) deceptively light for contrast reasons of their own, so the
  // luminance check could still fall through to the light-theme branch.
  // clWindowText is a much more direct, reliable signal: dark themes
  // always resolve it to a light color (since that's what body text needs
  // to look like against a dark background) and light themes always
  // resolve it dark - regardless of how any given style handles clWindow.
  // Using a fixed, safe dark shade (rather than trying to derive one from
  // another uncertain system color) guarantees contrast with that light
  // text either way.
  TextColor := StyleServices.GetSystemColor(clWindowText);
  Luminance := (GetRValue(ColorToRGB(TextColor)) * 299 +
                GetGValue(ColorToRGB(TextColor)) * 587 +
                GetBValue(ColorToRGB(TextColor)) * 114) div 1000;

  // TEMP/FEATURE: see SetDelayIconForTheme - Luminance > 128 here means
  // the same thing it means a few lines below (light/white body text =>
  // dark theme active).
  SetDelayIconForTheme(Luminance > 128);
  // Buttons bound to ActionDelaySynchToCursor/ActionDelay draw straight
  // from ImageList1 each time they paint, but nothing tells them to
  // repaint just because the list's underlying bitmap changed under
  // them - without this, the old icon stays on screen until some
  // unrelated repaint happens to touch that toolbar.
  Invalidate;

  // FIX (follow-up): a fixed neutral gray (70,78,85) was too close in tone
  // to some dark styles' own background (e.g. Windows10 SlateGray),
  // making the row hard to tell apart from an ordinary unselected row.
  // Deriving it from the theme's own accent/highlight color instead -
  // muted down for contrast with white text, not used at full brightness
  // - gives it a distinct hue (usually blue-ish) rather than relying on
  // brightness alone to stand out, and it automatically matches whichever
  // style is active instead of being one fixed guess for every theme.
  //
  // FIX (follow-up again): 45% of the highlight color was still too subtle
  // to stand out at a glance, especially for accent colors that are
  // already fairly dark/muted themselves (e.g. Amethyst's purple).
  // Raised the scale and added a flat brightness floor per channel, so
  // the row stays clearly visible regardless of how dark the active
  // style's own accent color happens to be, while remaining dark enough
  // overall for white subtitle text to stay readable on top of it.
  if Luminance > 128 then
  begin
    // Light/white text => dark theme active.
    HighlightColor := ColorToRGB(StyleServices.GetSystemColor(clHighlight));
    vtvSubsList.Colors.UnfocusedSelectionColor := RGB(
      Min(255, Round(GetRValue(HighlightColor) * 0.7) + 25),
      Min(255, Round(GetGValue(HighlightColor) * 0.7) + 25),
      Min(255, Round(GetBValue(HighlightColor) * 0.7) + 25));
  end
  else
    vtvSubsList.Colors.UnfocusedSelectionColor := clGradientInactiveCaption;

  // FIX: switching VCL Style triggers a RecreateWnd cascade across every
  // control in the app to reattach style hooks, vtvSubsList included,
  // which drops its focused node/selection (see the top of this routine).
  // That cascade apparently doesn't finish within TrySetStyle's own call,
  // and switching *to* the unstyled default "Windows" look settles even
  // later than switching between two styled looks - so the refocus is
  // done by a short burst spread across real time (a genuine TTimer, not
  // same-tick chaining), see TimerThemeSortRetryTimer.
  // (This burst used to re-sort the list too, because the tree's own
  // re-sort reversed it; that root cause is now fixed in
  // FullSortTreeAndSubList/vtvSubsListCompareNodes.)
  FThemeSortPreservedRange := PreservedRange;
  TimerThemeSortRetry.Enabled := False;
  TimerThemeSortRetryCount := 4;
  TimerThemeSortRetry.Enabled := True;

  vtvSubsList.Repaint;
end;

// -----------------------------------------------------------------------------

procedure TMainForm.cbThemeSelect(Sender: TObject);
begin
  if cbTheme.ItemIndex = -1 then
    Exit;
  ApplyTheme(GetThemeRealName(cbTheme.Items.Strings[cbTheme.ItemIndex]));
end;

// -----------------------------------------------------------------------------

// FIX: menu items auto-insert an "&" accelerator character before a
// letter in their Caption (for Alt+key keyboard navigation) - reading
// .Caption directly picked that "&" up as if it were part of the style
// name itself (e.g. "&Slate Classico" instead of "Slate Classico"),
// which TrySetStyle then correctly failed to find, surfacing as an
// unexpected error dialog. This never affected the toolbar combo, since
// a plain TComboBox item has no such accelerator mechanism to begin with
// - only menu items do. StripHotkey removes it, giving back the exact
// name TStyleManager.StyleNames originally provided.
procedure TMainForm.MenuItemThemeClick(Sender: TObject);
var
  StyleName : WideString;
begin
  StyleName := GetThemeRealName(StripHotkey(TTntMenuItem(Sender).Caption));
  TThread.ForceQueue(nil,
    procedure
    begin
      ApplyTheme(StyleName);
    end);
end;

// -----------------------------------------------------------------------------

procedure TMainForm.cbStylesSelect(Sender: TObject);
var
  Node : PVirtualNode;
  NodeData : PTreeData;
  NewStyle : WideString;
  SubChanged : Boolean;
begin
  if cbStyles.ItemIndex = -1 then
    Exit;
  SubChanged := False;
  try
    g_WebRWSynchro.BeginWrite;
    NewStyle := cbStyles.Items.Strings[cbStyles.ItemIndex];
    Node := vtvSubsList.GetFirstSelected;
    while Assigned(Node) do
    begin
      NodeData := vtvSubsList.GetNodeData(Node);
      if (NodeData.Range.Style <> NewStyle) then
      begin
        NodeData.Range.Style := NewStyle;
        SubChanged := True;
      end;
      Node := vtvSubsList.GetNextSelected(node);
    end;
    if SubChanged then
    begin
      CurrentProject.IsDirty := True;
    end;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  if SubChanged then
  begin
    vtvSubsList.Repaint;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateStylesComboBox;
var i : Integer;
    style : TSSAStyle;
begin
  cbStyles.Clear;
  for i := 0 to StyleFormInstance.GetCount-1 do
  begin
    style := StyleFormInstance.GetStyleAt(i);
    cbStyles.AddItem(style.name, nil);
  end;
  UpdateStylesComboboxFromSelection;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionStylesExecute(Sender: TObject);
var
  UsageCounts : TStringList;
  Node : PVirtualNode;
  NodeData : PTreeData;
  CurrentCount : Integer;
begin
  // Count how many subtitle lines use each style, so the Style Editor can
  // show "(N)" next to each name - helps see at a glance which styles are
  // actually in use vs safe to delete (e.g. old burned-in-cover styles
  // nothing references anymore).
  UsageCounts := TStringList.Create;
  try
    Node := vtvSubsList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvSubsList.GetNodeData(Node);
      CurrentCount := StrToIntDef(UsageCounts.Values[NodeData.Range.Style], 0);
      UsageCounts.Values[NodeData.Range.Style] := IntToStr(CurrentCount + 1);
      Node := vtvSubsList.GetNext(Node);
    end;
    StyleFormInstance.SetUsageCounts(UsageCounts);
  finally
    UsageCounts.Free;
  end;

  // Try to pre sselect current subtitle style
  StyleFormInstance.PreSelect(cbStyles.Text);
  StyleFormInstance.ShowModal;
  if StyleFormInstance.HaveStylesChanged then
  begin
    UpdateStylesComboBox;
    CurrentProjectSetDirty;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateStylesComboboxFromSelection;
var NodeCursor : PVirtualNode;
    NodeCursorData, PreviousNodeData : PTreeData;
    SeveralStylesSelected : Boolean;
begin
  SeveralStylesSelected := False;
  PreviousNodeData := nil;
  NodeCursor := vtvSubsList.GetFirstSelected;
  while Assigned(NodeCursor) do
  begin
    NodeCursorData := vtvSubsList.GetNodeData(NodeCursor);
    if (PreviousNodeData <> nil) and (NodeCursorData.Range.Style <> PreviousNodeData.Range.Style) then
    begin
      SeveralStylesSelected := True;
      Break;
    end;
    PreviousNodeData := NodeCursorData;
    NodeCursor := vtvSubsList.GetNextSelected(NodeCursor);
  end;

  if SeveralStylesSelected then
    cbStyles.ItemIndex := -1
  else
  begin
    NodeCursor := vtvSubsList.GetFirstSelected;
    if Assigned(NodeCursor) then
    begin
      NodeCursorData := vtvSubsList.GetNodeData(NodeCursor);
      cbStyles.ItemIndex := cbStyles.Items.IndexOf(NodeCursorData.Range.Style);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.RenameStyle(OldName, NewName : WideString);
var Node : PVirtualNode;
    NodeData : PTreeData;
    SubChanged : Boolean;
begin
  SubChanged := False;
  g_WebRWSynchro.BeginWrite;
  try
    Node := vtvSubsList.GetFirst;
    while Assigned(Node) do
    begin
      NodeData := vtvSubsList.GetNodeData(Node);
      if (NodeData.Range.Style = OldName) then
      begin
        NodeData.Range.Style := NewName;
        SubChanged := True;
      end;
      Node := vtvSubsList.GetNext(Node);
    end;
    if SubChanged then
    begin
      CurrentProject.IsDirty := True;
    end;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  if SubChanged then
  begin
    vtvSubsList.Repaint;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPauseExecute(Sender: TObject);
begin
  if ConfigObject.ForceStopOnPausing then
   begin
    if WAVDisplayer.IsPlaying AND (LastCursorPositionOnPause = 0) then
    begin
      LastCursorPositionOnPause := WavDisplayer.GetPlayCursorPos;
      WAVDisplayer.Pause;
    end
    else
    begin
     WAVDisplayer.Stop;
     ActionPlay.Execute;
     LastCursorPositionOnPause := 0;
    end;
   end
  else
   begin
    if WAVDisplayer.IsPlaying then
     begin
      WAVDisplayer.Pause;
     end
    else
    begin
      ActionPlay.Execute;
    end;
   end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionToggleTimingModeExecute(Sender: TObject);
begin
  if IsNormalMode then
  begin
    bttWorkingMode.Caption := 'Timing';
    bttWorkingMode.Font.Color := clRed;
    bttWorkingMode.Tag := 1;
    if ConfigObject.MouseEnableSSATimingMode then
      WAVDisplayer.SelMode := smSSA
    else
      WAVDisplayer.SelMode := smCoolEdit;
  end
  else
  begin
    bttWorkingMode.Caption := 'Normal';
    bttWorkingMode.Tag := 0;
    bttWorkingMode.Font.Color := clWindowText;
    WAVDisplayer.SelMode := smCoolEdit;
  end;
  KeyPreview := IsTimingMode;
  SetShortcut(IsTimingMode);
  MemoSubtitleText.Enabled := MemoLinesCounter.Enabled and
    ((not ConfigObject.DisableSubtitleEdition) or IsNormalMode);
  MemoSubtitleVO.Enabled := MemoLinesCounter.Enabled and
    ((not ConfigObject.DisableSubtitleEdition) or IsNormalMode);
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateVolume;
begin
  AudioOnlyRenderer.SetVolume(tbVolume.Position);
  VideoRenderer.SetVolume(tbVolume.Position);
end;

//------------------------------------------------------------------------------

procedure TMainForm.tbVolumeChange(Sender: TObject);
begin
  UpdateVolume;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetEditorFocusExecute(Sender: TObject);
begin
  if MemoSubtitleText.Enabled then
    MemoSubtitleText.SetFocus;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSetEditorFocusAndSelectExecute(Sender: TObject);
begin
  if MemoSubtitleText.Enabled then
    MemoSubtitleText.SetFocus;
  MemoSubtitleText.SelectAll;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateSubtitleForPreview(ForceUpdate : Boolean);
var TmpDstFilename : WideString;
    StartTime : Cardinal;
begin
  // TODO : Clean old files in temp directory

  if DisableVideoUpdatePreview
     or (Trim(CurrentProject.SubtitlesFile) = '')
     or (not VideoRenderer.IsOpen) then
  begin
    Exit;
  end;

  // Save current file as tmp file, reload subtitle if loaded
  StartTime := GetTickCount;
  TmpDstFilename := GetTemporaryFolder;
  if (Length(TmpDstFilename) > 0) then
  begin
    TmpDstFilename := TmpDstFilename + WideIncludeTrailingBackslash(RootAppData) ;
    // Create directory
    if not WideDirectoryExists(TmpDstFilename) then
      WideCreateDir(TmpDstFilename);
    TmpDstFilename := TmpDstFilename + WideExtractFileName(CurrentProject.SubtitlesFile);
  end
  else
  begin
    TmpDstFilename := WideExtractFilePath(CurrentProject.SubtitlesFile) + '~' +
      WideExtractFileName(CurrentProject.SubtitlesFile);
  end;
  if ShowingVideo then
  begin
    if (VideoRenderer.IsPlaying or VideoRenderer.IsPaused or ForceUpdate) then
    begin
      SaveSubtitles(TmpDstFilename, '', CurrentProject.IsUTF8, True, nil, False);
      VideoRenderer.SetSubtitleFilename(TmpDstFilename);
      if VideoRenderer.IsPaused then
      begin
        VideoRenderer.UpdateImage;
      end;
      VideoPreviewNeedSubtitleUpdate := False;
      //LogForm.SilentLogMsg('Save took ' + IntToStr(GetTickCount - StartTime) +' ms');
    end
  end
  else
  begin
    VideoPreviewNeedSubtitleUpdate := True;
  end
end;

//------------------------------------------------------------------------------

procedure TMainForm.CurrentProjectOnDirtySet(Sender: TObject);
begin
  UpdateSubtitleForPreview(False);
  VideoPreviewNeedSubtitleUpdate := True;
  CallJSOnSubtitleModification;
end;

//------------------------------------------------------------------------------

procedure TMainForm.CurrentProjectSetDirty;

begin
  g_WebRWSynchro.BeginWrite;
  try
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionNextErrorExecute(Sender: TObject);
begin
  ErrorReportForm.GoToNextError;
end;

//------------------------------------------------------------------------------

function TMainForm.GetVideoRendererFiltersList(list : TStrings) : Boolean;
begin
  Result := VideoRenderer.GetFilters(list);
end;

//------------------------------------------------------------------------------

procedure TMainForm.GetCurrentPreviousNextSubtitles(CurrentNode : PVirtualNode; var CurrentSub,
  PreviousSub, NextSub : TSubtitleRange);
var NextNode, PreviousNode : PVirtualNode;
    NodeData : PTreeData;
begin
  CurrentSub := nil;
  PreviousSub := nil;
  NextSub := nil;

  if Assigned(CurrentNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(CurrentNode);
    CurrentSub := NodeData.Range;

    NextNode := vtvSubsList.GetNext(CurrentNode);
    if Assigned(NextNode) then
    begin
      NodeData := vtvSubsList.GetNodeData(NextNode);
      NextSub := NodeData.Range;
    end;

    PreviousNode := vtvSubsList.GetPrevious(CurrentNode);
    if Assigned(PreviousNode) then
    begin
      NodeData := vtvSubsList.GetNodeData(PreviousNode);
      PreviousSub := NodeData.Range;
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.CallJSOnSubtitleModification;
var CurrentSub, PreviousSub, NextSub : TSubtitleRange;
    Selected : PVirtualNode;
begin
  Selected := nil;
  if Assigned(WAVDisplayer.SelectedRange) then
    Selected := TSubtitleRange(WAVDisplayer.SelectedRange).Node
  else if Assigned(vtvSubsList.FocusedNode) then
    Selected := vtvSubsList.FocusedNode;
  if Assigned(Selected) then
  begin
    GetCurrentPreviousNextSubtitles(Selected, CurrentSub, PreviousSub, NextSub);
    GeneralJSPlugin.NotifySubtitleModification(CurrentSub, PreviousSub, NextSub);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.CallJSOnSelectedSubtitle;
var CurrentSub, PreviousSub, NextSub : TSubtitleRange;
begin
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    GetCurrentPreviousNextSubtitles(vtvSubsList.FocusedNode, CurrentSub, PreviousSub, NextSub);
    GeneralJSPlugin.NotifySelectionModification(CurrentSub, PreviousSub, NextSub);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1RangeStartDblClick(Sender: TObject; Range : TRange);
var CurrentSub, PreviousSub, NextSub : TSubtitleRange;
begin
  if Assigned(Range) then
  begin
    UndoableMultiChangeTask := TUndoableMultiChangeTask.Create;

    // Install handler to fill UndoableMultiChangeTask
    GeneralJSPlugin.OnSubtitleChangeStart := OnSubtitleRangeJSWrapperChangeStart;
    GeneralJSPlugin.OnSubtitleChangeStop := OnSubtitleRangeJSWrapperChangeStop;
    GeneralJSPlugin.OnSubtitleChangeText := OnSubtitleRangeJSWrapperChangeText;

    GetCurrentPreviousNextSubtitles(TSubtitleRange(Range).Node, CurrentSub, PreviousSub, NextSub);
    GeneralJSPlugin.NotifyRangeStartDblClick(CurrentSub, PreviousSub, NextSub);

    GeneralJSPlugin.OnSubtitleChangeStart := nil;
    GeneralJSPlugin.OnSubtitleChangeStop := nil;
    GeneralJSPlugin.OnSubtitleChangeText := nil;

    if (UndoableMultiChangeTask.GetCount > 0) then
    begin
      SortAfterJSChange(UndoableMultiChangeTask);
      PushUndoableTask(UndoableMultiChangeTask);
      // Do not free the task, it's on the stack now
      UndoableMultiChangeTask := nil;
      UpdateAfterJSChange;
    end
    else
    begin
      FreeAndNil(UndoableMultiChangeTask);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.WAVDisplayer1RangeStopDblClick(Sender: TObject; Range : TRange);
var CurrentSub, PreviousSub, NextSub : TSubtitleRange;
begin
  if Assigned(Range) then
  begin
    UndoableMultiChangeTask := TUndoableMultiChangeTask.Create;

    // Install handler to fill UndoableMultiChangeTask
    GeneralJSPlugin.OnSubtitleChangeStart := OnSubtitleRangeJSWrapperChangeStart;
    GeneralJSPlugin.OnSubtitleChangeStop := OnSubtitleRangeJSWrapperChangeStop;
    GeneralJSPlugin.OnSubtitleChangeText := OnSubtitleRangeJSWrapperChangeText;

    GetCurrentPreviousNextSubtitles(TSubtitleRange(Range).Node, CurrentSub, PreviousSub, NextSub);
    GeneralJSPlugin.NotifyRangeStopDblClick(CurrentSub, PreviousSub, NextSub);

    GeneralJSPlugin.OnSubtitleChangeStart := nil;
    GeneralJSPlugin.OnSubtitleChangeStop := nil;
    GeneralJSPlugin.OnSubtitleChangeText := nil;

    if (UndoableMultiChangeTask.GetCount > 0) then
    begin
      SortAfterJSChange(UndoableMultiChangeTask);
      PushUndoableTask(UndoableMultiChangeTask);
      // Do not free the task, it's on the stack now
      UndoableMultiChangeTask := nil;
      UpdateAfterJSChange;
    end
    else
    begin
      FreeAndNil(UndoableMultiChangeTask);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnJsSetStatusBarText(const Msg : WideString);
begin
  SetStatusBarPrimaryText(Msg);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ProcessParams;
var Ext : WideString;
    ProjectFileIni : TIniFile;
    ArgFilename, TmpFilename, NewProjectName, SrtFilename : WideString;
    I : Integer;
const VideoExt : array[0..3] of string = ('.avi', '.mkv', '.mp4', '.mka');
begin
  // FEATURE: right-click "Create new VSS project" on a video (see
  // ShellRegisterVideoContextMenu): VisualSubSync_Baguette.exe /newproject "video".
  // Opens New Project with the video filled in. Queued, so it runs once VSS
  // is fully up and its window is shown, not in the middle of startup.
  if (ParamCount = 2) and SameText(WideParamStr(1), NEW_PROJECT_SWITCH) then
  begin
    ArgFilename := WideParamStr(2);
    if WideFileExists(ArgFilename) then
    begin
      FNewProjectVideoFile := ArgFilename;
      TThread.ForceQueue(nil,
        procedure
        begin
          ActionNewProjectExecute(nil);
        end);
    end;
    Exit;
  end;

  if (ParamCount = 1) then
  begin
    ArgFilename := WideParamStr(1);
    Ext := WideLowerCase(WideExtractFileExt(ArgFilename));

    // FEATURE (fork): a WebVTT file (e.g. opened from the Explorer). As in
    // New project, it is converted to SRT by Subtitle Edit, next to it, and
    // the project is made from the SRT. An existing project of the same
    // name is opened instead, and an existing SRT is never replaced.
    if (Ext = '.vtt') then
    begin
      NewProjectName := WideChangeFileExt(ArgFilename, '.vssprj');
      if WideFileExists(NewProjectName) then
      begin
        MainForm.LoadProject(NewProjectName);
        Exit;
      end;
      SrtFilename := WideChangeFileExt(ArgFilename, '.srt');
      if WideFileExists(SrtFilename) then
      begin
        MessageDlg(Format('%s already exists.' + #13#10 +
          'Open it, or make the project with File > New project.',
          [WideExtractFileName(SrtFilename)]), mtInformation, [mbOK], 0);
        Exit;
      end;
      if not NetFramework4Installed() then
      begin
        MessageDlg('Opening a WebVTT file requires the .NET Framework 4 to be installed in the system', mtWarning, [mbOk], 0);
        Exit;
      end;
      ConvertFromSupportedFormat(ArgFilename, SrtFilename, 'SRT');
      if not WideFileExists(SrtFilename) then
      begin
        MessageDlg(Format('%s could not be converted to SRT.',
          [WideExtractFileName(ArgFilename)]), mtWarning, [mbOK], 0);
        Exit;
      end;
      ArgFilename := SrtFilename;
      Ext := '.srt';
    end;

    if (Ext = '.vssprj') then
    begin
      MainForm.LoadProject(ArgFilename);
    end
    else if (Ext = '.srt') or (Ext = '.ssa') or (Ext = '.ass') then
    begin
      // First search if there is not a project with the same name
      NewProjectName := WideChangeFileExt(ArgFilename, '.vssprj');
      if WideFileExists(NewProjectName) then
      begin
        MainForm.LoadProject(NewProjectName);
        Exit;
      end;

      // Make project with existing data and load it
      // FIX: Unicode project file - see EnsureUnicodeIniFile (MiscToolsUnit)
      EnsureUnicodeIniFile(NewProjectName);
      ProjectFileIni := TIniFile.Create(NewProjectName);

      ProjectFileIni.WriteString('VisualSubsync','SubtitlesFile', ArgFilename);

      // Search for a matching video file
      for I := Low(VideoExt) to High(VideoExt) do
      begin
        TmpFilename := WideChangeFileExt(ArgFilename, VideoExt[i]);
        if WideFileExists(TmpFilename) then
        begin
          ProjectFileIni.WriteString('VisualSubsync','VideoSource', TmpFilename);
        end;
      end;

      // Search for a matching peak file
      TmpFilename := WideChangeFileExt(ArgFilename, '.peak');
      if WideFileExists(TmpFilename) then
      begin
        ProjectFileIni.WriteString('VisualSubsync','PeakFile', TmpFilename);
        ProjectFileIni.WriteInteger('VisualSubsync','WAVMode', Ord(pwmPeakOnly));
      end
      else
      begin
        ProjectFileIni.WriteInteger('VisualSubsync','WAVMode', Ord(pwmNoWaveform));
      end;

      ProjectFileIni.WriteBool('VisualSubsync','DetachedVideo', StartupDetachVideo);
      ProjectFileIni.WriteBool('VisualSubsync','ShowVideo', StartupShowVideo);
      ProjectFileIni.Free;

      MainForm.LoadProject(NewProjectName);
    end;
  end
  else if ConfigObject.LoadMostRecentProjectOnStartup then
  begin
    // Try to load most recent project
    ArgFilename := MRUList.GetMRUFilename;
    if WideFileExists(ArgFilename) then
    begin
      MainForm.LoadProject(ArgFilename);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveSubtitlesAsTXT(Filename, PreviousExt: WideString; InUTF8 : Boolean; ExcludeUnselected : Boolean);
var i : integer;
    Subrange : TSubtitleRange;
    FS : TTntFileStream;
    Text : WideString;

    // FIX (Delphi 12.1 port): 's'/'str' was 'string' (UnicodeString, 2
    // bytes/char), but Stream.Write(s[1], Length(s)) treats Length(s) as
    // a raw BYTE count - writing only half the actual buffer, truncating
    // the text and corrupting/dropping the trailing #13#10 line ending
    // (producing stray Mac-style lone-CR line endings in saved files).
    // AnsiString makes Length(s) correctly mean byte count again.
    procedure WriteStringLnStream(s : AnsiString; Stream : TStream);
    begin
      s := s + #13#10;
      Stream.Write(s[1],Length(s));
    end;

    function IsSelected(StartTime, StopTime : Integer): Boolean;
    var Cursor : PVirtualNode; NodeData : PTreeData; Selected : Boolean;
    begin
      Selected := False;
      Cursor := vtvSubsList.GetFirstSelected;
      while (Cursor <> nil) do
        begin
          NodeData := vtvSubsList.GetNodeData(Cursor);
          if (NodeData.Range.StartTime = StartTime) And (NodeData.Range.StopTime = StopTime) then
            begin
              Selected := True;
              Break;
            end;
          Cursor := vtvSubsList.GetNextSelected(Cursor);
        end;

        Result := Selected;
    end;

begin
  FS := TTntFileStream.Create(Filename, fmCreate);
  if InUTF8 then
  begin
    FS.Write(UTF8BOM[0],Length(UTF8BOM));
  end;

  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);

    if ExcludeUnselected = True then
      if Not IsSelected(SubRange.StartTime, SubRange.StopTime) then Continue;

    Text := Subrange.Text;
    // Remove line breaks
    Text := StringReplace(Text, ' ' + CRLF + ' ', ' ', [rfReplaceAll]);
    Text := StringReplace(Text, ' ' + CRLF, ' ', [rfReplaceAll]);
    Text := StringReplace(Text, CRLF + ' ', ' ', [rfReplaceAll]);
    Text := StringReplace(Text, CRLF, ' ', [rfReplaceAll]);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(Text), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(Text), FS);
  end;
  FS.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SaveSubtitlesAsCSV(Filename, PreviousExt: WideString; InUTF8 : Boolean; ExcludeUnselected : Boolean);
var i : integer;
    SubRange : TSubtitleRange;
    FS : TTntFileStream;
    SubText, LineText : WideString;

    // FIX (Delphi 12.1 port): 's'/'str' was 'string' (UnicodeString, 2
    // bytes/char), but Stream.Write(s[1], Length(s)) treats Length(s) as
    // a raw BYTE count - writing only half the actual buffer, truncating
    // the text and corrupting/dropping the trailing #13#10 line ending
    // (producing stray Mac-style lone-CR line endings in saved files).
    // AnsiString makes Length(s) correctly mean byte count again.
    procedure WriteStringLnStream(str : AnsiString; Stream : TStream);
    begin
      str := str + #13#10;
      Stream.Write(str[1], Length(str));
    end;
begin
  FS := TTntFileStream.Create(Filename, fmCreate);
  if InUTF8 then
  begin
    FS.Write(UTF8BOM[0],Length(UTF8BOM));
  end;

  WriteStringLnStream('Index,Start,Stop,Text', FS);
  for i:=0 to WAVDisplayer.RangeList.Count-1 do
  begin
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
    SubText := Subrange.Text;
    // Remove line breaks
    SubText := StringReplace(SubText, ' ' + CRLF + ' ', ' ', [rfReplaceAll]);
    SubText := StringReplace(SubText, ' ' + CRLF, ' ', [rfReplaceAll]);
    SubText := StringReplace(SubText, CRLF + ' ', ' ', [rfReplaceAll]);
    SubText := StringReplace(SubText, CRLF, ' ', [rfReplaceAll]);
    // Double quotes
    SubText := StringReplace(SubText, '"', '""', [rfReplaceAll]);
    LineText := Format('%d,%s,%s,"%s"',[i+1, TimeMsToString(SubRange.StartTime),
      TimeMsToString(SubRange.StopTime),SubText]);
    if InUTF8 then
      WriteStringLnStream(UTF8Encode(LineText), FS)
    else
      WriteStringLnStream(EncodeSubtitleAnsi(LineText), FS);
  end;
  FS.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ApplyDelay(var Indexes : array of Integer;
  DelayInMs : Integer; DelayShiftType : TDelayShiftType);
var i, Idx : Integer;
    DelaySelectedRange : Boolean;
    Range : TRange;
    SubtitleRange : TSubtitleRange;
    DelayedRangeList : TList;

    procedure DelaySub(Range : TRange; DelayInMs : Integer;
      DelayShiftType : TDelayShiftType);
    var i : Integer;
    begin
      if (DelayShiftType = dstBothTime) or (DelayShiftType = dstStartTimeOnly) then
      begin
        Range.StartTime := Range.StartTime + DelayInMs;
      end;
      if (DelayShiftType = dstBothTime) or (DelayShiftType = dstStopTimeOnly) then
      begin
        Range.StopTime := Range.StopTime + DelayInMs;
      end;
      if (DelayShiftType = dstBothTime) then
      begin
        // Shift karaoke subtime
        for i:=0 to Length(Range.SubTime)-1 do
        begin
          Range.SubTime[i] := Range.SubTime[i] + DelayInMs;
        end;
      end;
    end;

begin
  DelayedRangeList := TList.Create;
  DelaySelectedRange := False;
  g_WebRWSynchro.BeginWrite;
  try
    // Apply the delay on each subtitle based on their current index
    for i := Low(Indexes) to High(Indexes) do
    begin
      Idx := Indexes[i];
      Range := WavDisplayer.RangeList[Idx];
      DelayedRangeList.Add(Range);
      DelaySub(Range, DelayInMs, DelayShiftType);
      if (Range = WavDisplayer.SelectedRange) then
      begin
        DelaySelectedRange := True;
      end;
    end;
    // Delay the selected range if necessary 
    if (DelaySelectedRange = True) and Assigned(WavDisplayer.SelectedRange) then
    begin
      DelaySub(WavDisplayer.Selection, DelayInMs, DelayShiftType);
      if (DelayShiftType in [dstStartTimeOnly, dstStopTimeOnly]) and
         (Length(WavDisplayer.SelectedRange.SubTime) > 0) then
      begin
        // TODO : check undo for this
        WAVDisplayer1KaraokeChanged(WAVDisplayer, WavDisplayer.SelectedRange, -1, -1);
      end;
    end;
    // Sort subtitles
    FullSortTreeAndSubList;
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  // Update SearchNodeIndex  (TODO : SearchPos)  

  // Update indexes which have been changed during sorting
  for i := 0 to DelayedRangeList.Count-1 do
  begin
    SubtitleRange := TSubtitleRange(DelayedRangeList[i]);
    Indexes[i] := SubtitleRange.Node.Index;
  end;
  DelayedRangeList.Free;  

  UpdateDurationWithSubOnly;
  // FIX: same as MemoSubtitleTextChange/OffsetCurrentSubtitleStart-
  // /StopTime - ApplyDelay is what a "nudge time" keyboard shortcut
  // ultimately calls (via TUndoableDelayTask.DoTask), so holding such a
  // key down can call this many times/sec through Windows' own key-repeat.
  // Immediate defaulted to True here, forcing a synchronous WAV redraw on
  // every one of those repeats on top of the sort/repaint work just above.
  WAVDisplayer.UpdateView([uvfRange], False);
  vtvSubsList.Repaint;
end;

//------------------------------------------------------------------------------

procedure TMainForm.DeleteSubtitles(var Indexes : array of Integer);
var I, Idx : Integer;
    SubtitleRange : TSubtitleRange;
    NodeToFocus : PVirtualNode;
begin
  DiagLog('DeleteSubtitles: ' + IntToStr(Length(Indexes)) + ' subtitle(s)');
  g_WebRWSynchro.BeginWrite;
  try
    for I := High(Indexes) downto Low(Indexes) do
    begin
      Idx := Indexes[I];
      SubtitleRange := TSubtitleRange(WAVDisplayer.RangeList[Idx]);
      ErrorReportForm.DeleteError(SubtitleRange);
      vtvSubsList.DeleteNode(SubtitleRange.Node);
      WAVDisplayer.DeleteRangeAtIdx(Idx, False);

      // Update SearchNodeIndex  (TODO : SearchPos)
      if (SearchNodeIndex > Idx) then
        Dec(SearchNodeIndex);
      if (SearchNodeIndex >= Idx) then
        SearchPos := 1;
    end;
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  WAVDisplayer.UpdateView([uvfRange]);

  // Set focus
  Idx := Indexes[0];
  if (Idx > 0) then
  begin
    // Get the subtitle range just before the first deleted one
    SubtitleRange := TSubtitleRange(WAVDisplayer.RangeList[Idx - 1]);
    // The node to focus is the node just after it
    NodeToFocus := vtvSubsList.GetNext(SubtitleRange.Node);
  end
  else
  begin
    NodeToFocus := vtvSubsList.GetFirst;
  end;

  if Assigned(NodeToFocus) then
  begin
    FocusNode(NodeToFocus, False);
  end;

  UpdateDurationWithSubOnly;
end;

//------------------------------------------------------------------------------

procedure TMainForm.DeleteSubtitle(Index : Integer);
var ParamArray : array[0..0] of Integer;
begin
  ParamArray[0] := Index;
  DeleteSubtitles(ParamArray);
end;

//------------------------------------------------------------------------------

procedure TMainForm.JsDeleteSubtitle(Index : Integer);
var UndoableDeleteTask : TUndoableDeleteTask;
begin
  UndoableDeleteTask := TUndoableDeleteTask.Create;
  UndoableDeleteTask.SetCapacity(1);
  UndoableDeleteTask.AddSubtitleIndex(Index);
  UndoableDeleteTask.DoTask;
  PushUndoableTask(UndoableDeleteTask);
end;

//------------------------------------------------------------------------------

procedure TMainForm.CloneSubtitles(var Indexes : array of Integer; List : TList);
var i, idx : integer;
    Range, RangeClone : TRange;
begin
  List.Clear;
  for i := Low(Indexes) to High(Indexes) do
  begin
    idx := Indexes[i];
    Range := WAVDisplayer.RangeList[Idx];
    RangeClone := SubRangeFactory.CreateRange;
    RangeClone.Assign(Range);
    List.Add(RangeClone);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.RestoreSubtitles(List : TList; Indexes : TIntegerDynArray);
var i : integer;
    Range : TSubtitleRange;
    Node : PVirtualNode;
begin
  for i := List.Count-1 downto 0 do
  begin
    Range := List[i];
    Node := AddSubtitle(Range, False);
    Range.Node := Node;
  end;

  if Assigned(Indexes) then
  begin
    for i := 0 to List.Count-1 do
    begin
      Range := List[i];
      Indexes[i] := Range.Node.Index;    
    end;
  end;

  CurrentProject.IsDirty := True;
  UpdateDurationWithSubOnly;
  WAVDisplayer.UpdateView([uvfRange]);
  vtvSubsList.Repaint;
end;

//------------------------------------------------------------------------------

// FEATURE (Preferences > Subtitle > "Split at cursor: divide text lines
// between the two subtitles"): divides a subtitle's text into the part for
// the first subtitle and the part for the second one, like the original
// VisualSubSync did. Returns False (nothing to divide) when the text has
// fewer than 2 non-empty lines - the caller then keeps the old behaviour
// (whole text copied into both).
//  - 2 lines: first line / second line. 3+ lines: the first half (rounded
//    up) / the rest.
//  - HTML-like tags (<i>, <b>, <u>, <font ...>) still open at the end of the
//    first part are closed there and re-opened at the start of the second
//    part, so neither subtitle is left with an unmatched tag.
//  - A leading ASS override block on the first line (e.g. {\an8}) is
//    repeated at the start of the second part, so the position is kept.
//  - SplitPos (FEATURE): the text cursor position, counted with each line
//    break as ONE character (RichEdit's own counting - see
//    TMainForm.GetSplitTextCaretPos). When it is somewhere inside the text
//    (not at the very start or end), the text is cut exactly there - even
//    in the middle of a line - instead of using the line rule above; the
//    spaces/line breaks at the cut are dropped. 0 = the line rule.
function DivideSubtitleTextLines(const Text : WideString;
  out FirstText, SecondText : WideString; SplitPos : Integer = 0) : Boolean;
var S, Sep, Rest, TagText, Inner, TagName, Prefix, Suffix, LeadBlock, N : string;
    Lines : array of string;
    Count, FirstCount, i, j, P : Integer;
    OpenTexts, OpenNames : TStringList;
    CutAtCursor : Boolean;
begin
  Result := False;
  FirstText := Text;
  SecondText := Text;

  S := Text;
  if Pos(#13#10, S) > 0 then
    Sep := #13#10
  else
    Sep := #10;

  // Split into lines
  SetLength(Lines, 0);
  Rest := S;
  P := Pos(Sep, Rest);
  while P > 0 do
  begin
    SetLength(Lines, Length(Lines) + 1);
    Lines[High(Lines)] := Copy(Rest, 1, P - 1);
    Delete(Rest, 1, P - 1 + Length(Sep));
    P := Pos(Sep, Rest);
  end;
  SetLength(Lines, Length(Lines) + 1);
  Lines[High(Lines)] := Rest;

  // FEATURE: cut at the text cursor, when it is inside the text.
  CutAtCursor := False;
  if (SplitPos > 0) then
  begin
    // Same counting as the cursor: every line break = 1 character.
    N := StringReplace(S, #13#10, #10, [rfReplaceAll]);
    N := StringReplace(N, #13, #10, [rfReplaceAll]);
    if (SplitPos < Length(N)) then
    begin
      Prefix := TrimRight(Copy(N, 1, SplitPos));
      Suffix := TrimLeft(Copy(N, SplitPos + 1, MaxInt));
      // Cursor only before/after spaces at the very start/end => as if it
      // were at the start/end: keep the line rule.
      if (Prefix <> '') and (Suffix <> '') then
      begin
        Prefix := StringReplace(Prefix, #10, Sep, [rfReplaceAll]);
        Suffix := StringReplace(Suffix, #10, Sep, [rfReplaceAll]);
        CutAtCursor := True;
      end;
    end;
  end;

  if not CutAtCursor then
  begin
    // Ignore trailing empty lines
    Count := Length(Lines);
    while (Count > 0) and (Trim(Lines[Count - 1]) = '') do
      Dec(Count);
    if Count < 2 then
      Exit;

    FirstCount := (Count + 1) div 2;
    Prefix := '';
    for i := 0 to FirstCount - 1 do
    begin
      if i > 0 then Prefix := Prefix + Sep;
      Prefix := Prefix + Lines[i];
    end;
    Suffix := '';
    for i := FirstCount to Count - 1 do
    begin
      if i > FirstCount then Suffix := Suffix + Sep;
      Suffix := Suffix + Lines[i];
    end;
  end;

  // Leading ASS override block, e.g. {\an8}
  LeadBlock := '';
  if (Length(Lines[0]) > 0) and (Lines[0][1] = '{') then
  begin
    P := Pos('}', Lines[0]);
    if (P > 0) and (Pos('\', Copy(Lines[0], 1, P)) > 0) then
      LeadBlock := Copy(Lines[0], 1, P);
  end;

  // Find the tags still open at the end of the first part
  OpenTexts := TStringList.Create;
  OpenNames := TStringList.Create;
  try
    i := 1;
    while i <= Length(Prefix) do
    begin
      if Prefix[i] = '<' then
      begin
        j := PosEx('>', Prefix, i + 1);
        if j = 0 then
          Break;
        TagText := Copy(Prefix, i, j - i + 1);
        Inner := Trim(LowerCase(Copy(Prefix, i + 1, j - i - 1)));
        if (Length(Inner) > 0) and (Inner[1] = '/') then
        begin
          TagName := Trim(Copy(Inner, 2, MaxInt));
          // close the most recent matching open tag
          for P := OpenNames.Count - 1 downto 0 do
            if OpenNames[P] = TagName then
            begin
              OpenNames.Delete(P);
              OpenTexts.Delete(P);
              Break;
            end;
        end
        else
        begin
          P := Pos(' ', Inner);
          if P > 0 then
            TagName := Copy(Inner, 1, P - 1)
          else
            TagName := Inner;
          if (TagName = 'i') or (TagName = 'b') or (TagName = 'u') or
             (TagName = 'font') then
          begin
            OpenNames.Add(TagName);
            OpenTexts.Add(TagText);
          end;
        end;
        i := j + 1;
      end
      else
        Inc(i);
    end;

    // Close them at the end of the first part (innermost first) ...
    for P := OpenNames.Count - 1 downto 0 do
      Prefix := Prefix + '</' + OpenNames[P] + '>';
    // ... and re-open them at the start of the second part (same order)
    TagText := '';
    for P := 0 to OpenTexts.Count - 1 do
      TagText := TagText + OpenTexts[P];
    Suffix := TagText + Suffix;
  finally
    OpenNames.Free;
    OpenTexts.Free;
  end;

  if (LeadBlock <> '') and not ((Length(Suffix) > 0) and (Suffix[1] = '{')) then
    Suffix := LeadBlock + Suffix;

  FirstText := Prefix;
  SecondText := Suffix;
  Result := True;
end;

//------------------------------------------------------------------------------

// FEATURE: the text cursor position to split the text at (see
// DivideSubtitleTextLines), or 0 = use the line rule. Only when the text box
// really shows this subtitle (it is the selected one and its text is the
// same, nothing selected in it): splitting another subtitle from the
// waveform, or with text selected (e.g. the whole subtitle), keeps the line
// rule. SelStart is RichEdit's own counting (a line break = 1 character),
// the same counting DivideSubtitleTextLines uses for SplitPos.
function TMainForm.GetSplitTextCaretPos(SubRange : TSubtitleRange) : Integer;
var MemoText, SubText : WideString;
begin
  Result := 0;
  if (SubRange = nil) or (vtvSubsList.FocusedNode <> SubRange.Node) then
    Exit;
  if (MemoSubtitleText.SelLength <> 0) then
    Exit;
  MemoText := StringReplace(MemoSubtitleText.Text, #13#10, #10, [rfReplaceAll]);
  MemoText := StringReplace(MemoText, #13, #10, [rfReplaceAll]);
  SubText := StringReplace(SubRange.Text, #13#10, #10, [rfReplaceAll]);
  SubText := StringReplace(SubText, #13, #10, [rfReplaceAll]);
  if (MemoText <> SubText) then
    Exit;
  Result := MemoSubtitleText.SelStart;
end;

procedure TMainForm.SplitSubtitle(Index, SplitTime, BlankTime : Integer);
var SubRange, NewSubRange : TSubtitleRange;
    NewNode : PVirtualNode;
    NodeData : PTreeData;
    SplitTime1, SplitTime2 : Integer;
    FullVOText : WideString;
    FirstText, SecondText : WideString;
    TextDivided : Boolean;
    JSCurrentSub, JSPreviousSub, JSNextSub : TSubtitleRange;
begin
  TextDivided := False;
  SubRange := TSubtitleRange(WAVDisplayer.RangeList[Index]);

  // VO Sync Fix: capture whatever VO text is currently shown for this
  // subtitle (override if present, otherwise computed from RangeListVO
  // over its full, not-yet-split time span) BEFORE the split. The
  // chronologically first half keeps this as its own override, so the
  // user can manually divide it between the two new subtitles -- there's
  // no way for the app to guess where in the text the split should fall.
  if SubRange.VOTextOverride <> '' then
    FullVOText := SubRange.VOTextOverride
  else
    FullVOText := GetVOText(vtvSubsList.GetNodeData(SubRange.Node), False);

  NewSubRange := TSubtitleRange(SubRangeFactory.CreateRange);
  NewSubRange.Assign(SubRange);

  SplitTime1 := SplitTime - BlankTime;
  SplitTime2 := SplitTime;
  // Make sure there is enough space for the blank time
  if (SplitTime1 < SubRange.StartTime) or (SplitTime2 > SubRange.StopTime) then
  begin
    // no blank time
    SplitTime1 := SplitTime - 1;
    SplitTime2 := SplitTime;
  end;
  // Make sur there is no overlapping
  if (SplitTime1 = SplitTime2) then
  begin
    SplitTime1 := SplitTime1 - 1;
  end;
  SubRange.StopTime := SplitTime1;
  NewSubRange.StartTime := SplitTime2;

  // First (chronologically) subtitle: full text as editable override.
  // Second (chronologically) subtitle: starts empty, also editable.
  SubRange.VOTextOverride := FullVOText;
  NewSubRange.VOTextOverride := '';
  NewSubRange.VOTextOverrideBeforeNoVO := '';

  // FEATURE: optionally divide the text lines between the two subtitles
  // (Preferences > Subtitle). Karaoke subtitles (with SubTime) keep the
  // previous behaviour, since their text is rebuilt from timing data.
  if ConfigObject.SplitDivideLines and (Length(SubRange.SubTime) = 0) then
  begin
    if DivideSubtitleTextLines(SubRange.Text, FirstText, SecondText, FSplitTextPos) then
    begin
      SubRange.Text := FirstText;
      NewSubRange.Text := SecondText;
      TextDivided := True;
    end;
  end;

  // Update SearchIdx and SearchPos

  NewNode := vtvSubsList.InsertNode(SubRange.Node, amInsertAfter);
  NodeData := vtvSubsList.GetNodeData(NewNode);
  NodeData.Range := NewSubRange;
  NewSubRange.Node := NewNode;
  g_WebRWSynchro.BeginWrite;
  try
    WAVDisplayer.AddRange(NewSubRange);
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  // Fork (Spirit): the general plugin's OnSplitSubtitle may divide the text
  // (when it was not divided above) and put the cut on a scene change. Undo
  // of the split puts back the first subtitle's times and text and removes
  // the second one, so these changes are undone with it.
  if Assigned(GeneralJSPlugin) then
  begin
    GetCurrentPreviousNextSubtitles(SubRange.Node, JSCurrentSub, JSPreviousSub, JSNextSub);
    if JSNextSub = NewSubRange then
    begin
      GeneralJSPlugin.NotifySplitSubtitle(JSCurrentSub, JSPreviousSub, JSNextSub);
      TextDivided := True;
    end;
  end;
  vtvSubsList.Repaint;
  FullSortTreeAndSubList;

  if Assigned(vtvSubsList.FocusedNode) then
    UpdateMemoVO(vtvSubsList.GetNodeData(vtvSubsList.FocusedNode));

  // The first subtitle's text changed: refresh the text box and waveform
  if TextDivided then
  begin
    WAVDisplayer.UpdateView([uvfRange]);
    if Assigned(vtvSubsList.FocusedNode) then
      vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
  end;
end;

// -----------------------------------------------------------------------------

// Used by the Undo of Split (TUndoableSplitTask) to put back the original
// full text of the first subtitle. Does nothing if the text is unchanged.
procedure TMainForm.RestoreSubtitleText(Index : Integer; const Text : WideString);
var SubRange : TSubtitleRange;
begin
  SubRange := GetAt(Index);
  if (SubRange = nil) or (SubRange.Text = Text) then
    Exit;
  g_WebRWSynchro.BeginWrite;
  try
    SubRange.Text := Text;
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;
  WAVDisplayer.UpdateView([uvfRange]);
  if Assigned(vtvSubsList.FocusedNode) then
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
  vtvSubsList.Repaint;
end;

// -----------------------------------------------------------------------------

function TMainForm.SetSubtitleTime(Index, NewStartTime, NewStopTime : Integer) : Integer;
var SubRange : TSubtitleRange;
    NewText : WIdeString;
begin
  try
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[Index]);
    SubRange.StartTime := NewStartTime;
    SubRange.StopTime := NewStopTime;
    if (Length(SubRange.SubTime) > 0) then
    begin
      NewText := CalculateNewTextFromSubTime(SubRange);
      if (NewText <> SubRange.Text) then
        SubRange.Text := NewText;
    end;    
    FullSortTreeAndSubList;
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  if (WAVDisplayer.SelectedRange = SubRange) then
  begin
    WAVDisplayer.Selection.StartTime := NewStartTime;
    WAVDisplayer.Selection.StopTime := NewStopTime;
  end;

  WAVDisplayer.UpdateView([uvfRange]);
  if (Length(SubRange.SubTime) > 0) then
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
  vtvSubsList.Repaint;

  UpdateDurationWithSubOnly;

  Result := SubRange.Node.Index;
end;

// -----------------------------------------------------------------------------

function TMainForm.MergeSubtitles(var FIndexes : array of Integer; MergeType : TMergeType) : TSubtitleRange;
var i, idx : integer;
    AccuText : WideString;
    LastStopTime : Integer;
    FirstRange, SubRange : TSubtitleRange;
    DialogDash : WideString;
begin
  // Follows the same ParamCheckSpaceAfterDash setting the Greek typography
  // QC plugin uses (0=no space, 1=space) - one shared setting for both, so
  // merged dialogue lines and QC checking agree on the same convention
  // instead of drifting apart. Fork: GetPluginParamValue gives the value in
  // use (the active preset's), even when that check is off.
  // Fork: only for Greek. Other languages get '- ' (the form Spirit's
  // dialog check expects; its typography turns it into an en dash in
  // UTF-8 French files).
  if not SameText(GetTargetLanguage, 'EL') then
    DialogDash := '- '
  else if GetPluginParamValue('Fansubbers.gr Greek typography', 'ParamCheckSpaceAfterDash') = 1 then
    DialogDash := '- '
  else
    DialogDash := '-';

  idx := FIndexes[Low(FIndexes)];
  FirstRange := TSubtitleRange(WAVDisplayer.RangeList[idx]);
  if (MergeType = mtDialog) then
    AccuText := DialogDash + FirstRange.Text
  else if (MergeType = mtOneLine) then
    AccuText := TrimRight(FirstRange.Text)
  else
    AccuText := FirstRange.Text;

  LastStopTime := FirstRange.StopTime;
  for i := Low(FIndexes) + 1 to High(FIndexes) do
  begin
    idx := FIndexes[i];
    SubRange := TSubtitleRange(WAVDisplayer.RangeList[idx]);
    if (MergeType = mtDialog) then
      AccuText := AccuText + CRLF + DialogDash + SubRange.Text
    else if (MergeType = mtOneLine) then
      AccuText := TrimRight(AccuText) + ' ' + TrimLeft(SubRange.Text)
    else
      AccuText := AccuText + CRLF + SubRange.Text;
    LastStopTime := Max(LastStopTime, SubRange.StopTime);
  end;
  Result := TSubtitleRange(SubRangeFactory.CreateRange);
  Result.Assign(FirstRange);
  Result.StopTime := LastStopTime;
  Result.Text := Trim(AccuText);
end;

// -----------------------------------------------------------------------------

procedure TMainForm.OnUndo(Sender: TTntRichEdit; UndoTask : TUndoableTask);
var UndoableSubTextTask : TUndoableSubTextTask;
begin
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    UndoableSubTextTask := TUndoableSubTextTask.Create;
    UndoableSubTextTask.SetData(vtvSubsList.FocusedNode.Index, UndoTask);
    PushUndoableTask(UndoableSubTextTask);
  end
  else
    PushUndoableTask(UndoTask);
end;

// -----------------------------------------------------------------------------

procedure TMainForm.ProcessMultiChangeSub(ChangeList : TList; IsUndo : Boolean);
var i : integer;
    ChangeSubData : TChangeSubData;
    SubtitleRange : TSubtitleRange;
    ModifiedRangeList : TList;
begin
  if (not Assigned(ChangeList)) or (ChangeList.Count = 0) then
    Exit;

  ModifiedRangeList := TList.Create;
  g_WebRWSynchro.BeginWrite;
  try
    for i := 0 to ChangeList.Count-1 do
    begin
      ChangeSubData := ChangeList[i];
      SubtitleRange := TSubtitleRange(WavDisplayer.RangeList[ChangeSubData.Index]);
      ModifiedRangeList.Add(SubtitleRange);
      // Apply subtitle change
      if (ChangeSubData.StartChanged) then
        SubtitleRange.StartTime := ChangeSubData.GetStart(IsUndo);
      if (ChangeSubData.StopChanged) then
        SubtitleRange.StopTime := ChangeSubData.GetStop(IsUndo);
      if (ChangeSubData.TextChanged) then
        SubtitleRange.Text := ChangeSubData.GetText(IsUndo);
      if (ChangeSubData.SubTimeChanged) then
        SubtitleRange.SubTime := ChangeSubData.GetSubTime(IsUndo);
      if (SubtitleRange = WavDisplayer.SelectedRange) then
      begin
        // Change selection
        if (ChangeSubData.StartChanged) then
          WavDisplayer.Selection.StartTime := SubtitleRange.StartTime;
        if (ChangeSubData.StopChanged) then
          WavDisplayer.Selection.StopTime := SubtitleRange.StopTime;
      end;
    end;
    // Sort subtitles
    FullSortTreeAndSubList;
    CurrentProject.IsDirty := True;
  finally
    g_WebRWSynchro.EndWrite;
  end;

  // Update indexes which have been changed during sorting
  for i := 0 to ModifiedRangeList.Count-1 do
  begin
    ChangeSubData := ChangeList[i];
    SubtitleRange := ModifiedRangeList[i];
    ChangeSubData.Index := SubtitleRange.Node.Index;
  end;
  ModifiedRangeList.Free;

  UpdateDurationWithSubOnly;
  WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
  vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
  vtvSubsList.Repaint;
end;

//==============================================================================

procedure TMainForm.ClearStack(Stack : TObjectStack);
begin
  while (Stack.Count > 0) do
  begin
    Stack.Pop.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.PushUndoableTask(UndoableTask : TUndoableTask);
var TopTask : TUndoableTask;
    TaskMerged : Boolean;
begin
  ClearStack(RedoStack);
  ActionRedo.Enabled := False;
  TaskMerged := False;
  // Try to merge the new task with the task on top of stack
  if (UndoStack.Count > 0) then
  begin
    TopTask := TUndoableTask(UndoStack.Peek);
    TaskMerged := TopTask.Merge(UndoableTask);
  end;
  if (not TaskMerged) then
  begin
    UndoStack.Push(UndoableTask);
  end
  else
  begin
    // Free the undoable task it has been merged with the top task
    UndoableTask.Free;
  end;
  ActionUndo.Enabled := True;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionUndoExecute(Sender: TObject);
var UndoableTask : TUndoableTask;
begin
  if MainForm.ActiveControl = MemoTextPipe then
   begin
    MemoTextPipe.Undo;
    Exit;
   end;

  if (UndoStack.Count > 0) then
  begin
    UndoableTask := TUndoableTask(UndoStack.Pop);
    UndoableTask.UndoTask;
    RedoStack.Push(UndoableTask);
    ActionUndo.Enabled := (UndoStack.Count > 0);
    ActionRedo.Enabled := (RedoStack.Count > 0);
    CheckResynchToolMenu;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionRedoExecute(Sender: TObject);
var UndoableTask : TUndoableTask;
begin
  if (RedoStack.Count > 0) then
  begin
    UndoableTask := TUndoableTask(RedoStack.Pop);
    UndoableTask.DoTask;
    UndoStack.Push(UndoableTask);
    ActionUndo.Enabled := (UndoStack.Count > 0);
    ActionRedo.Enabled := (RedoStack.Count > 0);
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.IsTimingMode : Boolean;
begin
  Result := (bttWorkingMode.Tag = 1)
end;

function TMainForm.IsNormalMode : Boolean;
begin
  Result := (bttWorkingMode.Tag = 0)
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionWAVDisplayScrollRightExecute(Sender: TObject);
begin
  WAVDisplayer.Scroll(25);
end;

procedure TMainForm.ActionWAVDisplayScrollLeftExecute(Sender: TObject);
begin
  WAVDisplayer.Scroll(-25);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowHideSceneChangeExecute(Sender: TObject);
begin
  WAVDisplayer.SceneChangeEnabled := not WAVDisplayer.SceneChangeEnabled;
  WAVDisplayer.UpdateView([uvfRange]);
  ConfigObject.ShowSceneChange := WAVDisplayer.SceneChangeEnabled;
  MenuItemShowHideSceneChange.Checked := ConfigObject.ShowSceneChange;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TagText(StartTag, StopTag : WideString);
begin
  if MemoSubtitleText.Focused then
    TagTextMemo(StartTag, StopTag)
  else
    TagTextLines(StartTag, StopTag);
end;

//------------------------------------------------------------------------------

procedure TMainForm.TagTextMemo(StartTag, StopTag : WideString);
var SelStart, SelLength : Integer;
    OldSelText : WideString;
begin
  // FIX: this used to slice MemoSubtitleText.Text (a WideString, where
  // Delphi normalizes every line break to CRLF, 2 characters) using
  // MemoSubtitleText.SelStart/SelLength -- but those are RichEdit-internal
  // positions, where a line break between paragraphs counts as only 1
  // character. The two disagree by exactly 1 character for every line
  // break already passed, so text on line 1 (no line break crossed yet)
  // tagged correctly, but a word on line 2 or later got its tag inserted
  // one character early/late, chopping a letter off one side. Working
  // entirely through SelText sidesteps the mismatch, since the control
  // itself resolves SelStart/SelLength to the right underlying position
  // -- there's no separate coordinate system to convert between.
  SelStart := MemoSubtitleText.SelStart;
  SelLength := MemoSubtitleText.SelLength;

  TTntRichEditCustomUndo(MemoSubtitleText).SaveSelectionInfo;

  if (SelLength > 0) then
  begin
    // Put tag around selection
    OldSelText := MemoSubtitleText.SelText;
    MemoSubtitleText.SelText := StartTag + OldSelText + StopTag;
    MemoSubtitleText.SelStart := SelStart;
    MemoSubtitleText.SelLength := Length(StartTag) + Length(OldSelText) + Length(StopTag);
  end
  else if (SelStart = 0) then
  begin
    // Put tag around the entire text
    MemoSubtitleText.SelectAll;
    OldSelText := MemoSubtitleText.SelText;
    MemoSubtitleText.SelText := StartTag + OldSelText + StopTag;
    // Just place the cursor at the start
    MemoSubtitleText.SelStart := 0;
    MemoSubtitleText.SelLength := 0;
  end
  else
  begin
    // Insert tag at the cursor place
    MemoSubtitleText.SelText := StartTag + StopTag;
    // Place the cursor after the start tag
    MemoSubtitleText.SelStart := SelStart + Length(StartTag);
    MemoSubtitleText.SelLength := 0;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TagTextLines(StartTag, StopTag : WideString);
var Cursor : PVirtualNode;
    NodeData : PTreeData;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
    TaggedText : WideString;
    SubtitleRange : TSubtitleRange;
begin
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  Cursor := vtvSubsList.GetFirstSelected;
  while (Cursor <> nil) do
  begin
    NodeData := vtvSubsList.GetNodeData(Cursor);
    SubtitleRange := NodeData.Range;
    TaggedText := StartTag + SubtitleRange.Text + StopTag;
    if (TaggedText <> SubtitleRange.Text) then
    begin
      ChangeSubData := TChangeSubData.Create(Cursor.Index);
      ChangeSubData.OldText := SubtitleRange.Text;
      ChangeSubData.NewText := TaggedText;
      SubtitleRange.Text := TaggedText;
      MultiChangeTask.AddData(ChangeSubData);
    end;
    Cursor := vtvSubsList.GetNextSelected(Cursor);
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.TagText(TagType : TTagType);
var Ext : WideString;
begin

  // italic: <i></i> or {\i1}{\i0}
  // bold: <b></b> or {\b1}{\b0}
  // underline: <u></u> or {\u1}{\u0}
  // font size: <font size="10"></font> {\fs10}
  // font color: <font color="#FF0000"></font> {\1c&H000000&}
  // {\an1} ...
  // {\pos  ...

  Ext := WideLowerCase(WideExtractFileExt(CurrentProject.SubtitlesFile));
  if (Ext = '.srt') then
  begin
    case TagType of
    ttItalic: TagText('<i>','</i>');
    ttBold: TagText('<b>','</b>');
    ttUnderline: TagText('<u>','</u>');
    ttSize: TagText('<font size="16">','</font>');
    ttPosBottomLeft: TagText('{\an1}','');
    ttPosBottomMiddle: TagText('{\an2}','');
    ttPosBottomRight: TagText('{\an3}','');
    ttPosMiddleLeft: TagText('{\an4}','');
    ttPosMiddleMiddle: TagText('{\an5}','');
    ttPosMiddleRight: TagText('{\an6}','');
    ttPosTopLeft: TagText('{\an7}','');
    ttPosTopMiddle: TagText('{\an8}','');
    ttPosTopRight: TagText('{\an9}','');
    end;
  end
  else if (Ext = '.ass') or (Ext = '.ssa') then
  begin
    case TagType of
    ttItalic: TagText('{\i1}','{\i0}');
    ttBold: TagText('{\b1}','{\b0}');
    ttUnderline: TagText('{\u1}','{\u0}');
    ttSize: TagText('{\fs16}','{\fs}');
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionTextItalicExecute(Sender: TObject);
begin
  TagText(ttItalic);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionTextBoldExecute(Sender: TObject);
begin
  TagText(ttBold);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionTextUnderlineExecute(Sender: TObject);
begin
  TagText(ttUnderline);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionTextColorExecute(Sender: TObject);
var
  ColorDialog : TColorDialog;
  R, G, B : Byte;
  HtmlHex, AssHex : string;
  Ext : WideString;
  DialogConfirmed : Boolean;
  PersistIniFile : TIniFile;
begin
  ColorDialog := TColorDialog.Create(Self);
  try
    // cdFullOpen shows the "custom colors" grid expanded right away,
    // instead of behind the "Define Custom Colors >>" button -- since
    // it's now pre-loaded with the user's saved colors, there's no
    // reason to make them click through to see them.
    ColorDialog.Options := ColorDialog.Options + [cdFullOpen];
    if ConfigObject.TextColorCustomColors <> '' then
      ColorDialog.CustomColors.Text := StringReplace(ConfigObject.TextColorCustomColors, '|', sLineBreak, [rfReplaceAll]);
    ColorDialog.Color := clWhite;

    DialogConfirmed := ColorDialog.Execute;

    // Persist whatever custom colors are now in the picker's grid
    // regardless of OK/Cancel -- a color defined in the grid and then
    // "Cancel"ed out of should still be there next time, same as the
    // Windows custom colors picker behaves within a single session. This
    // is a small, standalone write (just the one key), not a full
    // SaveSettings, so it stays cheap even if this runs on every color
    // pick during a long subtitling session.
    ConfigObject.TextColorCustomColors := StringReplace(ColorDialog.CustomColors.Text, sLineBreak, '|', [rfReplaceAll]);
    try
      PersistIniFile := TIniFile.Create(GetIniFilename);
      try
        PersistIniFile.WriteString('Misc', 'TextColorCustomColors', ConfigObject.TextColorCustomColors);
      finally
        PersistIniFile.Free;
      end;
    except
      // Non-critical -- if this particular write fails, the color still
      // works for the rest of this session, it just won't carry over to
      // the next one. Not worth interrupting the user's tagging flow for.
    end;

    if not DialogConfirmed then
      Exit; // user cancelled -- insert nothing

    // TColor is stored as $00BBGGRR (Windows COLORREF byte order).
    R := ColorDialog.Color and $FF;
    G := (ColorDialog.Color shr 8) and $FF;
    B := (ColorDialog.Color shr 16) and $FF;

    HtmlHex := Format('%.2x%.2x%.2x', [R, G, B]);
    // ASS/SSA color tags use BGR byte order, not RGB.
    AssHex := Format('%.2x%.2x%.2x', [B, G, R]);

    Ext := WideLowerCase(WideExtractFileExt(CurrentProject.SubtitlesFile));
    if (Ext = '.srt') then
      TagText('<font color="#' + HtmlHex + '">', '</font>')
    else if (Ext = '.ass') or (Ext = '.ssa') then
      TagText('{\1c&H' + AssHex + '&}', '{\1c}');
  finally
    ColorDialog.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionTextSizeExecute(Sender: TObject);
begin
  TagText(ttSize);
end;

//------------------------------------------------------------------------------

procedure TMainForm.vtvSubsListBeforeCellPaint(Sender: TBaseVirtualTree;
  TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
  CellPaintMode: TVTCellPaintMode; CellRect: TRect; var ContentRect: TRect);
var CurrentSub, PreviousSub, NextSub : TSubtitleRange;
    NewColor : TColor;
begin
  if GeneralJSPlugin.IsColumnBGColorized(Column) then
  begin
    GetCurrentPreviousNextSubtitles(Node, CurrentSub, PreviousSub, NextSub);
    NewColor := GeneralJSPlugin.GetColumnBgColor(Column, CurrentSub, PreviousSub, NextSub);
    TargetCanvas.Brush.Color := NewColor;
    TargetCanvas.FillRect(CellRect);
    if vtvSubsList.Selected[Node] then
    begin
      // No selection blending
      vtvSubsList.SelectionBlendFactor := 2;
    end
    else
    begin
      // default
      vtvSubsList.SelectionBlendFactor := 255;
    end;
  end
  else
  begin
    // default  
    vtvSubsList.SelectionBlendFactor := 255;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.vtvSubsListPaintText(Sender: TBaseVirtualTree;
  const TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
  TextType: TVSTTextType);
begin
  if GeneralJSPlugin.IsColumnBGColorized(Column) then
  begin
    // Force default text color
    TargetCanvas.Font.Color := clWindowText;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionStripTagsExecute(Sender: TObject);
var Cursor : PVirtualNode;
    NodeData : PTreeData;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
    StrippedText : WideString;
    SubtitleRange : TSubtitleRange;
begin
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  Cursor := vtvSubsList.GetFirstSelected;
  while (Cursor <> nil) do
  begin
    NodeData := vtvSubsList.GetNodeData(Cursor);
    SubtitleRange := NodeData.Range;
    StrippedText := StripTags(SubtitleRange.Text);
    if (StrippedText <> SubtitleRange.Text) then
    begin
      ChangeSubData := TChangeSubData.Create(Cursor.Index);
      ChangeSubData.OldText := SubtitleRange.Text;
      ChangeSubData.NewText := StrippedText;
      SubtitleRange.Text := StrippedText;
      MultiChangeTask.AddData(ChangeSubData);
    end;
    Cursor := vtvSubsList.GetNextSelected(Cursor);
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.pmiToggleColumn(Sender: TObject);
var Column : TVirtualTreeColumn;
    SelectedMenuItem : TMenuItem;
begin
  if (Sender is TTntMenuItem) then
  begin
    SelectedMenuItem := (Sender as TMenuItem);
    Column := (TObject(SelectedMenuItem.Tag) as TVirtualTreeColumn);
    if (SelectedMenuItem.Checked) then
    begin
      ShowColumn(Column, False, True);
    end
    else
    begin
      ShowColumn(Column, True, True);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionOpenProjectFolderExecute(Sender: TObject);
var ProjectFolder : WideString;
begin
  ProjectFolder := WideExtractFilePath(CurrentProject.Filename);
  ShellExecute(Handle, 'explore', PWideChar(ProjectFolder), nil,
    nil, SW_SHOWNORMAL);
end;

//------------------------------------------------------------------------------

procedure TMainForm.InsertSceneChange(SrcSCArray : TIntegerDynArray);
var SCArray : TIntegerDynArray;
    SceneChangeFileName : WideString;
begin
  g_SceneChangeWrapper.Insert(SrcSCArray);
  SCArray := g_SceneChangeWrapper.GetSCArray;
  WAVDisplayer.SetSceneChangeList(SCArray);
  WAVDisplayer.UpdateView([uvfRange]);
  SceneChangeFileName := WideChangeFileExt(CurrentProject.VideoSource,
    '.scenechange');
  if WideFileExists(SceneChangeFileName) then
  begin
    SaveSceneChange(SceneChangeFileName, SCArray);
  end;
end;

function TMainForm.DeleteSceneChange(StartTimeMs, StopTimeMs : Integer) : TIntegerDynArray;
var SCArray :TIntegerDynArray;
    SceneChangeFileName : WideString;
begin
  Result := g_SceneChangeWrapper.Delete(StartTimeMs, StopTimeMs);
  SCArray := g_SceneChangeWrapper.GetSCArray;
  WAVDisplayer.SetSceneChangeList(SCArray);
  WAVDisplayer.UpdateView([uvfRange]);
  SceneChangeFileName := WideChangeFileExt(CurrentProject.VideoSource,
    '.scenechange');
  if WideFileExists(SceneChangeFileName) then
  begin
    SaveSceneChange(SceneChangeFileName, SCArray);
  end;
end;

procedure TMainForm.ActionDeleteSceneChangeExecute(Sender: TObject);
var UndoableDeleteSceneChange : TUndoableDeleteSceneChange;
begin
  if (WAVDisplayer.SelectionIsEmpty) then
    Exit;
  if (not g_SceneChangeWrapper.Contains(WAVDisplayer.Selection.StartTime,
      WAVDisplayer.Selection.StopTime)) then
    Exit;

  UndoableDeleteSceneChange := TUndoableDeleteSceneChange.Create;
  UndoableDeleteSceneChange.SetData(WAVDisplayer.Selection.StartTime,
    WAVDisplayer.Selection.StopTime);
  UndoableDeleteSceneChange.DoTask;
  PushUndoableTask(UndoableDeleteSceneChange);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionReloadExecute(Sender: TObject);
var Index : Integer;
begin
  if CheckSubtitlesAreSaved then
  begin
    if Assigned(vtvSubsList.FocusedNode) then
    begin
      Index := vtvSubsList.FocusedNode.Index;
    end
    else
    begin
      Index := -1;
    end;

    if WideFileExists(CurrentProject.SubtitlesVO) then
    begin
      ShowStatusBarMessage('Reloading VO reference subtitles...');
      LoadVO(CurrentProject.SubtitlesVO);
    end;
    ShowStatusBarMessage('Reloading subtitles...');
    LoadSubtitles(CurrentProject.SubtitlesFile, CurrentProject.IsUTF8);
    // BUG FIX (Antonis+Trias, 20/9/2026): same root cause as the one in
    // ActionSaveAsExecute -- LoadSubtitles alone leaves every range's
    // VOTextOverride empty. Re-attach from the current file's own
    // .override sidecar (if one exists) so a plain Reload never silently
    // wipes overrides that were already saved to disk.
    LoadVOOverridesFile(CurrentProject.SubtitlesFile);
    // Same repaint fix as ActionSaveAsExecute -- see the comment there.
    vtvSubsList.Invalidate;
    if Assigned(vtvSubsList.FocusedNode) then
      UpdateMemoVO(vtvSubsList.GetNodeData(vtvSubsList.FocusedNode));
    SelectNodeAtIndex(Index);
    ClearStack(RedoStack);
    ClearStack(UndoStack);
    ActionUndo.Enabled := False;
    ActionRedo.Enabled := False;
    CurrentProject.IsDirty := False;
  end;
  AdjustShowVO;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionMergeWithPreviousExecute(Sender: TObject);
var Node : PVirtualNode;
begin
  Node := vtvSubsList.GetFirstSelected;
  if not Assigned(Node) then Exit;
  Node := vtvSubsList.GetPrevious(Node);
  if not Assigned(Node) then Exit;
  Merge(mtNormal, mrWithPrevious);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionMergeWithNextExecute(Sender: TObject);
var Node : PVirtualNode;
begin
  Node := vtvSubsList.GetFirstSelected;
  if not Assigned(Node) then Exit;
  Node := vtvSubsList.GetNext(Node);
  if not Assigned(Node) then Exit;
  Merge(mtNormal, mrWithNext);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionMergeDialogExecute(Sender: TObject);
begin
  if (vtvSubsList.SelectedCount > 1) then
  begin
    Merge(mtDialog, mrSelected);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionMergeOnOneLineExecute(Sender: TObject);
begin
  if (vtvSubsList.SelectedCount > 1) then
  begin
    Merge(mtOneLine, mrSelected);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnJavascriptAction(Sender : TObject);
var JsAction : TJavascriptAction;
begin
  if (Sender is TJavascriptAction) then
  begin
    JsAction := (Sender as TJavascriptAction);

    UndoableMultiChangeTask := TUndoableMultiChangeTask.Create;

    GeneralJSPlugin.Eval(JsAction.JSObjectName + '.onExecute();');

    if (UndoableMultiChangeTask.GetCount > 0) then
    begin
      SortAfterJSChange(UndoableMultiChangeTask);
      PushUndoableTask(UndoableMultiChangeTask);
      // Do not free the task, it's on the stack now
      UndoableMultiChangeTask := nil;
      UpdateAfterJSChange;
    end
    else
    begin
      FreeAndNil(UndoableMultiChangeTask);
    end;
  end;
end;

//------------------------------------------------------------------------------

// Fork: a script may move a subtitle past its neighbours (for example "Move
// current and next subtitles to audio cursor" with the cursor before the
// previous subtitle, or a double-click on a start pushed after the next one
// by an overlapping previous subtitle). The list was then left out of order,
// and later steps worked on the wrong subtitles (wrong previous / next,
// access violations). It is sorted again, as after Delay, and the undo of the
// change keeps pointing at the right subtitles (its indexes are updated, as
// in ProcessMultiChangeSub).
procedure TMainForm.SortAfterJSChange(Task : TUndoableMultiChangeTask);
var i : Integer;
    Ranges : TList;
    InOrder : Boolean;
begin
  InOrder := True;
  for i := 1 to WAVDisplayer.RangeList.Count-1 do
    if WAVDisplayer.RangeList[i].StartTime < WAVDisplayer.RangeList[i-1].StartTime then
    begin
      InOrder := False;
      Break;
    end;
  if InOrder then
    Exit;
  Ranges := TList.Create;
  try
    for i := 0 to Task.GetCount-1 do
      Ranges.Add(WAVDisplayer.RangeList[Task.GetDataAt(i).Index]);
    FullSortTreeAndSubList;
    for i := 0 to Task.GetCount-1 do
      Task.GetDataAt(i).Index := TSubtitleRange(Ranges[i]).Node.Index;
  finally
    Ranges.Free;
  end;
  vtvSubsList.Repaint;
  WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateAfterJSChange;
var SubtitleRange : TSubtitleRange;
    NodeData : PTreeData;
    SelStart, SelLength : Integer;
begin
  CallJSOnSubtitleModification;
  
  // Update MemoSubtitleText if changed
  if Assigned(vtvSubsList.FocusedNode) then
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    SubtitleRange := NodeData.Range;
    if (MemoSubtitleText.Text <> SubtitleRange.Text) then
    begin
      SelStart := MemoSubtitleText.SelStart;
      SelLength := MemoSubtitleText.SelLength;

      vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);

      MemoSubtitleText.SelStart := SelStart;
      MemoSubtitleText.SelLength := SelLength;
    end;
  end;
  // Update subtitle list and wavdisplay
  vtvSubsList.Repaint;
  WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
  WAVDisplayer1SelectionChange(WAVDisplayer);
  CurrentProject.IsDirty := True;
end;

//------------------------------------------------------------------------------

procedure TMainForm.RegisterJavascriptAction(AName, ACaption, ADefaultShortcut : WideString);
var JSAction : TJavascriptAction;
    NewItem : TTntMenuItem;
begin
  JSAction := TJavascriptAction.Create(TntActionList1);
  JSAction.Caption := '[js] ' + ACaption;
  JSAction.Name := AName;
  JSAction.JSObjectName := AName;
  JSAction.ShortCut := TextToShortCut(ADefaultShortcut);
  JSAction.Tag := 1;
  JSAction.OnExecute := OnJavascriptAction;
  JSAction.ActionList := TntActionList1;

  NewItem := TTntMenuItem.Create(Self);
  NewItem.Action := JSAction;
  NewItem.Caption := StringReplace(NewItem.Caption, '[js] ', '', [rfReplaceAll]);
  // FEATURE: 'Fix typos' (ITASA common-errors rules) inserts Italian
  // replacement text (e.g. "Signor/Signora") - not appropriate for
  // Greek/English subtitles. Enabled only for Italian-target projects;
  // this sets the initial state at registration time (startup, before
  // any project is necessarily loaded yet) - EnableJavascriptItemMenu/
  // DisableJavascriptItemMenu get called again whenever the project's
  // target language actually changes, to keep this in sync afterward.
  if ACaption = 'Fix typos' then
    NewItem.Enabled := SameText(GetTargetLanguage, 'IT');
  MenuItemJSTools.Add(NewItem);
end;

// FIX: the four helpers below look up a JS Tools menu item by caption and
// used it straight away. An item only exists if the JS plugin that
// registers it is installed - e.g. "Fix typos" comes from
// jsplugin\general\action_itasa.js - so removing such a plugin made
// MenuItemJSTools.Find return nil and the app crashed with an access
// violation on opening any subtitle (UpdateFixTyposMenuState calls
// Enable/DisableJavascriptItemMenu('Fix typos')). Same for a plugin asking
// for a separator next to a caption that doesn't exist. A missing item is
// now simply ignored.
procedure TMainForm.DisableJavascriptItemMenu(ACaption : WideString);
 var NewItem : TMenuItem;
begin
 NewItem := MenuItemJSTools.Find(ACaption);
 if Assigned(NewItem) then
   NewItem.Enabled := False;
end;

procedure TMainForm.EnableJavascriptItemMenu(ACaption : WideString);
 var NewItem : TMenuItem;
begin
 NewItem := MenuItemJSTools.Find(ACaption);
 if Assigned(NewItem) then
   NewItem.Enabled := True;
end;

procedure TMainForm.InsertBreakBeforeJavascriptMenuItem(ACaption : WideString);
 var NewItem : TMenuItem;
begin
 NewItem := MenuItemJSTools.Find(ACaption);
 if Assigned(NewItem) then
   MenuItemJSTools.InsertNewLineBefore(NewItem);
end;

procedure TMainForm.InsertBreakAfterJavascriptMenuItem(ACaption : WideString);
 var NewItem : TMenuItem;
begin
 NewItem := MenuItemJSTools.Find(ACaption);
 if Assigned(NewItem) then
   MenuItemJSTools.InsertNewLineAfter(NewItem);
end;

function TMainForm.GetSubCount : Integer;
begin
  Result := vtvSubsList.RootNodeCount;
end;

// FIX: read the values in use (those of the active preset when one is
// loaded), not the app's own saved values: with a preset, the ini file keeps
// the app's values, so the AI got the app's line lengths instead of the
// preset's, and Merge dialog in Greek its dash. "Enabled" gives 1 when the
// check is on. A check that is not loaded falls back to the ini, as before.
function TMainForm.GetPluginParamValue(JsSection, JsParameter : WideString) : Integer;
var IniFile : TIniFile;
    IniFilename, V : WideString;
    i, j, R : Integer;
    Info : TJSPluginInfo;
    P : PJSPluginParam;
begin
  // Fork: what runs on an Italian or Greek project with its checks on.
  if SameText(JsSection, 'Typography') and SameText(JsParameter, 'Enabled') and
    LangBlocksTypography then
    Exit(0);
  if SameText(JsSection, 'Line') then
  begin
    R := LangLineMax;
    if (R > 0) and LangLineValue(GetTargetLanguage, JsParameter, R, V) then
      Exit(StrToIntDef(V, 0));
  end;
  for i := 0 to ConfigObject.ListJSPlugin.Count - 1 do
  begin
    Info := TJSPluginInfo(ConfigObject.ListJSPlugin[i]);
    if not SameText(Info.Name, JsSection) then
      Continue;
    if SameText(JsParameter, 'Enabled') then
      Exit(Ord(Info.Enabled));
    for j := 0 to Info.ParamList.Count - 1 do
    begin
      P := PJSPluginParam(Info.ParamList[j]);
      if SameText(P.Name, JsParameter) then
        case P.ParamType of
          jsptBoolean : Exit(Ord(P.BooleanValue));
          jsptInteger : Exit(P.IntegerValue);
          jsptDouble : Exit(Round(P.DoubleValue));
          jsptWideString : Exit(StrToIntDef(P.WideStringValue, 0));
        else
          Exit(0);
        end;
    end;
  end;
  IniFilename := GetIniFilename;
  try
    IniFile := TIniFile.Create(IniFilename);
    Result := IniFile.ReadInteger(JsSection,JsParameter,0);
  except
    Result := 0;
  end;
  IniFile.Free;
end;

procedure TMainForm.SetPluginParamValue(JsSection, JsParameter : WideString; Value: Integer);
var IniFile : TIniFile;
    IniFilename : WideString;
begin
  IniFilename := GetIniFilename;
  try
    IniFile := TIniFile.Create(IniFilename);
    IniFile.WriteInteger(JsSection,JsParameter,Value);
  except
  end;
  IniFile.Free;
end;

function TMainForm.GetCursorPosition : Integer;
begin
 Result := WavDisplayerCursorPos;
end;

procedure TMainForm.SetSubColor(StartIndex,LastIndex : Integer; Color : TColor);
 var I : Integer;
begin
 try
  if g_GlobalContext.SubList.Count>0 then
   if StartIndex <= LastIndex then
    if (StartIndex >= 1) AND (LastIndex-1 <= g_GlobalContext.SubList.Count) then
     begin
      for I := StartIndex to LastIndex do
       begin
        g_GlobalContext.SubList[I-1].MarkColor := Color;
       end;
      WAVDisplayer.UpdateView([uvfRange]);
     end;
 except
 end;
end;

procedure TMainForm.ResetSubColor;
 var I : Integer;
begin
 try
  if g_GlobalContext.SubList.Count>0 then
   begin
    for I := 0 to g_GlobalContext.SubList.Count-1 do
     begin
      g_GlobalContext.SubList[I].MarkColor := $000000;
     end;
     WAVDisplayer.UpdateView([uvfRange]);
   end;
 except
 end;
end;

procedure TMainForm.SetSubIcon(Index : Integer; BitMapIndex : Integer);
begin
 try
  if g_GlobalContext.SubList.Count>0 then
  if (BitMapIndex>=0) AND (BitMapIndex <= 6) then
   begin
    g_GlobalContext.SubList[Index-1].IconIndex := BitMapIndex;
    WAVDisplayer.UpdateView([uvfRange]);
   end;
 except
 end;
end;

function TMainForm.GetFirst : TSubtitleRange;
var Node : PVirtualNode;
    NodeData : PTreeData;
begin
  Node := vtvSubsList.GetFirst;
  if Assigned(Node) then
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    Result := NodeData.Range;
  end else begin
    Result := nil;
  end;
end;

function TMainForm.GetNext(SubtitleRange : TSubtitleRange) : TSubtitleRange;
var Node : PVirtualNode;
    NodeData : PTreeData;
begin
  Node := vtvSubsList.GetNext(SubtitleRange.Node);
  if Assigned(Node) then
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    Result := NodeData.Range;
  end else begin
    Result := nil;
  end;
end;

function TMainForm.GetPrevious(SubtitleRange : TSubtitleRange) : TSubtitleRange;
var Node : PVirtualNode;
    NodeData : PTreeData;
begin
  Node := vtvSubsList.GetPrevious(SubtitleRange.Node);
  if Assigned(Node) then
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    Result := NodeData.Range;
  end else begin
    Result := nil;
  end;
end;

function TMainForm.GetSelectedCount : Integer;
begin
  Result := vtvSubsList.SelectedCount;
end;

function TMainForm.GetFirstSelected : TSubtitleRange;
var Node : PVirtualNode;
    NodeData : PTreeData;
begin
  Node := vtvSubsList.GetFirstSelected;
  if Assigned(Node) then
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    Result := NodeData.Range;
  end else begin
    Result := nil;
  end;
end;

function TMainForm.GetNextSelected(SubtitleRange : TSubtitleRange) : TSubtitleRange;
var Node : PVirtualNode;
    NodeData : PTreeData;
begin
  Node := vtvSubsList.GetNextSelected(SubtitleRange.Node);
  if Assigned(Node) then
  begin
    NodeData := vtvSubsList.GetNodeData(Node);
    Result := NodeData.Range;
  end else begin
    Result := nil;
  end;
end;

function TMainForm.GetAt(Index : Integer) : TSubtitleRange;
begin
  if (Index >= 0) and (Index < WAVDisplayer.RangeList.Count) then
    Result := TSubtitleRange(WAVDisplayer.RangeList[Index])
  else
    Result := nil;
end;

//------------------------------------------------------------------------------

procedure TMainForm.LoadPresetFile(Filename : WideString);
var FilenameOnly : WideString;
    I : Integer;
begin
  if WideFileExists(Filename) then
  begin
    begin
      // Fork: the app settings, then the preset on top (nothing left over
      // from a preset loaded before).
      ConfigObject.ApplyPresetFile(Filename);
      SetShortcut(IsTimingMode);
      ApplyMouseSettings;
      ApplyFontSettings;
      ApplyMiscSettings;
      // FIX: a preset also holds the waveform colours (and "Improve
      // visibility of scene changes"); apply them at once, as at startup -
      // before, the waveform kept its old look until it was scrolled.
      WAVDisplayer.UpdateColors;
    end;
    // Fork: the preset may set the language (dictionary sites, language-only
    // plugins).
    SyncDictionaryLanguagesToTarget;
    UpdateFixTyposMenuState;
    // Check the menu item
    FilenameOnly := WideExtractFileName(Filename);
    for i:= 0 to MenuItemLoadPresets.Count-1 do
    begin
      MenuItemLoadPresets[i].Checked := (MenuItemLoadPresets[i].Hint = FilenameOnly);
    end;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionLoadPresetsExecute(Sender: TObject);
var Name : string;
begin
  OpenDialogPresets.Filter := 'Presets file|*.INI' + '|' + 'All files (*.*)|*.*';
  if not OpenDialogPresets.Execute then
    Exit;
  // Fork: a VSS 2 / Enhanced preset whose old checks this version replaces
  // is imported (converted copy) and that copy is used, never applied as it
  // is (its old checks would be read but not shown).
  if PresetNeedsImport(OpenDialogPresets.FileName) then
  begin
    Name := ImportPreset(OpenDialogPresets.FileName,
      'To be used, this preset must be imported: a converted copy is saved in your presets.');
    if Name <> '' then
      UsePreset(Name);
    Exit;
  end;
  LoadPresetFile(OpenDialogPresets.FileName);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionCopyExecute(Sender: TObject);
var actCtrl : TWinControl;
begin
  actCtrl := Screen.ActiveControl;
  if (actCtrl is TCustomEdit) then
    TCustomEdit(actCtrl).CopyToClipboard
  else if (actCtrl is TVirtualStringTree) then
  begin
    CopyVTVToClipboard(TVirtualStringTree(actCtrl));
  end;
end;


//------------------------------------------------------------------------------

procedure TMainForm.ActionCopyUpdate(Sender: TObject);
var actCtrl : TWinControl;
begin
  actCtrl := Screen.ActiveControl;
  ActionCopy.Enabled := ((actCtrl is TCustomEdit) and (TCustomEdit(actCtrl).SelLength > 0))
    or ((actCtrl is TVirtualStringTree) and (TVirtualStringTree(actCtrl).SelectedCount > 0));
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnLoadPresetMenuItemClick(Sender: TObject);
var MenuItem : TTntMenuItem;
begin
  if (Sender is TTntMenuItem) then
  begin
    MenuItem := Sender as TTntMenuItem;
    UsePreset(MenuItem.Hint);
  end;
end;

// Fork: loads a preset (built-in or the user's) for the project, as the
// Presets menu does.
procedure TMainForm.UsePreset(const Name : WideString);
begin
  LoadPresetFile(PresetFilePath(Name));
  CurrentProject.Presets := Name;
  // FIX: with no project open, choosing a preset marked the empty project
  // as modified, and opening the next one asked to save the file "".
  if CurrentProject.Filename <> '' then
    CurrentProject.IsDirty := True;
  // Fork (as in Spirit): the preset's dictionary, else the language's.
  SyncSpellDictionaryToLanguage(True);
end;

procedure TMainForm.NoActivePreset;
begin
  OnClearPresetMenuItemClick(nil);
end;

// Fork: after the preset manager changed the presets: menu filled again,
// and the active preset loaded again if it was the one edited.
procedure TMainForm.PresetsChanged(const EditedName : WideString);
var i : Integer;
begin
  FillPresetsMenu;
  if (EditedName <> '') and SameText(EditedName, ConfigObject.PresetFile) then
  begin
    LoadPresetFile(PresetFilePath(EditedName));
    SyncSpellDictionaryToLanguage(True);
  end
  else
    for i := 0 to MenuItemLoadPresets.Count-1 do
      MenuItemLoadPresets[i].Checked := (ConfigObject.PresetFile <> '') and
        SameText(MenuItemLoadPresets[i].Hint, ConfigObject.PresetFile);
end;

function TMainForm.CurrentLanguage : WideString;
begin
  Result := GetTargetLanguage;
end;

procedure TMainForm.OnManagePresetsMenuItemClick(Sender: TObject);
begin
  ShowPresetManager;
end;

// Fork: no preset: the app settings, all of them. Before (as in VSS), the
// settings the last preset loaded stayed (only its language and lengthening
// target were forgotten).
procedure TMainForm.ApplyAppSettingsNoPreset;
var i : Integer;
begin
  ConfigObject.RestoreAppSettings;
  SetShortcut(IsTimingMode);
  ApplyMouseSettings;
  ApplyFontSettings;
  ApplyMiscSettings;
  WAVDisplayer.UpdateColors;
  SyncDictionaryLanguagesToTarget;
  UpdateFixTyposMenuState;
  for i := 0 to MenuItemLoadPresets.Count-1 do
    MenuItemLoadPresets[i].Checked := False;
end;

// Fork: forget the active preset: back to the app settings.
procedure TMainForm.OnClearPresetMenuItemClick(Sender: TObject);
begin
  ApplyAppSettingsNoPreset;
  SyncSpellDictionaryToLanguage(False);
  if Assigned(CurrentProject) and (CurrentProject.Presets <> '') then
  begin
    CurrentProject.Presets := '';
    if CurrentProject.Filename <> '' then // FIX: see UsePreset
      CurrentProject.IsDirty := True;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.FillPresetsMenu;
var FFindFileAttrs : Integer;
    FSearchRec : TSearchRecW;
    FileList : TTntStringList;
    NewMenuItem : TTntMenuItem;
    i : Integer;
begin
  // Fork: the built-in presets and the user's (preset manager); filled
  // again after the manager changed them.
  MenuItemLoadPresets.Clear;
  FileList := TTntStringList.Create;
  ListPresetNames(FileList);

  for i:=0 to FileList.Count-1 do
  begin
    NewMenuItem := TTntMenuItem.Create(MenuItemLoadPresets);
    NewMenuItem.AutoHotkeys := maManual;
    NewMenuItem.Caption := FileList[i];
    NewMenuItem.Hint := FileList[i];
    NewMenuItem.OnClick := OnLoadPresetMenuItemClick;
    NewMenuItem.Checked := SameText(FileList[i], ConfigObject.PresetFile);
    MenuItemLoadPresets.Add(NewMenuItem);
  end;
  // Add special "Clear list" menu
  NewMenuItem := TTntMenuItem.Create(MenuItemLoadPresets);
  NewMenuItem.Caption := '-';
  MenuItemLoadPresets.Add(NewMenuItem);

  NewMenuItem := TTntMenuItem.Create(MenuItemLoadPresets);
  NewMenuItem.Caption := 'Manage presets...';
  NewMenuItem.OnClick := OnManagePresetsMenuItemClick;
  MenuItemLoadPresets.Add(NewMenuItem);

  // Fork: back to the project's / the app's language and target
  NewMenuItem := TTntMenuItem.Create(MenuItemLoadPresets);
  NewMenuItem.Caption := 'No active preset';
  NewMenuItem.OnClick := OnClearPresetMenuItemClick;
  MenuItemLoadPresets.Add(NewMenuItem);

  NewMenuItem := TTntMenuItem.Create(MenuItemLoadPresets);
  NewMenuItem.Action := ActionLoadPresets;
  NewMenuItem.Caption := 'Browse...';
  MenuItemLoadPresets.Add(NewMenuItem);

  FileList.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SetSelection(Start, Stop : Integer);
begin
  WAVDisplayer.ClearSelection;
  WAVDisplayer.Selection.StartTime := Start;
  WAVDisplayer.Selection.StopTime := Stop;
  WAVDisplayer.ZoomCenteredOn(Start + ((Stop - Start) div 2), 20000);
  WAVDisplayer1SelectionChange(WAVDisplayer);
  WAVDisplayer.UpdateView([uvfRange]);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowSilentZonesExecute(Sender: TObject);
var IniFile : TIniFile;
begin
  if (SilentZoneForm = nil) then
  begin
    SilentZoneForm := TSilentZoneForm.Create(Self, WAVDisplayer);
    SilentZoneForm.udDuration.Position := ConfigObject.SilentZoneDuration;
    SilentZoneForm.udThreshold.Position := ConfigObject.SilentZoneThreshold;
    IniFile := TIniFile.Create(GetIniFilename);
    LoadFormPosition(IniFile, SilentZoneForm);
    IniFile.Free;
  end;
  SilentZoneForm.PopupParent := Self;
  SilentZoneForm.Visible := True;
  SilentZoneForm.UpdateData;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnLoadDictionary(Sender: TObject);
begin
  SubMenuItemSpellcheck.Enabled:= False;
  FSpellChecker.Initialize((Sender as TBgThreadTask).Param);
end;

procedure TMainForm.OnLoadDictionaryTerminate(Sender: TObject);
var Event1, Event2 : TNotifyEvent;
    i : Integer;
begin
  SubMenuItemSpellcheck.Enabled:= True;
  if (MemoSubtitleText.Tag = 1) then
  begin
    TagHighlight(MemoSubtitleText, WAVDisplayer.KaraokeSelectedIndex);
  end;

  // Enable dictionary loading menus
  for i := 0 to SubMenuItemSpellcheck.Count-1 do
  begin
    Event1 := SubMenuItemSpellcheck.Items[i].OnClick;
    Event2 := Self.OnSpellcheckLanguageMenuItemClick;
    if (@Event1 = @Event2) then
    begin
      SubMenuItemSpellcheck.Items[i].Enabled := True;
    end;
  end;

  StartupDictionary := FSpellChecker.GetCurrentDictName;
  if Assigned(CurrentProject) and (CurrentProject.Filename <> '') then
  begin
    if (CurrentProject.Dictionary <> StartupDictionary) then
    begin
      CurrentProject.Dictionary := StartupDictionary;
      SaveProject(CurrentProject, True);
    end;
  end;
end;

procedure TMainForm.LoadDict(Idx : Integer);
var i, OldIdx : Integer;
    BgThreadTask : TBgThreadTask;
    Event1, Event2 : TNotifyEvent;
begin
  OldIdx := FSpellChecker.GetDictIdx(FSpellChecker.GetCurrentDictName);
  if (Idx = OldIdx) then
    Exit; // Already loaded

  // First remove previous dictionary from memory
  FSpellChecker.Cleanup;

  // Update display
  if (MemoSubtitleText.Tag = 1) then
  begin
    TagHighlight(MemoSubtitleText, WAVDisplayer.KaraokeSelectedIndex);
  end;

  // Disable dictionary loading menus
  for i := 0 to SubMenuItemSpellcheck.Count-1 do
  begin
    Event1 := SubMenuItemSpellcheck.Items[i].OnClick;
    Event2 := Self.OnSpellcheckLanguageMenuItemClick;
    if (@Event1 = @Event2) then
    begin
      SubMenuItemSpellcheck.Items[i].Enabled := False;
      if (SubMenuItemSpellcheck.Items[i].Tag = Idx) then
      begin
        SubMenuItemSpellcheck.Items[i].Checked := True;
      end;
    end;
  end;

  // Load new dictionary in background
  BgThreadTask := TBgThreadTask.Create(True, tpLowest);
  BgThreadTask.FreeOnTerminate := True;
  BgThreadTask.OnExecute := OnLoadDictionary;
  BgThreadTask.OnTerminate := OnLoadDictionaryTerminate;
  BgThreadTask.Param := Idx;
  BgThreadTask.Resume;
end;

procedure TMainForm.OnSpellcheckLanguageMenuItemClick(Sender: TObject);
begin
  LoadDict( (Sender as TMenuItem).Tag );
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionLiveSpellCheckExecute(Sender: TObject);
begin
  MenuItemLiveSpellcheck.Checked := not MenuItemLiveSpellcheck.Checked;
  if (MemoSubtitleText.Tag = 1) then
  begin
    TagHighlight(MemoSubtitleText, WAVDisplayer.KaraokeSelectedIndex);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MemoSubPopupMenuPopup(Sender: TObject);
var P : TPoint;
    AWord : WideString;
    Suggestions: TTntStrings;
    i, ii, j, jc: Integer;
    mi : TTntMenuItem;
    WordInfo : TWordInfo;
begin
  // "Suggest Translation" first: the spellcheck code below can Exit early.
  RebuildSuggestTranslationMenu;

  // Remove all old item before undo if any
  while (MemoSubPopupMenu.Items[0] <> pmiMemoSubUndo) do
  begin
    MemoSubPopupMenu.Items.Delete(0);
  end;

  if (not MenuItemLiveSpellcheck.Checked) or (not FSpellChecker.IsInitialized) then
    Exit;

  P := MemoSubPopupMenu.PopupPoint;
  if not GetWordAt(MemoSubtitleText, P.X, P.Y, WordInfo) then
    Exit;
  AWord := Copy(MemoSubtitleText.Text, WordInfo.Position, WordInfo.Length);

  if FSpellChecker.Spell(AWord) AND FSpellChecker.IsThesaurusInitialized AND
    (FSpellChecker.GetTotalMeanings(AWord) > 0) then
  begin
    j := 0;
    mi := nil;
    for i := 0 to FSpellChecker.GetTotalMeanings(AWord)-1 do
    begin
      for ii := 0 to FSpellChecker.GetTotalSynonymsByMeaningIndex(AWord,i+1)-1 do
        begin
          mi := TTntMenuItem.Create(Self);
          mi.AutoHotkeys := maManual;
          mi.ImageIndex := 55;
          mi.Caption := FSpellChecker.GetSynonym(AWord,i+1,ii+1) + chr(32) + FSpellChecker.GetMeaning(AWord, i+1);
          mi.Hint := FSpellChecker.GetSynonym(AWord,i+1,ii+1);
          mi.OnClick := OnSpellcheckSuggestionMenuItemClick;
          MemoSubPopupMenu.Items.Insert(j, mi);
          Inc(j);
        end;

      // -
      mi := TTntMenuItem.Create(Self);
      mi.Caption := cLineCaption;
      MemoSubPopupMenu.Items.Insert(j, mi);
      Inc(j);

    end;
  end;

  if not FSpellChecker.Spell(AWord) then
  begin
    j := 0;
    mi := nil;
    Suggestions := TTntStringList.Create;
    FSpellChecker.Suggest(AWord, Suggestions);
    for i := 0 to Suggestions.Count-1 do
    begin
      mi := TTntMenuItem.Create(Self);
      mi.AutoHotkeys := maManual;
      mi.Caption := Suggestions[i];
      mi.Hint := Suggestions[i];
      mi.ImageIndex := 56;
      mi.OnClick := OnSpellcheckSuggestionMenuItemClick;
      MemoSubPopupMenu.Items.Insert(i, mi);
      Inc(j);
    end;
    if (Suggestions.Count = 0) then
    begin
      mi := TTntMenuItem.Create(Self);
      mi.Caption := '(No suggestions)';
      mi.ImageIndex := 56;
      mi.Enabled := False;
      MemoSubPopupMenu.Items.Insert(0, mi);
      Inc(j);
    end;
    Suggestions.Free;
    // Add to dictionary
    mi := TTntMenuItem.Create(Self);
    mi.Caption := '=> Add to dictionary';
    mi.ImageIndex := 19;
    mi.OnClick := OnSpellcheckAddToDictionaryMenuItemClick;
    MemoSubPopupMenu.Items.Insert(j, mi);
    Inc(j);
    // Ignore
    mi := TTntMenuItem.Create(Self);
    mi.Caption := '=> Ignore';
    mi.ImageIndex := 50;
    mi.OnClick := OnSpellcheckIgnoreMenuItemClick;
    MemoSubPopupMenu.Items.Insert(j, mi);
    Inc(j);
    // -
    mi := TTntMenuItem.Create(Self);
    mi.Caption := cLineCaption;
    MemoSubPopupMenu.Items.Insert(j, mi);
    Inc(j);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnSpellcheckSuggestionMenuItemClick(Sender: TObject);
var TextBegin, TextEnd : WideString;
    P : TPoint;
    WordInfo : TWordInfo;
    SelStart : Integer;
begin
  P := MemoSubPopupMenu.PopupPoint;
  if not GetWordAt(MemoSubtitleText, P.X, P.Y, WordInfo) then
    Exit;
  TextBegin := Copy(MemoSubtitleText.Text, 1, WordInfo.Position - 1);
  TextEnd := Copy(MemoSubtitleText.Text, WordInfo.Position + WordInfo.Length, MaxInt);
  SelStart := MemoSubtitleText.SelStart;
  MemoSubtitleText.Text := TextBegin + (Sender as TTntMenuItem).Hint + TextEnd;
  MemoSubtitleText.SelStart := SelStart;
  CurrentProject.IsDirty := True;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnSpellcheckAddToDictionaryMenuItemClick(Sender: TObject);
var P : TPoint;
    WordInfo : TWordInfo;
    AWord : WideString;
begin
  P := MemoSubPopupMenu.PopupPoint;
  if not GetWordAt(MemoSubtitleText, P.X, P.Y, WordInfo) then
    Exit;
  AWord := Copy(MemoSubtitleText.Text, WordInfo.Position, WordInfo.Length);
  FSpellChecker.Add(AWord);

  // FIX: previously the personal dictionary was only written to disk in
  // FormDestroy, i.e. on a clean app close - any word added during a
  // session that ended in a crash or a forced close (Task Manager, power
  // loss, etc.) was silently lost, with no warning to the user. Saving
  // right here, immediately after every addition, means a word is safe
  // the moment it's added, regardless of how the session later ends.
  // Wrapped in try/except so a save hiccup (e.g. a locked file) can never
  // crash the app over something as minor as a dictionary addition.
  try
    {$IFNDEF enhanced}
    FSpellChecker.SavePersonalDict(g_DictPath + 'perso.dic');
    {$ELSE}
    FSpellChecker.SavePersonalDict(WideIncludeTrailingBackslash(g_AppDataDictPath) + 'perso.dic');
    {$ENDIF}
  except
  end;

  if (MemoSubtitleText.Tag = 1) then
  begin
    TagHighlight(MemoSubtitleText, WAVDisplayer.KaraokeSelectedIndex);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.OnSpellcheckIgnoreMenuItemClick(Sender: TObject);
var P : TPoint;
    WordInfo : TWordInfo;
    AWord : WideString;
begin
  P := MemoSubPopupMenu.PopupPoint;
  if not GetWordAt(MemoSubtitleText, P.X, P.Y, WordInfo) then
    Exit;
  AWord := Copy(MemoSubtitleText.Text, WordInfo.Position, WordInfo.Length);
  FSpellChecker.Ignore(AWord);
  if (MemoSubtitleText.Tag = 1) then
  begin
    TagHighlight(MemoSubtitleText, WAVDisplayer.KaraokeSelectedIndex);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.MenuItemGetMoreDictionariesClick(Sender: TObject);
begin
  ShellExecute(Handle, 'open', PChar('http://extensions.openoffice.org/'), '', '', SW_SHOWNORMAL);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSpellCheckExecute(Sender: TObject);
var SpellUndoableTask : TUndoableMultiChangeTask;
    IniFile : TIniFile;
begin
  if (not FSpellChecker.IsInitialized) then
  begin
    Exit;
  end;

  if (SpellCheckForm = nil) then
  begin
    SpellCheckForm := TSpellCheckForm.Create(Self);
    IniFile := TIniFile.Create(GetIniFilename);
    LoadFormPosition(IniFile, SpellCheckForm);
    IniFile.Free;    
  end;
  SpellCheckForm.ShowModal;

  SpellUndoableTask := SpellCheckForm.GetUndoableTask;
  if Assigned(SpellUndoableTask) then
  begin
    if (SpellUndoableTask.GetCount > 0) then
    begin
      PushUndoableTask(SpellUndoableTask);
      CurrentProject.IsDirty := True;
      WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
      vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
      vtvSubsList.Repaint;
      SpellCheckForm.Reset;
    end
    else
    begin
      FreeAndNil(SpellUndoableTask);
    end;
  end;
end;

//------------------------------------------------------------------------------

function TMainForm.GetSpellChecker : THunspellChecker;
begin
  Result := FSpellChecker;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSpellCheckUpdate(Sender: TObject);
begin
  ActionSpellCheck.Enabled := FSpellChecker.IsInitialized;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionInsertSceneChangeExecute(Sender: TObject);
var UndoableInsertSceneChange : TUndoableInsertSceneChange;
    CursorPos : Integer;
begin
  CursorPos := WAVDisplayer.GetCursorPos;
  if g_SceneChangeWrapper.Contains(CursorPos,CursorPos) then
    Exit;

  UndoableInsertSceneChange := TUndoableInsertSceneChange.Create;
  UndoableInsertSceneChange.SetData(CursorPos);
  UndoableInsertSceneChange.DoTask;
  PushUndoableTask(UndoableInsertSceneChange);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPasteExecute(Sender: TObject);
var actCtrl : TWinControl;
    SubList : TList;
    UndoableMultiAddTask : TUndoableMultiAddTask;
begin
  actCtrl := Screen.ActiveControl;
  if (actCtrl is TCustomEdit) then
  begin
    TCustomEdit(actCtrl).PasteFromClipboard;
  end
  else if (actCtrl is TVirtualStringTree) then
  begin
    SubList := TList.Create;
    PasteClipboard(SubList, SubRangeFactory);
    if (SubList.Count > 0) then
    begin
      // TODO : maybe check for duplicate sub when pasting ?
      UndoableMultiAddTask := TUndoableMultiAddTask.Create;
      UndoableMultiAddTask.SetData(SubList);
      UndoableMultiAddTask.DoTask;
      PushUndoableTask(UndoableMultiAddTask);
      CurrentProject.IsDirty := True;
    end;
    SubList.Free;
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPasteUpdate(Sender: TObject);
var actCtrl : TWinControl;
begin
  actCtrl := Screen.ActiveControl;
  ActionPaste.Enabled := ((actCtrl is TCustomEdit) and TntClipboard.HasFormat(CF_TEXT))
    or ((actCtrl is TVirtualStringTree) and
      (TntClipboard.HasFormat(VSSClipBoardFORMAT) or TntClipboard.HasFormat(CF_TEXT)));
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionPasteAtCursorExecute(Sender: TObject);
var SubList : TList;
    UndoableMultiAddTask : TUndoableMultiAddTask;
    SubRange : TSubtitleRange;
    Delay, i : Integer;
begin
  SubList := TList.Create;
  PasteClipboard(SubList, SubRangeFactory);
  if (SubList.Count > 0) then
  begin
    // Delay each subtitle so the start time of the first subtitle match
    // the cursor position
    SubRange := SubList[0];
    Delay := SubRange.StartTime - WAVDisplayer.GetCursorPos;
    for i:=0 to SubList.Count-1 do
    begin
      SubRange := SubList[i];
      SubRange.StartTime := SubRange.StartTime - Delay;
      SubRange.StopTime := SubRange.StopTime - Delay;
    end;
    // TODO : maybe check for duplicate sub when pasting ?
    UndoableMultiAddTask := TUndoableMultiAddTask.Create;
    UndoableMultiAddTask.SetData(SubList);
    UndoableMultiAddTask.DoTask;
    PushUndoableTask(UndoableMultiAddTask);
    CurrentProject.IsDirty := True;
  end;
  SubList.Free;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionToggleVOExecute(Sender: TObject);
begin
  if not Assigned(CurrentProject) then // just to be sure
  begin
    TurnOffVO;
    AutoFitSubsListColumns;
    Exit;
  end;

  if WAVDisplayer.RangeListVO.Count > 0 then // VO are available
  begin
    if CurrentProject.ShowVO then
    begin
      TurnOffVO;
      CurrentProject.ShowVO := False;
      SaveProject(CurrentProject, True);
    end
    else
    begin
      TurnOnVO;
      CurrentProject.ShowVO := True;
      SaveProject(CurrentProject, True);
    end;
  end
  else // VO are unavailable
  begin
    // First of all try to reload
    if CurrentProject.SubtitlesVO <> '' then
      LoadVO(CurrentProject.SubtitlesVO);
    // If failed then ask for the file
    if WAVDisplayer.RangeListVO.Count <= 0 then
    begin
      TntOpenDialog1.FileName := CurrentProject.SubtitlesVO;
      TntOpenDialog1.Filter := 'SRT files (*.srt)|*.SRT' + '|' +
        'SSA/ASS files (*.ssa,*.ass)|*.SSA;*.ASS' + '|' +
        'All files (*.*)|*.*';
      SetOpenDialogPath(TntOpenDialog1);
      if TntOpenDialog1.Execute then
      begin
        if (CurrentProject.SubtitlesVO <> TntOpenDialog1.FileName) then
        begin
          CurrentProject.SubtitlesVO := TntOpenDialog1.FileName;
          SaveProject(CurrentProject, True);
        end;
        LoadVO(CurrentProject.SubtitlesVO);
      end;
    end;
    // Update preferences...
    if (WAVDisplayer.RangeListVO.Count > 0) and (not CurrentProject.ShowVO) then
    begin
      CurrentProject.ShowVO := True;
      SaveProject(CurrentProject, True);
    end;
    // ...and adjust the visual part
    AdjustShowVO;
  end;

  AutoFitSubsListColumns;

end;

//------------------------------------------------------------------------------

procedure TMainForm.TurnOffVO;
var VOColumn : TVirtualTreeColumn;
begin
  SplitterSubtitleVO.Visible := False;
  MemoSubtitleVO.Visible := False;
  pmiWAVDispCreateFromVO.Enabled := False;
  VOColumn := vtvSubsList.Header.Columns.Items[VO_COL_INDEX];
  ShowColumn(VOColumn, False);
  WAVDisplayer.ShowVO(False);
  WAVDisplayer.UpdateView([uvfPageSize]);
  TabSheetUrbanDictionary.TabVisible := False;
  TabSheetWordReference.TabVisible := False;
  TabSheetGlosbe.TabVisible := False;
  TabSheetTheFreeDictionary.TabVisible := False;
  if Assigned(TabSheetMerriamWebster) then
    TabSheetMerriamWebster.TabVisible := False;
end;

procedure TMainForm.TurnOnVO;
var VOColumn : TVirtualTreeColumn;
begin
  MemoSubtitleVO.Visible := True;
  pmiWAVDispCreateFromVO.Enabled := True;
  SplitterSubtitleVO.Visible := True;
  VOColumn := vtvSubsList.Header.Columns.Items[VO_COL_INDEX];
  ShowColumn(VOColumn, True);
  if ConfigObject.DisableVOShowTextInWAVDisplay = False then WAVDisplayer.ShowVO(True);
  WAVDisplayer.UpdateView([uvfPageSize]);
end;

procedure TMainForm.AdjustShowVO;
begin
  if WAVDisplayer.RangeListVO.Count > 0 then
    if CurrentProject.ShowVO then
      TurnOnVO
    else
      TurnOffVO
  else
    TurnOffVO
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionShowHideSubsExecute(Sender: TObject);
begin
  if ShowingSubs then
  begin // Hide subs
    VideoRenderer.HideSubtitle(True);
    ShowingSubs := False;
  end
  else
  begin // Show subs
    VideoRenderer.HideSubtitle(False);
    ShowingSubs := True;
  end;

  if ShowingVideo then
  begin
    if (VideoRenderer.IsPlaying or VideoRenderer.IsPaused) then
    begin
      UpdateSubtitleForPreview(True);
    end
    else
    begin
      ActionShowStartFrameExecute(nil);
    end;
  end;

  MenuShowHideSubtitles.Checked := ShowingSubs;
end;

//------------------------------------------------------------------------------

procedure TMainForm.UpdateDurationWithSubOnly;
var LastSub : TRange;
begin
  if (not (WAVDisplayer.IsPeakDataLoaded or VideoRenderer.IsOpen)) and (WAVDisplayer.RangeList.Count > 0) then
  begin
    // Use last subtitle stop time + 1 minute
    LastSub := WAVDisplayer.RangeList[WAVDisplayer.RangeList.Count - 1];
    WAVDisplayer.Length := LastSub.StopTime + (1 * 60 * 1000);
  end;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionTranslationTemplateExecute(Sender: TObject);
var Ext, TranslatedFilename : WideString;
    Translator : TTranslator;
    SubtitleRange, NewRange : TSubtitleRange;
    i : integer;
    UndoableMultiAddTask : TUndoableMultiAddTask;
    SubList : TList;
begin
  if not CheckSubtitlesAreSaved then
  begin
    Exit;
  end;

  TranslateForm := TTranslateForm.Create(nil);

  // Prefill the dialog
  Ext := WideExtractFileExt(CurrentProject.SubtitlesFile);
  TranslatedFilename := Copy(CurrentProject.SubtitlesFile, 1,
    Length(CurrentProject.SubtitlesFile) - Length(Ext)) + '.translated' + Ext;
  TranslateForm.SetTargetFile(TranslatedFilename);
  TranslateForm.SetHasVO(CurrentProject.SubtitlesVO <> '');

  if TranslateForm.ShowModal = mrOk then
  begin
    if (TranslateForm.GetTranslateSelectionType = tstAll) then
    begin
      Translator := TranslateForm.GetTranslator;
      SaveSubtitles(TranslateForm.GetTargetFile, CurrentProject.SubtitlesFile, CurrentProject.IsUTF8,
        False, Translator, False);
      FreeAndNil(Translator);
      // FIX: the project is switched to the new file only if it was written.
      if not WideFileExists(TranslateForm.GetTargetFile) then
      begin
        FreeAndNil(TranslateForm);
        Exit;
      end;

      ErrorReportForm.Clear;

      CurrentProject.SubtitlesVO := CurrentProject.SubtitlesFile;
      CurrentProject.SubtitlesFile := TranslateForm.GetTargetFile;

      LoadSubtitles(CurrentProject.SubtitlesFile, CurrentProject.IsUTF8);
      LoadVO(CurrentProject.SubtitlesVO);
      // The translation file just written and loaded is what is on disk
      // (SaveSubtitles no longer clears the flag for a file that was not
      // the project's own yet).
      CurrentProject.IsDirty := False;

      if (VideoRenderer.IsOpen) then
        VideoRenderer.SetSubtitleFilename(CurrentProject.SubtitlesFile);

      SelectNode(vtvSubsList.GetFirst);

      TurnOnVO;
      CurrentProject.ShowVO := True;
      SaveProject(CurrentProject, True);

      ClearStack(RedoStack);
      ClearStack(UndoStack);
      ActionUndo.Enabled := False;
      ActionRedo.Enabled := False;
    end
    else if (TranslateForm.GetTranslateSelectionType = tstMissingOnly) then
    begin
      g_WebRWSynchro.BeginWrite;
      try
        Translator := TranslateForm.GetTranslator;
        SubList := TList.Create;
        for i:=0 to WAVDisplayer.RangeListVO.Count-1 do
        begin
          SubtitleRange := TSubtitleRange(WAVDisplayer.RangeListVO[i]);
          if WAVDisplayer.RangeList.GetRangeIdxAt(SubtitleRange.GetMiddle) = -1 then
          begin
            NewRange := TSubtitleRange(SubRangeFactory.CreateRange);
            NewRange.Assign(SubtitleRange);
            NewRange.Text := Translator.Translate(SubtitleRange.Text);
            SubList.Add(NewRange);
          end;
        end;
        FreeAndNil(Translator);

        if (SubList.Count > 0) then
        begin
          UndoableMultiAddTask := TUndoableMultiAddTask.Create;
          UndoableMultiAddTask.SetData(SubList);
          UndoableMultiAddTask.DoTask;
          PushUndoableTask(UndoableMultiAddTask);
          CurrentProject.IsDirty := True;
        end;
        FreeAndNil(SubList);
      finally
        g_WebRWSynchro.EndWrite;
      end;
      UpdateDurationWithSubOnly;
      WAVDisplayer.UpdateView([uvfRange]);
      vtvSubsList.Repaint;
    end;
  end;
  FreeAndNil(TranslateForm);
end;

procedure TMainForm.MoveToFromCurrentToEnd(DelayToApply : integer; CheckOverlap : boolean; UpdateIconIndex : Integer);
var Node, PreviousNode : PVirtualNode;
    NodeData, PreviousNodeData : PTreeData;
    UndoableMoveTask : TUndoableMultiPurposeTask;
    UndoableMinBlTask : TUndoableSetTimeTask;
    UndoableDelayTask : TUndoableDelayTask;
    UndoableIconTask : TUndoableIconTask;
begin
  UndoableMoveTask := TUndoableMultiPurposeTask.Create;

  Node := vtvSubsList.FocusedNode;
  NodeData := vtvSubsList.GetNodeData(Node);

  if CheckOverlap And (DelayToApply < 0) then
  begin
    PreviousNode := vtvSubsList.FocusedNode.PrevSibling;
    if Assigned(PreviousNode) then
    begin
      NodeData := vtvSubsList.GetNodeData(Node);
      PreviousNodeData := vtvSubsList.GetNodeData(PreviousNode);
      if ((PreviousNodeData.Range.StopTime + WAVDisplayer.MinimumBlank - DelayToApply >= NodeData.Range.StartTime) and
          (Copy(PreviousNodeData.Range.Text,1,1) <> '{') and
          (Copy(NodeData.Range.Text,1,1) <> '{')) then
      begin
        // Fork: the previous subtitle's end goes back with the move; when
        // the move goes as far as its start (Synch to cursor with the
        // cursor before the previous subtitle, or many small moves), its
        // end came before its start. Refused: nothing is changed.
        if NodeData.Range.StartTime - WAVDisplayer.MinimumBlank + DelayToApply <=
          PreviousNodeData.Range.StartTime then
        begin
          UndoableMoveTask.Free;
          MessageBoxW(Handle, PWideChar(WideString(
            'The previous subtitle would end before it starts. ' +
            'Put the cursor after the start of the previous subtitle.')),
            PWideChar(WideString('Move subtitles')), MB_OK or MB_ICONWARNING);
          Exit;
        end;
        UndoableMinBlTask := TUndoableSetTimeTask.Create;
        UndoableMinBlTask.SetData(PreviousNodeData.Range.Node.Index,
                                  PreviousNodeData.Range.StartTime,
                                  PreviousNodeData.Range.StopTime,
                                  PreviousNodeData.Range.StartTime,
                                  NodeData.Range.StartTime - WAVDisplayer.MinimumBlank + DelayToApply);
        UndoableMoveTask.AddData(UndoableMinBlTask);
      end;
    end;
  end;

  UndoableDelayTask := TUndoableDelayTask.Create;
  UndoableDelayTask.SetDelayInMs(DelayToApply);
  UndoableDelayTask.SetDelayShiftType(TDelayShiftType(0));

  if Assigned(Node) then
  begin
    UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount - Node.Index);
    if (UpdateIconIndex >= 1) And (Node.Index >= 0) then
    begin
      UndoableIconTask := TUndoableIconTask.Create;
      UndoableIconTask.SetIcon(Node.Index, UpdateIconIndex);
      UndoableMoveTask.AddData(UndoableIconTask);
    end;
  end;
  while Assigned(Node) do
  begin
    UndoableDelayTask.AddSubtitleIndex(Node.Index);
    Node := vtvSubsList.GetNext(Node);
  end;
  UndoableMoveTask.AddData(UndoableDelayTask);
  UndoableMoveTask.DoTask;
  PushUndoableTask(UndoableMoveTask);

  Node := vtvSubsList.GetFirst;
  if Assigned(Node) then
   begin
     NodeData := vtvSubsList.GetNodeData(Node);
     if NodeData.Range.StartTime < 0 then
      begin
       ActionUndoExecute(self);
       MessageDlg('Subtitle with negative start time are not allowed (an undo Ctrl+Z has been applied)', mtWarning, [MbOk], 0);
      end;
   end;

end;

procedure TMainForm.FillZone(ZoneList : TList);
var i : Integer;
    SilentRange : TSilentRangeInfo;
    Str : WideString;
    SilentDuration, MinDuration : Integer;
    MinumiumNewSilentZone : integer;
begin
  MinDuration :=udDuration.Position;
  ComboBoxSilentZone.Items.BeginUpdate;
  MinumiumNewSilentZone := 0;
  for i:=0 to ZoneList.Count-1 do
  begin
    SilentRange := TSilentRangeInfo(ZoneList[i]);
    SilentDuration := SilentRange.Stop - SilentRange.Start;
    if (SilentDuration >= MinDuration) then
     begin
      if SilentRange.Start < MinumiumNewSilentZone then
        continue;
      MinumiumNewSilentZone := SilentRange.Stop + udMinimunBetweenZones.position * 1000;
      Str := Format('%s -> %s (%.1f)', [TimeMsToString(SilentRange.Start),
        TimeMsToString(SilentRange.Stop),
        (SilentRange.RmsSum / SilentRange.RmsCount)]);
      ComboBoxSilentZone.Items.AddObject(Str, SilentRange);
     end;
  end;
  ComboBoxSilentZone.Items.EndUpdate;
  SpeedButtonGoCurrentSilentZone.enabled := False;
  if ComboBoxSilentZone.Items.Count > 0 then SpeedButtonGoCurrentSilentZone.enabled := True;
end;

//------------------------------------------------------------------------------
{procedure TMainForm.bttFastSmartWavCursorClick(Sender: TObject);
 var
  Node,PreviousNode : PVirtualNode;
  NodeData,PreviousNodeData : PTreeData;
  CursorPos : integer;
  CheckOverlap : boolean; SetMaskIndex : Integer;
  UndoableDelayTask : TUndoableDelayTask;
begin


end;}

procedure TMainForm.SpeedButtonUpQuickSilentZoneClick(Sender: TObject);
begin
  ComboBoxSilentZone.Items.Clear;
  FZoneList.Clear;
  WAVDisplayer.DetectSilentZone(FZoneList, udThreshold.Position, 100);
  FillZone(FZoneList);
end;

procedure TMainForm.ComboBoxSilentZoneSelect(Sender: TObject);
 var SilentRange : TSilentRangeInfo;
begin
  if (ComboBoxSilentZone.ItemIndex <> -1) then
  begin
    SilentRange := TSilentRangeInfo(ComboBoxSilentZone.Items.Objects[ComboBoxSilentZone.ItemIndex]);
    SetSelection(SilentRange.Start, SilentRange.Stop);
    PanelWavDisplay.SetFocus;
  end;
end;

procedure TMainForm.PageQuickSmartSilentZonePanelsChange(Sender: TObject);
begin
 if PageQuickSmartSilentZonePanels.ActivePage = TabSheetSilentZone then
  begin
   if ComboBoxSilentZone.Items.Count = 0 then
    begin
     SpeedButtonUpQuickSilentZoneClick(self);
    end;
  end;
end;

procedure TMainForm.MemoSubtitleVOSelectionChange(Sender: TObject);
 var Selection,SelectionForIdiomDictionary : String;
begin

 if Not ConfigObject.DictionaryOnLineEnabled then Exit;

 Selection := MemoSubtitleVo.SelText;

 SaveCompleteSelectionForMemoSubtitleVO := Selection;

 if pos(chr(32), Selection) > 0 then
  Selection := copy(Selection,1,pos(chr(32), Selection));

 SaveSelectionForMemoSubtitleVO := Selection;

end;

procedure TMainForm.PageControlMainChange(Sender: TObject);
begin
 if PageControlMain.ActivePage = TabSheetTheFreeDictionary then
  begin
   with WebBrowserTheFreeDictionary do
    if Document <> nil then
      with Application as IOleobject do
       DoVerb(OLEIVERB_UIACTIVATE, nil, WebBrowserTheFreeDictionary, 0, Handle, GetClientRect);
  end;
 if PageControlMain.ActivePage = TabSheetChatAI then
   LoadOrInjectChatAI;

 UpdateDetachedVideoTopMost;
 // FEATURE: "Lock video window with columns" - video follows into the
 // dictionary / AI tabs, at the same place.
 UpdateColumnsVideoHost(True);
end;

procedure TMainForm.MemoTextPipeSelectionChange(Sender: TObject);
 var Selection : String;
begin

 if Not ConfigObject.DictionaryOnLineEnabled Or ConfigObject.DictionaryOnLineExcludeTextPipe then Exit;

 Selection := MemoTextPipe.SelText;
 if pos(chr(32), Selection) > 0 then
  Selection := copy(Selection,1,pos(chr(32), Selection));
 SaveSelectionForMemoTextPipe := Selection;
end;

procedure TMainForm.MemoTextPipeEnter(Sender: TObject);
begin
  if (CurrentProject.Filename = '') Or Not ConfigObject.DictionaryOnLineEnabled Or ConfigObject.DictionaryOnLineExcludeTextPipe then Exit;
  if ConfigObject.OnLineSearchDict1 = true then begin TabSheetWordReference.TabVisible := True; end;
  if ConfigObject.OnLineSearchDict3 = true then begin TabSheetUrbanDictionary.TabVisible := True; end;
  if ConfigObject.OnLineSearchDict5 = true then begin TabSheetTheFreeDictionary.TabVisible := True; end;
  if ConfigObject.OnLineSearchDict6 = true then begin TabSheetGlosbe.TabVisible := True; end;
  if ConfigObject.OnLineSearchDictMerriamWebster then TabSheetMerriamWebster.TabVisible := True;
end;

procedure TMainForm.MemoSubtitleVOEnter(Sender: TObject);
begin
  if (CurrentProject.Filename = '') OR Not ConfigObject.DictionaryOnLineEnabled then Exit;
  if ConfigObject.OnLineSearchDict1 = true then begin TabSheetWordReference.TabVisible := True; end;
  if ConfigObject.OnLineSearchDict3 = true then begin TabSheetUrbanDictionary.TabVisible := True; end;
  if ConfigObject.OnLineSearchDict5 = true then begin TabSheetTheFreeDictionary.TabVisible := True; end;
  if ConfigObject.OnLineSearchDict6 = true then begin TabSheetGlosbe.TabVisible := True; end;
  if ConfigObject.OnLineSearchDictMerriamWebster then TabSheetMerriamWebster.TabVisible := True;
end;

procedure TMainForm.vtvSubsListHeaderDragged(Sender: TVTHeader;
  Column: TColumnIndex; OldPosition: Integer);
begin
 AutoFitSubsListColumns;
end;

//------------------------------------------------------------------------------

// FIX: widening a column used to be able to push the combined width of all
// columns past the visible width of vtvSubsList, forcing horizontal
// scrolling to reach the rest. This does NOT change how column resizing
// works otherwise (columns remain fully independent, no auto-resize of
// other columns) - it only clamps the endpoint of a drag so the total never
// exceeds the client area.
//
// TrackPoint is the anchor VirtualTrees uses internally to compute the
// column's new width (NewWidth := P.X - TrackPoint.X once this event
// returns). Advancing TrackPoint.X is the library's own mechanism for
// capping how far a resize can go, so the column simply stops growing at
// the limit instead of jittering or being blocked outright.
procedure TMainForm.vtvSubsListHeaderColumnWidthTracking(Sender: TVTHeader;
  Column: TColumnIndex; Shift: TShiftState; var TrackPoint: TPoint;
  P: TPoint; var Allowed: Boolean);
var
  i, OtherColumnsWidth, MaxWidthForColumn : Integer;
begin
  Allowed := True;

  // FEATURE: "Lock video window with columns" - in that mode the columns
  // keep exactly the width the user gives them (horizontal scrollbar if
  // needed); the video's divider adapts instead (vtvSubsListColumnResize).
  if FVideoInColumns then
    Exit;

  OtherColumnsWidth := 0;
  for i := 0 to Sender.Columns.Count - 1 do
    if (i <> Column) and (coVisible in Sender.Columns[i].Options) then
      Inc(OtherColumnsWidth, Sender.Columns[i].Width);

  MaxWidthForColumn := vtvSubsList.ClientWidth - OtherColumnsWidth;
  if MaxWidthForColumn < Sender.Columns[Column].MinWidth then
    MaxWidthForColumn := Sender.Columns[Column].MinWidth;

  if (P.X - TrackPoint.X) > MaxWidthForColumn then
    TrackPoint.X := P.X - MaxWidthForColumn;
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionDelaySynchToCursorExecute(Sender: TObject);
 var
  Node,PreviousNode : PVirtualNode;
  NodeData,PreviousNodeData : PTreeData;
  CursorPos : integer;
  CheckOverlap : boolean; SetMaskIndex : Integer;
  UndoableDelayTask : TUndoableDelayTask;
begin

 try
  Node := vtvSubsList.FocusedNode;
  NodeData := vtvSubsList.GetNodeData(Node);
 except
  MessageDlg('Error retrieving current node data retrieve.', mtWarning, [MbOk], 0);
 end;

 try
  CursorPos := WAVDisplayer.GetCursorPos;
 except
  MessageDlg('Error retrieving cursor position.', mtWarning, [MbOk], 0);
 end;

 try
  PreviousNode := vtvSubsList.FocusedNode.PrevSibling;
  if Assigned(PreviousNode) then
   PreviousNodeData := vtvSubsList.GetNodeData(PreviousNode);
 except
  MessageDlg('Error retrieving previous node data.', mtWarning, [MbOk], 0);
 end;

 try
  if Assigned(PreviousNode) then
   begin
    if (CursorPos >= PreviousNodeData.Range.StartTime) AND (CursorPos <= PreviousNodeData.Range.StopTime) then
     begin
      if CursorPos - WAVDisplayer.MinimumBlank <= PreviousNodeData.Range.StartTime then
       Exit;
     end;
    if (CursorPos >= PreviousNodeData.Range.StopTime) AND (CursorPos <= PreviousNodeData.Range.StopTime + WAVDisplayer.MinimumBlank) then
     begin
       WAVDisplayer.SetCursorPos(PreviousNodeData.Range.StopTime + WAVDisplayer.MinimumBlank);
       CursorPos := WAVDisplayer.GetCursorPos;
     end;
   end;
 except
  MessageDlg('Error checking minimium blank.', mtWarning, [MbOk], 0);
 end;

 CheckOverlap := true;
 if Assigned(PreviousNode) then
  if (CursorPos >= PreviousNodeData.Range.StartTime) AND (CursorPos <= PreviousNodeData.Range.StopTime) then
   begin
     CheckOverlap := false;
  end;

 try
  if Assigned(PreviousNode) then
   if (chkFastSmartWavCursor.Checked = False ) AND(CursorPos >= PreviousNodeData.Range.StartTime) AND (CursorPos <= PreviousNodeData.Range.StopTime) then
    begin
      UndoableDelayTask := TUndoableDelayTask.Create;
      UndoableDelayTask.SetDelayInMs(CursorPos - PreviousNodeData.Range.StopTime - WAVDisplayer.MinimumBlank);
      UndoableDelayTask.SetDelayShiftType(dstStopTimeOnly);
      UndoableDelayTask.SetCapacity(1);
      UndoableDelayTask.AddSubtitleIndex(vtvSubsList.FocusedNode.Index-1);
      UndoableDelayTask.DoTask;
      PushUndoableTask(UndoableDelayTask);
    end;
 except
  MessageDlg('Error positioning previous subtitle.', mtWarning, [MbOk], 0);
 end;

 try
  if chkFastSmartWavCursor.Checked = False then
   begin
    MoveToFromCurrentToEnd(CursorPos - NodeData.Range.StartTime, CheckOverlap, 1);
   end
  else
   begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(CursorPos - NodeData.Range.StartTime);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);

    Node := vtvSubsList.GetFirst;
    if Assigned(Node) then
     begin
       NodeData := vtvSubsList.GetNodeData(Node);
       if NodeData.Range.StartTime < 0 then
        begin
         ActionUndoExecute(self);
         MessageDlg('Subtitle with negative start time are not allowed (an undo Ctrl+Z has been applied)', mtWarning, [MbOk], 0);
         Exit;
        end;
     end;

   end;
 except
  MessageDlg('Error positioning current subtitle.', mtWarning, [MbOk], 0);
 end;

 try
  if ConfigObject.QuickSmartSilentZonePanels and (ConfigObject.SpaceKeyMoveAfterSmartButtonIsUsed > 0) then
   begin
    if CursorPos - ConfigObject.SpaceKeyMoveAfterSmartButtonIsUsed>0 then
      WAVDisplayer.SetCursorPos(CursorPos - ConfigObject.SpaceKeyMoveAfterSmartButtonIsUsed)
    else
      WAVDisplayer.SetCursorPos(1);
    if ConfigObject.AutoPlaySmartButtonIsUsed then
     begin
      ActionPlayExecute(nil);
     end;
   end;
 except
  MessageDlg('Error positioning cursor and autoplay.', mtWarning, [MbOk], 0);
 end;

end;

procedure TMainForm.ActionDelayMoveNegative50Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(-50,true, 2);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(-50);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.ActionDelayMoveNegative10Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(-10,true, 2);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(-10);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.ActionDelayMoveNegative200Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(-200,true, 2);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(-200);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.ActionDelayMoveNegative100Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(-100,true, 2);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(-100);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.ActionDelayMovePositive10Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(10, true, 3);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(10);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.ActionDelayMovePositive50Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(50, true, 3);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(50);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.ActionDelayMovePositive100Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(100,true, 3);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(100);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.ActionDelayMovePositive200Execute(Sender: TObject);
var
  Node : PVirtualNode;
  UndoableDelayTask : TUndoableDelayTask;
begin
 if chkFastSmartWavCursor.Checked = False then
  begin
    MoveToFromCurrentToEnd(200, true, 3);
  end
 else
  begin
     UndoableDelayTask := TUndoableDelayTask.Create;
     UndoableDelayTask.SetDelayInMs(200);
     UndoableDelayTask.SetDelayShiftType(dstBothTime);
     UndoableDelayTask.SetCapacity(vtvSubsList.RootNodeCount);
     Node := vtvSubsList.GetFirst;
     while Assigned(Node) do
     begin
       UndoableDelayTask.AddSubtitleIndex(Node.Index);
       Node := vtvSubsList.GetNext(Node);
     end;
    UndoableDelayTask.DoTask;
    PushUndoableTask(UndoableDelayTask);
  end;
end;

procedure TMainForm.MemoSubtitleVOMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
 if Not ConfigObject.DictionaryOnLineEnabled then Exit;
 MouseLeftButtonIsUpOnMemoSubtitleVO := false;
end;

procedure TMainForm.MemoSubtitleVOMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
 var I : word; SaveCompleteSelectionForMemoSubtitleVOLocal : String;
 sJSonUrbanDictionary : String;
 oUrbanDictionary, oListUrbanDictionary : TlkJSONBase;
 oUrbanDictionaryListIndex : Integer;

 function WebGetData(const UserAgent: string; const URL: string): string;
  var
    hInet: HINTERNET;
    hURL: HINTERNET;
    Buffer: array[0..1023] of AnsiChar;
    BufferLen: cardinal;
    Timeout: DWORD;
  begin
    result := '';
    hInet := InternetOpen(PChar(UserAgent), INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
    if hInet = nil then RaiseLastOSError;
    // Same timeout guard as the AI chat providers - avoid an indefinite
    // freeze of the whole app if the connection stalls.
    Timeout := 20000;
    InternetSetOption(hInet, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(hInet, INTERNET_OPTION_SEND_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(hInet, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
    try
      hURL := InternetOpenUrl(hInet, PChar(URL), nil, 0, 0, 0);
      if hURL = nil then RaiseLastOSError;
      try
        repeat
          if not InternetReadFile(hURL, @Buffer, SizeOf(Buffer), BufferLen) then
            RaiseLastOSError;
          result := result + UTF8Decode(Copy(Buffer, 1, BufferLen))
        until BufferLen = 0;
      finally
        InternetCloseHandle(hURL);
      end;
    finally
      InternetCloseHandle(hInet);
    end;
  end;

begin

 if Not ConfigObject.DictionaryOnLineEnabled then Exit;

 MouseLeftButtonIsUpOnMemoSubtitleVO := true;

 if SaveSelectionForMemoSubtitleVO = '' then Exit;

 if Length(SaveSelectionForMemoSubtitleVO)>=2 then
  begin

   try

    // Wordreference.com
    if ConfigObject.OnLineSearchDict1 = true then
     begin
      NavigateWordReference('https://www.wordreference.com/'+lowercase(copy(ConfigObject.WordReferenceLanguage,1,4))+'/'+lowercase(SaveSelectionForMemoSubtitleVO));
      if TabSheetWordReference.TabVisible = False then TabSheetWordReference.TabVisible := True;
      TabSheetWordReference.Caption := 'Word Reference [ ' + uppercase(SaveSelectionForMemoSubtitleVO) + ' ]';
     end;
    // -------------------------

    // Glosbe.com
    if ConfigObject.OnLineSearchDict6 = true then
     begin
      NavigateGlosbe('https://glosbe.com/'+lowercase(copy(ConfigObject.GlosbeLanguage,1,2))+'/'+lowercase(copy(ConfigObject.GlosbeLanguage,3,2))+'/'+lowercase(SaveSelectionForMemoSubtitleVO));
      if TabSheetGlosbe.TabVisible = False then TabSheetGlosbe.TabVisible := True;
      TabSheetGlosbe.Caption := 'Glosbe [ ' + uppercase(SaveSelectionForMemoSubtitleVO) + ' ]';
     end;
    // -------------------------

    // Merriam-Webster
    if ConfigObject.OnLineSearchDictMerriamWebster then
     begin
      NavigateMerriamWebster(SaveSelectionForMemoSubtitleVO);
      if TabSheetMerriamWebster.TabVisible = False then TabSheetMerriamWebster.TabVisible := True;
      TabSheetMerriamWebster.Caption := 'Merriam-Webster [ ' + uppercase(SaveSelectionForMemoSubtitleVO) + ' ]';
     end;
    // -------------------------

    // TheFreeDictionary
    if ConfigObject.OnLineSearchDict5 = true then
     begin
      WebBrowserTheFreeDictionary.Navigate('http://www.thefreedictionary.com/' + lowercase(SaveSelectionForMemoSubtitleVO));
      if TabSheetTheFreeDictionary.TabVisible = False then TabSheetTheFreeDictionary.TabVisible := True;
      TabSheetTheFreeDictionary.Caption := 'TheFreeDictionary [ ' + uppercase(SaveSelectionForMemoSubtitleVO) + ' ]';
     end;
    // -------------------------

    // Urban Dictionary
    if ConfigObject.OnLineSearchDict3 = true then
     begin

      SaveCompleteSelectionForMemoSubtitleVOLocal := SaveCompleteSelectionForMemoSubtitleVO;
      for I:= 33 to 47 do
       begin
        SaveCompleteSelectionForMemoSubtitleVOLocal := AnsiReplaceStr(SaveCompleteSelectionForMemoSubtitleVOLocal,chr(I),'%'+IntToHex(I,2));
       end;
      for I:= 58 to 64 do
       begin
        SaveCompleteSelectionForMemoSubtitleVOLocal := AnsiReplaceStr(SaveCompleteSelectionForMemoSubtitleVOLocal,chr(I),'%'+IntToHex(I,2));
       end;
      SaveCompleteSelectionForMemoSubtitleVOLocal := AnsiReplaceStr(SaveCompleteSelectionForMemoSubtitleVO,chr(32),'+');

      // API
      sJSonUrbanDictionary := WebGetData('Visualsubsync Enhanced', 'http://api.urbandictionary.com/v0/define?term='+lowercase(SaveCompleteSelectionForMemoSubtitleVOLocal));
      oUrbanDictionary := TlkJSON.ParseText(sJSonUrbanDictionary);
      oListUrbanDictionary := oUrbanDictionary.Field['list'];
      RichEditUrbanDictionary.Clear;
      for oUrbanDictionaryListIndex := 0 to oListUrbanDictionary.count-1 do
      begin
        RichEditUrbanDictionary.SelAttributes.Color := clBlack;
        RichEditUrbanDictionary.SelAttributes.Style := [fsBold, fsUnderline];
        RichEditUrbanDictionary.SelAttributes.Size := 10;
        if oUrbanDictionaryListIndex > 0 then
        begin
          RichEditUrbanDictionary.Lines.Add(IntToStr(oUrbanDictionaryListIndex+1));
        end
        else
        begin
          RichEditUrbanDictionary.Lines.Add('Top definition');
        end;
        RichEditUrbanDictionary.SelAttributes.Color := clBlack;
        RichEditUrbanDictionary.SelAttributes.Style := [];
        RichEditUrbanDictionary.SelAttributes.Size := 9;
        RichEditUrbanDictionary.Lines.Add(Vartostr(oListUrbanDictionary.Child[oUrbanDictionaryListIndex].Field['definition'].Value));
        RichEditUrbanDictionary.Lines.Add('');

        RichEditUrbanDictionary.SelAttributes.Color := clBlack;
        RichEditUrbanDictionary.SelAttributes.Style := [fsItalic];
        RichEditUrbanDictionary.SelAttributes.Size := 8;
        RichEditUrbanDictionary.Lines.Add(Vartostr(oListUrbanDictionary.Child[oUrbanDictionaryListIndex].Field['example'].Value));
        RichEditUrbanDictionary.Lines.Add('');

      end;

      RichEditUrbanDictionary.SelStart := 0;
      // *********

      //WebBrowserUrbanDictionary.Navigate('http://www.urbandictionary.com/define.php?term='+lowercase(SaveCompleteSelectionForMemoSubtitleVOLocal));
      if TabSheetUrbanDictionary.TabVisible = False then TabSheetUrbanDictionary.TabVisible := True;
      if oListUrbanDictionary.count = 0 then TabSheetUrbanDictionary.TabVisible := False;
      TabSheetUrbanDictionary.Caption := 'Urban Dictionary [ ' + uppercase(SaveCompleteSelectionForMemoSubtitleVO) + ' ]';
     end;
    // -------------------------

   except
   end;

  end;
end;

procedure TMainForm.MemoTextPipeMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
 if Not ConfigObject.DictionaryOnLineEnabled Or ConfigObject.DictionaryOnLineExcludeTextPipe then Exit;
 MouseLeftButtonIsUpOnMemoTextPipe := false;
end;

procedure TMainForm.MemoTextPipeMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  var I : word; SaveCompleteSelectionForMemoTextPipeVOLocal : String;
begin

 if Not ConfigObject.DictionaryOnLineEnabled Or ConfigObject.DictionaryOnLineExcludeTextPipe then Exit;

 MouseLeftButtonIsUpOnMemoTextPipe := true;

 if SaveSelectionForMemoTextPipe = '' then Exit;

 if Length(SaveSelectionForMemoTextPipe)>=3 then
  begin

   try

    // Wordreference.com
    if ConfigObject.OnLineSearchDict1 = true then
     begin
      NavigateWordReference('https://www.wordreference.com/'+lowercase(copy(ConfigObject.WordReferenceLanguage,1,4))+'/'+lowercase(SaveSelectionForMemoTextPipe));
      if TabSheetWordReference.TabVisible = False then TabSheetWordReference.TabVisible := True;
      TabSheetWordReference.Caption := 'Word Reference [ ' + uppercase(SaveSelectionForMemoTextPipe) + ' ]';
     end;
    // -------------------------

    // Glosbe.com
    if ConfigObject.OnLineSearchDict6 = true then
     begin
      NavigateGlosbe('https://glosbe.com/'+lowercase(copy(ConfigObject.GlosbeLanguage,1,2))+'/'+lowercase(copy(ConfigObject.GlosbeLanguage,3,2))+'/'+lowercase(SaveSelectionForMemoTextPipe));
      if TabSheetGlosbe.TabVisible = False then TabSheetGlosbe.TabVisible := True;
      TabSheetGlosbe.Caption := 'Glosbe [ ' + uppercase(SaveSelectionForMemoTextPipe) + ' ]';
     end;
    // -------------------------

    // Merriam-Webster
    if ConfigObject.OnLineSearchDictMerriamWebster then
     begin
      NavigateMerriamWebster(SaveSelectionForMemoTextPipe);
      if TabSheetMerriamWebster.TabVisible = False then TabSheetMerriamWebster.TabVisible := True;
      TabSheetMerriamWebster.Caption := 'Merriam-Webster [ ' + uppercase(SaveSelectionForMemoTextPipe) + ' ]';
     end;
    // -------------------------

    // TheFreeDictionary
    if ConfigObject.OnLineSearchDict5 = true then
     begin
      WebBrowserTheFreeDictionary.Navigate('http://www.thefreedictionary.com/' + lowercase(SaveSelectionForMemoTextPipe));
      if TabSheetTheFreeDictionary.TabVisible = False then TabSheetTheFreeDictionary.TabVisible := True;
      TabSheetTheFreeDictionary.Caption := 'TheFreeDictionary [ ' + uppercase(SaveSelectionForMemoTextPipe) + ' ]';
     end;
    // -------------------------

    // Urban Dictionary
    if ConfigObject.OnLineSearchDict3 = true then
     begin
      SaveCompleteSelectionForMemoTextPipeVOLocal := SaveSelectionForMemoTextPipe;
      for I:= 33 to 47 do
       begin
        SaveCompleteSelectionForMemoTextPipeVOLocal := AnsiReplaceStr(SaveCompleteSelectionForMemoTextPipeVOLocal,chr(I),'%'+IntToHex(I,2));
       end;
      for I:= 58 to 64 do
       begin
        SaveCompleteSelectionForMemoTextPipeVOLocal := AnsiReplaceStr(SaveCompleteSelectionForMemoTextPipeVOLocal,chr(I),'%'+IntToHex(I,2));
       end;
      SaveCompleteSelectionForMemoTextPipeVOLocal := AnsiReplaceStr(SaveCompleteSelectionForMemoTextPipeVOLocal,chr(32),'+');
      if TabSheetUrbanDictionary.TabVisible = False then TabSheetUrbanDictionary.TabVisible := True;
      TabSheetUrbanDictionary.Caption := 'Urban Dictionary [ ' + uppercase(SaveCompleteSelectionForMemoTextPipeVOLocal) + ' ]';
     end;
    // -------------------------

   except
   end;

  end;


end;

// -----------------------------------------------------------------------------
// Claude AI integration
// -----------------------------------------------------------------------------
// Note for future maintainers:
// Delphi 7 has no "UTF8String" type (introduced in Delphi 2009+), so we
// use plain "string" (=AnsiString in Delphi 7) as a "box" for raw UTF-8
// bytes. In Delphi 7 this does NOT trigger any hidden codepage conversion,
// so it is safe. We deliberately avoid uLkJSON for parsing the response
// (we only use it indirectly for the request), and parse the response
// manually instead, so we fully control Unicode handling for Greek text,
// without relying on library behaviour we cannot verify without an actual
// compile/run.

// -----------------------------------------------------------------------------
// TRichEdit.Lines.Text can still silently round-trip through the system
// ANSI codepage internally on assignment, even with a fully correct
// WideString input -- a long-standing Delphi RichEdit quirk. EM_SETTEXTEX
// with an explicit CP_WINUNICODE codepage bypasses that entirely.

procedure TMainForm.SetRichEditUnicodeText(RE: TTntRichEdit; const WS: WideString);
const
  LOCAL_EM_SETTEXTEX = WM_USER + 97;
  LOCAL_ST_DEFAULT   = 0;
type
  TLocalSetTextEx = record
    Flags    : DWORD;
    Codepage : UINT;
  end;
var
  TextEx : TLocalSetTextEx;
begin
  FillChar(TextEx, SizeOf(TextEx), 0);
  TextEx.Flags := LOCAL_ST_DEFAULT;
  TextEx.Codepage := 1200; // CP_WINUNICODE
  SendMessage(RE.Handle, LOCAL_EM_SETTEXTEX, WPARAM(@TextEx), LPARAM(PWideChar(WS)));
end;

// -----------------------------------------------------------------------------
// Explicit, unambiguous UTF-8 byte-array decode. Deliberately NOT using
// UTF8Decode() here: that relies on the input string's tagged codepage
// being correctly propagated as UTF8 (65001) through every intermediate
// step, which turned out not to hold in practice for our hand-built
// UTF8String values (see ClaudeExtractResponseText). Copying the raw
// bytes into a TBytes array and decoding with TEncoding.UTF8 removes
// that ambiguity entirely -- there is no string codepage tag involved.

// -----------------------------------------------------------------------------
// Very simple, targeted "manual" JSON parsing helpers, shared by all three
// API integrations (Claude/ChatGPT/Gemini responses all use plain nested
// JSON with UTF-8 string values). All scanning here happens on raw UTF-8
// bytes. This is safe even for multi-byte Greek characters, because JSON's
// structural characters ('"', '\', ':') are always single ASCII bytes in
// UTF-8 and never appear as part of a multi-byte sequence.

function TMainForm.JSONExtractStringValue(const Raw: UTF8String; const Key: UTF8String; StartPos: Integer): UTF8String;
var
  KeyPos, ValStart, ValEnd, i : Integer;
  Escaped : Boolean;
  KeyPattern : UTF8String;
begin
  Result := '';
  
  // Try both "key":"value" (no space) and "key": "value" (with space).
  // Many JSON responses from APIs use whitespace for readability.
  KeyPattern := '"' + Key + '":"';
  KeyPos := PosEx(KeyPattern, Raw, StartPos);
  
  if KeyPos = 0 then
  begin
    // Try with space after colon
    KeyPattern := '"' + Key + '": "';
    KeyPos := PosEx(KeyPattern, Raw, StartPos);
  end;
  
  if KeyPos = 0 then Exit;
  
  ValStart := KeyPos + Length(KeyPattern);
  ValEnd := ValStart;
  Escaped := False;
  
  while (ValEnd <= Length(Raw)) do
  begin
    if Escaped then
      Escaped := False
    else if Raw[ValEnd] = '\' then
      Escaped := True
    else if Raw[ValEnd] = '"' then
      Break;
    Inc(ValEnd);
  end;
  
  Result := Copy(Raw, ValStart, ValEnd - ValStart);
end;

function TMainForm.JSONUnescape(const S: UTF8String): UTF8String;
var
  i, SegStart : Integer;
begin
  Result := '';
  i := 1;
  SegStart := 1;
  while i <= Length(S) do
  begin
    if (S[i] = '\') and (i < Length(S)) then
    begin
      // Flush the plain (non-escaped) run seen so far as one bulk byte
      // copy. Appending multi-byte UTF-8 characters one AnsiChar at a
      // time via string concatenation silently corrupts them -- each
      // individual byte gets round-tripped through the system ANSI
      // codepage instead of being carried through as a raw byte. Copy()
      // on a contiguous range does not have that problem.
      if SegStart < i then
        Result := Result + Copy(S, SegStart, i - SegStart);

      case S[i+1] of
        'n' : Result := Result + #13#10;
        't' : Result := Result + #9;
        '"' : Result := Result + '"';
        '\' : Result := Result + '\';
        '/' : Result := Result + '/';
        else  Result := Result + S[i+1];
      end;
      Inc(i, 2);
      SegStart := i;
    end
    else
      Inc(i);
  end;
  if SegStart <= Length(S) then
    Result := Result + Copy(S, SegStart, Length(S) - SegStart + 1);
end;

// -----------------------------------------------------------------------------

function TMainForm.UTF8BytesToWideString(const B: UTF8String): WideString;
var
  Bytes : TBytes;
begin
  if Length(B) = 0 then
  begin
    Result := '';
    Exit;
  end;
  SetLength(Bytes, Length(B));
  Move(B[1], Bytes[0], Length(B));
  Result := TEncoding.UTF8.GetString(Bytes);
end;

// -----------------------------------------------------------------------------

function TMainForm.ClaudeJSONEscape(const S: WideString): WideString;
var
  i : Integer;
  c : WideChar;
begin
  Result := '';
  for i := 1 to Length(S) do
  begin
    c := S[i];
    case c of
      '"'      : Result := Result + '\"';
      '\'      : Result := Result + '\\';
      #13      : Result := Result + '\n'; // CR -> escaped \n (VSS uses #13 as line break in memos)
      #10      : ; // ignore LF, the #13 case above already covers the line break
      #9       : Result := Result + '\t';
      else       Result := Result + c;
    end;
  end;
end;

// -----------------------------------------------------------------------------

function TMainForm.ClaudeBuildRequestBody(const Prompt: WideString): UTF8String;
var
  BodyWide : WideString;
begin
  BodyWide := '{"model":"claude-sonnet-5","max_tokens":512,"messages":[{"role":"user","content":"' +
              ClaudeJSONEscape(Prompt) + '"}]}';
  // IMPORTANT: keep this as raw UTF8String bytes all the way through to
  // HttpSendRequest. Returning/storing this as a Unicode "string" would
  // silently re-encode it through the Windows ANSI codepage later (e.g.
  // via PAnsiChar()), corrupting any non-ASCII (Greek) text.
  Result := UTF8Encode(BodyWide);
end;

// -----------------------------------------------------------------------------
// Very simple, targeted "manual" JSON parsing for just what we need from
// the Claude response, working directly on the raw UTF-8 bytes.
// We expect either: {"content":[{"type":"text","text":"..."}], ...}
// or (on error): {"type":"error","error":{"type":"...","message":"..."}}

function TMainForm.ClaudeExtractResponseText(const RawResponse: UTF8String): WideString;
var
  ErrMsg : UTF8String;
begin
  Result := '';

  // Check for an API error first
  if Pos('"type":"error"', RawResponse) > 0 then
  begin
    ErrMsg := JSONExtractStringValue(RawResponse, 'message', 1);
    Result := UTF8BytesToWideString(JSONUnescape(ErrMsg));
    if Result = '' then
      Result := 'Unknown API error. Full response:'#13#10 + UTF8BytesToWideString(RawResponse);
    Result := 'ERROR: ' + Result;
    Exit;
  end;

  Result := UTF8BytesToWideString(JSONUnescape(JSONExtractStringValue(RawResponse, 'text', 1)));

  if Result = '' then
    Result := '(No response text found. Full response:'#13#10 + UTF8BytesToWideString(RawResponse) + ')';
end;

// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// The number of alternative translations to ask the AI for is a personal
// preference, not a one-size-fits-all default -- some translators want a
// single best guess, others want several to pick from depending on the
// show's tone. Configurable in Preferences (Dictionary tab), shared by
// all three providers so the wording only needs to live in one place.

// -----------------------------------------------------------------------------
// The number of alternative translations to ask the AI for is a personal
// preference, not a one-size-fits-all default -- some translators want a
// single best guess, others want several to pick from depending on the
// show's tone. Configurable in Preferences (Dictionary tab), shared by
// all three providers so the wording only needs to live in one place.
// The target language is likewise configurable (Preferences > Dictionary >
// "Target language") rather than assumed to always be Greek, so the same
// prompt wording works for any of the fansubbers.gr-style communities that
// might use this tool for a different language pair.

// Prefers the current project's own target language (set in Project
// Properties) over the global Preferences default, so translators
// working multiple projects in different languages at once don't have
// to remember to flip the global setting back and forth between them.
// Falls back to the global default when the project hasn't set one
// (brand-new project, or one saved before this field existed) or when
// there's no project loaded at all (CurrentProject can be nil at
// startup, before any project is opened).
function TMainForm.GetEffectiveLanguageInfo: TLanguageInfo;
begin
  // Fork: order = active preset, then project, then the app setting.
  if ConfigObject.PresetLanguage <> '' then
    Result := GetLanguageInfoByCode(ConfigObject.PresetLanguage)
  else if Assigned(CurrentProject) and (CurrentProject.TargetLanguage <> '') then
    Result := GetLanguageInfoByCode(CurrentProject.TargetLanguage)
  else
    Result := GetLanguageInfoByCode(ConfigObject.TargetLanguage);
end;

// FEATURE: same fallback as GetEffectiveLanguageInfo above (project's own
// target language takes priority, falls back to the global default),
// but returns just the raw language code (e.g. 'it', 'el') rather than
// the full TLanguageInfo record - this is what gets exposed to JS
// plugins via TVSSCoreEngineIntf, so a script can check
// VSSCore.GetTargetLanguage() == 'it' before applying language-specific
// rules to subtitles in some other language.
function TMainForm.GetTargetLanguage : WideString;
begin
  // Fork: order = active preset, then project, then the app setting.
  if ConfigObject.PresetLanguage <> '' then
    Result := ConfigObject.PresetLanguage
  else if Assigned(CurrentProject) and (CurrentProject.TargetLanguage <> '') then
    Result := CurrentProject.TargetLanguage
  else
    Result := ConfigObject.TargetLanguage;
end;

// Fork (Spirit): typography.js and action_text_tools.js use Unicode-only
// characters (en dash for dialogues, narrow no-break space) only when the
// subtitle file is saved as UTF-8.
function TMainForm.IsSubtitleUnicode : Boolean;
begin
  Result := Assigned(CurrentProject) and CurrentProject.IsUTF8;
end;

function TMainForm.IsPluginAllowedForProject(const PluginFilename : WideString) : Boolean;
begin
  Result := (not IsHiddenDuplicatePlugin(PluginFilename)) and
    ((not IsItalianOnlyPlugin(PluginFilename)) or
    SameText(GetTargetLanguage, 'IT')) and
    // Fork: the Greek typography plugin only for Greek. VSS 2 meant to
    // disable it by default but used the wrong name, so it ran on every
    // language (and turned '?' into ';' in French).
    ((not IsGreekOnlyPlugin(PluginFilename)) or
    SameText(GetTargetLanguage, 'EL')) and
    // Fork: French checks ('*_french.js') only for French.
    ((not IsFrenchOnlyPlugin(PluginFilename)) or
    SameText(GetTargetLanguage, 'FR')) and
    // Fork: Typography and the check of the language (ITASA - Common
    // errors, the Greek check) undo each other.
    not (SameText(WideExtractFileName(PluginFilename), 'typography.js') and
    LangBlocksTypography);
end;

function TMainForm.LangBlocksTypography : Boolean;
var Info : TJSPluginInfo;
begin
  Result := False;
  if LangTypographyBlocker(GetTargetLanguage) = '' then
    Exit;
  Info := ConfigObject.GetJSPluginInfoByName(LangTypographyBlocker(GetTargetLanguage));
  Result := Assigned(Info) and Info.Enabled;
end;

function TMainForm.LangLineMax : Integer;
var Info : TJSPluginInfo;
    i : Integer;
    Leader, MaxParam, SwitchParam : string;
    P : PJSPluginParam;
begin
  Result := 0;
  Leader := LangLineLeader(GetTargetLanguage, MaxParam, SwitchParam);
  if Leader = '' then
    Exit;
  Info := ConfigObject.GetJSPluginInfoByName(Leader);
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

function TMainForm.TargetLanguageCode : WideString;
begin
  Result := GetTargetLanguage;
end;

//------------------------------------------------------------------------------

// FEATURE: the settings in use and where each one comes from, for the
// "Current settings..." window. The same rules as the code that applies
// them: GetTargetLanguage (preset, then project, then Preferences),
// SyncSpellDictionaryToLanguage, EffectiveRsTarget, PresetSetsSetting (a
// key the active preset sets), IsPluginAllowedForProject and
// ApplyPluginParams (checks limited to a language, Line following the check
// of the language).
procedure TMainForm.GetCurrentSettings(Rows : TStrings);
var C : TConfigObject;
    Snap : TMemIniFile;
    PresetName, Lang, Origin, Dict, V, Group, State : WideString;
    MaxParam, SwitchParam, Leader : string;
    HasProject : Boolean;
    i, j, R : Integer;
    Info : TJSPluginInfo;
    P : PJSPluginParam;
    SC : TIntegerDynArray;
    FS : TFormatSettings;

  procedure Add(const AGroup, AName, AValue, AFrom : WideString);
  begin
    Rows.Add(AGroup + #9 + AName + #9 + AValue + #9 + AFrom);
  end;

  // A setting the active preset may set.
  function From(const Section, Key : String) : WideString;
  begin
    if C.PresetSetsSetting(Section, Key) then
      Result := 'Preset ' + PresetName
    else
      Result := 'App (Preferences)';
  end;

  function Value(const Section, Key : String) : WideString;
  begin
    Result := Snap.ReadString(Section, Key, '');
  end;

  function YesNo(const Section, Key : String) : WideString;
  begin
    if Snap.ReadBool(Section, Key, False) then
      Result := 'Yes'
    else
      Result := 'No';
  end;

begin
  C := ConfigObject;
  FS := TFormatSettings.Invariant;
  HasProject := Assigned(CurrentProject) and (CurrentProject.Filename <> '');
  PresetName := ChangeFileExt(C.PresetFile, '');
  Lang := GetTargetLanguage;
  Snap := C.Snapshot;
  try
    // --- Project and language ---
    Group := 'Project and language';
    if HasProject then
      Add(Group, 'Project', WideExtractFileName(CurrentProject.Filename), 'File > Open project')
    else
      Add(Group, 'Project', 'none open', '');

    if PresetName = '' then
      V := 'none'
    else
      V := PresetName;
    if HasProject and (PresetName = '') then
      Origin := 'Project (no preset chosen for it)'
    else if HasProject then
      Origin := 'Project (the preset chosen for it)'
    else
      Origin := 'File > Load presets (kept from the last session)';
    Add(Group, 'Active preset', V, Origin);

    if Lang = '' then
      V := 'none'
    else
      V := GetLanguageInfoByCode(Lang).NameEnglish + ' (' + UpperCase(Lang) + ')';
    if C.PresetLanguage <> '' then
    begin
      Origin := 'Preset ' + PresetName;
      if HasProject and (CurrentProject.TargetLanguage <> '') and
         not SameText(CurrentProject.TargetLanguage, C.PresetLanguage) then
        Origin := Origin + ' (it comes before the project''s, ' +
          UpperCase(CurrentProject.TargetLanguage) + ')';
    end
    else if HasProject and (CurrentProject.TargetLanguage <> '') then
      Origin := 'Project (Project Properties)'
    else
      Origin := 'App (Preferences)';
    Add(Group, 'Language', V, Origin);

    Dict := FSpellChecker.GetCurrentDictName;
    if Dict = '' then
    begin
      V := 'none';
      Origin := '';
    end
    else
    begin
      V := Dict;
      if (C.PresetDictionary <> '') and SameText(Dict, C.PresetDictionary) then
        Origin := 'Preset ' + PresetName
      else if SameText(Dict, DictionaryForLanguage(Lang)) then
        Origin := 'Program (built-in rule): the dictionary of the language'
      else if HasProject and SameText(Dict, CurrentProject.Dictionary) then
        Origin := 'Project'
      else
        Origin := 'Chosen by hand';
    end;
    Add(Group, 'Spelling dictionary', V, Origin);

    if HasProject then
    begin
      if CurrentProject.IsUTF8 then
        V := 'UTF-8 (Typography: en dash, no-break spaces)'
      else
        V := 'ANSI (Typography: plain characters)';
      Add(Group, 'Subtitle file encoding', V, 'The subtitle file');
      if CurrentProject.SubtitlesVO <> '' then
        V := WideExtractFileName(CurrentProject.SubtitlesVO)
      else
        V := 'none';
      Add(Group, 'VO subtitles', V, 'Project (Project Properties)');
    end;

    // --- Timing and reading speed ---
    Group := 'Timing and reading speed';
    V := 'RS ' + FormatFloat('0.##', C.EffectiveRsTarget, FS);
    if C.PresetHasRsTarget then
      Origin := 'Preset ' + PresetName
    else if PresetName <> '' then
      Origin := 'App (Preferences): the preset sets none'
    else
      Origin := 'App (Preferences)';
    Add(Group, 'Lengthening target (fixes of a too fast subtitle)', V, Origin);
    Add(Group, 'Characters per second target', Value('Misc', 'SpaceKeyCPSTarget'), From('Misc', 'SpaceKeyCPSTarget'));
    Add(Group, 'Blank between subtitles (ms)', Value('Misc', 'SpaceKeyBlankBetweenSubtitles'), From('Misc', 'SpaceKeyBlankBetweenSubtitles'));
    Add(Group, 'Minimum subtitle duration (ms)', Value('Misc', 'SpaceKeyMinimalDuration'), From('Misc', 'SpaceKeyMinimalDuration'));
    Add(Group, 'Maximum subtitle duration (ms)', Value('Misc', 'MaximumSubtitleDuration'), From('Misc', 'MaximumSubtitleDuration'));

    // --- Scene changes ---
    Group := 'Scene changes';
    if Assigned(CurrentProject) and WideFileExists(CurrentProject.VideoSource) then
    begin
      SC := g_SceneChangeWrapper.GetSCArray;
      V := IntToStr(Length(SC)) + ' marks';
      if WideFileExists(WideChangeFileExt(CurrentProject.VideoSource, '.scenechange')) then
        Origin := 'File ' + WideExtractFileName(WideChangeFileExt(CurrentProject.VideoSource, '.scenechange'))
      else
        Origin := 'Keyframes of the video';
    end
    else
    begin
      V := 'none (no video)';
      Origin := '';
    end;
    Add(Group, 'Scene changes of the video', V, Origin);
    Add(Group, 'Safety zone offset, start (ms)', Value('WAVDisplay', 'SceneChangeStartOffset'), From('WAVDisplay', 'SceneChangeStartOffset'));
    Add(Group, 'Safety zone offset, stop (ms)', Value('WAVDisplay', 'SceneChangeStopOffset'), From('WAVDisplay', 'SceneChangeStopOffset'));
    Add(Group, 'Filter inside subtitle (ms)', Value('WAVDisplay', 'SceneChangeFilterOffset'), From('WAVDisplay', 'SceneChangeFilterOffset'));
    Add(Group, 'Show scene change', YesNo('WAVDisplay', 'ShowSceneChange'), From('WAVDisplay', 'ShowSceneChange'));
    if C.SceneDetectMethod = 1 then
      V := 'scenecut'
    else
      V := 'ffmpeg, threshold ' + Value('SceneDetection', 'FfmpegThreshold');
    Add(Group, 'Detection method (whole video)', V, From('SceneDetection', 'Method'));
    Add(Group, 'Find scene change in selection: minimum score', Value('SceneDetection', 'FindMinScore'), From('SceneDetection', 'FindMinScore'));

    // --- Checks: one group each ---
    R := LangLineMax;
    Leader := LangLineLeader(Lang, MaxParam, SwitchParam);
    for i := 0 to C.ListJSPlugin.Count - 1 do
    begin
      Info := C.ListJSPlugin[i];
      if IsHiddenDuplicatePlugin(Info.Filename) then
        Continue;
      Group := 'Check: ' + Info.Name;
      Origin := From(Info.Name, 'Enabled');
      if not Info.Enabled then
        State := 'Off'
      else if IsPluginAllowedForProject(Info.Filename) then
        State := 'On'
      else
      begin
        if SameText(WideExtractFileName(Info.Filename), 'typography.js') and LangBlocksTypography then
          State := 'On, but does not run: ' + LangTypographyBlocker(Lang) + ' is on'
        else if IsItalianOnlyPlugin(Info.Filename) then
          State := 'On, but runs only on Italian projects'
        else if IsGreekOnlyPlugin(Info.Filename) then
          State := 'On, but runs only on Greek projects'
        else if IsFrenchOnlyPlugin(Info.Filename) then
          State := 'On, but runs only on French projects'
        else
          State := 'On, but does not run';
        Origin := Origin + ' / Program (built-in rule)';
      end;
      Add(Group, 'Check', State, Origin);
      for j := 0 to Info.ParamList.Count - 1 do
      begin
        P := PJSPluginParam(Info.ParamList[j]);
        if (R > 0) and SameText(Info.Name, 'Line') and LangLineValue(Lang, P.Name, R, V) then
          Add(Group, P.Name, V, Format('Program (built-in rule): follows %s (%d per line)', [Leader, R]))
        else
        begin
          V := GetParamValueAsWideString(P);
          if P.UnitStr <> '' then
            V := V + ' ' + P.UnitStr;
          Add(Group, P.Name, V, From(Info.Name, P.Name));
        end;
      end;
    end;
  finally
    Snap.Free;
  end;
end;

procedure TMainForm.ActionCurrentSettingsClick(Sender : TObject);
var Rows : TStringList;
begin
  Rows := TStringList.Create;
  try
    GetCurrentSettings(Rows);
    ShowCurrentSettings(Rows);
  finally
    Rows.Free;
  end;
end;

procedure TMainForm.ApplyPluginParams(JPlugin : TJavaScriptPlugin);
var Info : TJSPluginInfo;
    i, R : Integer;
    V : WideString;
begin
  ConfigObject.ApplyParam(JPlugin);
  if not SameText(JPlugin.Name, 'Line') then
    Exit;
  R := LangLineMax;
  Info := ConfigObject.GetJSPluginInfoByName('Line');
  if (R <= 0) or not Assigned(Info) then
    Exit;
  for i := 0 to Info.ParamList.Count - 1 do
    if LangLineValue(GetTargetLanguage, PJSPluginParam(Info.ParamList[i]).Name, R, V) then
      JPlugin.SetParamValue(PJSPluginParam(Info.ParamList[i]).Name, V);
end;

procedure TMainForm.UpdateFixTyposMenuState;
begin
  if SameText(GetTargetLanguage, 'IT') then
    EnableJavascriptItemMenu('Fix typos')
  else
    DisableJavascriptItemMenu('Fix typos');
end;

// Keeps the WordReference and Glosbe dictionary language selections in
// step with whatever the effective target language is (project-level if
// set, otherwise the global Preferences default -- see
// GetEffectiveLanguageInfo). Call this anywhere that target language can
// change: after loading a project, after creating one, after editing
// Project Properties, and after the global Preferences default changes.
//
// The two dictionary sites don't use the same code for every language
// (WordReference: "ENGR" for Greek; Glosbe: "ENEL" for the same language,
// for instance), and neither one covers every language in
// SUPPORTED_LANGUAGES (no Dutch, Polish, or Russian pair on either site).
// Where there's no equivalent, this leaves whatever the person already
// had selected untouched rather than guessing or blanking it out.
// Fork: language of a dictionary file, from its name ('fr-moderne.dic',
// 'fr_FR.dic' -> 'FR', 'el_GR.dic' -> 'EL'). '' if unknown.
function DictLanguageCode(const DictName : WideString) : String;
var i : Integer;
begin
  Result := '';
  for i := 1 to Length(DictName) do
  begin
    if CharInSet(DictName[i], ['A'..'Z', 'a'..'z']) then
      Result := Result + UpperCase(String(DictName[i]))
    else
      Break;
  end;
  if Length(Result) <> 2 then
    Result := '';
end;

// Fork: the dictionary for a language: the active preset's if it is for
// that language, else the usual one (fr-classique for French, en_US for
// English...), else the first one for that language. '' if none.
function TMainForm.DictionaryForLanguage(const Code : String) : WideString;
const
  // fr-classique: Grammalecte 7.7 (the 'moderne' variant no longer exists;
  // fr-moderne 5.6 is kept for the presets that still name it).
  PREFERRED : array[0..6] of String = ('fr-classique.dic', 'fr-moderne.dic',
    'fr_FR.dic', 'en_US.dic', 'en_GB.dic', 'el_GR.dic', 'it_IT.dic');
var i : Integer;
begin
  Result := '';
  if Code = '' then
    Exit;
  if (ConfigObject.PresetDictionary <> '') and
    (FSpellChecker.GetDictIdx(ConfigObject.PresetDictionary) <> -1) and
    SameText(DictLanguageCode(ConfigObject.PresetDictionary), Code) then
  begin
    Result := ConfigObject.PresetDictionary;
    Exit;
  end;
  for i := Low(PREFERRED) to High(PREFERRED) do
    if SameText(DictLanguageCode(PREFERRED[i]), Code) and
      (FSpellChecker.GetDictIdx(PREFERRED[i]) <> -1) then
    begin
      Result := PREFERRED[i];
      Exit;
    end;
  for i := 0 to FSpellChecker.GetDictCount-1 do
    if SameText(DictLanguageCode(FSpellChecker.GetDict(i)), Code) then
    begin
      Result := FSpellChecker.GetDict(i);
      Exit;
    end;
end;

// Fork: after the language changed (preset loaded or cleared). With
// UsePresetDictionary, the preset's dictionary is loaded (as in Spirit);
// otherwise the dictionary only changes when it is for another language.
procedure TMainForm.SyncSpellDictionaryToLanguage(UsePresetDictionary : Boolean);
var Code : String;
    Wanted : WideString;
    Idx : Integer;
begin
  Code := UpperCase(GetTargetLanguage);
  Wanted := '';
  if UsePresetDictionary and (ConfigObject.PresetDictionary <> '') and
    (FSpellChecker.GetDictIdx(ConfigObject.PresetDictionary) <> -1) then
    Wanted := ConfigObject.PresetDictionary
  else if (Code <> '') and
    not SameText(DictLanguageCode(FSpellChecker.GetCurrentDictName), Code) then
    Wanted := DictionaryForLanguage(Code);
  if (Wanted = '') or SameText(Wanted, FSpellChecker.GetCurrentDictName) then
    Exit;
  Idx := FSpellChecker.GetDictIdx(Wanted);
  if (Idx <> -1) then
    LoadDict(Idx);
end;

procedure TMainForm.SyncDictionaryLanguagesToTarget;
var
  Code : String;
  WordReferenceValue, GlosbeValue : String;
begin
  Code := GetEffectiveLanguageInfo.Code;

  WordReferenceValue := '';
  GlosbeValue := '';

  if SameText(Code, 'EL') then
  begin
    WordReferenceValue := 'ENGR (English-Greek)';
    GlosbeValue := 'ENEL (English-Greek)';
  end
  else if SameText(Code, 'FR') then
  begin
    WordReferenceValue := 'ENFR (English-French)';
    GlosbeValue := 'ENFR (English-French)';
  end
  else if SameText(Code, 'DE') then
  begin
    // WordReference has no English-German pair -- leave it as is.
    GlosbeValue := 'ENDE (English-German)';
  end
  else if SameText(Code, 'IT') then
  begin
    WordReferenceValue := 'ENIT (English-Italian)';
    GlosbeValue := 'ENIT (English-Italian)';
  end
  else if SameText(Code, 'ES') then
  begin
    WordReferenceValue := 'ENES (English-Spanish)';
    GlosbeValue := 'ENES (English-Spanish)';
  end
  else if SameText(Code, 'PT') then
  begin
    WordReferenceValue := 'ENPT (English-Portuguese)';
    GlosbeValue := 'ENPT (English-Portuguese)';
  end
  else if SameText(Code, 'RO') then
  begin
    WordReferenceValue := 'ENRO (English-Romanian)';
    GlosbeValue := 'ENRO (English-Romanian)';
  end
  else if SameText(Code, 'TR') then
  begin
    WordReferenceValue := 'ENTR (English-Turkish)';
    GlosbeValue := 'ENTR (English-Turkish)';
  end
  else if SameText(Code, 'PL') then
  begin
    // WordReference has an English-Polish pair, Glosbe doesn't.
    WordReferenceValue := 'ENPL (English-Polish)';
  end;
  // EL/EN aside, EN/NL/RU have no equivalent on either site -- both stay
  // blank, so nothing gets overwritten below for those.

  if (WordReferenceValue <> '') then
    ConfigObject.WordReferenceLanguage := WordReferenceValue;
  if (GlosbeValue <> '') then
    ConfigObject.GlosbeLanguage := GlosbeValue;
end;

function TMainForm.BuildAlternativesInstruction(Count: Integer; const LanguageName: WideString): WideString;
begin
  if Count <= 1 then
    Result := 'Give exactly 1 short, natural alternative ' + LanguageName + ' translation '
  else
    Result := 'Give exactly ' + IntToStr(Count) + ' short, natural alternative ' + LanguageName + ' translations ';
end;

function TMainForm.ClaudeAskForSuggestion(const APIKey: string; const CurrentText, PreviousText, NextText: WideString): WideString;
var
  hInet, hConnect, hRequest : HINTERNET;
  RequestBody : UTF8String;
  Headers : string;
  ResponseBuffer : UTF8String;
  Chunk : RawByteString;
  Buffer : array[0..4095] of AnsiChar;
  BytesRead : DWORD;
  PromptText : WideString;
  LangName : WideString;
  dwFlags : DWORD;
  Timeout : DWORD;
begin
  Result := '';
  LangName := GetEffectiveLanguageInfo.NameEnglish;

  PromptText :=
    // FIX (fork): no community or language named here, the target language
    // comes just below.
    'You are an assistant for professional subtitling. The subtitle line ' +
    'below is in its original source language (often English, but could ' +
    'be another language) and needs to be translated into ' + LangName + '. ' +
    BuildAlternativesInstruction(ConfigObject.TranslationAlternativesCount, LangName) +
    'for the subtitle line ' +
    'below. Adapt the meaning naturally, do not translate word for word, ' +
    'keep it short and concise. Reply with only the suggestions, no extra ' +
    'explanation.' + #13#10#13#10;

  if PreviousText <> '' then
    PromptText := PromptText + 'Previous subtitle: ' + PreviousText + #13#10;
  PromptText := PromptText + 'SUBTITLE TO RENDER: ' + CurrentText + #13#10;
  if NextText <> '' then
    PromptText := PromptText + 'Next subtitle: ' + NextText + #13#10;

  RequestBody := ClaudeBuildRequestBody(PromptText);

  hInet := InternetOpen(PChar('VisualSubSync'), INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if hInet = nil then
  begin
    Result := 'ERROR: InternetOpen failed (code ' + IntToStr(GetLastError) + ')';
    Exit;
  end;
  // Guard against a stalled/unresponsive connection freezing the whole
  // app indefinitely (WinINet calls here run on the main thread with no
  // default timeout) - give up after 20s at each stage instead of
  // waiting forever. See the "app fully freezes with no error" investigation.
  Timeout := 20000;
  InternetSetOption(hInet, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
  InternetSetOption(hInet, INTERNET_OPTION_SEND_TIMEOUT, @Timeout, SizeOf(Timeout));
  InternetSetOption(hInet, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
  try
    hConnect := InternetConnect(hInet, 'api.anthropic.com', INTERNET_DEFAULT_HTTPS_PORT,
                                 nil, nil, INTERNET_SERVICE_HTTP, 0, 0);
    if hConnect = nil then
    begin
      Result := 'ERROR: InternetConnect failed (code ' + IntToStr(GetLastError) + ')';
      Exit;
    end;
    try
      dwFlags := INTERNET_FLAG_SECURE or INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_CACHE_WRITE;
      hRequest := HttpOpenRequest(hConnect, 'POST', '/v1/messages', nil, nil, nil, dwFlags, 0);
      if hRequest = nil then
      begin
        Result := 'ERROR: HttpOpenRequest failed (code ' + IntToStr(GetLastError) + ')';
        Exit;
      end;
      try
        Headers := 'Content-Type: application/json'#13#10 +
                   'x-api-key: ' + APIKey + #13#10 +
                   'anthropic-version: 2023-06-01'#13#10;

        if not HttpSendRequest(hRequest, PChar(Headers), Length(Headers),
                                PAnsiChar(RequestBody), Length(RequestBody)) then
        begin
          Result := 'ERROR: HttpSendRequest failed (code ' + IntToStr(GetLastError) + '). ' +
                     'Check your internet connection or proxy settings.';
          Exit;
        end;

        ResponseBuffer := '';
        repeat
          if not InternetReadFile(hRequest, @Buffer, SizeOf(Buffer), BytesRead) then
          begin
            Result := 'ERROR: InternetReadFile failed (code ' + IntToStr(GetLastError) + ')';
            Exit;
          end;
          if BytesRead > 0 then
          begin
            // SetString into a RawByteString copies the bytes exactly as-is,
            // with no codepage conversion -- unlike Copy() on the AnsiChar
            // buffer directly, which would tag the result with the system
            // default ANSI codepage and silently corrupt the UTF-8 bytes
            // the API actually sent (e.g. Greek suggestion text).
            System.SetString(Chunk, PAnsiChar(@Buffer), BytesRead);
            ResponseBuffer := ResponseBuffer + Chunk;
          end;
        until BytesRead = 0;

        Result := ClaudeExtractResponseText(ResponseBuffer);
      finally
        InternetCloseHandle(hRequest);
      end;
    finally
      InternetCloseHandle(hConnect);
    end;
  finally
    InternetCloseHandle(hInet);
  end;
end;

// -----------------------------------------------------------------------------
// ChatGPT (OpenAI) API. Same shape of code as Claude's above, just a
// different host/path/headers/request-response format. Model name is a
// separate constant so it's easy to bump later without hunting through
// the request-building code.

function TMainForm.ChatGPTBuildRequestBody(const Prompt: WideString): UTF8String;
const
  CHATGPT_MODEL = 'gpt-4o-mini';
var
  BodyWide : WideString;
begin
  BodyWide := '{"model":"' + CHATGPT_MODEL + '","messages":[{"role":"user","content":"' +
              ClaudeJSONEscape(Prompt) + '"}]}';
  Result := UTF8Encode(BodyWide);
end;

// Expected: {"choices":[{"message":{"role":"assistant","content":"..."}}], ...}
// or (on error): {"error":{"message":"...","type":"...","code":...}}

function TMainForm.ChatGPTExtractResponseText(const RawResponse: UTF8String): WideString;
var
  ErrMsg : UTF8String;
begin
  Result := '';

  if Pos('"error":', RawResponse) > 0 then
  begin
    ErrMsg := JSONExtractStringValue(RawResponse, 'message', 1);
    Result := UTF8BytesToWideString(JSONUnescape(ErrMsg));
    if Result = '' then
      Result := 'Unknown API error. Full response:'#13#10 + UTF8BytesToWideString(RawResponse);
    Result := 'ERROR: ' + Result;
    Exit;
  end;

  Result := UTF8BytesToWideString(JSONUnescape(JSONExtractStringValue(RawResponse, 'content', 1)));

  if Result = '' then
    Result := '(No response text found. Full response:'#13#10 + UTF8BytesToWideString(RawResponse) + ')';
end;

function TMainForm.ChatGPTAskForSuggestion(const APIKey: string; const CurrentText, PreviousText, NextText: WideString): WideString;
var
  hInet, hConnect, hRequest : HINTERNET;
  RequestBody : UTF8String;
  Headers : string;
  ResponseBuffer : UTF8String;
  Chunk : RawByteString;
  Buffer : array[0..4095] of AnsiChar;
  BytesRead : DWORD;
  PromptText : WideString;
  LangName : WideString;
  dwFlags : DWORD;
  Timeout : DWORD;
begin
  Result := '';
  LangName := GetEffectiveLanguageInfo.NameEnglish;

  PromptText :=
    // FIX (fork): no community or language named here, the target language
    // comes just below.
    'You are an assistant for professional subtitling. The subtitle line ' +
    'below is in its original source language (often English, but could ' +
    'be another language) and needs to be translated into ' + LangName + '. ' +
    BuildAlternativesInstruction(ConfigObject.TranslationAlternativesCount, LangName) +
    'for the subtitle line ' +
    'below. Adapt the meaning naturally, do not translate word for word, ' +
    'keep it short and concise. Reply with only the suggestions, no extra ' +
    'explanation.' + #13#10#13#10;

  if PreviousText <> '' then
    PromptText := PromptText + 'Previous subtitle: ' + PreviousText + #13#10;
  PromptText := PromptText + 'SUBTITLE TO RENDER: ' + CurrentText + #13#10;
  if NextText <> '' then
    PromptText := PromptText + 'Next subtitle: ' + NextText + #13#10;

  RequestBody := ChatGPTBuildRequestBody(PromptText);

  hInet := InternetOpen(PChar('VisualSubSync'), INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if hInet = nil then
  begin
    Result := 'ERROR: InternetOpen failed (code ' + IntToStr(GetLastError) + ')';
    Exit;
  end;
  Timeout := 20000;
  InternetSetOption(hInet, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
  InternetSetOption(hInet, INTERNET_OPTION_SEND_TIMEOUT, @Timeout, SizeOf(Timeout));
  InternetSetOption(hInet, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
  try
    hConnect := InternetConnect(hInet, 'api.openai.com', INTERNET_DEFAULT_HTTPS_PORT,
                                 nil, nil, INTERNET_SERVICE_HTTP, 0, 0);
    if hConnect = nil then
    begin
      Result := 'ERROR: InternetConnect failed (code ' + IntToStr(GetLastError) + ')';
      Exit;
    end;
    try
      dwFlags := INTERNET_FLAG_SECURE or INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_CACHE_WRITE;
      hRequest := HttpOpenRequest(hConnect, 'POST', '/v1/chat/completions', nil, nil, nil, dwFlags, 0);
      if hRequest = nil then
      begin
        Result := 'ERROR: HttpOpenRequest failed (code ' + IntToStr(GetLastError) + ')';
        Exit;
      end;
      try
        Headers := 'Content-Type: application/json'#13#10 +
                   'Authorization: Bearer ' + APIKey + #13#10;

        if not HttpSendRequest(hRequest, PChar(Headers), Length(Headers),
                                PAnsiChar(RequestBody), Length(RequestBody)) then
        begin
          Result := 'ERROR: HttpSendRequest failed (code ' + IntToStr(GetLastError) + '). ' +
                     'Check your internet connection or proxy settings.';
          Exit;
        end;

        ResponseBuffer := '';
        repeat
          if not InternetReadFile(hRequest, @Buffer, SizeOf(Buffer), BytesRead) then
          begin
            Result := 'ERROR: InternetReadFile failed (code ' + IntToStr(GetLastError) + ')';
            Exit;
          end;
          if BytesRead > 0 then
          begin
            System.SetString(Chunk, PAnsiChar(@Buffer), BytesRead);
            ResponseBuffer := ResponseBuffer + Chunk;
          end;
        until BytesRead = 0;

        Result := ChatGPTExtractResponseText(ResponseBuffer);
      finally
        InternetCloseHandle(hRequest);
      end;
    finally
      InternetCloseHandle(hConnect);
    end;
  finally
    InternetCloseHandle(hInet);
  end;
end;

// -----------------------------------------------------------------------------
// Gemini (Google) API. Uses a different auth header (x-goog-api-key
// instead of Bearer) and a different request/response JSON shape than
// the other two.

function TMainForm.GeminiBuildRequestBody(const Prompt: WideString): UTF8String;
var
  BodyWide : WideString;
begin
  BodyWide := '{"contents":[{"parts":[{"text":"' + ClaudeJSONEscape(Prompt) + '"}]}]}';
  Result := UTF8Encode(BodyWide);
end;

// Expected: {"candidates":[{"content":{"parts":[{"text":"..."}]}}], ...}
// or (on error): {"error":{"code":...,"message":"...","status":"..."}}

function TMainForm.GeminiExtractResponseText(const RawResponse: UTF8String): WideString;
var
  ErrMsg : UTF8String;
begin
  Result := '';

  if Pos('"error":', RawResponse) > 0 then
  begin
    ErrMsg := JSONExtractStringValue(RawResponse, 'message', 1);
    Result := UTF8BytesToWideString(JSONUnescape(ErrMsg));
    if Result = '' then
      Result := 'Unknown API error. Full response:'#13#10 + UTF8BytesToWideString(RawResponse);
    Result := 'ERROR: ' + Result;
    Exit;
  end;

  Result := UTF8BytesToWideString(JSONUnescape(JSONExtractStringValue(RawResponse, 'text', 1)));

  if Result = '' then
    Result := '(No response text found. Full response:'#13#10 + UTF8BytesToWideString(RawResponse) + ')';
end;

function TMainForm.GeminiAskForSuggestion(const APIKey: string; const CurrentText, PreviousText, NextText: WideString): WideString;
const
  GEMINI_MODEL = 'gemini-2.5-flash';
var
  hInet, hConnect, hRequest : HINTERNET;
  RequestBody : UTF8String;
  Headers : string;
  ResponseBuffer : UTF8String;
  Chunk : RawByteString;
  Buffer : array[0..4095] of AnsiChar;
  BytesRead : DWORD;
  PromptText : WideString;
  LangName : WideString;
  dwFlags : DWORD;
  RequestPath : string;
  Timeout : DWORD;
begin
  Result := '';
  LangName := GetEffectiveLanguageInfo.NameEnglish;

  PromptText :=
    // FIX (fork): no community or language named here, the target language
    // comes just below.
    'You are an assistant for professional subtitling. The subtitle line ' +
    'below is in its original source language (often English, but could ' +
    'be another language) and needs to be translated into ' + LangName + '. ' +
    BuildAlternativesInstruction(ConfigObject.TranslationAlternativesCount, LangName) +
    'for the subtitle line ' +
    'below. Adapt the meaning naturally, do not translate word for word, ' +
    'keep it short and concise. Reply with only the suggestions, no extra ' +
    'explanation.' + #13#10#13#10;

  if PreviousText <> '' then
    PromptText := PromptText + 'Previous subtitle: ' + PreviousText + #13#10;
  PromptText := PromptText + 'SUBTITLE TO RENDER: ' + CurrentText + #13#10;
  if NextText <> '' then
    PromptText := PromptText + 'Next subtitle: ' + NextText + #13#10;

  RequestBody := GeminiBuildRequestBody(PromptText);

  hInet := InternetOpen(PChar('VisualSubSync'), INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if hInet = nil then
  begin
    Result := 'ERROR: InternetOpen failed (code ' + IntToStr(GetLastError) + ')';
    Exit;
  end;
  Timeout := 20000;
  InternetSetOption(hInet, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
  InternetSetOption(hInet, INTERNET_OPTION_SEND_TIMEOUT, @Timeout, SizeOf(Timeout));
  InternetSetOption(hInet, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
  try
    hConnect := InternetConnect(hInet, 'generativelanguage.googleapis.com', INTERNET_DEFAULT_HTTPS_PORT,
                                 nil, nil, INTERNET_SERVICE_HTTP, 0, 0);
    if hConnect = nil then
    begin
      Result := 'ERROR: InternetConnect failed (code ' + IntToStr(GetLastError) + ')';
      Exit;
    end;
    try
      dwFlags := INTERNET_FLAG_SECURE or INTERNET_FLAG_RELOAD or INTERNET_FLAG_NO_CACHE_WRITE;
      RequestPath := '/v1beta/models/' + GEMINI_MODEL + ':generateContent';
      hRequest := HttpOpenRequest(hConnect, 'POST', PChar(RequestPath), nil, nil, nil, dwFlags, 0);
      if hRequest = nil then
      begin
        Result := 'ERROR: HttpOpenRequest failed (code ' + IntToStr(GetLastError) + ')';
        Exit;
      end;
      try
        Headers := 'Content-Type: application/json'#13#10 +
                   'x-goog-api-key: ' + APIKey + #13#10;

        if not HttpSendRequest(hRequest, PChar(Headers), Length(Headers),
                                PAnsiChar(RequestBody), Length(RequestBody)) then
        begin
          Result := 'ERROR: HttpSendRequest failed (code ' + IntToStr(GetLastError) + '). ' +
                     'Check your internet connection or proxy settings.';
          Exit;
        end;

        ResponseBuffer := '';
        repeat
          if not InternetReadFile(hRequest, @Buffer, SizeOf(Buffer), BytesRead) then
          begin
            Result := 'ERROR: InternetReadFile failed (code ' + IntToStr(GetLastError) + ')';
            Exit;
          end;
          if BytesRead > 0 then
          begin
            System.SetString(Chunk, PAnsiChar(@Buffer), BytesRead);
            ResponseBuffer := ResponseBuffer + Chunk;
          end;
        until BytesRead = 0;

        Result := GeminiExtractResponseText(ResponseBuffer);
      finally
        InternetCloseHandle(hRequest);
      end;
    finally
      InternetCloseHandle(hConnect);
    end;
  finally
    InternetCloseHandle(hInet);
  end;
end;


// page navigation only happens once the WebView2 environment has finished
// being created (see EdgeBrowserAICreateWebViewCompleted below); Navigate
// isn't reliable before that.

// -----------------------------------------------------------------------------
// Chat AI tab: URL and chat-input CSS selector per provider. Selectors
// confirmed via browser inspection: Claude 2026-07-19, Gemini 2026-07-20.
// ChatGPT's selector (#prompt-textarea) is ChatGPT's long-standing,
// well-documented input id, but hasn't been confirmed via inspection in
// this app the way the other two have -- if it stops working, inspecting
// chatgpt.com's chat input the same way will show the current one.

// -----------------------------------------------------------------------------
// Injects PromptText into the chat input identified by Selector, inside
// Browser's currently loaded page. All three providers' inputs are
// contenteditable rich-text editors (Claude/ChatGPT: ProseMirror, Gemini:
// Quill) rather than plain <textarea>/<input> elements -- confirmed via
// browser inspection for all three (see comment above
// GetChatAIProviderSelector). Setting .value directly does not work on
// these and would silently do nothing, so this always drives them through
// focus + selectAll + execCommand('insertText'), which is what makes the
// browser fire the real, trusted input events these frameworks listen for.
// A plain-input branch is kept as a fallback in case a future provider (or
// a redesign of an existing one) uses a real form field instead.
//
// The target element may not exist yet the instant this is called -- the
// page is a client-rendered SPA and NavigationCompleted only means the
// initial HTML finished loading, not that React/whatever has mounted the
// editor. So this polls for the selector for a few seconds before giving
// up quietly (no error shown -- if the selector is stale, the user simply
// won't see any text typed in, which is a big enough clue on its own).

procedure TMainForm.InjectPromptIntoBrowser(Browser: TCustomEdgeBrowser; const Selector, PromptText: WideString);
const
  MAX_ATTEMPTS = 40; // ~10 seconds at 250ms per attempt
var
  Script : WideString;
begin
  if not Assigned(Browser) then Exit;
  if Trim(Selector) = '' then Exit;

  Script :=
    '(function(){' +
    '  var selector = "' + ClaudeJSONEscape(Selector) + '";' +
    '  var text = "' + ClaudeJSONEscape(PromptText) + '";' +
    '  var attempts = 0;' +
    '  var timer = setInterval(function(){' +
    '    attempts++;' +
    '    var el = document.querySelector(selector);' +
    '    if (el) {' +
    '      clearInterval(timer);' +
    '      el.focus();' +
    '      if ("value" in el && (el.tagName === "TEXTAREA" || el.tagName === "INPUT")) {' +
    '        var proto = el.tagName === "TEXTAREA" ? window.HTMLTextAreaElement.prototype : window.HTMLInputElement.prototype;' +
    '        var setter = Object.getOwnPropertyDescriptor(proto, "value").set;' +
    '        setter.call(el, text);' +
    '        el.dispatchEvent(new Event("input", { bubbles: true }));' +
    '      } else {' +
    '        var range = document.createRange();' +
    '        range.selectNodeContents(el);' +
    '        var sel = window.getSelection();' +
    '        sel.removeAllRanges();' +
    '        sel.addRange(range);' +
    '        document.execCommand("selectAll", false, null);' +
    '        document.execCommand("insertText", false, text);' +
    '      }' +
    '    } else if (attempts >= ' + IntToStr(MAX_ATTEMPTS) + ') {' +
    '      clearInterval(timer);' +
    '    }' +
    '  }, 250);' +
    '})();';

  Browser.ExecuteScript(Script);
end;

// -----------------------------------------------------------------------------

function TMainForm.GetChatAIProviderURL(ProviderIndex: Integer): WideString;
begin
  case ProviderIndex of
    0 : Result := 'https://claude.ai';
    1 : Result := 'https://chatgpt.com';
    2 : Result := 'https://gemini.google.com';
  else
    Result := 'https://claude.ai';
  end;
end;

function TMainForm.GetChatAIProviderSelector(ProviderIndex: Integer): WideString;
begin
  case ProviderIndex of
    0 : Result := '[data-testid="chat-input"]'; // Claude (Tiptap/ProseMirror)
    // ChatGPT: the legacy id first, then the ProseMirror composer that
    // ChatGPT's 2026-09 redesign switched to (no id; rolled out per
    // account, so both layouts can exist at the same time across users).
    // document.querySelector accepts the comma list as-is. The new
    // selector comes from third-party reports, not yet confirmed via
    // inspection inside this app.
    1 : Result := '#prompt-textarea, div.ProseMirror[contenteditable="true"]'; // ChatGPT
    2 : Result := '.ql-editor';                  // Gemini (Quill)
  else
    Result := '';
  end;
end;

// -----------------------------------------------------------------------------
// Single shared browser for all three Chat AI providers -- per Microsoft's
// own guidance, reusing one WebView2 and navigating it to a different URL
// is far lighter on system resources than maintaining a separate WebView2
// instance per provider (each one spins up its own browser/renderer/GPU
// process set). Switching providers costs a short reload, which is the
// trade-off for that.

procedure TMainForm.LoadOrInjectChatAI;
var
  CurrentText, PreviousText, NextText : WideString;
  TargetProviderIndex : Integer;
begin
  TargetProviderIndex := ComboBoxChatAIProvider.ItemIndex;
  if TargetProviderIndex < 0 then Exit;

  if (not FChatAIBrowserLoaded) or (TargetProviderIndex <> FChatAILoadedProviderIndex) then
  begin
    FChatAILoadedProviderIndex := TargetProviderIndex;
    // GetCurrentSubtitleContext requires a real (non-empty) VO text -- if
    // none is selected, this just leaves FChatAIPendingPrompt empty and
    // the page loads normally with nothing auto-typed. Just the
    // highlighted text itself, nothing else -- no instructions, no
    // previous/next context. Unlike the Chat API tab, whatever gets typed
    // here is typed straight into the visible, editable compose box of
    // the person's own Claude.ai/ChatGPT/Gemini account -- there's no
    // hidden channel to carry a translate-into-<language>/give-N-
    // alternatives instruction the way a real system prompt would, so
    // adding one just clutters the box with something the person didn't
    // type and has to read past every time. Each person's own account-
    // level Custom Instructions (set once, in that site's own settings)
    // is the right place for that kind of standing preference here.
    if GetCurrentSubtitleContext(CurrentText, PreviousText, NextText) then
      FChatAIPendingPrompt := CurrentText
    else
      FChatAIPendingPrompt := '';

    if not FChatAIBrowserLoaded then
    begin
      FChatAIBrowserLoaded := True;
      EdgeBrowserAI.CreateWebView;
    end
    else
      EdgeBrowserAI.Navigate(GetChatAIProviderURL(TargetProviderIndex));
  end
  else if GetCurrentSubtitleContext(CurrentText, PreviousText, NextText) then
    // Same provider, already loaded -- inject right away.
    InjectPromptIntoBrowser(EdgeBrowserAI, GetChatAIProviderSelector(TargetProviderIndex), CurrentText);
end;

procedure TMainForm.ComboBoxChatAIProviderChange(Sender: TObject);
begin
  LoadOrInjectChatAI;
end;

// -----------------------------------------------------------------------------

procedure TMainForm.EdgeBrowserAICreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
const
  // Microsoft's permanent, official link for the small (~2MB) WebView2
  // Runtime "Evergreen Bootstrapper" -- downloads and installs the correct
  // runtime for this machine. See: https://developer.microsoft.com/microsoft-edge/webview2/
  WEBVIEW2_BOOTSTRAPPER_URL = 'https://go.microsoft.com/fwlink/p/?LinkId=2124703';
var
  InstallerPath : string;
begin
  if AResult <> S_OK then
  begin
    // Let the user retry after installing, next time they change provider.
    FChatAIBrowserLoaded := False;

    if MessageBoxW(Handle,
      PWideChar(WideString(
        'This tab needs a small, free component from Microsoft ("WebView2 Runtime") ' +
        'that is not yet installed on this computer.'#13#10#13#10 +
        'Install it now automatically? (about 2 MB, needs an internet connection)')),
      PWideChar(WideString('AI website')), MB_YESNO or MB_ICONQUESTION) = IDYES then
    begin
      InstallerPath := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
        'MicrosoftEdgeWebview2Setup.exe';
      Screen.Cursor := crHourGlass;
      try
        if URLDownloadToFile(nil, PChar(WEBVIEW2_BOOTSTRAPPER_URL), PChar(InstallerPath), 0, nil) = S_OK then
        begin
          ShellExecute(Handle, 'open', PChar(InstallerPath), '', '', SW_SHOWNORMAL);
          MessageBoxW(Handle,
            PWideChar(WideString('Once the installer finishes, change the provider dropdown again to load it.')),
            PWideChar(WideString('AI website')), MB_OK or MB_ICONINFORMATION);
        end
        else
        begin
          MessageBoxW(Handle,
            PWideChar(WideString(
              'The download failed. You can install it manually from:'#13#10 +
              'https://developer.microsoft.com/microsoft-edge/webview2/')),
            PWideChar(WideString('AI website')), MB_OK or MB_ICONWARNING or MB_TOPMOST);
        end;
      finally
        Screen.Cursor := crDefault;
      end;
    end;
    Exit;
  end;

  EdgeBrowserAI.Navigate(GetChatAIProviderURL(FChatAILoadedProviderIndex));
end;

// -----------------------------------------------------------------------------
// NOTE: deliberately no OnNewWindowRequested block here, unlike WordReference/
// Glosbe - this tab hosts claude.ai/chatgpt.com/gemini directly, and login
// (Google/Microsoft OAuth) commonly opens in a genuine popup window that a
// blanket block would break.
// -----------------------------------------------------------------------------

procedure TMainForm.EdgeBrowserAINavigationCompleted(Sender: TCustomEdgeBrowser;
  IsSuccess: Boolean; WebErrorStatus: TOleEnum);
begin
  if IsSuccess then
  begin
    InjectUniformScrollbarCSS(EdgeBrowserAI);
    if Trim(FChatAIPendingPrompt) <> '' then
    begin
      InjectPromptIntoBrowser(EdgeBrowserAI, GetChatAIProviderSelector(FChatAILoadedProviderIndex), FChatAIPendingPrompt);
      FChatAIPendingPrompt := '';
    end;
  end;
end;

// -----------------------------------------------------------------------------

// FIX: one line of plain text for Chat AI / Chat API: line breaks and '|'
// (VSS's internal line separator) become spaces, repeated spaces shrink.
function TMainForm.FlattenTextForAI(const S : WideString) : WideString;
begin
  Result := StringReplace(S, #13#10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, '|', ' ', [rfReplaceAll]);
  Result := Trim(StringConvertShrinkSpace(Result));
end;

// FIX: the VO text of a subtitle exactly as the VO field shows it (see
// UpdateMemoVO): the manual override when there is one ("No VO" = nothing),
// otherwise only the subtitle's own part of GetVOText's "before|...|after"
// - not the unassigned VO before/after it ([<<<] / [>>>] in the field).
function TMainForm.GetVOTextForAI(NodeData : PTreeData) : WideString;
var EnhText : WideString;
    TextFirst, TextLast : Integer;
begin
  Result := '';
  if not Assigned(NodeData) then
    Exit;

  if (NodeData.Range.VOTextOverride <> '') then
  begin
    if not IsNoVOOverride(NodeData.Range.VOTextOverride) then
      Result := NodeData.Range.VOTextOverride;
  end
  else
  begin
    EnhText := GetVOText(NodeData, True);
    TextFirst := Pos('|', EnhText);
    TextLast := LastDelimiter('|', EnhText);
    if (TextFirst > 0) and (TextLast > TextFirst) then
      Result := Copy(EnhText, TextFirst + 1, TextLast - TextFirst - 1)
    else
      Result := EnhText; // same fallback as UpdateMemoVO
  end;

  Result := FlattenTextForAI(Result);
end;

function TMainForm.GetCurrentSubtitleContext(out CurrentText, PreviousText, NextText: WideString): Boolean;
var
  NodeData, NodeDataPrev, NodeDataNext : PTreeData;
begin
  Result := False;
  CurrentText := '';
  PreviousText := '';
  NextText := '';

  if not Assigned(vtvSubsList.FocusedNode) then Exit;

  // If the user has manually highlighted part of the VO text (e.g. to skip
  // SDH annotations, sound effects, interjections that don't need
  // translating), send only that selected portion instead of the whole line.
  // FIX: the text always comes from the VO field, as it shows it, with
  // line breaks turned into spaces - no '|' characters any more (they came
  // from GetVOText's internal "before|line 1|line 2|after" format, which
  // used to be sent as-is). See GetVOTextForAI / FlattenTextForAI.
  if Trim(MemoSubtitleVO.SelText) <> '' then
    CurrentText := FlattenTextForAI(MemoSubtitleVO.SelText)
  else
  begin
    NodeData := vtvSubsList.GetNodeData(vtvSubsList.FocusedNode);
    // Use the VO (original-language) text as the source to translate, not
    // NodeData.Range.Text -- that field holds the Greek translation-in-progress,
    // which is the wrong direction for "give me Greek alternatives".
    CurrentText := GetVOTextForAI(NodeData);
  end;
  if Trim(CurrentText) = '' then Exit;

  if Assigned(vtvSubsList.GetPrevious(vtvSubsList.FocusedNode)) then
  begin
    NodeDataPrev := vtvSubsList.GetNodeData(vtvSubsList.GetPrevious(vtvSubsList.FocusedNode));
    PreviousText := GetVOTextForAI(NodeDataPrev);
  end;

  if Assigned(vtvSubsList.GetNext(vtvSubsList.FocusedNode)) then
  begin
    NodeDataNext := vtvSubsList.GetNodeData(vtvSubsList.GetNext(vtvSubsList.FocusedNode));
    NextText := GetVOTextForAI(NodeDataNext);
  end;

  Result := True;
end;

// -----------------------------------------------------------------------------

procedure TMainForm.ButtonAskAIClick(Sender: TObject);
begin
  if not Assigned(vtvSubsList.FocusedNode) then
  begin
    ShowMessage('Please select a subtitle from the list first.');
    Exit;
  end;
  // Every AI, the API keys of VSS 2 included, gets the same tasks and the
  // same prompt (BuildAIPrompt). VSS 2's own API-key requests
  // (ClaudeAskForSuggestion...) are no longer used by the panel.
  AskAIAgent;
end;

// -----------------------------------------------------------------------------
// Fork: AI with Claude Code (the user's own sign-in) or an OpenAI-compatible
// server, with the subtitle's context, and proposals applied on a click.
// See AIAgentUnit.pas. Nothing is sent before "Ask", nothing changes before
// "Apply", and Apply goes through the text field (Ctrl+Z undoes it).
// -----------------------------------------------------------------------------

procedure TMainForm.CreateAIControls;
begin
  // 0-2: VSS 2's API keys (paid separately, per use, by Anthropic, OpenAI,
  // Google: not the Claude / ChatGPT subscriptions), as VSS 2 does them.
  ComboBoxChatAPIProvider.Items[0] := 'Claude (API key, paid separately)';
  ComboBoxChatAPIProvider.Items[1] := 'ChatGPT (API key, paid separately)';
  ComboBoxChatAPIProvider.Items[2] := 'Gemini (API key)';
  ComboBoxChatAPIProvider.Items.Add('Claude (your subscription, Claude Code)');
  ComboBoxChatAPIProvider.Items.Add('Server (Ollama, LM Studio, OpenRouter...)');
  ComboBoxChatAPIProvider.Items.Add('ChatGPT (your subscription, Codex)');

  ComboBoxAITask := TComboBox.Create(Self);
  ComboBoxAITask.Parent := PanelChatAPIToolbar;
  ComboBoxAITask.Style := csDropDownList;
  ComboBoxAITask.SetBounds(ButtonAskAI.Left + ButtonAskAI.Width + ComboBoxChatAPIProvider.Left,
    ComboBoxChatAPIProvider.Top, ComboBoxChatAPIProvider.Width + ComboBoxChatAPIProvider.Width div 3,
    ComboBoxChatAPIProvider.Height);
  ComboBoxAITask.Items.Add('Translate the VO');
  ComboBoxAITask.Items.Add('Shorten (reading speed)');
  ComboBoxAITask.Items.Add('Proofread');
  ComboBoxAITask.Items.Add('Explain the problems');
  ComboBoxAITask.ItemIndex := 0;
  ComboBoxAITask.Hint := 'What to ask about the selected subtitle. The AI gets the subtitle, ' +
    'its VO, the 2 before and after, its duration and reading speed, the scene changes ' +
    'near it, the norms (preset) and the glossary of the project, if any (<project>.glossary.txt).';
  ComboBoxAITask.ShowHint := True;

  PanelAIProposals := TPanel.Create(Self);
  PanelAIProposals.Parent := PanelChatAPIHalf;
  PanelAIProposals.BevelOuter := bvNone;
  PanelAIProposals.Height := ButtonAskAI.Height * 5;
  PanelAIProposals.Align := alBottom;

  ButtonAIApply := TTntButton.Create(Self);
  ButtonAIApply.Parent := PanelAIProposals;
  ButtonAIApply.Caption := 'Apply';
  ButtonAIApply.Width := ButtonAskAI.Width div 2;
  ButtonAIApply.Align := alRight;
  ButtonAIApply.Enabled := False;
  ButtonAIApply.Hint := 'Puts the selected proposal in the subtitle (Ctrl+Z in the text undoes it).';
  ButtonAIApply.ShowHint := True;
  ButtonAIApply.OnClick := ButtonAIApplyClick;

  ListBoxAIProposals := TListBox.Create(Self);
  ListBoxAIProposals.Parent := PanelAIProposals;
  ListBoxAIProposals.Align := alClient;
  ListBoxAIProposals.OnDblClick := ButtonAIApplyClick;
end;

function TMainForm.BuildAIPrompt(Task : Integer; out Prompt, ErrorText : WideString) : Boolean;
var Node, N : PVirtualNode;
    NodeData, ND : PTreeData;
    LangName, VO, Text, Glossary, GlossaryFile, Context, Sdh : WideString;
    Lines : TStringList;
    Dur, Len, MaxPerLine, MaxChars, i, SC, Count, SdhStart, MaxLines, StrictMax : Integer;
    MaxDur, DurationMax : Integer;
    Rs, RsTarget : Double;
    FS : TFormatSettings;

  function OneLine(const S : WideString) : WideString;
  begin
    Result := StringReplace(StringReplace(Trim(S), #13#10, ' | ', [rfReplaceAll]), #10, ' | ', [rfReplaceAll]);
  end;

  function TextLength(const S : WideString) : Integer;
  begin
    Result := Length(StringReplace(StringReplace(StripTags(S), #13, '', [rfReplaceAll]), #10, '', [rfReplaceAll]));
  end;

begin
  Result := False;
  Prompt := '';
  ErrorText := '';
  Node := vtvSubsList.FocusedNode;
  if not Assigned(Node) then
  begin
    ErrorText := 'Please select a subtitle from the list first.';
    Exit;
  end;
  FS := TFormatSettings.Invariant;
  NodeData := vtvSubsList.GetNodeData(Node);
  LangName := GetEffectiveLanguageInfo.NameEnglish;
  // The VO part the user selected, as for VSS 2's translation
  if Trim(MemoSubtitleVO.SelText) <> '' then
    VO := FlattenTextForAI(MemoSubtitleVO.SelText)
  else
    VO := GetVOTextForAI(NodeData);
  Text := NodeData.Range.Text;
  if (Task = 0) and (Trim(VO) = '') then
  begin
    ErrorText := 'No VO (original) text found for this subtitle line.' + #13#10 +
      'Make sure a VO subtitle file is loaded and covers this timing.';
    Exit;
  end;
  if (Task > 0) and (Trim(Text) = '') then
  begin
    ErrorText := 'This subtitle has no text yet.';
    Exit;
  end;

  Dur := NodeData.Range.StopTime - NodeData.Range.StartTime;
  Len := TextLength(Text);
  if Dur > 500 then
    Rs := Len * 1000 / (Dur - 500)
  else
    Rs := 999;
  RsTarget := ConfigObject.EffectiveRsTarget;
  MaxPerLine := GetPluginParamValue('Line', 'ParamMaxPerLine');
  if MaxPerLine <= 0 then
    MaxPerLine := 37;
  if (RsTarget > 0) and (Dur > 500) then
    MaxChars := Trunc(RsTarget * (Dur - 500) / 1000)
  else
    MaxChars := 2 * MaxPerLine;
  if MaxChars > 2 * MaxPerLine then
    MaxChars := 2 * MaxPerLine;

  Lines := TStringList.Create;
  try
    if ConfigObject.PresetFile <> '' then
      Lines.Add('Subtitles in ' + LangName + ' (norms of the preset ' +
        ChangeFileExt(ConfigObject.PresetFile, '') + ').')
    else
      Lines.Add('Subtitles in ' + LangName + '.');
    Lines.Add('');
    Lines.Add('NORMS');
    // The line break rules of the preset's Line check (line.js), so the AI
    // breaks the lines the way that check will judge them.
    MaxLines := GetPluginParamValue('Line', 'ParamMaxLines');
    if MaxLines <= 0 then
      MaxLines := 2;
    StrictMax := GetPluginParamValue('Line', 'ParamStrictMaxPerLine');
    if StrictMax < MaxPerLine then
      StrictMax := MaxPerLine;
    Lines.Add(Format('- At most %d lines. One line: at most %d characters. Two lines: at most %d ' +
      'characters each.', [MaxLines, MaxPerLine, StrictMax]));
    if GetPluginParamValue('Line', 'ParamNoNeedForTwoLines') > 0 then
      Lines.Add(Format('- If the text fits on one line (%d characters), keep it on one line.', [MaxPerLine]));
    Lines.Add('- Line break: between two units of meaning (after punctuation if possible), with lines ' +
      'of similar length.' + AINonEndingWords);
    if RsTarget > 0 then
      Lines.Add('- Reading speed (RS) = characters * 1000 / (duration in ms - 500). Target: at most RS ' +
        FormatFloat('0.##', RsTarget, FS) + '.');
    // Fork: the maximum the checks accept: the Duration check's own maximum
    // when it is on and stricter than the common setting.
    MaxDur := ConfigObject.MaximumSubtitleDuration;
    if GetPluginParamValue('Duration', 'Enabled') = 1 then
    begin
      DurationMax := GetPluginParamValue('Duration', 'ParamStrictMaxDuration');
      if (DurationMax > 0) and ((MaxDur <= 0) or (DurationMax < MaxDur)) then
        MaxDur := DurationMax;
    end;
    Lines.Add(Format('- Duration from %d to %d ms, at least %d ms between two subtitles.',
      [ConfigObject.SpaceKeyMinimalDuration, MaxDur,
       ConfigObject.SpaceKeyBlankBetweenSubtitles]));
    Lines.Add('- ' + AITypographyRule);
    Lines.Add('- Two people speaking in the same subtitle: two lines, each starting with "' +
      AIDialogDash + '" (dialogue check). One speaker: no dash.');
    Lines.Add('- Italics only as <i>...</i>, closed on the same subtitle (Tag check).');
    Lines.Add('');

    Lines.Add('CONTEXT (before)');
    N := Node;
    Count := 0;
    while (Count < 2) and Assigned(vtvSubsList.GetPrevious(N)) do
    begin
      N := vtvSubsList.GetPrevious(N);
      Inc(Count);
    end;
    while N <> Node do
    begin
      ND := vtvSubsList.GetNodeData(N);
      Lines.Add('- Subtitle: ' + OneLine(ND.Range.Text) + '   [VO: ' + OneLine(GetVOTextForAI(ND)) + ']');
      N := vtvSubsList.GetNext(N);
    end;
    Lines.Add('');

    Lines.Add('CURRENT SUBTITLE');
    if Trim(Text) = '' then
      Lines.Add('- Text: (none yet)')
    else
      Lines.Add('- Text: ' + OneLine(Text));
    if Trim(VO) = '' then
      Lines.Add('- VO: (none)')
    else
      Lines.Add('- VO: ' + VO);
    Lines.Add(Format('- Duration: %d ms. Characters: %d. RS: %s. Room for at most %d characters at the target.',
      [Dur, Len, FormatFloat('0.0', Rs, FS), MaxChars]));
    SC := g_SceneChangeWrapper.GetNext(NodeData.Range.StartTime - 1000);
    i := 0;
    while (SC >= 0) and (SC <= NodeData.Range.StopTime + 1000) and (i < 6) do
    begin
      if SC < NodeData.Range.StartTime then
        Lines.Add(Format('- Scene change %d ms before its start.', [NodeData.Range.StartTime - SC]))
      else if SC > NodeData.Range.StopTime then
        Lines.Add(Format('- Scene change %d ms after its end.', [SC - NodeData.Range.StopTime]))
      else
        Lines.Add(Format('- Scene change %d ms after its start (%d ms before its end).',
          [SC - NodeData.Range.StartTime, NodeData.Range.StopTime - SC]));
      SC := g_SceneChangeWrapper.GetNext(SC + 1);
      Inc(i);
    end;
    Lines.Add('');

    Lines.Add('CONTEXT (after)');
    N := vtvSubsList.GetNext(Node);
    Count := 0;
    while Assigned(N) and (Count < 2) do
    begin
      ND := vtvSubsList.GetNodeData(N);
      Lines.Add('- Subtitle: ' + OneLine(ND.Range.Text) + '   [VO: ' + OneLine(GetVOTextForAI(ND)) + ']');
      N := vtvSubsList.GetNext(N);
      Inc(Count);
    end;
    Lines.Add('');

    // Glossary of the series: <project>.glossary.txt, else glossary.txt
    // next to the project (characters, places, terms, as the user writes it).
    Glossary := '';
    if Assigned(CurrentProject) and (CurrentProject.Filename <> '') then
    begin
      GlossaryFile := WideChangeFileExt(CurrentProject.Filename, '.glossary.txt');
      if not WideFileExists(GlossaryFile) then
        GlossaryFile := WideExtractFilePath(CurrentProject.Filename) + 'glossary.txt';
      if WideFileExists(GlossaryFile) then
      try
        Glossary := Copy(TFile.ReadAllText(GlossaryFile), 1, 6000);
      except
        Glossary := '';
      end;
    end;
    if Trim(Glossary) <> '' then
    begin
      Lines.Add('GLOSSARY OF THE SERIES (use these names and terms)');
      Lines.Add(Trim(Glossary));
      Lines.Add('');
    end;

    // The original VO with its SDH around the subtitle: who speaks.
    N := Node;
    Count := 0;
    while (Count < 2) and Assigned(vtvSubsList.GetPrevious(N)) do
    begin
      N := vtvSubsList.GetPrevious(N);
      Inc(Count);
    end;
    ND := vtvSubsList.GetNodeData(N);
    SdhStart := ND.Range.StartTime;
    N := Node;
    Count := 0;
    while (Count < 2) and Assigned(vtvSubsList.GetNext(N)) do
    begin
      N := vtvSubsList.GetNext(N);
      Inc(Count);
    end;
    ND := vtvSubsList.GetNodeData(N);
    Sdh := AISdhVOText(SdhStart, ND.Range.StopTime);
    if Sdh <> '' then
    begin
      Lines.Add('ORIGINAL VO WITH ITS SDH, AROUND THIS SUBTITLE (speaker names in capitals before a colon: ' +
        'who speaks, so who says what to whom)');
      Lines.Add(Sdh);
      Lines.Add('');
    end;

    // The context sheet of the work ("Get context", <project>.context.txt).
    Context := AIReadContext;
    if Context <> '' then
    begin
      Lines.Add('CONTEXT SHEET OF THE WORK (story, characters, how they address each other, terms)');
      Lines.Add(Context);
      Lines.Add('');
    end;

    Lines.Add('TASK');
    case Task of
      0 : Lines.Add(Format('Translate the VO of the current subtitle into %s, adapted, not word for word, ' +
            'consistent with the context: the story, who speaks to whom and how they address each other, ' +
            'the names and terms of the context sheet and the glossary. Give %d different proposals.',
            [LangName, ConfigObject.TranslationAlternativesCount]));
      1 : Lines.Add(Format('The current subtitle is too long or too fast. Rewrite it in %s, same meaning, ' +
            'natural, in at most %d characters in all. Give %d different proposals.',
            [LangName, MaxChars, ConfigObject.TranslationAlternativesCount]));
      2 : Lines.Add('Check the current subtitle for spelling, grammar, punctuation and typography errors, ' +
            'and for a wrong translation of the VO. If it is correct, answer only: OK. ' +
            'Otherwise give the corrected subtitle (one proposal, change only what is wrong).');
    else
      Lines.Add('Explain in a few short lines (in the language of the subtitler''s instruction, ' +
        'if there is one, else in English) what is wrong with the current subtitle ' +
        'against the norms (length, line break, reading speed, timing against the scene changes, ' +
        'translation of the VO, spelling). If nothing is wrong, say so. No proposal.');
    end;
    if Assigned(EditAIInstruction) and (Trim(EditAIInstruction.Text) <> '') then
    begin
      Lines.Add('');
      Lines.Add('INSTRUCTION OF THE SUBTITLER ABOUT THIS SUBTITLE (follow it, within the norms): ' +
        Trim(EditAIInstruction.Text));
    end;
    if Task <= 2 then
      Lines.Add('Answer format: one proposal per line, numbered (1., 2., ...), nothing else. ' +
        'Write " | " where the subtitle goes to its second line.');
    Prompt := Lines.Text;
    Result := True;
  finally
    Lines.Free;
  end;
end;

// The words the Line check does not want at the end of a first line
// (Common.NON_TERMINATING_WORDS in jsplugin\common\common.js), for the
// target language.
// The dialogue dash, as "Merge dialog" writes it: "- ", except in Greek
// where the Greek typography check decides ("-" by default).
function TMainForm.AIDialogDash : WideString;
begin
  if not SameText(GetTargetLanguage, 'EL') then
    Result := '- '
  else if GetPluginParamValue('Fansubbers.gr Greek typography', 'ParamCheckSpaceAfterDash') = 1 then
    Result := '- '
  else
    Result := '-';
end;

// The typography the checks of the target language want.
function TMainForm.AITypographyRule : WideString;
var Code : string;
begin
  Code := UpperCase(GetEffectiveLanguageInfo.Code);
  Result := 'Use the typography and punctuation rules of ' + GetEffectiveLanguageInfo.NameEnglish;
  if (Code = 'FR') or (Code = 'EN') then
    Result := Result + ' (the exact spaces around punctuation are set afterwards by the Typography ' +
      'check of the preset).'
  else if Code = 'IT' then
    Result := Result + ', as the Italian checks (ITASA) want them: straight apostrophe (''), three ' +
      'dots (...) for an ellipsis, no punctuation at the start of a line, a capital letter after a ' +
      'full stop.'
  else
    Result := Result + '.';
end;

function TMainForm.AINonEndingWords : WideString;
const
  FR_WORDS = 'que, qui, qu''il, qu''ils, qu''elle, qu''elles, qu''on, je, tu, il, ils, on, j''en, ' +
    'j''y, en, y, mais, ou, et, donc, ni, car, dont, où, quand, lorsque, puisque, le, la, les, ' +
    'de, du, des, à, au, aux, ce, cet, cette, ces, mon, notre, votre, me, te, se, ma, ta, sa, mes, ' +
    'tes, ses, nos, vos, chez, sur, sous, dans, par, dès, entre, pendant, ne, n''en, n''y, ' +
    'd''en, d''y, m''en, m''y, t''en, t''y, s''en, s''y, très, parce, s''il, s''ils, M., Mme, ' +
    'Mlle, Dr, qu''a, qu''ont, qu''en, qu''à, qu''au, qu''aux, jusqu''à, jusqu''au, jusqu''aux';
  EN_WORDS = 'that, who, which, I, I''d, I''ll, I''m, I''ve, he, she, we, they, and, but, or, nor, so, ' +
    'a, an, the, my, your, its, our, their, as, than, till, until, unless, every, very, let''s, ' +
    'Mr., Mrs., Ms., Dr.';
var Code : string;
begin
  Code := UpperCase(GetEffectiveLanguageInfo.Code);
  if Code = 'FR' then
    Result := ' The first line must not end with one of these words: ' + FR_WORDS + '.'
  else if Code = 'EN' then
    Result := ' The first line must not end with one of these words: ' + EN_WORDS + '.'
  else
    Result := ' The first line must not end with an article, a preposition, a conjunction or a subject pronoun.';
end;

procedure TMainForm.FillAIProposals(const Answer : WideString; Task : Integer);
var P : TArray<string>;
    i : Integer;
begin
  if not Assigned(ListBoxAIProposals) then
    Exit;
  ListBoxAIProposals.Items.Clear;
  FAIProposalNode := vtvSubsList.FocusedNode;
  if (Task <= 2) and not StartsText('ERROR', Answer) then
  begin
    P := ParseAIProposals(Answer);
    for i := 0 to High(P) do
      ListBoxAIProposals.Items.Add(P[i]);
  end;
  if ListBoxAIProposals.Items.Count > 0 then
    ListBoxAIProposals.ItemIndex := 0;
  ButtonAIApply.Enabled := ListBoxAIProposals.Items.Count > 0;
end;

procedure TMainForm.ButtonAIApplyClick(Sender : TObject);
var NewText : WideString;
begin
  if (ListBoxAIProposals.ItemIndex < 0) or not Assigned(vtvSubsList.FocusedNode) then
    Exit;
  // Only on the subtitle the proposals were made for
  if vtvSubsList.FocusedNode <> FAIProposalNode then
  begin
    ShowMessage('These proposals are for another subtitle: select it again, or ask again.');
    Exit;
  end;
  NewText := ListBoxAIProposals.Items[ListBoxAIProposals.ItemIndex];
  NewText := StringReplace(NewText, ' | ', #13#10, [rfReplaceAll]);
  NewText := StringReplace(NewText, '|', #13#10, [rfReplaceAll]);
  // Through the text field, as a typed change: Ctrl+Z undoes it there.
  MemoSubtitleText.SelectAll;
  MemoSubtitleText.SelText := NewText;
  if Assigned(CurrentProject) then
    CurrentProject.IsDirty := True;
end;

// -----------------------------------------------------------------------------
// Fork: the AI panel on the right of the subtitles (AI > Show the AI panel)
// and "Get context". The panel is the former "Chat API" tab, moved next to
// the list so the subtitle stays in view. The AI itself is chosen in
// Preferences > AI (provider, sign-in, model, effort). No free chat: the AI
// only works on the selected subtitle (an optional instruction about it) and
// on the context sheet of the work.
// -----------------------------------------------------------------------------

procedure TMainForm.CreateAISidePanel;
var Item : TTntMenuItem;
    RowH : Integer;
begin
  RowH := ButtonAskAI.Height;

  PanelAISide := TPanel.Create(Self);
  PanelAISide.Parent := TabSheetSub;
  PanelAISide.BevelOuter := bvNone;
  PanelAISide.Align := alRight;
  PanelAISide.Width := RowH * 16;
  PanelAISide.Visible := False;

  SplitterAISide := TSplitter.Create(Self);
  SplitterAISide.Parent := TabSheetSub;
  SplitterAISide.Align := alRight;
  SplitterAISide.Width := 5;
  SplitterAISide.MinSize := RowH * 8;
  SplitterAISide.Visible := False;
  SplitterAISide.OnMoved := SplitterAISideMoved;

  // The former tab's content, as it is, in the side panel.
  PanelChatAPIHalf.Parent := PanelAISide;
  PanelChatAPIHalf.Align := alClient;
  TabSheetChatAPI.TabVisible := False;

  // Toolbar on three rows: Ask + task / the AI used + Get context / the
  // instruction about the subtitle.
  PanelChatAPIToolbar.Height := RowH * 3 + 10;
  ButtonAskAI.SetBounds(2, 2, RowH * 3, RowH);
  ComboBoxAITask.SetBounds(ButtonAskAI.Left + ButtonAskAI.Width + 4, 2 + (RowH - ComboBoxAITask.Height) div 2,
    RowH * 7, ComboBoxAITask.Height);
  ComboBoxChatAPIProvider.SetBounds(2, RowH + 6 + (RowH - ComboBoxChatAPIProvider.Height) div 2,
    RowH * 8, ComboBoxChatAPIProvider.Height);
  ComboBoxChatAPIProvider.DropDownCount := 8;
  ComboBoxChatAPIProvider.Hint := 'The AI used. Its sign-in, model and effort: AI > AI settings.' + #13#10 +
    'With "your subscription", it uses your Claude or ChatGPT account, at no extra cost.' + #13#10 +
    'An API key is paid separately, per use, and is not included in the Claude or ChatGPT ' +
    'subscriptions (Gemini''s API has a limited free tier).';
  ComboBoxChatAPIProvider.ShowHint := True;
  ComboBoxChatAPIProvider.OnChange := ComboBoxChatAPIProviderChangeAI;

  ButtonAIGetContext := TTntButton.Create(Self);
  ButtonAIGetContext.Parent := PanelChatAPIToolbar;
  ButtonAIGetContext.Caption := 'Get context';
  ButtonAIGetContext.SetBounds(ComboBoxChatAPIProvider.Left + ComboBoxChatAPIProvider.Width + 4,
    RowH + 6, RowH * 4, RowH);
  ButtonAIGetContext.Hint := 'The AI finds out what is being translated (from the file names, ' +
    'the dialogue, and what you tell it),'#13#10'reads the whole VO and the translation so far, ' +
    'searches the web for the series and this episode,'#13#10'and writes a context sheet (story, ' +
    'characters, who says tu or vous to whom, names and terms).'#13#10'It is saved with the project ' +
    '(<project>.context.txt) and given to the AI with every question after that.';
  ButtonAIGetContext.ShowHint := True;
  ButtonAIGetContext.OnClick := ButtonAIGetContextClick;

  ButtonAIContextOpen := TTntButton.Create(Self);
  ButtonAIContextOpen.Parent := PanelChatAPIToolbar;
  ButtonAIContextOpen.Caption := 'Context...';
  ButtonAIContextOpen.SetBounds(ButtonAIGetContext.Left + ButtonAIGetContext.Width + 4,
    RowH + 6, RowH * 3, RowH);
  ButtonAIContextOpen.Hint := 'Opens the context sheet in Notepad, to read or correct it.';
  ButtonAIContextOpen.ShowHint := True;
  ButtonAIContextOpen.OnClick := ButtonAIContextOpenClick;

  EditAIInstruction := TEdit.Create(Self);
  EditAIInstruction.Parent := PanelChatAPIToolbar;
  EditAIInstruction.SetBounds(2, RowH * 2 + 8, RowH * 15, EditAIInstruction.Height);
  EditAIInstruction.Anchors := [akLeft, akTop, akRight];
  EditAIInstruction.TextHint := 'Instruction about this subtitle (optional), e.g. shorter, ' +
    'he says vous to her, it is ironic';
  EditAIInstruction.Hint := 'Optional: what you want for the selected subtitle ("shorter", ' +
    '"he says vous to her", "it is a pun on..."),'#13#10'or a question about it with ' +
    '"Explain the problems". Enter asks.'#13#10'Only about the subtitle: anything else is refused.';
  EditAIInstruction.ShowHint := True;
  EditAIInstruction.OnKeyPress := EditAIInstructionKeyPress;

  // AI menu, before "?" (Help).
  MenuItemAI := TTntMenuItem.Create(Self);
  MenuItemAI.Caption := 'AI';
  TntMainMenu1.Items.Insert(TntMainMenu1.Items.IndexOf(MenuItemHelpRoot), MenuItemAI);

  MenuItemAIShowPanel := TTntMenuItem.Create(Self);
  MenuItemAIShowPanel.Caption := 'Show the AI panel';
  MenuItemAIShowPanel.OnClick := MenuItemAIShowPanelClick;
  MenuItemAI.Add(MenuItemAIShowPanel);

  Item := TTntMenuItem.Create(Self);
  Item.Caption := 'Ask the AI about the selected subtitle';
  Item.OnClick := MenuItemAIAskClick;
  MenuItemAI.Add(Item);

  Item := TTntMenuItem.Create(Self);
  Item.Caption := 'Get the context of the episode...';
  Item.OnClick := ButtonAIGetContextClick;
  MenuItemAI.Add(Item);

  Item := TTntMenuItem.Create(Self);
  Item.Caption := 'Open the context sheet';
  Item.OnClick := ButtonAIContextOpenClick;
  MenuItemAI.Add(Item);

  Item := TTntMenuItem.Create(Self);
  Item.Caption := '-';
  MenuItemAI.Add(Item);

  Item := TTntMenuItem.Create(Self);
  Item.Caption := 'AI settings...';
  Item.OnClick := MenuItemAISettingsClick;
  MenuItemAI.Add(Item);

  // Right-click on a subtitle.
  Item := TTntMenuItem.Create(Self);
  Item.Caption := 'Ask the AI';
  Item.OnClick := MenuItemAIAskClick;
  SubListPopupMenu.Items.Add(Item);
end;

// Once the settings are read (FinishLoadSettings).
procedure TMainForm.ApplyAISettings;
begin
  if (ConfigObject.AIProvider >= 0) and (ConfigObject.AIProvider < ComboBoxChatAPIProvider.Items.Count) then
    ComboBoxChatAPIProvider.ItemIndex := ConfigObject.AIProvider;
  if ConfigObject.AIPanelWidth >= SplitterAISide.MinSize then
    PanelAISide.Width := ConfigObject.AIPanelWidth;
  SetAIPanelVisible(ConfigObject.AIPanelVisible);
  ApplyAIWebsiteTab;
end;

// The "AI website" tab (the AI's own site, a general chat that does not see
// the project): hidden unless Preferences > AI asks for it.
procedure TMainForm.ApplyAIWebsiteTab;
begin
  if (not ConfigObject.AIWebsiteTab) and (PageControlMain.ActivePage = TabSheetChatAI) then
    PageControlMain.ActivePage := TabSheetSub;
  TabSheetChatAI.TabVisible := ConfigObject.AIWebsiteTab;
end;

procedure TMainForm.SetAIPanelVisible(Show : Boolean);
begin
  if Show then
  begin
    PanelAISide.Visible := True;
    SplitterAISide.Visible := True;
    SplitterAISide.Left := PanelAISide.Left - SplitterAISide.Width;
    if PageControlMain.ActivePage <> TabSheetSub then
      PageControlMain.ActivePage := TabSheetSub;
  end
  else
  begin
    SplitterAISide.Visible := False;
    PanelAISide.Visible := False;
  end;
  MenuItemAIShowPanel.Checked := Show;
  ConfigObject.AIPanelVisible := Show;
end;

procedure TMainForm.MenuItemAIShowPanelClick(Sender : TObject);
begin
  SetAIPanelVisible(not PanelAISide.Visible);
end;

procedure TMainForm.MenuItemAISettingsClick(Sender : TObject);
begin
  ShowPreferences(PreferencesFormInstance.tsAI);
  // The provider may have changed there.
  if (ConfigObject.AIProvider >= 0) and (ConfigObject.AIProvider < ComboBoxChatAPIProvider.Items.Count) then
    ComboBoxChatAPIProvider.ItemIndex := ConfigObject.AIProvider;
end;

procedure TMainForm.MenuItemAIAskClick(Sender : TObject);
begin
  SetAIPanelVisible(True);
  if ButtonAskAI.Enabled then
    ButtonAskAIClick(ButtonAskAI);
end;

procedure TMainForm.SplitterAISideMoved(Sender : TObject);
begin
  ConfigObject.AIPanelWidth := PanelAISide.Width;
end;

procedure TMainForm.ComboBoxChatAPIProviderChangeAI(Sender : TObject);
begin
  ConfigObject.AIProvider := ComboBoxChatAPIProvider.ItemIndex;
end;

procedure TMainForm.EditAIInstructionKeyPress(Sender : TObject; var Key : Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    if ButtonAskAI.Enabled then
      ButtonAskAIClick(ButtonAskAI);
  end;
end;

function TMainForm.AIContextFile : WideString;
begin
  Result := '';
  if Assigned(CurrentProject) and (CurrentProject.Filename <> '') then
    Result := WideChangeFileExt(CurrentProject.Filename, '.context.txt');
end;

function TMainForm.AIReadContext : WideString;
var F : WideString;
begin
  Result := '';
  F := AIContextFile;
  if (F <> '') and WideFileExists(F) then
  try
    Result := Trim(Copy(TFile.ReadAllText(F), 1, 20000));
  except
    Result := '';
  end;
end;

// The whole VO or the whole translation, one subtitle per line:
// "12 [01:10] text | second line".
function TMainForm.AIAllSubtitles(VO : Boolean) : WideString;
var List : TRangeList;
    Range : TSubtitleRange;
    SL : TStringList;
    i : Integer;
begin
  if VO then
    List := WAVDisplayer.RangeListVO
  else
    List := WAVDisplayer.RangeList;
  SL := TStringList.Create;
  try
    for i := 0 to List.Count - 1 do
    begin
      Range := TSubtitleRange(List[i]);
      SL.Add(Format('%d [%.2d:%.2d] %s', [i + 1, Range.StartTime div 60000, (Range.StartTime div 1000) mod 60,
        StringReplace(StringReplace(Trim(Range.Text), #13#10, ' | ', [rfReplaceAll]), #10, ' | ', [rfReplaceAll])]));
    end;
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

// FEATURE: the last line of an answer in the AI panel: the exact model that
// answered (an alias like "opus" in the Preferences does not say which
// version it was).
function TMainForm.AIModelLine : WideString;
begin
  if FAIModelUsed = '' then
    Result := ''
  else
    Result := #13#10#13#10 + 'Answered by: ' + FAIModelUsed;
end;

// Runs the AI chosen (Claude Code, Codex or a server) in a thread; OnDone
// gets the answer (or the error) in the main thread.
procedure TMainForm.RunAIRequest(const SystemPrompt, Prompt : WideString; AllowWeb : Boolean;
  TimeoutMs : Cardinal; const OnDone : TAIDoneProc);
var ProviderIndex : Integer;
    Exe, Model, Effort, ServerURL, ServerModel, ServerKey : string;
    ProviderName, APIKey : string;
    SysP, P, Via : string;
    Done : TAIDoneProc;
begin
  Done := OnDone;
  ProviderIndex := ComboBoxChatAPIProvider.ItemIndex;
  FAIModelUsed := '';
  case ProviderIndex of
    3 : Via := 'Claude Code';
    5 : Via := 'Codex';
    4 : Via := 'server';
  else
    Via := 'API key';
  end;
  ServerURL := ConfigObject.AIServerURL;
  ServerModel := ConfigObject.AIServerModel;
  ServerKey := ConfigObject.AIServerKey;
  case ProviderIndex of
    3 : begin
          ProviderName := 'Claude Code';
          Exe := FindClaudeCode(ConfigObject.AIClaudeCodePath);
          Model := ConfigObject.AIClaudeCodeModel;
          Effort := ConfigObject.AIClaudeCodeEffort;
          if Exe = '' then
          begin
            OnDone(False, 'Claude Code was not found on this PC. Install it (claude.com/claude-code), ' +
              'then sign in: AI > AI settings > Sign in.');
            Exit;
          end;
        end;
    5 : begin
          ProviderName := 'Codex';
          Exe := FindCodex(ConfigObject.AICodexPath);
          Model := ConfigObject.AICodexModel;
          Effort := ConfigObject.AICodexEffort;
          if Exe = '' then
          begin
            OnDone(False, 'Codex was not found on this PC. Install the Codex app (or "npm install -g ' +
              '@openai/codex"), then sign in with your ChatGPT account: AI > AI settings > Sign in.');
            Exit;
          end;
        end;
    4 : begin
          ProviderName := 'the server';
          if (Trim(ServerURL) = '') or (Trim(ServerModel) = '') then
          begin
            OnDone(False, 'Set the server address and the model in AI > AI settings.');
            Exit;
          end;
        end;
    0, 1, 2 :
        begin
          case ProviderIndex of
            0 : begin ProviderName := 'Claude (API)';  APIKey := ConfigObject.ClaudeAPIKey;
                  Model := ConfigObject.AIClaudeAPIModel; end;
            1 : begin ProviderName := 'ChatGPT (API)'; APIKey := ConfigObject.ChatGPTAPIKey;
                  Model := ConfigObject.AIChatGPTAPIModel; end;
          else
            begin ProviderName := 'Gemini (API)'; APIKey := ConfigObject.GeminiAPIKey;
              Model := ConfigObject.AIGeminiAPIModel; end;
          end;
          if Trim(Model) = '' then
            Model := AI_API_DEFAULT_MODEL[ProviderIndex];
          if Trim(APIKey) = '' then
          begin
            OnDone(False, 'No API key is set for ' + ProviderName + ': Preferences > Dictionary. ' +
              'An API key is paid separately, per use; with your Claude or ChatGPT subscription, ' +
              'choose "your subscription" in the list instead.');
            Exit;
          end;
        end;
  else
    OnDone(False, 'Choose an AI in the list above (AI > AI settings).');
    Exit;
  end;

  FAIBusy := True;
  ButtonAskAI.Enabled := False;
  ButtonAIGetContext.Enabled := False;
  SysP := SystemPrompt;
  P := Prompt;
  TThread.CreateAnonymousThread(
    procedure
    var Answer, Err, Used : string;
        OK : Boolean;
    begin
      Used := '';
      try
        case ProviderIndex of
          3 : OK := RunClaudeCode(Exe, Model, Effort, SysP, P, AllowWeb, TimeoutMs, Answer, Err);
          5 : OK := RunCodex(Exe, Model, Effort, SysP, P, AllowWeb, TimeoutMs, Answer, Err);
          0, 1, 2 :
            // OpenAI's reasoning models refuse a temperature; Claude needs max_tokens.
            OK := RunOpenAICompatible(AI_API_URL[ProviderIndex], Trim(APIKey), Model, SysP, P,
              TimeoutMs, Answer, Err, ProviderIndex <> 1, IfThen(ProviderIndex = 0, 8192, 0));
        else
          OK := RunOpenAICompatible(ServerURL, ServerKey, ServerModel, SysP, P, TimeoutMs, Answer, Err);
        end;
        Used := TakeLastAIModel;
      except
        on E : Exception do
        begin
          OK := False;
          Err := E.Message;
        end;
      end;
      if (not OK) and (ProviderIndex <= 2) and ((Pos(' 401', Err) > 0) or (Pos(' 403', Err) > 0) or
        (Pos('api key', LowerCase(Err)) > 0) or (Pos('api_key', LowerCase(Err)) > 0)) then
        Err := Err + #13#10#13#10 + 'Check the API key of ' + ProviderName + ' (Preferences > ' +
          'Dictionary), and that its account has credit: an API key is paid separately, per use.'
      else if (not OK) and ((ProviderIndex = 3) or (ProviderIndex = 5)) and ((Pos('authenticat', LowerCase(Err)) > 0) or
        (Pos('login', LowerCase(Err)) > 0) or (Pos('oauth', LowerCase(Err)) > 0) or
        (Pos('sign in', LowerCase(Err)) > 0) or (Pos('not logged', LowerCase(Err)) > 0)) then
        Err := Err + #13#10#13#10 + ProviderName + ' is not signed in: AI > AI settings > Sign in.';
      TThread.Queue(nil,
        procedure
        begin
          FAIBusy := False;
          ButtonAskAI.Enabled := True;
          ButtonAIGetContext.Enabled := True;
          if OK and (Used <> '') then
            FAIModelUsed := Used + ' (' + Via + ')'
          else
            FAIModelUsed := '';
          if OK then
            Done(True, Answer)
          else
            Done(False, Err);
        end);
    end
  ).Start;
end;

// Fork: the context sheet is plain text (opened in Notepad, sent with every
// question). Some models still put Markdown in it although the prompt asks
// for plain text (**bold**, # titles): it is removed.
function PlainContextSheet(const Answer : WideString) : WideString;
var Lines : TStringList;
    i : Integer;
    T : string;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := StringReplace(Trim(Answer), '**', '', [rfReplaceAll]);
    for i := 0 to Lines.Count-1 do
    begin
      T := Lines[i];
      if (T <> '') and (T[1] = '#') then
      begin
        while (T <> '') and (T[1] = '#') do
          Delete(T, 1, 1);
        Lines[i] := TrimLeft(T);
      end;
    end;
    Result := Trim(Lines.Text);
  finally
    Lines.Free;
  end;
end;

procedure TMainForm.ButtonAIGetContextClick(Sender : TObject);
var Prompt : TStringList;
    LangName, Sdh : WideString;
    Hint : string;
begin
  SetAIPanelVisible(True);
  if FAIBusy then
    Exit;
  if (not Assigned(CurrentProject)) or (CurrentProject.Filename = '') then
  begin
    ShowMessage('Open a project first.');
    Exit;
  end;
  if (WAVDisplayer.RangeListVO.Count = 0) and (WAVDisplayer.RangeList.Count = 0) then
  begin
    ShowMessage('Load a VO first (File > Project Properties...): the AI needs the dialogue.');
    Exit;
  end;
  Hint := FAIContextHint;
  if not InputQuery('Get context',
    'What is it? Optional: the series or film, the season and episode.' + #13#10 +
    'Leave it empty to let the AI find it from the file names and the dialogue.', Hint) then
    Exit;
  FAIContextHint := Trim(Hint);
  LangName := GetEffectiveLanguageInfo.NameEnglish;
  Prompt := TStringList.Create;
  try
    Prompt.Add('Subtitles are being translated into ' + LangName + '.');
    Prompt.Add('Video file name: ' + WideExtractFileName(CurrentProject.VideoSource));
    Prompt.Add('Subtitle file name: ' + WideExtractFileName(CurrentProject.SubtitlesFile));
    if FAIContextHint <> '' then
      Prompt.Add('The subtitler says it is: ' + FAIContextHint);
    Prompt.Add('');
    if WAVDisplayer.RangeListVO.Count > 0 then
    begin
      Prompt.Add('THE WHOLE VO (original dialogue, one subtitle per line: number [minutes:seconds] text, | = line break)');
      Prompt.Add(AIAllSubtitles(True));
    end;
    Sdh := AISdhVOText(0, 0);
    if Sdh <> '' then
    begin
      Prompt.Add('THE SAME VO WITH ITS SDH (speaker names in capitals before a colon, sounds in brackets: ' +
        'they tell who speaks to whom)');
      Prompt.Add(Sdh);
    end;
    if WAVDisplayer.RangeList.Count > 0 then
    begin
      Prompt.Add('THE TRANSLATION SO FAR');
      Prompt.Add(AIAllSubtitles(False));
    end;
    Prompt.Add('TASK');
    Prompt.Add('1. Find out what this is (series or film, season, episode, title) from what the ' +
      'subtitler says, the file names and the dialogue.');
    if (ComboBoxChatAPIProvider.ItemIndex <> 3) and (ComboBoxChatAPIProvider.ItemIndex <> 5) then
      // Only Claude Code and Codex search the web; a server or an API key cannot.
      Prompt.Add('2. You cannot search the web here: use the files, the dialogue and only what you ' +
        'know for sure about this work. Do not invent a cast, a synopsis or facts you are not sure ' +
        'of: write what the dialogue shows, and say "not sure" for the rest.')
    else
      Prompt.Add('2. If you can search the web, search for this work and this episode (synopsis, ' +
        'characters, cast) and use what you find. Search only about this work.');
    Prompt.Add('3. Write a context sheet for the translator, in ' + LangName + ', plain text ' +
      '(no Markdown: no ** and no # titles), ' +
      'at most 900 words, with these parts:');
    Prompt.Add('- The work: title, season and episode, genre, setting, tone and register.');
    Prompt.Add('- This episode: what happens, in a few lines.');
    Prompt.Add('- Characters: name, who they are, how they are related, and how each one ' +
      'addresses the others in ' + LangName + ' (formal or familiar "you": tu / vous in French, ' +
      'tu / Lei in Italian, du / Sie in German, singular / plural in Greek...), from their ' +
      'relationship and, when there is one, the speaker names of the SDH.');
    Prompt.Add('- Names, places, institutions, recurring terms and jargon, with the translation ' +
      'to use (or "keep as is").');
    Prompt.Add('- Pitfalls: wordplay, references, double meanings, running jokes.');
    Prompt.Add('Say where you are not sure. Answer with the sheet only.');
    FillAIProposals('', 3);
    SetRichEditUnicodeText(MemoAIResult, 'Getting the context of the episode (reading the VO, ' +
      'searching the web)... This can take a few minutes.');
    RunAIRequest(AI_CONTEXT_SYSTEM_PROMPT, Prompt.Text, True, 900000,
      procedure(OK : Boolean; Answer : WideString)
      var F : WideString;
      begin
        if not OK then
        begin
          SetRichEditUnicodeText(MemoAIResult, 'ERROR: ' + Answer);
          Exit;
        end;
        F := AIContextFile;
        try
          TFile.WriteAllText(F, PlainContextSheet(Answer) + sLineBreak, TEncoding.UTF8);
          SetRichEditUnicodeText(MemoAIResult, 'CONTEXT SHEET, saved in ' + WideExtractFileName(F) +
            ' and given to the AI with every question ("Context..." to correct it):' + #13#10#13#10 +
            PlainContextSheet(Answer) + AIModelLine);
        except
          on E : Exception do
            SetRichEditUnicodeText(MemoAIResult, 'Could not save ' + F + ': ' + E.Message + #13#10#13#10 + Answer);
        end;
      end);
  finally
    Prompt.Free;
  end;
end;

procedure TMainForm.ButtonAIContextOpenClick(Sender : TObject);
var F : WideString;
begin
  F := AIContextFile;
  if F = '' then
  begin
    ShowMessage('Open a project first.');
    Exit;
  end;
  if not WideFileExists(F) then
  begin
    if MessageDlg('No context sheet yet for this project. "Get context" writes one.' + #13#10 +
      'Create an empty one to write it yourself (' + WideExtractFileName(F) + ')?',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
    TFile.WriteAllText(F, '', TEncoding.UTF8);
  end;
  ShellExecute(Handle, 'open', 'notepad.exe', PWideChar('"' + F + '"'), nil, SW_SHOWNORMAL);
end;

// The VO with its SDH (speaker names, sounds), when the project's VO is the
// cleaned one (<VO>.nosdh.srt, see "Clean the SDH of the VO") and the
// original is still next to it. The speaker names tell who speaks to whom:
// what decides tu or vous.
function TMainForm.AISdhVOFile : WideString;
const NoSdh = '.nosdh.srt';
begin
  Result := '';
  if Assigned(CurrentProject) and EndsText(NoSdh, CurrentProject.SubtitlesVO) then
  begin
    Result := Copy(CurrentProject.SubtitlesVO, 1, Length(CurrentProject.SubtitlesVO) - Length(NoSdh)) + '.srt';
    if not WideFileExists(Result) then
      Result := '';
  end;
end;

// The SDH VO, one subtitle per line ("12 [01:10] text | second line"), or
// only the subtitles over [Start, Stop] when Stop > 0.
function TMainForm.AISdhVOText(Start, Stop : Integer) : WideString;
var F : WideString;
    Parser : TSRTParser;
    Sub : TSRTSubtitle;
    SL : TStringList;
    i : Integer;
begin
  Result := '';
  F := AISdhVOFile;
  if F = '' then
    Exit;
  Parser := TSRTParser.Create;
  SL := TStringList.Create;
  try
    try
      Parser.Load(F, 1252);
    except
      Exit;
    end;
    for i := 0 to Parser.GetCount - 1 do
    begin
      Sub := Parser.GetAt(i);
      if (Stop > 0) and ((Sub.Stop <= Start) or (Sub.Start >= Stop)) then
        Continue;
      if Stop > 0 then
        SL.Add(StringReplace(StringReplace(Trim(Sub.Text), #13#10, ' | ', [rfReplaceAll]), #10, ' | ', [rfReplaceAll]))
      else
        SL.Add(Format('%d [%.2d:%.2d] %s', [i + 1, Sub.Start div 60000, (Sub.Start div 1000) mod 60,
          StringReplace(StringReplace(Trim(Sub.Text), #13#10, ' | ', [rfReplaceAll]), #10, ' | ', [rfReplaceAll])]));
    end;
    if Stop > 0 then
      Result := Trim(StringReplace(SL.Text, sLineBreak, ' / ', [rfReplaceAll]))
    else
      Result := SL.Text;
  finally
    SL.Free;
    Parser.Free;
  end;
end;

procedure TMainForm.AskAIAgent;
var Prompt, ErrorText, ProviderName : WideString;
    Task : Integer;
begin
  Task := ComboBoxAITask.ItemIndex;
  if not BuildAIPrompt(Task, Prompt, ErrorText) then
  begin
    ShowMessage(ErrorText);
    Exit;
  end;
  SetAIPanelVisible(True);
  case ComboBoxChatAPIProvider.ItemIndex of
    0, 3 : ProviderName := 'Claude';
    1, 5 : ProviderName := 'ChatGPT';
    2 : ProviderName := 'Gemini';
  else
    ProviderName := 'the server';
  end;
  SetRichEditUnicodeText(MemoAIResult, 'Please wait, asking ' + ProviderName + '...');
  FillAIProposals('', 3);
  RunAIRequest(AI_SYSTEM_PROMPT, Prompt, False, 240000,
    procedure(OK : Boolean; Answer : WideString)
    var Shown : WideString;
    begin
      if not OK then
      begin
        SetRichEditUnicodeText(MemoAIResult, 'ERROR: ' + Answer);
        FillAIProposals('', 3);
      end
      else if StartsText('OFF-TOPIC', Trim(Answer)) then
      begin
        Shown := 'The AI only works on the subtitles: the instruction must be about the selected ' +
          'subtitle (its translation, length, tone, the characters...).';
        SetRichEditUnicodeText(MemoAIResult, Shown + AIModelLine);
        FillAIProposals('', 3);
      end
      else
      begin
        SetRichEditUnicodeText(MemoAIResult, Answer + AIModelLine);
        FillAIProposals(Answer, Task);
      end;
    end);
end;


procedure TMainForm.ActionScrollTextPipeDownExecute(Sender: TObject);
var
  ScrollMessage:TWMVScroll;
begin
  if MemoTextPipe.Visible = False then Exit;
  ScrollMessage.Msg:=WM_VScroll;
  ScrollMessage.ScrollCode:=sb_LineDown;
  ScrollMessage.Pos:=0;
  MemoTextPipe.Dispatch(ScrollMessage) ;
end;

procedure TMainForm.ActionScrollTextPipeUpExecute(Sender: TObject);
var
  ScrollMessage:TWMVScroll;
begin
  if MemoTextPipe.Visible = False then Exit;
  ScrollMessage.Msg:=WM_VScroll;
  ScrollMessage.ScrollCode:=sb_LineUp;
  ScrollMessage.Pos:=0;
  MemoTextPipe.Dispatch(ScrollMessage) ;
end;

procedure TMainForm.SpeedButtonGoCurrentSilentZoneClick(Sender: TObject);
begin
 ComboBoxSilentZoneSelect(nil);
end;

procedure TMainForm.ActionMoveForwardToClosestSilentZoneExecute(
  Sender: TObject);
var
  I,CursorPosition, StartSilence : Integer;
  SilentRange : TSilentRangeInfo;
  SilentDuration, MinDuration : Integer;
  Str : WideString;
begin
 MinDuration :=udDuration.Position;
 CursorPosition := GetCursorPosition;
 for i:=0 to FZoneList.Count-1 do
  begin
    SilentRange := TSilentRangeInfo(FZoneList[i]);
    StartSilence := SilentRange.Start;
    SilentDuration := SilentRange.Stop - SilentRange.Start;
    if (SilentDuration >= MinDuration) then
     if StartSilence>CursorPosition then
      begin
       Str := Format('%s -> %s (%.1f)', [TimeMsToString(SilentRange.Start),
         TimeMsToString(SilentRange.Stop),
         (SilentRange.RmsSum / SilentRange.RmsCount)]);
       if ComboBoxSilentZone.Items.IndexOf(Str)>-1 then
        begin
         WAVDisplayer.SetCursorPos(SilentRange.Start);
         ComboBoxSilentZone.ItemIndex:=ComboBoxSilentZone.Items.IndexOf(Str);
         ComboBoxSilentZoneSelect(nil);
         Break;
        end;
      end;
  end;
end;

procedure TMainForm.ActionMoveBackwardToClosestSilentZoneExecute(
  Sender: TObject);
var
  I,CursorPosition, StartSilence : Integer;
  SilentRange : TSilentRangeInfo;
  SilentDuration, MinDuration : Integer;
  Str : WideString;
begin
 MinDuration :=udDuration.Position;
 CursorPosition := GetCursorPosition;
 for i:=FZoneList.Count-1 downto 0 do
  begin
    SilentRange := TSilentRangeInfo(FZoneList[i]);
    StartSilence := SilentRange.Start;
    SilentDuration := SilentRange.Stop - SilentRange.Start;
    if (SilentDuration >= MinDuration) then
     if StartSilence<CursorPosition then
      begin
       Str := Format('%s -> %s (%.1f)', [TimeMsToString(SilentRange.Start),
         TimeMsToString(SilentRange.Stop),
         (SilentRange.RmsSum / SilentRange.RmsCount)]);
       if ComboBoxSilentZone.Items.IndexOf(Str)>-1 then
        begin
         WAVDisplayer.SetCursorPos(SilentRange.Start);
         ComboBoxSilentZone.ItemIndex:=ComboBoxSilentZone.Items.IndexOf(Str);
         ComboBoxSilentZoneSelect(nil);
         Break;
        end;
      end;
  end;
end;

procedure TMainForm.ActionShiftForwardWaveFormExecute(Sender: TObject);
begin
 WavDisplayer.ShiftPeakData(True);
end;

procedure TMainForm.ActionShiftBackwardWaveFormExecute(Sender: TObject);
begin
 WavDisplayer.ShiftPeakData(False)
end;

function TMainForm.GetSubIcon(Index : Integer) : Integer;
//var Icon : Integer;
begin
  if g_GlobalContext.SubList.Count > 0 then
  try
    Result := g_GlobalContext.SubList[Index].IconIndex;
  except
    Result := 0;
  end;
end;

procedure TMainForm.ActionResynchToolsSetPosExecute(Sender: TObject);
var UndoableResTask : TUndoableMultiPurposeTask;
    fs : TSubtitleRange;
begin
  fs := MainForm.GetFirstSelected;
  if fs = nil then fs := MainForm.GetFirst;
  UndoableResTask := TUndoableMultiPurposeTask.Create;
  UndoableResTask := ResynchToolForm.SetPos(fs, WAVDisplayer.GetCursorPos);
  if UndoableResTask <> nil then
   begin
    PushUndoableTask(UndoableResTask);
    CheckResynchToolMenu;
   end;
end;

procedure TMainForm.ActionResynchToolsDelPosExecute(Sender: TObject);
var UndoableDeleteTask : TUndoableMultiPurposeTask;
    fs : TSubtitleRange;
begin
  fs := MainForm.GetFirstSelected;
  if fs <> nil then
  begin
    UndoableDeleteTask := TUndoableMultiPurposeTask.Create;
    UndoableDeleteTask := ResynchToolForm.DeletePos(fs);
    if UndoableDeleteTask <> nil then
     begin
      PushUndoableTask(UndoableDeleteTask);
      CheckResynchToolMenu;
     end;
  end;
end;

procedure TMainForm.ActionResynchToolsResetExecute(Sender: TObject);
 var UndoableResetTask : TUndoableMultiPurposeTask;
begin
  UndoableResetTask := ResynchToolForm.Reset;
  if UndoableResetTask <> nil then
   begin
    PushUndoableTask(UndoableResetTask);
    CheckResynchToolMenu;
   end;
end;

procedure TMainForm.CheckResynchToolMenu;
begin
 ActionResynchToolsSetPos.Enabled := True;
 ActionResynchToolsDelPos.Enabled := False;
 ActionResynchToolsReset.Enabled := False;
 if ResynchToolForm.vtvPoSList.TotalCount > 0 then
  begin
   ActionResynchToolsSetPos.Enabled := True;
   ActionResynchToolsDelPos.Enabled := True;
   ActionResynchToolsReset.Enabled := True;
  end;
end;

procedure TMainForm.ChangeFps(FPSSource : double; FPSDestination : double);
var
  I : Integer;
  Node, NodeN : PVirtualNode;
  NodeData, NodeDataN : PTreeData;
  MultiChangeTask : TUndoableMultiChangeTask;
  ChangeSubData : TChangeSubData;
  TempStart : Integer;
begin
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  Node := vtvSubsList.GetFirst;
  while Node <> nil do
  begin
    NodeN := vtvSubsList.GetNext(Node);
    NodeData := vtvSubsList.GetNodeData(Node);
    NodeDataN := vtvSubsList.GetNodeData(NodeN);

    ChangeSubData := TChangeSubData.Create(Node.Index);
    ChangeSubData.OldStart := NodeData.Range.StartTime;
    ChangeSubData.OldStop := NodeData.Range.StopTime;
    ChangeSubData.NewStart := Round( NodeData.Range.StartTime / FPSDestination * FPSSource);
    ChangeSubData.NewStop := Round( NodeData.Range.StopTime / FPSDestination * FPSSource);

    if MenuItemKeepDurationIntact.Checked then
    begin
      ChangeSubData.NewStop := ChangeSubData.NewStart + (NodeData.Range.StopTime-NodeData.Range.StartTime);
      if Assigned(NodeDataN) then
      begin
        TempStart := Round( NodeDataN.Range.StartTime / FPSDestination * FPSSource);
        if ((ChangeSubData.NewStop >= TempStart) and
            (Pos('{',NodeDataN.Range.Text) = 0) and
            (Pos('{',NodeData.Range.Text) = 0) and
            (Pos('}',NodeDataN.Range.Text) = 0) and
            (Pos('}',NodeData.Range.Text) = 0) )
        then ChangeSubData.NewStop := TempStart - ConfigObject.SpaceKeyBlankBetweenSubtitles;
      end;
    end;
    MultiChangeTask.AddData(ChangeSubData);
    Node := vtvSubsList.GetNext(Node);
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    MultiChangeTask.DoTask;
    PushUndoableTask(MultiChangeTask);
    // Update subtitle list and wavdisplay
    vtvSubsList.Repaint;
    WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
    WAVDisplayer1SelectionChange(WAVDisplayer);
    CurrentProject.IsDirty := True;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

procedure TMainForm.ChangeFpsCinemaToPalClick(Sender: TObject);
begin
// ChangeFps(23.976,25);
 ChangeFps(24000/1001,25);
end;

procedure TMainForm.ChangeFpsPalToCinemaClick(Sender: TObject);
begin
// ChangeFps(25,23.976);
 ChangeFps(25,24000/1001);
end;

procedure TMainForm.ChangeFpsCinemaToNtscClick(Sender: TObject);
begin
// ChangeFps(23.976,29.97);
 ChangeFps(24000/1001,30000/1001);
end;

procedure TMainForm.ChangeFpsNtscToCinemaClick(Sender: TObject);
begin
// ChangeFps(29.97,23.976);
 ChangeFps(30000/1001,24000/1001);
end;

procedure TMainForm.ChangeFpsPalToNtscClick(Sender: TObject);
begin
// ChangeFps(25,29.97);
 ChangeFps(25,30000/1001);
end;

procedure TMainForm.ChangeFpsNtscToPalClick(Sender: TObject);
begin
// ChangeFps(29.97,25);
 ChangeFps(30000/1001,25);
end;

procedure TMainForm.ActionTextBottomLeftExecute(Sender: TObject);
begin
 TagText(ttPosBottomLeft);
end;

procedure TMainForm.ActionTextBottomMiddleExecute(Sender: TObject);
begin
 TagText(ttPosBottomMiddle);
end;

procedure TMainForm.ActionTextBottomRightExecute(Sender: TObject);
begin
 TagText(ttPosBottomRight);
end;

procedure TMainForm.ActionTextTopLeftExecute(Sender: TObject);
begin
 TagText(ttPosTopLeft);
end;

procedure TMainForm.ActionTextTopMiddleExecute(Sender: TObject);
begin
 TagText(ttPosTopMiddle);
end;

procedure TMainForm.ActionTextTopRightExecute(Sender: TObject);
begin
 TagText(ttPosTopRight);
end;

procedure TMainForm.ActionTextMiddleLeftExecute(Sender: TObject);
begin
 TagText(ttPosMiddleLeft);
end;

procedure TMainForm.ActionTextMiddleRightExecute(Sender: TObject);
begin
 TagText(ttPosMiddleRight);
end;

procedure TMainForm.ActionTextMiddleMiddleExecute(Sender: TObject);
begin
 TagText(ttPosMiddleMiddle);
end;

//------------------------------------------------------------------------------

function TMainForm.GetTextSelectionStart : Integer;
begin
  Result := MemoSubtitleText.SelStart;
end;

function TMainForm.GetTextSelectionLength : Integer;
begin
  Result := MemoSubtitleText.SelLength;
end;

function TMainForm.GetAudioCursorPosition : Integer;
begin
  Result := WAVDisplayer.GetCursorPos;
end;

//------------------------------------------------------------------------------

procedure TMainForm.pmiMemoSubtitleCopyVOToSubtitleTextClick(Sender: TObject);
begin
 MemoSubtitleText.Text := MemoSubtitleVO.Text;
end;

procedure TMainForm.pmiWAVDispCreateFromVOClick(Sender: TObject);
var SelStart, SelStop, IdxStart, IdxStop, idx : Integer;
    UndoableMultiAddTask : TUndoableMultiAddTask;
    Sub : TRange;
    SubList : TList;
begin
  SelStart := WavDisplayer.Selection.StartTime;
  SelStop := WavDisplayer.Selection.StopTime;
  if ( (SelStart = 0) and (SelStop = 0) ) then
  begin
    SelStart := WavDisplayer.GetCursorPos;
    SelStop := WavDisplayer.GetCursorPos;
  end;

  IdxStart := WavDisplayer.RangeListVO.GetRangeIdxAt(SelStart);
  IdxStop := WavDisplayer.RangeListVO.GetRangeIdxAt(SelStop);
  idx := IdxStart;

  UndoableMultiAddTask := TUndoableMultiAddTask.Create;

  SubList := TList.Create;
  if (idx >= 0) then
  begin
    while (idx <= IdxStop) do
    begin
      Sub := SubRangeFactory.CreateRangeSS(WavDisplayer.RangeListVO.Ranges[idx].StartTime,
                                           WavDisplayer.RangeListVO.Ranges[idx].StopTime);
      TSubtitleRange(Sub).Text := TSubtitleRange(WAVDisplayer.RangeListVO[idx]).Text;
      SubList.Add(Sub);
      idx := idx + 1;
    end;
  end;
  if (SubList.Count > 0) then
  begin
    UndoableMultiAddTask.SetData(SubList);
    UndoableMultiAddTask.DoTask;
    PushUndoableTask(UndoableMultiAddTask);
    CurrentProject.IsDirty := True;
  end;
end;

procedure TMainForm.ActionMouseAntiOverlappingExecute(Sender: TObject);
begin
 if (ConfigObject.EnableMouseAntiOverlapping = true) then
  ConfigObject.EnableMouseAntiOverlapping := false
 else ConfigObject.EnableMouseAntiOverlapping := true;
 ApplyMouseSettings;
end;

procedure TMainForm.edThresholdChange(Sender: TObject);
begin
 ConfigObject.SilentZoneThreshold := StrToInt(edThreshold.Text);
end;

procedure TMainForm.edDurationChange(Sender: TObject);
begin
 ConfigObject.SilentZoneDuration := StrToInt(MainForm.edDuration.Text);
end;

procedure TMainForm.edMinimunBetweenZonesChange(Sender: TObject);
begin
 ConfigObject.SilentZoneMinimunBetweenZones := StrToInt(MainForm.edMinimunBetweenZones.Text);
end;

procedure TMainForm.ActionRangeStopDblClickExecute(Sender: TObject);
var CurrentSub, PreviousSub, NextSub : TSubtitleRange;
begin
  if Assigned(vtvSubsList.FocusedNode) then
   begin
    UndoableMultiChangeTask := TUndoableMultiChangeTask.Create;

    // Install handler to fill UndoableMultiChangeTask
    GeneralJSPlugin.OnSubtitleChangeStart := OnSubtitleRangeJSWrapperChangeStart;
    GeneralJSPlugin.OnSubtitleChangeStop := OnSubtitleRangeJSWrapperChangeStop;
    GeneralJSPlugin.OnSubtitleChangeText := OnSubtitleRangeJSWrapperChangeText;

    GetCurrentPreviousNextSubtitles(vtvSubsList.FocusedNode, CurrentSub, PreviousSub, NextSub);
    GeneralJSPlugin.NotifyRangeStopDblClick(CurrentSub, PreviousSub, NextSub);

    GeneralJSPlugin.OnSubtitleChangeStart := nil;
    GeneralJSPlugin.OnSubtitleChangeStop := nil;
    GeneralJSPlugin.OnSubtitleChangeText := nil;

    if (UndoableMultiChangeTask.GetCount > 0) then
    begin
      SortAfterJSChange(UndoableMultiChangeTask);
      PushUndoableTask(UndoableMultiChangeTask);
      // Do not free the task, it's on the stack now
      UndoableMultiChangeTask := nil;
      UpdateAfterJSChange;
    end
    else
    begin
      FreeAndNil(UndoableMultiChangeTask);
    end;
   end;
end;

procedure TMainForm.ActionRangeStartDblClickExecute(Sender: TObject);
var CurrentSub, PreviousSub, NextSub : TSubtitleRange;
begin
  if Assigned(vtvSubsList.FocusedNode) then
   begin
    UndoableMultiChangeTask := TUndoableMultiChangeTask.Create;

    // Install handler to fill UndoableMultiChangeTask
    GeneralJSPlugin.OnSubtitleChangeStart := OnSubtitleRangeJSWrapperChangeStart;
    GeneralJSPlugin.OnSubtitleChangeStop := OnSubtitleRangeJSWrapperChangeStop;
    GeneralJSPlugin.OnSubtitleChangeText := OnSubtitleRangeJSWrapperChangeText;

    GetCurrentPreviousNextSubtitles(vtvSubsList.FocusedNode, CurrentSub, PreviousSub, NextSub);
    GeneralJSPlugin.NotifyRangeStartDblClick(CurrentSub, PreviousSub, NextSub);

    GeneralJSPlugin.OnSubtitleChangeStart := nil;
    GeneralJSPlugin.OnSubtitleChangeStop := nil;
    GeneralJSPlugin.OnSubtitleChangeText := nil;

    if (UndoableMultiChangeTask.GetCount > 0) then
    begin
      SortAfterJSChange(UndoableMultiChangeTask);
      PushUndoableTask(UndoableMultiChangeTask);
      // Do not free the task, it's on the stack now
      UndoableMultiChangeTask := nil;
      UpdateAfterJSChange;
    end
    else
    begin
      FreeAndNil(UndoableMultiChangeTask);
    end;
   end;
end;

procedure TMainForm.MenuItemSetVideoResolutionAdd50PercClick(Sender: TObject);
begin
 if not MenuItemDetachVideoWindow.Checked then
  begin
   if MainForm.ConfigObject.DoubledSubResolution AND
         (StrToInt(MainForm.CurrentProject.VideoWidth) < 1280) AND
         (StrToInt(MainForm.CurrentProject.VideoHeight) < 720) then
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 2 + VideoRenderer.VideoWidth div 4;
     PanelVideo.Height := VideoRenderer.VideoHeight div 2 + VideoRenderer.VideoHeight div 4;
     PanelTop.Height := VideoRenderer.VideoHeight div 2 + VideoRenderer.VideoHeight div 4;
    end
   else
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth + VideoRenderer.VideoWidth div 2;
     PanelVideo.Height := VideoRenderer.VideoHeight + VideoRenderer.VideoHeight div 2;
     PanelTop.Height := VideoRenderer.VideoHeight + VideoRenderer.VideoHeight div 2;
    end;
  end
 else DetachedVideoForm.SetVideo125Size;
end;

procedure TMainForm.MenuItemSetVideoResolutionAdd25PercClick(Sender: TObject);
begin
 if not MenuItemDetachVideoWindow.Checked then
  begin
   if MainForm.ConfigObject.DoubledSubResolution AND
         (StrToInt(MainForm.CurrentProject.VideoWidth) < 1280) AND
         (StrToInt(MainForm.CurrentProject.VideoHeight) < 720) then
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 2 + VideoRenderer.VideoWidth div 8;
     PanelVideo.Height := VideoRenderer.VideoHeight div 2 + VideoRenderer.VideoHeight div 8;
     PanelTop.Height := VideoRenderer.VideoHeight div 2 + VideoRenderer.VideoHeight div 8;
    end
   else
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth + VideoRenderer.VideoWidth div 4;
     PanelVideo.Height := VideoRenderer.VideoHeight + VideoRenderer.VideoHeight div 4;
     PanelTop.Height := VideoRenderer.VideoHeight + VideoRenderer.VideoHeight div 4;
    end;
  end
 else DetachedVideoForm.SetVideo150Size;
end;

procedure TMainForm.MenuItemSetVideoResolutionNormalClick(Sender: TObject);
begin
 if not MenuItemDetachVideoWindow.Checked then
  begin
   if MainForm.ConfigObject.DoubledSubResolution AND
         (StrToInt(MainForm.CurrentProject.VideoWidth) < 1280) AND
         (StrToInt(MainForm.CurrentProject.VideoHeight) < 720) then
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 2;
     PanelVideo.Height := VideoRenderer.VideoHeight div 2;
     PanelTop.Height := VideoRenderer.VideoHeight div 2;
    end
   else
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth;
     PanelVideo.Height := VideoRenderer.VideoHeight;
     PanelTop.Height := VideoRenderer.VideoHeight;
    end;
  end
 else DetachedVideoForm.SetVideoFullSize;
end;

procedure TMainForm.MenuItemSetVideoResolutionTo75PercClick(Sender: TObject);
begin
 if not MenuItemDetachVideoWindow.Checked then
  begin
   if MainForm.ConfigObject.DoubledSubResolution AND
         (StrToInt(MainForm.CurrentProject.VideoWidth) < 1280) AND
         (StrToInt(MainForm.CurrentProject.VideoHeight) < 720) then
    begin
      PanelVideo.Width := VideoRenderer.VideoWidth div 2 * 3 div 4;
      PanelVideo.Height := VideoRenderer.VideoHeight div 2 * 3 div 4;
      PanelTop.Height := VideoRenderer.VideoHeight div 2 * 3 div 4;
    end
   else
    begin
      PanelVideo.Width := VideoRenderer.VideoWidth * 3 div 4;
      PanelVideo.Height := VideoRenderer.VideoHeight * 3 div 4;
      PanelTop.Height := VideoRenderer.VideoHeight * 3 div 4;
    end;
  end
 else DetachedVideoForm.SetVideo75Size;
end;

procedure TMainForm.MenuItemSetVideoResolutionTo50PercClick(Sender: TObject);
begin
 if not MenuItemDetachVideoWindow.Checked then
  begin
   if MainForm.ConfigObject.DoubledSubResolution AND
         (StrToInt(MainForm.CurrentProject.VideoWidth) < 1280) AND
         (StrToInt(MainForm.CurrentProject.VideoHeight) < 720) then
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 2 * 2 div 4;
     PanelVideo.Height := VideoRenderer.VideoHeight div 2 * 2 div 4;
     PanelTop.Height := VideoRenderer.VideoHeight div 2 * 2 div 4;
    end
   else
     begin
       PanelVideo.Width := VideoRenderer.VideoWidth * 2 div 4;
       PanelVideo.Height := VideoRenderer.VideoHeight * 2 div 4;
       PanelTop.Height := VideoRenderer.VideoHeight * 2 div 4;
     end;
  end
 else DetachedVideoForm.SetVideo50Size;
end;

procedure TMainForm.MenuItemSetVideoResolutionTo33PercClick(Sender: TObject);
begin
 if not MenuItemDetachVideoWindow.Checked then
  begin
   if MainForm.ConfigObject.DoubledSubResolution AND
         (StrToInt(MainForm.CurrentProject.VideoWidth) < 1280) AND
         (StrToInt(MainForm.CurrentProject.VideoHeight) < 720) then
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 2 div 3;
     PanelVideo.Height := VideoRenderer.VideoHeight div 2 div 3;
     PanelTop.Height := VideoRenderer.VideoHeight div 2 div 3;
    end
   else
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 3;
     PanelVideo.Height := VideoRenderer.VideoHeight div 3;
     PanelTop.Height := VideoRenderer.VideoHeight div 3;
    end;
  end
 else DetachedVideoForm.SetVideo33Size;
end;

procedure TMainForm.MenuItemSetVideoResolutionTo25PercClick(Sender: TObject);
begin
 if not MenuItemDetachVideoWindow.Checked then
  begin
   if MainForm.ConfigObject.DoubledSubResolution AND
         (StrToInt(MainForm.CurrentProject.VideoWidth) < 1280) AND
         (StrToInt(MainForm.CurrentProject.VideoHeight) < 720) then
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 2 div 4;
     PanelVideo.Height := VideoRenderer.VideoHeight div 2 div 4;
     PanelTop.Height := VideoRenderer.VideoHeight div 2 div 4;
    end
   else
    begin
     PanelVideo.Width := VideoRenderer.VideoWidth div 4;
     PanelVideo.Height := VideoRenderer.VideoHeight div 4;
     PanelTop.Height := VideoRenderer.VideoHeight div 4;
    end;
  end
 else DetachedVideoForm.SetVideo25Size;
end;

procedure TMainForm.ActionDiffSubFilesExecute(Sender: TObject);
begin
 DiffSubsForm.OpenFileText(CurrentProject.SubtitlesFile);
 DiffSubsForm.OpenFileVoOther(CurrentProject.SubtitlesVO);
 DiffSubsForm.Caption := ExtractFileName(CurrentProject.SubtitlesFile) + ' <--> ' + ExtractFileName(CurrentProject.SubtitlesVO);
 DiffSubsForm.Compare();
 DiffSubsForm.ShowModal;
end;

function TMainForm.GetUTF8Default : boolean;
begin
 Result := ConfigObject.UTF8AsDefault;
end;

procedure TMainForm.CheckUpdates(Silent:Boolean);
var
  sJSonRelease : String;
  oJSON, oPlatformReleases, oWinRelease : TlkJSONBase;
  DownloadLink, ReleaseVersion, ReleaseFilename : String;

  function WebGetData(const UserAgent: string; const URL: string): string;
  var
    hInet: HINTERNET;
    hURL: HINTERNET;
    Buffer: array[0..1023] of AnsiChar;
    BufferLen: cardinal;
    Timeout: DWORD;
  begin
    result := '';
    hInet := InternetOpen(PChar(UserAgent), INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
    if hInet = nil then RaiseLastOSError;
    // Same timeout guard as the AI chat providers - avoid an indefinite
    // freeze of the whole app if the connection stalls.
    Timeout := 20000;
    InternetSetOption(hInet, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(hInet, INTERNET_OPTION_SEND_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(hInet, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
    try
      hURL := InternetOpenUrl(hInet, PChar(URL), nil, 0, 0, 0);
      if hURL = nil then RaiseLastOSError;
      try
        repeat
          if not InternetReadFile(hURL, @Buffer, SizeOf(Buffer), BufferLen) then
            RaiseLastOSError;
          result := result + UTF8Decode(Copy(Buffer, 1, BufferLen))
        until BufferLen = 0;
      finally
        InternetCloseHandle(hURL);
      end;
    finally
      InternetCloseHandle(hInet);
    end;
  end;

  Function FormatVersionString(sOriginal : String) : String;
  var sFinal : String; sNumber:String;
  begin
   While Pos('.',sOriginal) > 0 do
   begin
    sNumber := copy(sOriginal,1,Pos('.',sOriginal)-1);
    sFinal := sFinal + RightPad(sNumber, '0', 2) + '.';
    sOriginal := copy(sOriginal,Pos('.',sOriginal)+1,100);
   end;
   sNumber := copy(sOriginal,1,100);
   sFinal := sFinal + RightPad(sNumber, '0', 2);
   Result := sFinal;
  end;

  // Every VisualSubSync setup file is named e.g.
  // "VisualSubSync_2.0.1.0_setup.exe" - so instead of relying on release
  // metadata (which SourceForge's API doesn't provide the way GitHub's
  // does), we just pull the X.X.X.X version straight out of the filename.
  function ExtractVersionFromFilename(const AFilename: String): String;
  var
    RE: TRegExpr;
  begin
    Result := '';
    RE := TRegExpr.Create;
    try
      RE.Expression := '\d+\.\d+\.\d+\.\d+';
      if RE.Exec(AFilename) then
        Result := RE.Match[0];
    finally
      RE.Free;
    end;
  end;

begin
   try
    begin

      if IsUniversalAppEnviroment = true then Exit; // Microsoft Store build: the Store handles updates itself

      // Fork (27/11/2026): the SourceForge project below is VSS 2's, so a
      // new VSS 2 release would be offered as an "update" that replaces
      // VisualSubSync_Baguette by VSS 2. This build has no online update
      // channel: nothing is asked of the web.
      if not Silent then
        MessageDlg(ApplicationName + ' has no online update channel. ' +
          'The VSS 2 releases on SourceForge are a different program.',
          mtInformation, [MbOk], 0);
      Exit;

      // SourceForge's "best_release.json" is a public, no-API-key-needed
      // endpoint that reports the most recently published download for a
      // project. We ask it for our own project; it tries to guess the
      // right platform from our User-Agent, and separately gives us a
      // "platform_releases" section with a dedicated Windows entry, which
      // is what we actually want since VSS is Windows-only.
      sJSonRelease := WebGetData('VisualSubSync',
        'https://sourceforge.net/projects/visualsubsync-2-x-x-x/best_release.json');

      oJSON := TlkJSON.ParseText(sJSonRelease);

      oWinRelease := nil;
      oPlatformReleases := oJSON.Field['platform_releases'];
      if Assigned(oPlatformReleases) then
        oWinRelease := oPlatformReleases.Field['windows'];
      if not Assigned(oWinRelease) then
        oWinRelease := oJSON.Field['release']; // fallback: whatever SF guessed as "best" for us

      ReleaseFilename := VarToStr(oWinRelease.Field['filename'].Value);
      DownloadLink := VarToStr(oWinRelease.Field['url'].Value);
      ReleaseVersion := ExtractVersionFromFilename(ReleaseFilename);

      if (ReleaseVersion <> '') and
         (FormatVersionString(ReleaseVersion) > FormatVersionString(g_ApplicationVersion.VersionString)) then
        begin
          if MessageDlg('A new version of VisualSubSync (' + ReleaseVersion + ') is available on SourceForge. ' + chr(13) + chr(13) +
            'Do you want to download it?', mtInformation, [MbYes, MbNo], 0) = mrYes then
           ShellExecute(Handle, 'open', PChar(DownloadLink),nil,nil, SW_SHOWNORMAL);
        end
      else
        begin
          if not Silent then
            MessageDlg('No new updates are avaiable.', mtInformation, [MbOk], 0);
        end;

    end;
   except
   end;
end;

procedure TMainForm.ChangeFpsTrueCinemaToPalClick(Sender: TObject);
begin
 ChangeFps(24,25);
end;

procedure TMainForm.ChangeFpsPalToTrueCinemaClick(Sender: TObject);
begin
 ChangeFps(25,24);
end;

procedure TMainForm.MenuItemKeepDurationIntactClick(Sender: TObject);
begin
  MenuItemKeepDurationIntact.Checked:= not MenuItemKeepDurationIntact.Checked;
  ConfigObject.KeepDurationIntact := MenuItemKeepDurationIntact.Checked;
end;

procedure TMainForm.LabelSelBeginClick(Sender: TObject);
 var OldStart, OldStop, NewStart, NewStop : Integer; SubRange : TSubtitleRange;
   UndoableSetTimeTask : TUndoableSetTimeTask;
begin
 if Assigned(WAVDisplayer.SelectedRange) then
  begin
   SubtitleTimingForm := TSubtitleTimingForm.Create(self);
   SubtitleTimingForm.edTime.Text := edSelBegin.Text;
   if SubtitleTimingForm.ShowModal = mrOk then
    begin
     edSelBegin.Text := SubtitleTimingForm.edTime.EditText;
     SubRange := TSubtitleRange(WAVDisplayer.SelectedRange);
     UndoableSetTimeTask := TUndoableSetTimeTask.Create;
     UndoableSetTimeTask.SetData(SubRange.Node.Index, SubRange.StartTime, SubRange.StopTime,
       TimeStringToMs(edSelBegin.Text), SubRange.StopTime);
     UndoableSetTimeTask.DoTask;
     PushUndoableTask(UndoableSetTimeTask);
     edSelLength.Text := TimeMsToString(WAVDisplayer.Selection.StopTime -
      WAVDisplayer.Selection.StartTime);
    end;
   SubtitleTimingForm.Close;
  end;
end;

procedure TMainForm.LabelSelEndClick(Sender: TObject);
 var OldStart, OldStop, NewStart, NewStop : Integer; SubRange : TSubtitleRange;
   UndoableSetTimeTask : TUndoableSetTimeTask;
begin
 if Assigned(WAVDisplayer.SelectedRange) then
  begin
   SubtitleTimingForm := TSubtitleTimingForm.Create(self);
   SubtitleTimingForm.edTime.Text := edSelEnd.Text;
   if SubtitleTimingForm.ShowModal = mrOk then
    begin
     edSelEnd.Text := SubtitleTimingForm.edTime.EditText;
     SubRange := TSubtitleRange(WAVDisplayer.SelectedRange);
     UndoableSetTimeTask := TUndoableSetTimeTask.Create;
     UndoableSetTimeTask.SetData(SubRange.Node.Index, SubRange.StartTime, SubRange.StopTime,
       SubRange.StartTime, TimeStringToMs(edSelEnd.Text));
     UndoableSetTimeTask.DoTask;
     PushUndoableTask(UndoableSetTimeTask);
     edSelLength.Text := TimeMsToString(WAVDisplayer.Selection.StopTime -
      WAVDisplayer.Selection.StartTime);
    end;
   SubtitleTimingForm.Close;
  end;
end;

procedure TMainForm.LabelSelLenghtClick(Sender: TObject);
 var OldStart, OldStop, NewStart, NewStop : Integer; SubRange : TSubtitleRange;
   UndoableSetTimeTask : TUndoableSetTimeTask;
begin
 if Assigned(WAVDisplayer.SelectedRange) then
  begin
   SubtitleTimingForm := TSubtitleTimingForm.Create(self);
   SubtitleTimingForm.edTime.Text := edSelLength.Text;
   if SubtitleTimingForm.ShowModal = mrOk then
    begin
     edSelLength.Text := SubtitleTimingForm.edTime.EditText;
     SubRange := TSubtitleRange(WAVDisplayer.SelectedRange);
     UndoableSetTimeTask := TUndoableSetTimeTask.Create;
     UndoableSetTimeTask.SetData(SubRange.Node.Index, SubRange.StartTime, SubRange.StopTime,
       SubRange.StartTime, TimeStringToMs(edSelBegin.Text)+TimeStringToMs(edSelLength.Text));
     UndoableSetTimeTask.DoTask;
     PushUndoableTask(UndoableSetTimeTask);
     edSelEnd.Text := TimeMsToString(WAVDisplayer.Selection.StopTime);
     edSelLength.Text := TimeMsToString(WAVDisplayer.Selection.StopTime - WAVDisplayer.Selection.StartTime);
    end;
   SubtitleTimingForm.Close;
  end;
end;

procedure TMainForm.extinlowercaseClick(Sender: TObject);
var Cursor : PVirtualNode;
    NodeData : PTreeData;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
    TaggedText : WideString;
    SubtitleRange : TSubtitleRange;
    i : Integer;
    WordArray : TWideStringDynArray;
begin
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  Cursor := vtvSubsList.GetFirstSelected;
  while (Cursor <> nil) do
  begin
    NodeData := vtvSubsList.GetNodeData(Cursor);
    SubtitleRange := NodeData.Range;
    TagSplit(SubtitleRange.Text, WordArray);
    TaggedText := '';
    for i:=0 to Length(WordArray)-1 do
    begin
      if (i mod 2) = 0
      then TaggedText := TaggedText + AnsiLowerCase(WordArray[i])
      else TaggedText := TaggedText + WordArray[i];
    end;
    if (TaggedText <> SubtitleRange.Text) then
    begin
      ChangeSubData := TChangeSubData.Create(Cursor.Index);
      ChangeSubData.OldText := SubtitleRange.Text;
      ChangeSubData.NewText := TaggedText;
      SubtitleRange.Text := TaggedText;
      MultiChangeTask.AddData(ChangeSubData);
    end;
    Cursor := vtvSubsList.GetNextSelected(Cursor);
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

procedure TMainForm.extinuppercaseClick(Sender: TObject);
var Cursor : PVirtualNode;
    NodeData : PTreeData;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
    TaggedText : WideString;
    SubtitleRange : TSubtitleRange;
    i : Integer;
    WordArray : TWideStringDynArray;
begin
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  Cursor := vtvSubsList.GetFirstSelected;
  while (Cursor <> nil) do
  begin
    NodeData := vtvSubsList.GetNodeData(Cursor);
    SubtitleRange := NodeData.Range;
    TagSplit(SubtitleRange.Text, WordArray);
    TaggedText := '';
    for i:=0 to Length(WordArray)-1 do
    begin
      if (i mod 2) = 0
      then TaggedText := TaggedText + AnsiUpperCase(WordArray[i])
      else TaggedText := TaggedText + WordArray[i];
    end;
    if (TaggedText <> SubtitleRange.Text) then
    begin
      ChangeSubData := TChangeSubData.Create(Cursor.Index);
      ChangeSubData.OldText := SubtitleRange.Text;
      ChangeSubData.NewText := TaggedText;
      SubtitleRange.Text := TaggedText;
      MultiChangeTask.AddData(ChangeSubData);
    end;
    Cursor := vtvSubsList.GetNextSelected(Cursor);
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

procedure TMainForm.extinuppercaseFirstLetterClick(Sender: TObject);
var Cursor : PVirtualNode;
    NodeData : PTreeData;
    MultiChangeTask : TUndoableMultiChangeTask;
    ChangeSubData : TChangeSubData;
    TaggedText : WideString;
    SubtitleRange : TSubtitleRange;
    i : Integer;
    WordArray : TWideStringDynArray;

  function Capitalize(const s: String): String;
  var flag: Boolean;
      i : Byte;
      t : String;
  begin
    flag := true;
    t := '';
    for i := 1 to Length(s) do
    begin
      if flag
      then t := t + AnsiUpperCase(s[i])
      else t := t + s[i];
      flag := (s[i] = ' ') or (s[i] = #13) or (s[i] = #10);
    end;
    Result := t
  end; {Capitalize}
begin
  extinlowercaseClick(Sender);
  MultiChangeTask := TUndoableMultiChangeTask.Create;
  Cursor := vtvSubsList.GetFirstSelected;
  while (Cursor <> nil) do
  begin
    NodeData := vtvSubsList.GetNodeData(Cursor);
    SubtitleRange := NodeData.Range;
    TagSplit(SubtitleRange.Text, WordArray);
    TaggedText := '';
    for i:=0 to Length(WordArray)-1 do
    begin
      if (i mod 2) = 0
      then TaggedText := TaggedText + Capitalize(WordArray[i])
      else TaggedText := TaggedText + WordArray[i];
    end;
    if (TaggedText <> SubtitleRange.Text) then
    begin
      ChangeSubData := TChangeSubData.Create(Cursor.Index);
      ChangeSubData.OldText := SubtitleRange.Text;
      ChangeSubData.NewText := TaggedText;
      SubtitleRange.Text := TaggedText;
      MultiChangeTask.AddData(ChangeSubData);
    end;
    Cursor := vtvSubsList.GetNextSelected(Cursor);
  end;

  if (MultiChangeTask.GetCount > 0) then
  begin
    PushUndoableTask(MultiChangeTask);
    CurrentProject.IsDirty := True;
    WAVDisplayer.UpdateView([uvfSelection, uvfRange]);
    vtvSubsListFocusChanged(vtvSubsList, vtvSubsList.FocusedNode, 0);
    vtvSubsList.Repaint;
  end
  else
  begin
    FreeAndNil(MultiChangeTask);
  end;
end;

procedure TMainForm.TimerChkUpdatesTimer(Sender: TObject);
begin
  TimerChkUpdates.Enabled := False;
  CheckUpdates(True);
end;

procedure TMainForm.MenuItemUpdateClick(Sender: TObject);
begin
end;

//------------------------------------------------------------------------------

{

TODO UNDO:
undo text pipe text modification (modifiy, clear, load)

undo for style?

TODO : display karaoke sylables in wavdisplay

// -----------------------------------------------------------------------------

ScriptLog('todo = ' + VSSCore);
ScriptLog('VSSCore = ' + VSSCore.abc);

TODO : test wav extraction with divx installed
DivX Demux - 85516702-9C45-4A9C-861B-BC4492D355DC - C:\WINDOWS\system32\DivXMedia.ax ( 0.0.0.28)

}

procedure TMainForm.MenuItemCheckUpdatesClick(Sender: TObject);
begin
 CheckUpdates(false);
end;

procedure TMainForm.ChangeFpsCinemaToTrueCinemaClick(Sender: TObject);
begin
// ChangeFps(23.976,24);
 ChangeFps(24000/1001,24);
end;

procedure TMainForm.ChangeFpsTrueCinemaToCinemaClick(Sender: TObject);
begin
// ChangeFps(24,23.976);
 ChangeFps(24,24000/1001);
end;

procedure TMainForm.ChangeFpsTrueCinemaToNtscClick(Sender: TObject);
begin
 ChangeFps(24,30000/1001);
end;

procedure TMainForm.ChangeFpsNtscToTrueCinemaClick(Sender: TObject);
begin
// ChangeFps(29.97,24);
 ChangeFps(30000/1001,24);
end;

procedure TMainForm.ActionZipSubtitleExecute(Sender: TObject);
var
    zip: TZipFile;
    i: Integer;
    tmp : string;
begin
  if CurrentProject.IsDirty then
  begin
    SaveSubtitles(CurrentProject.SubtitlesFile, '', CurrentProject.IsUTF8, False, nil, False);
    SaveProject(CurrentProject, False);
  end;

    // FIX: switched from TKAZip to Delphi's own built-in TZipFile
    // (System.Zip) - same root cause and same fix as Save Configuration in
    // PreferencesFormUnit.pas: TKAZip's CreateZip immediately followed by
    // Open on that same file could leave its internal state inconsistent,
    // producing a .zip that Windows Explorer's own "Extract All" refuses
    // to open. TZipFile is Embarcadero's own, spec-compliant
    // implementation, so anything it writes is guaranteed to be a valid,
    // standard zip.
    i := 0;
    tmp := ChangeFileExt(CurrentProject.SubtitlesFile,'.zip');
    if FileExists(tmp) then
      while not RenameFile(tmp, ChangeFileExt(tmp,'.bak' + IntToStr(i) + '.zip')) do
        i := i + 1;

    zip := TZipFile.Create;
    try
      zip.Open(tmp, zmWrite);
      zip.Add(CurrentProject.SubtitlesFile, ExtractFileName(CurrentProject.SubtitlesFile));
      zip.Close;
    finally
      zip.Free;
    end;

end;

procedure TMainForm.pmUndoTPClick(Sender: TObject);
begin
 MemoTextPipe.Undo;
end;

procedure TMainForm.MenuItemGooglePageClick(Sender: TObject);
var s : string;
begin
  s := 'https://plus.google.com/u/0/b/112999295353890945638/112999295353890945638/posts';
  ShellExecute(Self.WindowHandle, 'open', PChar(s), nil, nil, SW_SHOWNORMAL);
end;

procedure TMainForm.ActionSaveSelectedAsExecute(Sender: TObject);
var InputExt : WideString;
    NewExt : WideString;
    Translator : TTranslator;
    Cursor : PVirtualNode;
    NodeData : PTreeData;
    SelectedStartTime, SelectedStopTime : Integer;
    sSelectedStartTime, sSelectedStopTime : String;
    Index : Integer;
begin

  Index := 0;
  Cursor := vtvSubsList.GetFirstSelected;
  while (Cursor <> nil) do
    begin
      NodeData := vtvSubsList.GetNodeData(Cursor);
      if Index = 0 then SelectedStartTime := NodeData.Range.StartTime;
      SelectedStopTime := NodeData.Range.StopTime;
      Cursor := vtvSubsList.GetNextSelected(Cursor);
      Index := Index + 1;
    end;
  sSelectedStartTime := TimeMsToString(SelectedStartTime);
  sSelectedStartTime := AnsiReplaceStr(sSelectedStartTime, ':', '.');
  sSelectedStopTime := TimeMsToString(SelectedStopTime);
  sSelectedStopTime := AnsiReplaceStr(sSelectedStopTime, ':', '.');

  TntSaveDialog1.Filter :=
    'SRT files (*.srt)|*.SRT' + '|' +
    'TXT files (*.txt)|*.TXT' + '|' +
    'All files (*.*)|*.*';
  TntSaveDialog1.FileName := ChangeFileExt(CurrentProject.SubtitlesFile,'') +
    '_' + sSelectedStartTime + '-' + sSelectedStopTime;
  // Preselect format
  InputExt := WideLowerCase(WideExtractFileExt(CurrentProject.SubtitlesFile));
  if (InputExt = '.srt') then
    TntSaveDialog1.FilterIndex := 1
  else if (InputExt = '.ssa') then
    TntSaveDialog1.FilterIndex := 3
  else if (InputExt = '.ass') then
    TntSaveDialog1.FilterIndex := 4
  else
    TntSaveDialog1.FilterIndex := 7;

  if ExecuteSubtitleSaveDialog(TntSaveDialog1) then
  begin
    // Force extension filter
    NewExt := '';
    case TntSaveDialog1.FilterIndex of
      1 : NewExt := '.srt';
      2 : NewExt := '.srt';
      3 : NewExt := '.ssa';
      4 : NewExt := '.ass';
      5 : NewExt := '.cue';
      6 : NewExt := '.txt';
      7 : NewExt := '.csv';
    end;
    if (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.srt') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.ssa') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.ass') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.cue') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.txt') AND
       (WideLowerCase(WideExtractFileExt(TntSaveDialog1.FileName)) <> '.csv') Then
       begin
        TntSaveDialog1.FileName := TntSaveDialog1.FileName + NewExt;
       end;
    if NewExt <> '' then
      TntSaveDialog1.FileName := WideChangeFileExt(TntSaveDialog1.FileName, NewExt);
    Translator := nil;
    if (TntSaveDialog1.FilterIndex = 2) then
      Translator := TTranslatorEmpty.Create;
    SaveSubtitles(TntSaveDialog1.FileName, CurrentProject.SubtitlesFile,
      CurrentProject.IsUTF8, False, Translator, True);
    if (Assigned(Translator)) then
      FreeAndNil(Translator);
  end;

end;

// FEATURE: Tools > Split subtitle. Splits the currently loaded subtitle
// into N parts with (as close as possible to) an equal number of lines
// each, so a team can divide translation work. Deliberately reuses the
// SAME mechanism as "Save selected as..." above (select subtitle range
// nodes in vtvSubsList, then call SaveSubtitles with ExcludeUnselected =
// True) instead of writing a separate export routine: this means every
// format SaveSubtitles already knows how to write is supported for free,
// and original timestamps are always preserved (no "recalculate time"
// step - each part keeps its real position in the timeline).
const
  // Fork: these messages were in Greek (VSS 2); in English like the rest
  // of the program.
  S_SplitNoFileLoaded : WideString = 'No subtitle file is loaded to split.';
  S_SplitTooFewSubs : WideString = 'At least 2 subtitles are needed to split.';
  S_SplitOverwriteConfirm : WideString = ' file(s) already exist in the folder and will be replaced. Continue?';
  S_SplitDoneSuffix : WideString = ' files in the folder:';
  S_SplitDoneCreated : WideString = 'Created ';

procedure TMainForm.MenuItemSplitSubtitleClick(Sender: TObject);
var
  TotalSubs, NumParts, DefaultNumParts, PartIdx, StartIdx, EndIdx, ChunkSize, Remainder, i, PadLen : Integer;
  BaseName, Ext, OutDir, PartFileName, PadStr : WideString;
  SubRange : TSubtitleRange;
  ExistingFiles, PartFileNames : TStringList;
  SplitForm : TSplitSubtitleForm;
  IniFile : TIniFile;
begin
  if (not Assigned(CurrentProject)) or (Trim(CurrentProject.SubtitlesFile) = '') then
  begin
    MessageDlg(S_SplitNoFileLoaded, mtWarning, [mbOk], 0);
    Exit;
  end;

  TotalSubs := WAVDisplayer.RangeList.Count;
  if TotalSubs < 2 then
  begin
    MessageDlg(S_SplitTooFewSubs, mtWarning, [mbOk], 0);
    Exit;
  end;

  Ext := WideExtractFileExt(CurrentProject.SubtitlesFile);
  BaseName := WideExtractFileName(WideChangeFileExt(CurrentProject.SubtitlesFile, ''));
  OutDir := WideExtractFileDir(CurrentProject.SubtitlesFile);

  // Remember the split count between runs (same VisualSubSync.ini already
  // used for window positions/volume/etc.), clamped to the current file's
  // subtitle count so a value remembered from a much longer episode never
  // opens the dialog in an already-invalid state.
  IniFile := TIniFile.Create(GetIniFilename);
  try
    DefaultNumParts := IniFile.ReadInteger('SplitSubtitle', 'NumParts', 2);
  finally
    IniFile.Free;
  end;
  if DefaultNumParts < 1 then DefaultNumParts := 1;
  if DefaultNumParts > TotalSubs then DefaultNumParts := TotalSubs;

  NumParts := 0;
  SplitForm := TSplitSubtitleForm.Create(nil);
  try
    SplitForm.Initialize(TotalSubs, DefaultNumParts, BaseName, Ext);
    if SplitForm.ShowModal <> mrOk then Exit;
    NumParts := SplitForm.GetNumParts;
    BaseName := SplitForm.GetBaseName;
  finally
    SplitForm.Free;
  end;
  if NumParts < 1 then Exit;

  IniFile := TIniFile.Create(GetIniFilename);
  try
    IniFile.WriteInteger('SplitSubtitle', 'NumParts', NumParts);
  finally
    IniFile.Free;
  end;

  // Build every target filename up front and check which already exist,
  // so we can ask ONE combined overwrite question instead of one per file
  // (SaveSubtitles/EnableBackup will still .bak each one as usual).
  PadLen := Length(IntToStr(NumParts));
  PartFileNames := TStringList.Create;
  ExistingFiles := TStringList.Create;
  try
    for PartIdx := 1 to NumParts do
    begin
      PadStr := IntToStr(PartIdx);
      while Length(PadStr) < PadLen do PadStr := '0' + PadStr;
      PartFileName := OutDir + '\' + PadStr + '. ' + BaseName + Ext;
      PartFileNames.Add(PartFileName);
      if WideFileExists(PartFileName) then
        ExistingFiles.Add(PartFileName);
    end;

    if (ExistingFiles.Count > 0) and
       (MessageDlg(IntToStr(ExistingFiles.Count) + S_SplitOverwriteConfirm,
         mtWarning, [mbYes, mbNo], 0) <> mrYes) then
      Exit;

    vtvSubsList.BeginUpdate;
    try
      ChunkSize := TotalSubs div NumParts;
      Remainder := TotalSubs mod NumParts;
      StartIdx := 0;
      for PartIdx := 1 to NumParts do
      begin
        EndIdx := StartIdx + ChunkSize - 1;
        if PartIdx <= Remainder then Inc(EndIdx); // first "Remainder" parts absorb the extra lines

        vtvSubsList.ClearSelection;
        for i := StartIdx to EndIdx do
        begin
          SubRange := TSubtitleRange(WAVDisplayer.RangeList[i]);
          vtvSubsList.Selected[SubRange.Node] := True;
        end;

        // Same extension as the source file -> PreviousFilename passed so
        // SaveSubtitles has it for reference, but no format conversion
        // takes place; ExcludeUnselected=True saves just this chunk.
        SaveSubtitles(PartFileNames[PartIdx - 1], CurrentProject.SubtitlesFile,
          CurrentProject.IsUTF8, False, nil, True);

        StartIdx := EndIdx + 1;
      end;
      vtvSubsList.ClearSelection;
    finally
      vtvSubsList.EndUpdate;
    end;

    MessageDlg(S_SplitDoneCreated + IntToStr(NumParts) + S_SplitDoneSuffix + #13#10 + OutDir,
      mtInformation, [mbOk], 0);
  finally
    PartFileNames.Free;
    ExistingFiles.Free;
  end;
end;

procedure TMainForm.ActionResynchShowHideExecute(Sender: TObject);
begin
  if not ResynchToolForm.Visible then
   begin
    ResynchToolForm.PopupParent := Self;
    ResynchToolForm.Visible := True;
   end
  else ResynchToolForm.Visible := False;
end;

//------------------------------------------------------------------------------

procedure TMainForm.SmartAccents(RichEdit : TTntRichEdit);
var savSelStart, savSelLength : Integer;
    i, j, eventMask, len : Integer;
    WordArray : TWideStringDynArray;
    WordColor : TColor;
    TextToSpell, AWord, AWordAlt : WideString; PosAlt : Integer;
    Offset : Integer;
    SpellOk : Boolean; SmartAccentsOn : Boolean;
    WordInfo : TWordInfo;
begin
  RichEdit.Tag := 0;
  savSelStart := RichEdit.SelStart;
  savSelLength := RichEdit.SelLength;

  TagSplit(RichEdit.Text, WordArray);

  eventMask := RichEdit.Perform(EM_SETEVENTMASK, 0, 0);

  RichEdit.Lines.BeginUpdate;
  for i:=0 to Length(WordArray)-1 do
    begin
      Offset := 1;
      TextToSpell := WordArray[i];
      while (Offset <= Length(TextToSpell)) do
      begin
        GetNextWordPos(Offset, TextToSpell, WordInfo);
        AWord := Copy(TextToSpell, WordInfo.Position, WordInfo.Length);
        AWordAlt := '';

        SpellOk := FSpellChecker.Spell(AWord);
        if (not SpellOk) then
        begin
          SmartAccentsOn := false;
          if Copy(AWord,Length(AWord),1) = '''' then
            begin
              AWordAlt := Copy(AWord,1,Length(AWord)-1);

              // eccezioni
              if (AWordAlt = 'da') then Continue;

              if (LowerCase(AWordAlt) = 'di') then Continue;

              // ï¿½
              if Copy(AWordAlt,Length(AWord)-1,1) = 'i' then
                if FSpellChecker.Spell(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½') then
                 begin
                    AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                    SmartAccentsOn := True;
                 end;
              // ï¿½ (accentata maiuscola grave)
              if Copy(AWordAlt,Length(AWord)-1,1) = 'I' then
                if SmartAccentsOn = False then
                  if FSpellChecker.Spell(LowerCase(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½')) then
                   begin
                      AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                      SmartAccentsOn := True;
                   end;

              // ï¿½
              if Copy(AWordAlt,Length(AWord)-1,1) = 'o' then
                if FSpellChecker.Spell(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½') then
                 begin
                    AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                    SmartAccentsOn := True;
                 end;
              // ï¿½ (accentata maiuscola grave)
              if Copy(AWordAlt,Length(AWord)-1,1) = 'O' then
                if SmartAccentsOn = False then
                  if FSpellChecker.Spell(LowerCase(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½')) then
                   begin
                      AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                      SmartAccentsOn := True;
                   end;

              // ï¿½
              if Copy(AWordAlt,Length(AWord)-1,1) = 'a' then
                if SmartAccentsOn = False then
                 if FSpellChecker.Spell(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½') then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;
                // ï¿½ (accentata maiuscola grave)
              if Copy(AWordAlt,Length(AWord)-1,1) = 'A' then
                if SmartAccentsOn = False then
                 if FSpellChecker.Spell(LowerCase(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½')) then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;

              // ï¿½
              if Copy(AWordAlt,Length(AWord)-1,1) = 'u' then
                if SmartAccentsOn = False then
                 if FSpellChecker.Spell(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½') then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;
                // ï¿½ (accentata maiuscola grave)
              if Copy(AWordAlt,Length(AWord)-1,1) = 'U' then
                if SmartAccentsOn = False then
                 if FSpellChecker.Spell(LowerCase(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½')) then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;

              // ï¿½
              if Copy(AWordAlt,Length(AWord)-1,1) = 'e' then
               if SmartAccentsOn = False then
                 if FSpellChecker.Spell(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½') then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;
              // ï¿½
              if Copy(AWordAlt,Length(AWord)-1,1) = 'e' then
               if SmartAccentsOn = False then
                 if FSpellChecker.Spell(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½') then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;
              // ï¿½ (accentata maiuscola acuto)
              if Copy(AWordAlt,Length(AWord)-1,1) = 'E' then
                if SmartAccentsOn = False then
                 if FSpellChecker.Spell(LowerCase(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½')) then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;
              // ï¿½ (accentata maiuscola grave)
              if Copy(AWordAlt,Length(AWord)-1,1) = 'E' then
                if SmartAccentsOn = False then
                 if FSpellChecker.Spell(LowerCase(Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½')) then
                  begin
                     AWordAlt := Copy(AWordAlt,1,Length(AWordAlt)-1)+'ï¿½';
                     SmartAccentsOn := True;
                  end;

              if SmartAccentsOn = True then
                begin
                  PosAlt := RichEdit.SelStart;
                  RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
                  RichEdit.SelStart := PosAlt-1;
                  SmartAccentsOn := false;
                end;

            end;

          if Copy(AWord,Length(AWord),1) = 'ï¿½' then
            if FSpellChecker.Spell(Copy(AWord,1,Length(AWord)-1)+'ï¿½') then
              begin
                AWordAlt := Copy(AWord,1,Length(AWord)-1)+'ï¿½';
                PosAlt := RichEdit.SelStart;
                RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
                RichEdit.SelStart := PosAlt;
              end;

          if Copy(AWord,Length(AWord),1) = 'ï¿½' then
            if FSpellChecker.Spell(Copy(AWord,1,Length(AWord)-1)+'ï¿½') then
              begin
                AWordAlt := Copy(AWord,1,Length(AWord)-1)+'ï¿½';
                PosAlt := RichEdit.SelStart;
                RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
                RichEdit.SelStart := PosAlt;
              end;

        end;
        Inc(Offset);
      end;
    end;

  RichEdit.Lines.EndUpdate;

  RichEdit.Perform(EM_SETEVENTMASK, 0, eventMask);

  RichEdit.Tag := 1;

end;

//------------------------------------------------------------------------------

procedure TMainForm.SmartUppercase(RichEdit : TTntRichEdit; PreviousSubtitleText: String);
var savSelStart, savSelLength : Integer;
    i, j, eventMask, len : Integer;
    WordArray : TWideStringDynArray;
    WordColor : TColor;
    TextToSpell, AWord, AWordAlt : WideString; PosAlt : Integer;
    Offset : Integer; LeftSide, RightSide : string;
    SpellOk : Boolean; SmartUppercaseOn : Boolean;
    WordInfo : TWordInfo; Period : Boolean;
begin
  RichEdit.Tag := 0;
  savSelStart := RichEdit.SelStart;
  savSelLength := RichEdit.SelLength;

  if  (Length(RichEdit.Text) >= 1) AND
      (Ord(Copy(RichEdit.Text,1,1)[1]) >= 97) AND
      (Ord(Copy(RichEdit.Text,1,1)[1]) <= 122) then
  begin
    if  (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText)-4,1) = '.') AND not ( Copy(PreviousSubtitleText,length(PreviousSubtitleText)-5,2) = '..')  ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText)-4,1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText)-4,1) = '!') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
          begin
            PosAlt := RichEdit.SelStart;
            RichEdit.Text := UpperCase(Copy(RichEdit.Text,1,1)) + Copy(RichEdit.Text,2,Length(RichEdit.Text)-1);
            RichEdit.SelStart := PosAlt;
          end;
  end;

  if  (Length(RichEdit.Text) >= 1) and ( Copy(RichEdit.Text,1,1) = 'ï¿½')
      then
  begin
    if  (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
          begin
            PosAlt := RichEdit.SelStart;
            RichEdit.Text := 'ï¿½' + Copy(RichEdit.Text,2,Length(RichEdit.Text)-1);
            RichEdit.SelStart := PosAlt;
          end;
  end;

  if  ( (Length(RichEdit.Text) >= 3) AND (Copy(RichEdit.Text,1,3) = '- ï¿½') AND (Copy(RichEdit.Text,2,1) = Chr(32)) )
      then
  begin
    if  (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
          begin
            PosAlt := RichEdit.SelStart;
            RichEdit.Text := '- ' + 'ï¿½' + Copy(RichEdit.Text,4,Length(RichEdit.Text)-1);
            RichEdit.SelStart := PosAlt;
          end;
  end;

  if (Length(RichEdit.Text) >= 3) AND
      (Copy(RichEdit.Text,1,1) = '-') AND
      (Copy(RichEdit.Text,2,1) = Chr(32)) AND
      (Ord(Copy(RichEdit.Text,3,1)[1]) >= 97) AND
      (Ord(Copy(RichEdit.Text,3,1)[1]) <= 122) then
  begin
    if (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
        begin
          PosAlt := RichEdit.SelStart;
          RichEdit.Text := Copy(RichEdit.Text,1,2) + UpperCase(Copy(RichEdit.Text,3,1)) + Copy(RichEdit.Text,4,Length(RichEdit.Text)-3);
          RichEdit.SelStart := PosAlt;
        end;
  end;

  if (Length(RichEdit.Text) >= 4) AND
      (Copy(RichEdit.Text,1,1) = '<') AND
      (Copy(RichEdit.Text,3,1) = '>') AND
      (Ord(Copy(RichEdit.Text,4,1)[1]) >= 97) AND
      (Ord(Copy(RichEdit.Text,4,1)[1]) <= 122) then
  begin
    if (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
        begin
          PosAlt := RichEdit.SelStart;
          RichEdit.Text := Copy(RichEdit.Text,1,3) + UpperCase(Copy(RichEdit.Text,4,1)) + Copy(RichEdit.Text,5,Length(RichEdit.Text)-3);
          RichEdit.SelStart := PosAlt;
        end;
  end;

if (Length(RichEdit.Text) >= 6) AND
      (Copy(RichEdit.Text,1,1) = '<') AND
      (Copy(RichEdit.Text,3,1) = '>') AND
      (Copy(RichEdit.Text,4,1) = '-') AND
      (Ord(Copy(RichEdit.Text,6,1)[1]) >= 97) AND
      (Ord(Copy(RichEdit.Text,6,1)[1]) <= 122) then
  begin
    if (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
        begin
          PosAlt := RichEdit.SelStart;
          RichEdit.Text := Copy(RichEdit.Text,1,5) + UpperCase(Copy(RichEdit.Text,6,1)) + Copy(RichEdit.Text,7,Length(RichEdit.Text)-3);
          RichEdit.SelStart := PosAlt;
        end;
  end;

  if (Length(RichEdit.Text) >= 6) AND
      (Copy(RichEdit.Text,1,1) = '-') AND
      (Copy(RichEdit.Text,3,1) = '<') AND
      (Copy(RichEdit.Text,5,1) = '>') AND
      (Ord(Copy(RichEdit.Text,6,1)[1]) >= 97) AND
      (Ord(Copy(RichEdit.Text,6,1)[1]) <= 122) then
  begin
    if (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
        begin
          PosAlt := RichEdit.SelStart;
          RichEdit.Text := Copy(RichEdit.Text,1,5) + UpperCase(Copy(RichEdit.Text,6,1)) + Copy(RichEdit.Text,7,Length(RichEdit.Text)-3);
          RichEdit.SelStart := PosAlt;
        end;
  end;

  if (Length(RichEdit.Text) >= 4) AND
      (Copy(RichEdit.Text,1,1) = '-') AND
      (Copy(RichEdit.Text,3,1) = '"') AND
      (Ord(Copy(RichEdit.Text,4,1)[1]) >= 97) AND
      (Ord(Copy(RichEdit.Text,4,1)[1]) <= 122) then
  begin
    if (PreviousSubtitleText = '') OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '.') AND (Copy(PreviousSubtitleText,length(PreviousSubtitleText)-1,1) <> '.') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '?') ) OR
        ( (PreviousSubtitleText > '') AND (Length(PreviousSubtitleText) >= 2) AND ( Copy(PreviousSubtitleText,length(PreviousSubtitleText),1) = '!') ) Then
        begin
          PosAlt := RichEdit.SelStart;
          RichEdit.Text := Copy(RichEdit.Text,1,3) + UpperCase(Copy(RichEdit.Text,4,1)) + Copy(RichEdit.Text,5,Length(RichEdit.Text)-4);
          RichEdit.SelStart := PosAlt;
        end;
  end;

  LeftSide := Copy(RichEdit.Text,1,RichEdit.SelStart);
  RightSide := Copy(RichEdit.Text,RichEdit.SelStart+1,length(RichEdit.Text)-RichEdit.SelStart+1);

  //TagSplit(RichEdit.Text, WordArray);
  TagSplit(LeftSide, WordArray);

  eventMask := RichEdit.Perform(EM_SETEVENTMASK, 0, 0);

  RichEdit.Lines.BeginUpdate;
  for i:=0 to Length(WordArray)-1 do
    begin
      Offset := 1;
      TextToSpell := WordArray[i];

      if  ( (Copy(TextToSpell,Length(TextToSpell)-1,1) = Chr(10)) AND
            (Copy(TextToSpell,Length(TextToSpell)-2,1) = Chr(13)) AND
          ( (Copy(TextToSpell,Length(TextToSpell)-3,1) = '.') OR
            (Copy(TextToSpell,Length(TextToSpell)-3,1) = '?') OR
            (Copy(TextToSpell,Length(TextToSpell)-3,1) = '!') )
          ) then
      begin
        if not ( (Length(TextToSpell)> 3) AND (Copy(TextToSpell,Length(TextToSpell)-4,1) = '.') ) then
          if  (Ord(Copy(TextToSpell,Length(TextToSpell),1)[1]) >= 97) AND
              (Ord(Copy(TextToSpell,Length(TextToSpell),1)[1]) <= 122) then
            begin
              AWord := Copy(TextToSpell,Length(TextToSpell)-2,3);
              AWordAlt := UpperCase(Copy(TextToSpell,Length(TextToSpell)-2,3));
              PosAlt := RichEdit.SelStart;
              //RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
              LeftSide := AnsiReplaceStr(LeftSide, AWord, AWordAlt);
              RichEdit.Text := LeftSide + RightSide;
              RichEdit.SelStart := PosAlt;
            end
          else
            if (Copy(TextToSpell,Length(TextToSpell),1) = 'ï¿½') then
              begin
                AWord := Copy(TextToSpell,Length(TextToSpell)-2,3);
                AWordAlt := Copy(TextToSpell,Length(TextToSpell)-2,2) + 'ï¿½';
                PosAlt := RichEdit.SelStart;
                //RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
                LeftSide := AnsiReplaceStr(LeftSide, AWord, AWordAlt);
                RichEdit.Text := LeftSide + RightSide;
                RichEdit.SelStart := PosAlt;
              end;
      end;

      if  ( (Copy(TextToSpell,Length(TextToSpell)-3,1) = Chr(10)) AND
            (Copy(TextToSpell,Length(TextToSpell)-4,1) = Chr(13)) AND
            (Copy(TextToSpell,Length(TextToSpell)-2,2) = '- ') ) then
      begin
        if  (Ord(Copy(TextToSpell,Length(TextToSpell),1)[1]) >= 97) AND
            (Ord(Copy(TextToSpell,Length(TextToSpell),1)[1]) <= 122) then
            begin
              AWord := Copy(TextToSpell,Length(TextToSpell)-4,5);
              AWordAlt := UpperCase(Copy(TextToSpell,Length(TextToSpell)-4,5));
              PosAlt := RichEdit.SelStart;
              //RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
              LeftSide := AnsiReplaceStr(LeftSide, AWord, AWordAlt);
              RichEdit.Text := LeftSide + RightSide;
              RichEdit.SelStart := PosAlt;
            end
          else
            if (Copy(TextToSpell,Length(TextToSpell),1) = 'ï¿½') then
              begin
                AWord := Copy(TextToSpell,Length(TextToSpell)-4,5);
                AWordAlt := Copy(TextToSpell,Length(TextToSpell)-4,4) + 'ï¿½';
                PosAlt := RichEdit.SelStart;
                //RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
                LeftSide := AnsiReplaceStr(LeftSide, AWord, AWordAlt);
                RichEdit.Text := LeftSide + RightSide;
                RichEdit.SelStart := PosAlt;
              end;
      end;

      if  ( (Copy(TextToSpell,Length(TextToSpell)-1,1) = ' ') AND
          ( (Copy(TextToSpell,Length(TextToSpell)-2,1) = '.') OR
            (Copy(TextToSpell,Length(TextToSpell)-2,1) = '?') OR
            (Copy(TextToSpell,Length(TextToSpell)-2,1) = '!') )
          ) then
      begin
        if (Length(TextToSpell)< 3) OR not ( (Length(TextToSpell)> 3) AND (Copy(TextToSpell,Length(TextToSpell)-3,1) = '.') ) then
          if (Ord(Copy(TextToSpell,Length(TextToSpell),1)[1]) >= 97) AND
             (Ord(Copy(TextToSpell,Length(TextToSpell),1)[1]) <= 122) then
            begin
              AWord := Copy(TextToSpell,Length(TextToSpell)-2,3);
              AWordAlt := UpperCase(Copy(TextToSpell,Length(TextToSpell)-2,3));
              PosAlt := RichEdit.SelStart;
              //RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
              LeftSide := AnsiReplaceStr(LeftSide, AWord, AWordAlt);
              RichEdit.Text := LeftSide + RightSide;
              RichEdit.SelStart := PosAlt;
            end
          else
            if (Copy(TextToSpell,Length(TextToSpell),1) = 'ï¿½') then
              begin
                AWord := Copy(TextToSpell,Length(TextToSpell)-2,3);
                AWordAlt := Copy(TextToSpell,Length(TextToSpell)-2,2) + 'ï¿½';
                PosAlt := RichEdit.SelStart;
                //RichEdit.Text := AnsiReplaceStr(RichEdit.Text, AWord, AWordAlt);
                LeftSide := AnsiReplaceStr(LeftSide, AWord, AWordAlt);
                RichEdit.Text := LeftSide + RightSide;
                RichEdit.SelStart := PosAlt;
              end;

      end;

    end;

  //RichEdit.Text := LeftSide + RightSide;

  RichEdit.Lines.EndUpdate;

  RichEdit.Perform(EM_SETEVENTMASK, 0, eventMask);

  RichEdit.Tag := 1;

end;

procedure TMainForm.MenuCustomDictionaryCopyToClipboardClick(
  Sender: TObject);
var Words: TTntStringList;
begin
 Words := TTntStringList.Create;
 {$IFNDEF enhanced}
 Words.LoadFromFile(g_DictPath + 'perso.dic');
 {$ELSE}
 Words.LoadFromFile(WideIncludeTrailingBackslash(g_AppDataDictPath) + 'perso.dic');
 {$ENDIF}
 Clipboard.AsText := Words.Text;
 Words.Free;
end;

procedure TMainForm.MenuCustomDictionaryPasteFromClipboardClick(
  Sender: TObject);
var Words: TTntStringList;
begin
  Words := TTntStringList.Create;
  Words.Text := Clipboard.AsText;
  Words.SaveToFile(g_DictPath + 'perso.dic');
  Words.Free;
  {$IFNDEF enhanced}
  FSpellChecker.LoadPersonalDict(g_DictPath + 'perso.dic');
  {$ELSE}
  FSpellChecker.LoadPersonalDict(WideIncludeTrailingBackslash(g_AppDataDictPath) + 'perso.dic');
  {$ENDIF}
  MemoSubtitleTextChange(nil);
end;

procedure TMainForm.MenuCustomDictionaryAppendFromClipboardClick(
  Sender: TObject);
var Words: TTntStringList;
begin
  Words := TTntStringList.Create;
  Words.LoadFromFile(g_DictPath + 'perso.dic');
  Words.Text := Words.Text + Clipboard.AsText;
  Words.SaveToFile(g_DictPath + 'perso.dic');
  Words.Free;
  {$IFNDEF enhanced}
  FSpellChecker.LoadPersonalDict(g_DictPath + 'perso.dic');
  {$ELSE}
  FSpellChecker.LoadPersonalDict(WideIncludeTrailingBackslash(g_AppDataDictPath) + 'perso.dic');
  {$ENDIF}
  MemoSubtitleTextChange(nil);
end;

procedure TMainForm.SubMenuCustomDictionaryClick(Sender: TObject);
var Words: TTntStringList;
begin
 Words := TTntStringList.Create;
 {$IFNDEF enhanced}
 Words.LoadFromFile(g_DictPath + 'perso.dic');
 {$ELSE}
 Words.LoadFromFile(WideIncludeTrailingBackslash(g_AppDataDictPath) + 'perso.dic');
 {$ENDIF}
 MenuCustomDictionaryCopyToClipboard.Enabled := True;
 if Words.Count=0 then MenuCustomDictionaryCopyToClipboard.Enabled := False;
 Words.Free;
end;

procedure TMainForm.TimerSubtitlePreviewTimer(Sender: TObject);
begin
 TimerSubtitlePreview.Enabled := False;
 CurrentProject.IsDirty := True;
end;

procedure TMainForm.ConvertSubToNetFlixFormat(Filename, NewFileName : WideString);
var
  SourceFileOperationCancel : TSourceFileOperationCancel;
  SEPathCommand : String; ConvertedSubFilePath : String;
begin

  if not NetFramework4Installed() then
  begin
    MessageDlg('Selected format requires the .NET Framework 4 to be installed in the system', mtWarning,[mbOk],0);
    exit;
  end;

  SEPathCommand := format('/convert "%s" netflixtimedtext /overwrite', [FileName]);

  SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
  SourceFileOperationCancel.SEPath := uppercase(ExtractFileDir(ParamStr(0))+'\SE\SubtitleEdit.exe');
  SourceFileOperationCancel.SEPathCommand := SEPathCommand;
  SourceFileOperationCancel.ExecuteSE();
  SourceFileOperationCancel.Free;

  ConvertedSubFilePath := ExtractFileDir(Filename)+'\'+ChangeFileExt(ExtractFileName(Filename),'')+'.DFXP';

  If FileExists(ConvertedSubFilePath) = true then
  begin
    if not SameText(ConvertedSubFilePath, NewFileName) then
    begin
      // FIX: the rename failed when the file chosen in Save As already
      // existed (the dialog had already asked to replace it).
      if WideFileExists(NewFileName) then
        System.SysUtils.DeleteFile(NewFileName);
      WideRenameFile(ConvertedSubFilePath, NewFileName);
    end;
  end;

end;

procedure TMainForm.ConvertFromSupportedFormat(Filename, NewFileName, Ext : WideString);
var
  SourceFileOperationCancel : TSourceFileOperationCancel;
  SEPathCommand : String; ConvertedSubFilePath : String;
begin

  if Uppercase(Ext) = 'SRT' then
  begin
    SEPathCommand := format('/convert "%s" SubRip /overwrite', [FileName]);
    ConvertedSubFilePath := ExtractFileDir(Filename)+'\'+ChangeFileExt(ExtractFileName(Filename),'')+'.SRT';
  end
  else if Uppercase(Ext) = 'SSA' then
  begin
    SEPathCommand := format('/convert "%s" SubStationAlpha /overwrite', [FileName]);
    ConvertedSubFilePath := ExtractFileDir(Filename)+'\'+ChangeFileExt(ExtractFileName(Filename),'')+'.SSA';
  end
  else if Uppercase(Ext) = 'ASS' then
  begin
    SEPathCommand := format('/convert "%s" AdvancedSubStationAlpha /overwrite', [FileName]);
    ConvertedSubFilePath := ExtractFileDir(Filename)+'\'+ChangeFileExt(ExtractFileName(Filename),'')+'.ASS';
  end;

  SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
  SourceFileOperationCancel.SEPath := uppercase(ExtractFileDir(ParamStr(0))+'\SE\SubtitleEdit.exe');
  SourceFileOperationCancel.SEPathCommand := SEPathCommand;
  SourceFileOperationCancel.ExecuteSE();
  SourceFileOperationCancel.Free;

  If FileExists(ConvertedSubFilePath) = true then
  begin
    if ConvertedSubFilePath <> NewFileName then
    begin
      WideRenameFile(ConvertedSubFilePath, NewFileName);
    end;
  end;
end;

procedure TMainForm.ConvertSubToYouTubeSbv(Filename, NewFileName : WideString);
var
  SourceFileOperationCancel : TSourceFileOperationCancel;
  SEPathCommand : String; ConvertedSubFilePath : String;
begin

  if not NetFramework4Installed() then
  begin
    MessageDlg('Selected format requires the .NET Framework 4 to be installed in the system', mtWarning,[mbOk],0);
    exit;
  end;

  SEPathCommand := format('/convert "%s" YouTubesbv /overwrite', [FileName]);

  SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
  SourceFileOperationCancel.SEPath := uppercase(ExtractFileDir(ParamStr(0))+'\SE\SubtitleEdit.exe');
  SourceFileOperationCancel.SEPathCommand := SEPathCommand;
  SourceFileOperationCancel.ExecuteSE();
  SourceFileOperationCancel.Free;

  ConvertedSubFilePath := ExtractFileDir(Filename)+'\'+ChangeFileExt(ExtractFileName(Filename),'')+'.SBV';

  If FileExists(ConvertedSubFilePath) = true then
  begin
    if not SameText(ConvertedSubFilePath, NewFileName) then
    begin
      // FIX: the rename failed when the file chosen in Save As already
      // existed (the dialog had already asked to replace it).
      if WideFileExists(NewFileName) then
        System.SysUtils.DeleteFile(NewFileName);
      WideRenameFile(ConvertedSubFilePath, NewFileName);
    end;
  end;

end;

procedure TMainForm.ConvertSubTowebVTT(Filename, NewFileName : WideString);
var
  SourceFileOperationCancel : TSourceFileOperationCancel;
  SEPathCommand : String; ConvertedSubFilePath : String;
begin

  if not NetFramework4Installed() then
  begin
    MessageDlg('Selected format requires the .NET Framework 4 to be installed in the system', mtWarning,[mbOk],0);
    exit;
  end;

  SEPathCommand := format('/convert "%s" WebVTT /overwrite', [FileName]);

  SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
  SourceFileOperationCancel.SEPath := uppercase(ExtractFileDir(ParamStr(0))+'\SE\SubtitleEdit.exe');
  SourceFileOperationCancel.SEPathCommand := SEPathCommand;
  SourceFileOperationCancel.ExecuteSE();
  SourceFileOperationCancel.Free;

  ConvertedSubFilePath := ExtractFileDir(Filename)+'\'+ChangeFileExt(ExtractFileName(Filename),'')+'.VTT';

  If FileExists(ConvertedSubFilePath) = true then
  begin
    if not SameText(ConvertedSubFilePath, NewFileName) then
    begin
      // FIX: the rename failed when the file chosen in Save As already
      // existed (the dialog had already asked to replace it).
      if WideFileExists(NewFileName) then
        System.SysUtils.DeleteFile(NewFileName);
      WideRenameFile(ConvertedSubFilePath, NewFileName);
    end;
  end;

end;

// Fork: what Save As writes once its dialog is closed, by the type chosen
// in it (1 = SRT ... 10 = WebVTT, the order of its filter list).
procedure TMainForm.SaveSubtitlesInFormat(const NewFileName : WideString; FilterIndex : Integer);
var Translator : TTranslator;
begin
  if (FilterIndex >= 8) then
  begin
    ExportWithSubtitleEdit(NewFileName, FilterIndex);
    Exit;
  end;
  Translator := nil;
  if (FilterIndex = 2) then
    Translator := TTranslatorEmpty.Create;
  try
    SaveSubtitles(NewFileName, CurrentProject.SubtitlesFile,
      CurrentProject.IsUTF8, False, Translator, False);
  finally
    if Assigned(Translator) then
      FreeAndNil(Translator);
  end;
end;

// FIX: DFXP, SBV and WebVTT (Save As types 8, 9 and 10) are written by
// SubtitleEdit from a SRT file. It converted the file on disk (the subtitles
// as last saved: the changes not saved yet were missing) and wrote its result
// next to it with /overwrite, so a file of that name already there was
// replaced. It now converts the subtitles as they are in the list, from a SRT
// written in a folder of its own in %TEMP%.
procedure TMainForm.ExportWithSubtitleEdit(const NewFileName : WideString; FilterIndex : Integer);
var ExportTmpDir, ExportTmpSrt : WideString;
begin
  ExportTmpDir := IncludeTrailingPathDelimiter(TPath.GetTempPath) +
    'VSS_Baguette_export_' + IntToStr(GetCurrentProcessId) + '_' + IntToStr(GetTickCount);
  ForceDirectories(ExportTmpDir);
  ExportTmpSrt := IncludeTrailingPathDelimiter(ExportTmpDir) +
    WideChangeFileExt(WideExtractFileName(NewFileName), '.srt');
  try
    // BackupOnly: no backup copy, and the project keeps its modified state.
    SaveSubtitles(ExportTmpSrt, CurrentProject.SubtitlesFile, True, True, nil, False);
    if (FilterIndex = 8) then
      ConvertSubToNetFlixFormat(ExportTmpSrt, NewFileName)
    else if (FilterIndex = 9) then
      ConvertSubToYouTubeSbv(ExportTmpSrt, NewFileName)
    else if (FilterIndex = 10) then
      ConvertSubToWebVTT(ExportTmpSrt, NewFileName);
  finally
    try
      TDirectory.Delete(ExportTmpDir, True);
    except
    end;
  end;
  if not WideFileExists(NewFileName) then
    MessageBoxW(Handle, PWideChar(WideString('Cannot write the file "' +
      NewFileName + '" (the conversion by SubtitleEdit failed).')),
      PWideChar(WideString('Error')), MB_OK or MB_ICONERROR);
end;

//------------------------------------------------------------------------------

procedure TMainForm.ActionSubtitleEdit(RemoveTextForHiExecute, FixCommonErrorsExecute : boolean);
 var
  SourceFileOperationCancel : TSourceFileOperationCancel;
  SEPathCommand : String; ConvertedSubFilePath : String;
  SubtitlesFileFolder, SubtitlesFileName, SubtitlesFileExt : String;
  FFindFileAttrs : Integer;
  FSearchRec : TSearchRecW;
  ProjectType : String;
begin

  SubtitlesFileFolder := WideExtractFileDir(CurrentProject.SubtitlesFile);
  SubtitlesFileName := WideChangeFileExt(WideExtractFileName(CurrentProject.SubtitlesFile),'');
  SubtitlesFileExt := WideExtractFileExt(CurrentProject.SubtitlesFile);

  if Uppercase(SubtitlesFileExt) = '.SRT' then
  begin
    ProjectType := 'SubRip';
  end
  else if Uppercase(SubtitlesFileExt) = '.SSA' then
  begin
    ProjectType := 'SubStationAlpha';
  end
  else if Uppercase(SubtitlesFileExt) = '.ASS' then
  begin
    ProjectType := 'AdvancedSubStationAlpha';
  end;

  if (RemoveTextForHiExecute = False) And (FixCommonErrorsExecute = True) then
  begin
    SEPathCommand := Format('/convert "%s" %s /fixcommonerrors', [CurrentProject.SubtitlesFile, ProjectType]);
  end
  else if (RemoveTextForHiExecute = True) And (FixCommonErrorsExecute = False) then
  begin
    SEPathCommand := Format('/convert "%s" %s /removetextforhi', [CurrentProject.SubtitlesFile, ProjectType]);
  end
  else if (RemoveTextForHiExecute = True) And (FixCommonErrorsExecute = True) then
  begin
    SEPathCommand := Format('/convert "%s" %s /removetextforhi /fixcommonerrors', [CurrentProject.SubtitlesFile, ProjectType]);
  end;

  SourceFileOperationCancel := TSourceFileOperationCancel.Create(self);
  SourceFileOperationCancel.SEPath := uppercase(ExtractFileDir(ParamStr(0))+'\SE\SubtitleEdit.exe');
  SourceFileOperationCancel.SEPathCommand := SEPathCommand;
  SourceFileOperationCancel.ExecuteSE();
  SourceFileOperationCancel.Free;

  FFindFileAttrs := faAnyFile;
  FSearchRec.FindHandle := INVALID_HANDLE_VALUE;
  if (WideFindFirst(SubtitlesFileFolder + '\' + SubtitlesFileName + '.*' + SubtitlesFileExt, FFindFileAttrs, FSearchRec) <> 0) then
  begin
    WideFindClose(FSearchRec);
  end
  else
  begin
    DeleteFile(CurrentProject.SubtitlesFile);
    WideRenameFile(SubtitlesFileFolder + '\' + FSearchRec.Name, CurrentProject.SubtitlesFile);

    // ----- Load subtitles
    ShowStatusBarMessage('Loading subtitles...');
    LoadSubtitles(CurrentProject.SubtitlesFile,CurrentProject.IsUTF8);
  end;

end;

procedure TMainForm.ActionFixCommonErrorsExecute(Sender: TObject);
begin
  if MessageDlg('Do you want to execute this fix for the current project and reload it?', mtConfirmation,[mbYes,mbNo],0) = mrYes then
   begin
    ActionSubtitleEdit(False, True);
   end;
end;

procedure TMainForm.ActionRemoveTextForHiExecute(Sender: TObject);
begin
  if MessageDlg('Do you want to execute this fix for the current project and reload it?', mtConfirmation,[mbYes,mbNo],0) = mrYes then
   begin
    ActionSubtitleEdit(True, False);
   end;
end;

procedure TMainForm.MenuItemSEFixClick(Sender: TObject);
begin
  if MessageDlg('Do you want to execute these fix for the current project and reload it?', mtConfirmation,[mbYes,mbNo],0) = mrYes then
   begin
    ActionSubtitleEdit(True, True);
   end;
end;

procedure TMainForm.ActionWrapAroundSCExecute(Sender: TObject);
var SelStart, SelStop, Idx, SC : Integer;
    ChangeSubData : TChangeSubData;
    MultiChangeTask : TUndoableMultiChangeTask;
begin

  if (WAVDisplayer.SelectionIsEmpty) then
    Exit;
  SelStart := WavDisplayer.Selection.StartTime;
  SelStop := WavDisplayer.Selection.StopTime;
  if ( (SelStart = 0) and (SelStop = 0) ) then
  begin
    SelStart := WavDisplayer.GetCursorPos;
    SelStop := WavDisplayer.GetCursorPos;
  end;

  if (not g_SceneChangeWrapper.Contains(SelStart, SelStop)) then
    Exit;
  SC := g_SceneChangeWrapper.GetNext(SelStart);

  Idx := WAVDisplayer.RangeList.GetRangeIdxAt(SelStart);

  MultiChangeTask := TUndoableMultiChangeTask.Create;

  if (Idx > -1) then
  begin
    ChangeSubData := TChangeSubData.Create( Idx );
    ChangeSubData.OldStart := WavDisplayer.RangeList[Idx].StartTime;
    ChangeSubData.OldStop := WavDisplayer.RangeList[Idx].StopTime;
    ChangeSubData.NewStart := WavDisplayer.RangeList[Idx].StartTime;
    ChangeSubData.NewStop := SC - WAVDisplayer.MinimumBlank;
    MultiChangeTask.AddData( ChangeSubData );
  end;

  if (Idx < 0)
  then Idx := WAVDisplayer.RangeList.GetRangeIdxAt(SelStop)
  else Idx := Idx+1;

  if (Idx > -1) and (Idx < WAVDisplayer.RangeList.Count) and (WavDisplayer.RangeList[Idx].StartTime < SelStop) then
  begin
    ChangeSubData := TChangeSubData.Create( Idx );
    ChangeSubData.OldStart := WavDisplayer.RangeList[Idx].StartTime;
    ChangeSubData.OldStop := WavDisplayer.RangeList[Idx].StopTime;
    ChangeSubData.NewStart := SC;
    ChangeSubData.NewStop := WavDisplayer.RangeList[Idx].StopTime;
    MultiChangeTask.AddData( ChangeSubData );
  end;

  MultiChangeTask.DoTask;
  PushUndoableTask(MultiChangeTask);

end;

// FIX: TImageCollection/TVirtualImageList raised EClassNotFound at startup
// while the main form's .dfm was being loaded. Same root cause as the Tnt
// design package issue - a class can compile fine (the unit is in the uses
// clause, so the class exists in the exe) without being registered for the
// runtime .dfm-streaming system, which looks classes up by name via
// RegisterClass/RegisterClasses. This must run before Application.CreateForm
// reads main's .dfm, so it goes in this unit's own initialization section
// rather than FormCreate (which runs too late - after the .dfm is already
// being parsed).
initialization
  RegisterClasses([TImageCollection, TVirtualImageList]);

end.



