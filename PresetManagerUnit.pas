// -----------------------------------------------------------------------------
//  VisualSubSync fork, 2026
//
//  Preset manager (Presets > Manage presets...): list, create (from a
//  preset or from the current settings), duplicate, edit, delete, import
//  and export presets. The language of a preset is mandatory.
//
//  Two places: the built-in presets next to the program (presets\, never
//  changed: duplicate one to make your own) and the user's presets in
//  "user presets\" of the user data folder (next to the program in a
//  portable copy), so an update that replaces presets\ never touches them.
//
//  The editor shows the settings in words: options are listed by name (from
//  the plugins' own descriptions), never as raw numbers, with the reading
//  speed (RS) of each level. Keys the editor doesn't know are kept as they
//  are, so presets of Spirit and Enhanced stay compatible both ways.
//
//  Forms built in code (no .dfm).
//
//  This program is free software; you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation; either version 2 of the License, or
//  (at your option) any later version.
// -----------------------------------------------------------------------------
unit PresetManagerUnit;

interface

uses Classes;

// Folder of the user's own presets (created when needed).
function UserPresetsPath : WideString;
// Full path of a preset from its file name ('SW4_US_FR.ini'), '' if none.
function PresetFilePath(const Name : WideString) : WideString;
// File names of all the presets, built-in and the user's, sorted.
procedure ListPresetNames(List : TStrings);
// True for the presets in the program's folder (protected).
function IsBuiltInPreset(const Name : WideString) : Boolean;
procedure ShowPresetManager;
// Fork: True when a preset sets VSS 2 / Enhanced checks this version
// replaces by Spirit's (Too long line, Too many lines, Un-closed tags,
// Flashing) without setting their replacement: it must be imported (and
// converted) before it is used.
function PresetNeedsImport(const Path : WideString) : Boolean;
// Imports a preset file as one of the user's presets (converted copy): the
// name given, '' when cancelled. Intro: first lines of the conversion window.
function ImportPreset(const Src, Intro : string) : string;
// Fork: True when Copy is what importing Src gave: the same settings once
// converted, apart from the language the import added when Src had none.
function IsImportedCopy(const Copy, Src : WideString) : Boolean;

implementation

uses Windows, SysUtils, StrUtils, Math, Controls, Forms, StdCtrls, ExtCtrls, Graphics,
  ComCtrls, CheckLst, Dialogs, Grids, ValEdit, IniFiles, ShellAPI,
  System.Generics.Collections,
  GlobalUnit, PreferencesFormUnit, JavaScriptPluginUnit, LibHunspellUnit, Main;

const
  CURRENT_SETTINGS = '(the current settings)';
  // Reading speed bounds of the levels (common.js getRsFromHighLevel /
  // getRsFromLowLevel), for the level names shown in the editor.
  RS_HIGH : array[1..4] of string = ('35', '31', '27', '23');
  RS_LOW : array[1..4] of string = ('5', '10', '13', '15');
  RS_SCALE = 'Reading speed (RS) scale:  TOO SLOW under 5  |  Slow, acceptable 5-10  |  ' +
    'A bit slow 10-13  |  Good 13-15  |  Perfect 15-23  |  Good 23-27  |  A bit fast 27-31  |  ' +
    'Fast, acceptable 31-35  |  TOO FAST 35 and more';
  LEVEL_CHOICES : array[0..3] of string = ('Perfect (RS 15-23)', 'Good (RS 23-27)',
    'A bit fast (RS 27-31)', 'Fast, acceptable (RS 31-35)');

//------------------------------------------------------------------------------
// Files

function UserPresetsPath : WideString;
begin
  Result := IncludeTrailingPathDelimiter(g_UserDataPath) + 'user presets\';
end;

function IsBuiltInPreset(const Name : WideString) : Boolean;
begin
  Result := (Name <> '') and FileExists(g_PresetsPath + Name);
end;

function PresetFilePath(const Name : WideString) : WideString;
begin
  Result := '';
  if Name = '' then
    Exit;
  if FileExists(g_PresetsPath + Name) then
    Result := g_PresetsPath + Name
  else if FileExists(UserPresetsPath + Name) then
    Result := UserPresetsPath + Name;
end;

procedure AddIniFiles(const Dir : WideString; List : TStringList);
var SR : TSearchRec;
begin
  if FindFirst(Dir + '*.ini', faAnyFile, SR) = 0 then
  try
    repeat
      if ((SR.Attr and faDirectory) = 0) and (List.IndexOf(SR.Name) = -1) then
        List.Add(SR.Name);
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

procedure ListPresetNames(List : TStrings);
var SL : TStringList;
begin
  SL := TStringList.Create;
  try
    SL.CaseSensitive := False;
    AddIniFiles(g_PresetsPath, SL);
    AddIniFiles(UserPresetsPath, SL);
    SL.Sort;
    List.Assign(SL);
  finally
    SL.Free;
  end;
end;

//------------------------------------------------------------------------------
// Languages

function LanguageIndex(const Code : String) : Integer;
var i : Integer;
begin
  Result := -1;
  for i := 0 to SUPPORTED_LANGUAGES_COUNT-1 do
    if SameText(SUPPORTED_LANGUAGES[i].Code, Code) then
      Exit(i);
end;

procedure FillLanguageCombo(Combo : TComboBox; const Code : String);
var i : Integer;
begin
  Combo.Items.Clear;
  for i := 0 to SUPPORTED_LANGUAGES_COUNT-1 do
    Combo.Items.Add(SUPPORTED_LANGUAGES[i].NameDisplay);
  Combo.ItemIndex := LanguageIndex(Code);
end;

function ComboLanguageCode(Combo : TComboBox) : String;
begin
  if (Combo.ItemIndex >= 0) and (Combo.ItemIndex < SUPPORTED_LANGUAGES_COUNT) then
    Result := SUPPORTED_LANGUAGES[Combo.ItemIndex].Code
  else
    Result := '';
end;

function LanguageName(const Code : String) : String;
begin
  if LanguageIndex(Code) >= 0 then
    Result := GetLanguageInfoByCode(Code).NameEnglish
  else
    Result := 'Not set';
end;

// The language written in a preset ([Misc] TargetLanguage), '' if none.
function PresetLanguageOf(const Path : WideString) : String;
var Ini : TIniFile;
begin
  Result := '';
  if not FileExists(Path) then
    Exit;
  Ini := TIniFile.Create(Path);
  try
    Result := ReadLanguageCode(Ini, 'Misc');
  finally
    Ini.Free;
  end;
end;

// For an imported preset without a language (Spirit, Enhanced): the one of
// its dictionary or of its plugins' ParamLanguage. Only a suggestion: the
// user confirms it.
function GuessPresetLanguage(const Path : WideString) : String;
var Ini : TIniFile;
    S : String;
begin
  Result := PresetLanguageOf(Path);
  if Result <> '' then
    Exit;
  Ini := TIniFile.Create(Path);
  try
    S := DictLanguageCode(Ini.ReadString('General', 'Dictionary', ''));
    if S = '' then
      S := UpperCase(Trim(Ini.ReadString('Typography', 'ParamLanguage', '')));
    if S = '' then
      S := UpperCase(Trim(Ini.ReadString('Line', 'ParamLanguage', '')));
    if LanguageIndex(S) >= 0 then
      Result := UpperCase(S);
  finally
    Ini.Free;
  end;
end;

//------------------------------------------------------------------------------
// Small helpers for the forms built in code

function NewDialog(const ACaption : string; W, H : Integer) : TForm;
begin
  Result := TForm.CreateNew(Application);
  Result.Caption := ACaption;
  Result.BorderStyle := bsDialog;
  Result.Position := poMainFormCenter;
  Result.ClientWidth := W;
  Result.ClientHeight := H;
end;

function AddLabel(Parent : TWinControl; X, Y, W : Integer; const Text : string) : TLabel;
begin
  Result := TLabel.Create(Parent);
  Result.Parent := Parent;
  Result.SetBounds(X, Y + 3, W, 15);
  Result.AutoSize := False;
  Result.Caption := Text;
end;

function AddNote(Parent : TWinControl; X, Y, W, H : Integer; const Text : string) : TLabel;
begin
  Result := TLabel.Create(Parent);
  Result.Parent := Parent;
  Result.AutoSize := False;
  Result.WordWrap := True;
  Result.SetBounds(X, Y, W, H);
  Result.Caption := Text;
end;

function AddEdit(Parent : TWinControl; X, Y, W : Integer; const Text : string) : TEdit;
begin
  Result := TEdit.Create(Parent);
  Result.Parent := Parent;
  Result.SetBounds(X, Y, W, 21);
  Result.Text := Text;
end;

function AddCombo(Parent : TWinControl; X, Y, W : Integer) : TComboBox;
begin
  Result := TComboBox.Create(Parent);
  Result.Parent := Parent;
  Result.Style := csDropDownList;
  Result.SetBounds(X, Y, W, 21);
end;

function AddButton(Parent : TWinControl; X, Y, W : Integer; const ACaption : string;
  AResult : TModalResult; AOnClick : TNotifyEvent) : TButton;
begin
  Result := TButton.Create(Parent);
  Result.Parent := Parent;
  Result.SetBounds(X, Y, W, 25);
  Result.Caption := ACaption;
  Result.ModalResult := AResult;
  Result.OnClick := AOnClick;
end;

procedure ShowError(const Msg : string);
begin
  MessageDlg(Msg, mtWarning, [mbOK], 0);
end;

// Preset file name from what the user typed: '.ini' added, '' if it can't
// be a file name.
function CleanPresetName(const S : string) : string;
var i : Integer;
begin
  Result := Trim(S);
  if Result = '' then
    Exit;
  for i := 1 to Length(Result) do
    if CharInSet(Result[i], ['\', '/', ':', '*', '?', '"', '<', '>', '|']) then
      Exit('');
  if not SameText(ExtractFileExt(Result), '.ini') then
    Result := Result + '.ini';
end;

function CheckNewName(const Name : string) : string;
begin
  Result := '';
  if Name = '' then
    Result := 'Type a name for the preset (letters, digits, spaces, - and _).'
  else if IsBuiltInPreset(Name) or (PresetFilePath(Name) <> '') then
    Result := 'A preset called ' + Name + ' already exists. Choose another name.';
end;

//------------------------------------------------------------------------------
// FIX: in "New preset", the language was only set from the preset selected
// in the list when the dialog opened: choosing another one in "Start from"
// kept the first one's language (a preset made from an English one was then
// declared French, and the French checks ran on it). It now follows the
// preset chosen in "Start from".
type
  TTemplateLanguageLink = class
    Template, Lang : TComboBox;
    procedure TemplateChange(Sender : TObject);
  end;

procedure TTemplateLanguageLink.TemplateChange(Sender : TObject);
var L : string;
begin
  if (Template.Text = '') or (Template.Text = CURRENT_SETTINGS) then
    L := UpperCase(MainForm.CurrentLanguage)
  else
    L := PresetLanguageOf(PresetFilePath(Template.Text));
  if L <> '' then
    Lang.ItemIndex := LanguageIndex(L);
end;

//------------------------------------------------------------------------------
// "New preset" dialog: template, name, language (mandatory)

function AskNewPreset(const Title : string; AllowTemplate : Boolean;
  var Template, Name, Lang : String) : Boolean;
var F : TForm;
    cbTemplate, cbLang : TComboBox;
    edName : TEdit;
    Names : TStringList;
    Err : string;
    Y : Integer;
    Link : TTemplateLanguageLink;
begin
  Result := False;
  F := NewDialog(Title, 420, 170);
  Names := TStringList.Create;
  Link := TTemplateLanguageLink.Create;
  try
    Y := 12;
    AddLabel(F, 12, Y, 120, 'Start from:');
    cbTemplate := AddCombo(F, 136, Y, 270);
    if AllowTemplate then
    begin
      ListPresetNames(Names);
      cbTemplate.Items.Add(CURRENT_SETTINGS);
      cbTemplate.Items.AddStrings(Names);
      cbTemplate.ItemIndex := Max(0, cbTemplate.Items.IndexOf(Template));
    end
    else
    begin
      cbTemplate.Items.Add(Template);
      cbTemplate.ItemIndex := 0;
      cbTemplate.Enabled := False;
    end;
    Inc(Y, 32);
    AddLabel(F, 12, Y, 120, 'Name:');
    edName := AddEdit(F, 136, Y, 270, ChangeFileExt(Name, ''));
    Inc(Y, 32);
    AddLabel(F, 12, Y, 120, 'Language:');
    cbLang := AddCombo(F, 136, Y, 270);
    FillLanguageCombo(cbLang, Lang);
    Link.Template := cbTemplate;
    Link.Lang := cbLang;
    if AllowTemplate then
      cbTemplate.OnChange := Link.TemplateChange;
    AddButton(F, 236, 134, 80, 'OK', mrOk, nil).Default := True;
    AddButton(F, 326, 134, 80, 'Cancel', mrCancel, nil).Cancel := True;
    repeat
      if F.ShowModal <> mrOk then
        Exit;
      Name := CleanPresetName(edName.Text);
      Err := CheckNewName(Name);
      if (Err = '') and (cbLang.ItemIndex < 0) then
        Err := 'Choose the language of the preset: it selects the spelling dictionary ' +
          'and the checks of that language.';
      if Err <> '' then
        ShowError(Err);
    until Err = '';
    Template := cbTemplate.Text;
    Lang := ComboLanguageCode(cbLang);
    Result := True;
  finally
    Names.Free;
    F.Free;
    Link.Free;
  end;
end;

function AskLanguage(const Prompt : string; var Lang : String) : Boolean;
var F : TForm;
    cbLang : TComboBox;
begin
  Result := False;
  F := NewDialog('Language of the preset', 420, 130);
  try
    AddNote(F, 12, 12, 396, 48, Prompt);
    cbLang := AddCombo(F, 12, 64, 270);
    FillLanguageCombo(cbLang, Lang);
    AddButton(F, 236, 96, 80, 'OK', mrOk, nil).Default := True;
    AddButton(F, 326, 96, 80, 'Cancel', mrCancel, nil).Cancel := True;
    repeat
      if F.ShowModal <> mrOk then
        Exit;
      if cbLang.ItemIndex < 0 then
        ShowError('Choose a language: it is mandatory for a preset.');
    until cbLang.ItemIndex >= 0;
    Lang := ComboLanguageCode(cbLang);
    Result := True;
  finally
    F.Free;
  end;
end;

//------------------------------------------------------------------------------
// Values of the JS plugins' parameters

function ParamValueText(P : PJSPluginParam) : string;
begin
  case P.ParamType of
    jsptBoolean : Result := StrUtils.IfThen(P.BooleanValue, '1', '0');
    jsptInteger : Result := IntToStr(P.IntegerValue);
    jsptDouble : Result := FloatToStr(P.DoubleValue);
    jsptWideString : Result := UTF8Encode(P.WideStringValue);
  else
    Result := '';
  end;
end;

// Readable name of a parameter: the first line of its description, without
// "(default: ...)", with its unit when it is one ("ms", "char/s").
// FIX: a choice is "1 = TOO FAST" or, in Line and Typography, a word:
// "auto = Autodetect (default)", "en = English". The word choices were not
// seen as choices: their "=" ended up in the row name of the editor, which
// broke the row, and saving wrote "Autodetect=en" as the language.
function OptionKey(const L : string; out Key : string) : Boolean;
var k, i : Integer;
begin
  Result := False;
  k := Pos('=', L);
  if k < 2 then
    Exit;
  Key := Trim(Copy(L, 1, k - 1));
  if (Key = '') or (Length(Key) > 12) then
    Exit;
  for i := 1 to Length(Key) do
    if not CharInSet(Key[i], ['0'..'9', 'A'..'Z', 'a'..'z', '_', '-']) then
      Exit;
  Result := True;
end;

function IsOptionLine(const L : string) : Boolean;
var Key : string;
begin
  Result := OptionKey(L, Key);
end;

function ParamLabel(P : PJSPluginParam) : string;
var S : string;
    k : Integer;
    Lines : TStringList;
begin
  // The description up to its list of choices, on one line.
  Lines := TStringList.Create;
  try
    Lines.Text := StringReplace(P.Description, #13, '', [rfReplaceAll]);
    S := '';
    for k := 0 to Lines.Count - 1 do
    begin
      if IsOptionLine(Trim(Lines[k])) then
        Break;
      // A blank line ends the name: the explanation follows (ParamHelpUnit)
      if (Trim(Lines[k]) = '') and (S <> '') then
        Break;
      S := Trim(S + ' ' + Trim(Lines[k]));
    end;
  finally
    Lines.Free;
  end;
  k := Pos('(default', LowerCase(S));
  if k > 0 then
    S := Trim(Copy(S, 1, k - 1));
  while (S <> '') and CharInSet(S[Length(S)], ['.', ':', ',']) do
    S := Trim(Copy(S, 1, Length(S) - 1));
  if S = '' then
    S := P.Name;
  if (P.UnitStr <> '') and not CharInSet(Copy(P.UnitStr + ' ', 1, 1)[1], ['(', '[']) then
    S := S + ' (' + P.UnitStr + ')';
  Result := S;
end;

// Choices listed in a parameter's description ("1 = TOO FAST (default)"),
// as 'value=shown name' lines, with the RS bounds of the reading speed levels.
// The shown name starts with the value written in the preset file
// ("1 = TOO FAST: error from RS 35"): the file holds the number, not the name.
procedure ParamOptions(P : PJSPluginParam; Options : TStringList);
var Lines : TStringList;
    i, k, V : Integer;
    L, Lbl, Key : string;
begin
  Options.Clear;
  Lines := TStringList.Create;
  try
    Lines.Text := StringReplace(P.Description, #13, '', [rfReplaceAll]);
    for i := 1 to Lines.Count - 1 do
    begin
      L := Trim(Lines[i]);
      if not OptionKey(L, Key) then
        Continue;
      k := Pos('=', L);
      if not TryStrToInt(Key, V) then
        V := -1;
      Lbl := Trim(Copy(L, k + 1, MaxInt));
      Lbl := Trim(StringReplace(Lbl, '(default)', '', [rfIgnoreCase]));
      if Lbl = '' then
        Continue;
      if EndsText('MaxRsLevel', P.Name) and (V >= 1) and (V <= 4) then
        Lbl := Lbl + ': error from RS ' + RS_HIGH[V]
      else if EndsText('MinRsLevel', P.Name) and (V >= 1) and (V <= 4) then
        Lbl := Lbl + ': error under RS ' + RS_LOW[V];
      Options.Add(Key + '=' + Key + ' = ' + Lbl);
    end;
  finally
    Lines.Free;
  end;
end;

function OptionName(Options : TStringList; const Value : string) : string;
var i : Integer;
begin
  for i := 0 to Options.Count - 1 do
    if Options.Names[i] = Trim(Value) then
      Exit(Options.ValueFromIndex[i]);
  Result := Value;
end;

function OptionValue(Options : TStringList; const Name : string) : string;
var i : Integer;
begin
  for i := 0 to Options.Count - 1 do
    if Options.ValueFromIndex[i] = Name then
      Exit(Options.Names[i]);
  Result := Trim(Name);
end;

// Full explanation of a setting, for the box under the settings list: its
// whole description (with every choice), its key in the preset file, its
// unit, and whether this preset sets it (State: 0 set, 1 not set, 2 not said).
function ParamHelpText(const Section : string; P : PJSPluginParam; State : Integer;
  const Current : string = '') : string;
var Lines, Opt : TStringList;
    k : Integer;
    HasChoices : Boolean;
begin
  Opt := TStringList.Create;
  try
    ParamOptions(P, Opt);
    HasChoices := Opt.Count > 0;
  finally
    Opt.Free;
  end;
  Lines := TStringList.Create;
  try
    Lines.Text := StringReplace(P.Description, #13, '', [rfReplaceAll]);
    for k := 0 to Lines.Count - 1 do
      Lines[k] := Trim(Lines[k]);
    while (Lines.Count > 0) and (Lines[Lines.Count - 1] = '') do
      Lines.Delete(Lines.Count - 1);
    if Lines.Count = 0 then
      Lines.Add(P.Name);
    Lines.Add('');
    if P.UnitStr <> '' then
    begin
      // The choices are listed above with their numbers: no raw list again.
      if CharInSet(Copy(P.UnitStr + ' ', 1, 1)[1], ['(', '[']) then
      begin
        if not HasChoices then
          Lines.Add('Values: ' + P.UnitStr);
      end
      else
        Lines.Add('Unit: ' + P.UnitStr);
    end;
    if Current <> '' then
      Lines.Add('In the preset file: [' + Section + '] ' + P.Name + '=' + Current)
    else
      Lines.Add('In the preset file: [' + Section + '] ' + P.Name);
    if State = 0 then
      Lines.Add('Set by this preset.')
    else if State = 1 then
      Lines.Add('Not set by this preset: the value shown is your current setting, ' +
        'which loading the preset keeps. It is saved in the preset only if you change it.');
    Result := TrimRight(Lines.Text);
  finally
    Lines.Free;
  end;
end;

// A preset made of the current settings (Preferences, active preset, error
// checking): the keys a preset holds, no personal settings (API keys,
// fonts, hotkeys...).
procedure WriteCurrentSettings(const Path : WideString; const Lang : String);
var Ini : TIniFile;
    C : TConfigObject;
    Info : TJSPluginInfo;
    i, j : Integer;
    Dict : string;
begin
  C := MainForm.ConfigObject;
  Ini := TIniFile.Create(Path);
  try
    Dict := MainForm.GetSpellChecker.GetCurrentDictName;
    if Dict <> '' then
      Ini.WriteString('General', 'Dictionary', Dict);
    Ini.WriteString('Misc', 'TargetLanguage', Lang);
    Ini.WriteInteger('Misc', 'SpaceKeyBlankBetweenSubtitles', C.SpaceKeyBlankBetweenSubtitles);
    Ini.WriteInteger('Misc', 'SpaceKeyCPSTarget', C.SpaceKeyCPSTarget);
    Ini.WriteInteger('Misc', 'SpaceKeyMinimalDuration', C.SpaceKeyMinimalDuration);
    Ini.WriteInteger('Misc', 'MaximumSubtitleDuration', C.MaximumSubtitleDuration);
    if C.PresetHasRsTarget then
      WriteRsTargetKeys(Ini, 'Misc', C.PresetRsTargetMode, C.PresetRsTargetValue, C.PresetRsTargetLevel)
    else
      WriteRsTargetKeys(Ini, 'Misc', C.RsTargetMode, C.RsTargetValue, C.RsTargetLevel);
    Ini.WriteInteger('Misc', 'SpaceKeyRSTargetIndex', C.NearestSpiritRsTargetIndex);
    Ini.WriteBool('WAVDisplay', 'ShowSceneChange', C.ShowSceneChange);
    Ini.WriteInteger('WAVDisplay', 'SceneChangeStartOffset', C.SceneChangeStartOffset);
    Ini.WriteInteger('WAVDisplay', 'SceneChangeStopOffset', C.SceneChangeStopOffset);
    Ini.WriteInteger('WAVDisplay', 'SceneChangeFilterOffset', C.SceneChangeFilterOffset);
    for i := 0 to C.ListJSPlugin.Count - 1 do
    begin
      Info := TJSPluginInfo(C.ListJSPlugin[i]);
      if IsHiddenDuplicatePlugin(Info.Filename) then
        Continue;
      Ini.WriteBool(Info.Name, 'Enabled', Info.Enabled);
      for j := 0 to Info.ParamList.Count - 1 do
        Ini.WriteString(Info.Name, PJSPluginParam(Info.ParamList[j]).Name,
          ParamValueText(PJSPluginParam(Info.ParamList[j])));
    end;
  finally
    Ini.Free;
  end;
end;

//------------------------------------------------------------------------------
// Fork: VSS 2 / Enhanced checks replaced by Spirit's.
//
// This version hides and never runs 4 checks of VSS 2 / Enhanced, because a
// Spirit check does their work (and more), and a few of their settings are
// settings of the preset here (Speed's target and limit) or do not exist
// (Enhanced's WordNet / OneLook tabs). A VSS 2 / Enhanced preset that sets
// them is converted when it is imported, and saved converted, so nothing is
// applied that the editor does not show and nothing is silently ignored.
// Export can write them back for VSS 2 / Enhanced. (VSS 2 and Enhanced have
// no command to save a preset: theirs are .ini files made by hand or copies
// of VisualSubSync.ini, so any of their keys can be there.)

const
  OLD_CHECKS : array[0..3] of string = ('Too long line', 'Too many lines',
    'Un-closed tags', 'Flashing');
  OLD_CHECKS_WHY =
    'Why: these old VSS checks are replaced by checks of the Spirit edition, ' +
    'which do the same work and more:' + #13#10 +
    '- Line: the number of lines and the line length in one check, with a limit ' +
    'for one-line and one for two-line subtitles, in characters and/or in pixels. ' +
    'It also flags subtitles that do not need two lines and unbalanced lines, and ' +
    'its fix splits lines following language rules (French, English). The fix of ' +
    'Too long line only handled two lines and skipped dialogues.' + #13#10 +
    '- Tag: unclosed tags, and also badly placed tags (italics around a dialogue ' +
    'dash, ASS tags...).' + #13#10 +
    '- Scene change: uses the scene change safety zone of the preset (General tab) ' +
    'instead of a margin of its own, so every check and fix keeps the same ' +
    'distance from the cuts.' + #13#10 +
    '- Speed: the check of the Spirit edition aims at the lengthening target of ' +
    'the preset (Target tab: any RS, or at least a level) instead of a fixed RS, ' +
    'and never lengthens a subtitle past the next one, a scene change or the ' +
    'maximum subtitle duration.';

function SecEnabled(Ini : TCustomIniFile; const Sec : string) : Boolean;
begin
  Result := Trim(Ini.ReadString(Sec, 'Enabled', '1')) <> '0';
end;

function OnOffText(B : Boolean) : string;
begin
  if B then
    Result := 'on'
  else
    Result := 'off';
end;

// Fork: sections of the Spirit presets for checks that did not exist any
// more in the Spirit edition itself (they did nothing there either).
const
  DEAD_SPIRIT_CHECKS : array[0..5] of string = ('All to...', 'French typography',
    'Too long display time', 'Too short display time', 'Merge suggestion',
    'TOO SLOW subtitles');

function HasDeadSpiritChecks(Ini : TCustomIniFile) : Boolean;
var i : Integer;
begin
  Result := False;
  for i := 0 to High(DEAD_SPIRIT_CHECKS) do
    if Ini.SectionExists(DEAD_SPIRIT_CHECKS[i]) then
      Result := True;
end;

// Keys of VSS 2 / Enhanced / Spirit that this version reads elsewhere or not
// at all (Spirit's presets misspell a setting of Line, so it was ignored).
function HasOldKeys(Ini : TCustomIniFile) : Boolean;
begin
  Result := HasDeadSpiritChecks(Ini) or
    Ini.ValueExists('Line', 'ParamNoNeedForTwoLine') or
    Ini.ValueExists('Speed', 'ParamRsTarget') or
    Ini.ValueExists('Speed', 'ParamMaxDuration') or
    Ini.SectionExists('Greek typography') or
    Ini.ValueExists('Misc', 'OnLineSearchDict2') or
    Ini.ValueExists('Misc', 'OnLineSearchDict4');
end;

function TargetText(Mode : Integer; Value : Double; Level : Integer) : string;
begin
  if Mode = 1 then
    Result := 'at least level ' + IntToStr(Level) + ', RS ' +
      FloatToStr(RsTargetOf(Mode, Value, Level), TFormatSettings.Invariant)
  else
    Result := 'RS ' + FloatToStr(Value, TFormatSettings.Invariant);
end;

function PresetNeedsImport(const Path : WideString) : Boolean;
var Ini : TMemIniFile;
begin
  Ini := TMemIniFile.Create(Path);
  try
    Result :=
      ((Ini.SectionExists('Too long line') or Ini.SectionExists('Too many lines')) and
        not Ini.SectionExists('Line')) or
      (Ini.SectionExists('Un-closed tags') and not Ini.SectionExists('Tag')) or
      (Ini.SectionExists('Flashing') and not Ini.SectionExists('Scene change')) or
      HasOldKeys(Ini);
  finally
    Ini.Free;
  end;
end;

// Converts the old checks in Ini (their replacement gets their values, then
// they are removed). Report: one line per change. False: nothing to convert.
function ConvertOldChecks(Ini : TCustomIniFile; Report : TStrings) : Boolean;
var HasLong, HasMany, IsOn : Boolean;
    i, N, TMode, TLevel : Integer;
    TValue : Double;
begin
  Result := HasOldKeys(Ini);
  for i := 0 to High(OLD_CHECKS) do
    if Ini.SectionExists(OLD_CHECKS[i]) then
      Result := True;
  if not Result then
    Exit;
  HasLong := Ini.SectionExists('Too long line');
  HasMany := Ini.SectionExists('Too many lines');
  if HasLong or HasMany then
  begin
    if Ini.SectionExists('Line') then
      Report.Add('- Too long line / Too many lines: removed. The preset already sets ' +
        'Line, which does their work, so its values are kept.')
    else
    begin
      IsOn := (HasLong and SecEnabled(Ini, 'Too long line')) or
        (HasMany and SecEnabled(Ini, 'Too many lines'));
      Ini.WriteString('Line', 'Enabled', IfThen(IsOn, '1', '0'));
      Report.Add('- Too long line and Too many lines become Line (' + OnOffText(IsOn) + ').');
      if HasLong then
      begin
        N := Ini.ReadInteger('Too long line', 'ParamMaxPerLine', 50);
        Ini.WriteString('Line', 'ParamMode', '1');
        Ini.WriteInteger('Line', 'ParamMaxPerLine', N);
        Ini.WriteInteger('Line', 'ParamStrictMaxPerLine', N);
        Report.Add('  Line length: at most ' + IntToStr(N) + ' characters per line, as ' +
          'before (Line''s two limits, for one-line and two-line subtitles, are both ' +
          'set to ' + IntToStr(N) + ').');
      end;
      if HasMany then
      begin
        N := Ini.ReadInteger('Too many lines', 'ParamMaxLines', 2);
        Ini.WriteInteger('Line', 'ParamMaxLines', N);
        Report.Add('  Number of lines: at most ' + IntToStr(N) + ', as before.');
      end;
      Report.Add('  Line''s other settings are not set by the preset: your current ' +
        'settings are used for them.');
    end;
  end;
  if Ini.SectionExists('Un-closed tags') then
  begin
    if Ini.SectionExists('Tag') then
      Report.Add('- Un-closed tags: removed. The preset already sets Tag, which does its ' +
        'work, so its values are kept.')
    else
    begin
      IsOn := SecEnabled(Ini, 'Un-closed tags');
      Ini.WriteString('Tag', 'Enabled', IfThen(IsOn, '1', '0'));
      Report.Add('- Un-closed tags becomes Tag (' + OnOffText(IsOn) + ').');
    end;
  end;
  if Ini.SectionExists('Flashing') then
  begin
    if Ini.SectionExists('Scene change') then
      Report.Add('- Flashing: removed. The preset already sets Scene change, which does ' +
        'its work, so its values are kept.')
    else
    begin
      IsOn := SecEnabled(Ini, 'Flashing');
      Ini.WriteString('Scene change', 'Enabled', IfThen(IsOn, '1', '0'));
      Report.Add('- Flashing becomes Scene change (' + OnOffText(IsOn) + ').');
      if Ini.ValueExists('Flashing', 'ParamStrictMargin') then
      begin
        N := Ini.ReadInteger('Flashing', 'ParamStrictMargin', 100);
        if not IsOn then
          Report.Add('  Flashing was off: its margin (' + IntToStr(N) + ' ms) is not carried over.')
        else if Ini.ValueExists('WAVDisplay', 'SceneChangeStartOffset') or
          Ini.ValueExists('WAVDisplay', 'SceneChangeStopOffset') then
          Report.Add('  Flashing''s margin (' + IntToStr(N) + ' ms) is not carried over: the ' +
            'preset already sets the scene change safety zone (start ' +
            Ini.ReadString('WAVDisplay', 'SceneChangeStartOffset', '-') + ' ms, stop ' +
            Ini.ReadString('WAVDisplay', 'SceneChangeStopOffset', '-') + ' ms), which Scene ' +
            'change uses.')
        else
        begin
          Ini.WriteInteger('WAVDisplay', 'SceneChangeStartOffset', N);
          Ini.WriteInteger('WAVDisplay', 'SceneChangeStopOffset', N);
          Report.Add('  Flashing''s margin (' + IntToStr(N) + ' ms) becomes the scene change ' +
            'safety zone of the preset (General tab: start and stop ' + IntToStr(N) + ' ms), ' +
            'which Scene change uses. The waveform and the other checks and fixes use that ' +
            'zone too.');
        end;
      end;
    end;
  end;
  for i := 0 to High(OLD_CHECKS) do
    Ini.EraseSection(OLD_CHECKS[i]);

  // Speed of VSS 2 / Enhanced: its target and its limit are settings of the
  // preset in this version (Spirit's Speed check has neither key).
  if Ini.ValueExists('Speed', 'ParamRsTarget') then
  begin
    TValue := StrToFloatDef(Trim(Ini.ReadString('Speed', 'ParamRsTarget', '')), 23,
      TFormatSettings.Invariant);
    if (TValue < 5) or (TValue > 60) then
      TValue := 23;
    Ini.DeleteKey('Speed', 'ParamRsTarget');
    TMode := 0;
    TLevel := 0;
    if ReadRsTargetKeys(Ini, 'Misc', TMode, TValue, TLevel) then
      Report.Add('- Speed: its ideal reading speed is removed. The preset already sets a ' +
        'lengthening target (' + TargetText(TMode, TValue, TLevel) + '), which the Speed ' +
        'fix aims at.')
    else
    begin
      WriteRsTargetKeys(Ini, 'Misc', 0, TValue, 0);
      Report.Add('- Speed: its ideal reading speed (' + TargetText(0, TValue, 0) + ') becomes ' +
        'the lengthening target of the preset (Target tab), which the Speed fix aims at.');
    end;
  end;
  if Ini.ValueExists('Speed', 'ParamMaxDuration') then
  begin
    N := Ini.ReadInteger('Speed', 'ParamMaxDuration', 5000);
    Ini.DeleteKey('Speed', 'ParamMaxDuration');
    if Ini.ValueExists('Misc', 'MaximumSubtitleDuration') then
      Report.Add('- Speed: its own limit for lengthening (' + IntToStr(N) + ' ms) is removed. ' +
        'The Speed fix stops at the maximum subtitle duration the preset already sets (' +
        Ini.ReadString('Misc', 'MaximumSubtitleDuration', '') + ' ms).')
    else
    begin
      Ini.WriteInteger('Misc', 'MaximumSubtitleDuration', N);
      Report.Add('- Speed: its own limit for lengthening (' + IntToStr(N) + ' ms) becomes the ' +
        'maximum subtitle duration of the preset (General tab), which the Speed fix never ' +
        'goes beyond. The Duration check (its fix, its acceptable limit) and Safe merge use ' +
        'that duration too.');
    end;
  end;
  // Enhanced's Greek check is "Greek typography"; VSS 2 and this version have
  // "Fansubbers.gr Greek typography" (VSS 2 also wrote a [Greek typography]
  // section, by mistake, that did nothing).
  if Ini.SectionExists('Greek typography') then
  begin
    if Ini.SectionExists('Fansubbers.gr Greek typography') then
      Report.Add('- [Greek typography]: removed. It did nothing in VSS 2 (a wrong name); the ' +
        'Greek check, Fansubbers.gr Greek typography, is set by the preset.')
    else
    begin
      IsOn := SecEnabled(Ini, 'Greek typography');
      Ini.WriteString('Fansubbers.gr Greek typography', 'Enabled', IfThen(IsOn, '1', '0'));
      Report.Add('- Greek typography (VSS Enhanced) becomes the Greek check of this version, ' +
        'Fansubbers.gr Greek typography (' + OnOffText(IsOn) + '). It only runs on Greek ' +
        'subtitles.');
    end;
    Ini.EraseSection('Greek typography');
  end;
  if Ini.ValueExists('Misc', 'OnLineSearchDict2') or Ini.ValueExists('Misc', 'OnLineSearchDict4') then
  begin
    Ini.DeleteKey('Misc', 'OnLineSearchDict2');
    Ini.DeleteKey('Misc', 'OnLineSearchDict4');
    Report.Add('- Online dictionaries WordNet and OneLook (VSS Enhanced): removed, this ' +
      'version does not have them (it has Word Reference, Urban Dictionary, ' +
      'TheFreeDictionary and Glosbe).');
  end;
  // Spirit's presets
  if Ini.ValueExists('Line', 'ParamNoNeedForTwoLine') then
  begin
    if Ini.ValueExists('Line', 'ParamNoNeedForTwoLines') then
      Report.Add('- Line: ParamNoNeedForTwoLine removed (a misspelled key that did ' +
        'nothing; the preset also has the right one, ParamNoNeedForTwoLines, which is kept).')
    else
    begin
      Ini.WriteString('Line', 'ParamNoNeedForTwoLines',
        Ini.ReadString('Line', 'ParamNoNeedForTwoLine', '1'));
      Report.Add('- Line: ParamNoNeedForTwoLine (misspelled in the Spirit presets, so it ' +
        'did nothing) becomes ParamNoNeedForTwoLines = ' +
        Ini.ReadString('Line', 'ParamNoNeedForTwoLines', '') + ', "subtitles that do ' +
        'not need two lines".');
    end;
    Ini.DeleteKey('Line', 'ParamNoNeedForTwoLine');
  end;
  if HasDeadSpiritChecks(Ini) then
  begin
    for i := 0 to High(DEAD_SPIRIT_CHECKS) do
      if Ini.SectionExists(DEAD_SPIRIT_CHECKS[i]) then
      begin
        Report.Add('- ' + DEAD_SPIRIT_CHECKS[i] + ': removed. This check did not exist ' +
          'any more in the Spirit edition either, so it never ran.');
        Ini.EraseSection(DEAD_SPIRIT_CHECKS[i]);
      end;
  end;
end;

// Shows the changes; True when the user accepts them.
function ConfirmChanges(const Title, Intro, Changes, OkCaption : string) : Boolean;
var F : TForm;
    M : TMemo;
begin
  F := NewDialog(Title, 620, 440);
  try
    M := TMemo.Create(F);
    M.Parent := F;
    M.SetBounds(8, 8, 604, 390);
    M.ReadOnly := True;
    M.WordWrap := True;
    M.ScrollBars := ssVertical;
    M.ParentColor := True;
    M.Text := Intro + #13#10#13#10 + Changes;
    AddButton(F, 352, 406, 170, OkCaption, mrOk, nil).Default := True;
    AddButton(F, 530, 406, 82, 'Cancel', mrCancel, nil).Cancel := True;
    Result := F.ShowModal = mrOk;
  finally
    F.Free;
  end;
end;

function ImportPreset(const Src, Intro : string) : string;
var Name, Lang, Dest : string;
    Ini : TIniFile;
    Mem : TMemIniFile;
    Report : TStringList;
    Convert : Boolean;
begin
  Result := '';
  // The conversion is shown first, and it is not optional.
  Report := TStringList.Create;
  Mem := TMemIniFile.Create(Src);
  try
    Convert := ConvertOldChecks(Mem, Report);
    if Convert and not ConfirmChanges('Import ' + ExtractFileName(Src),
      IfThen(Intro <> '', Intro + #13#10#13#10, '') +
      'This preset sets things of VSS 2 / Enhanced / Spirit that this version ' +
      'does differently. Your copy is saved converted, so what it sets is shown by the ' +
      'preset editor and nothing is ignored (the file you import is not changed):' +
      #13#10#13#10 + Report.Text,
      OLD_CHECKS_WHY + #13#10#13#10 + 'To use this preset again in VSS 2 or Enhanced, ' +
      'export it "For VSS 2 / Enhanced".', 'Import converted') then
      Exit;
  finally
    Mem.Free;
    Report.Free;
  end;
  Name := ExtractFileName(Src);
  while CheckNewName(Name) <> '' do
  begin
    if not InputQuery('Import a preset', CheckNewName(Name) + #13#10 + 'Name:', Name) then
      Exit;
    Name := CleanPresetName(Name);
  end;
  Lang := GuessPresetLanguage(Src);
  if not AskLanguage('Language of ' + Name + ' (mandatory). It selects the spelling dictionary ' +
    'and the checks of that language.', Lang) then
    Exit;
  Dest := UserPresetsPath + Name;
  ForceDirectories(UserPresetsPath);
  if not CopyFile(PChar(Src), PChar(Dest), True) then
  begin
    ShowError('Could not write ' + Dest + ': ' + SysErrorMessage(GetLastError));
    Exit;
  end;
  Ini := TIniFile.Create(Dest);
  Report := TStringList.Create;
  try
    if Convert then
      ConvertOldChecks(Ini, Report);
    Ini.WriteString('Misc', 'TargetLanguage', Lang);
  finally
    Report.Free;
    Ini.Free;
  end;
  MainForm.PresetsChanged('');
  Result := Name;
end;

function IsImportedCopy(const Copy, Src : WideString) : Boolean;
var A, B : TMemIniFile;
    Report, Secs, Keys : TStringList;
    i, j : Integer;
    NoLang : Boolean;

  // Every key of X is in Y with the same value (the language excepted).
  function Within(X, Y : TMemIniFile) : Boolean;
  var i, j : Integer;
  begin
    Result := False;
    X.ReadSections(Secs);
    for i := 0 to Secs.Count - 1 do
    begin
      X.ReadSection(Secs[i], Keys);
      for j := 0 to Keys.Count - 1 do
      begin
        if NoLang and SameText(Secs[i], 'Misc') and SameText(Keys[j], 'TargetLanguage') then
          Continue;
        if (not Y.ValueExists(Secs[i], Keys[j])) or
          (X.ReadString(Secs[i], Keys[j], '') <> Y.ReadString(Secs[i], Keys[j], '')) then
          Exit;
      end;
    end;
    Result := True;
  end;

begin
  Result := False;
  if (not FileExists(Copy)) or (not FileExists(Src)) then
    Exit;
  A := TMemIniFile.Create(Src);
  B := TMemIniFile.Create(Copy);
  Report := TStringList.Create;
  Secs := TStringList.Create;
  Keys := TStringList.Create;
  try
    ConvertOldChecks(A, Report);
    NoLang := Trim(A.ReadString('Misc', 'TargetLanguage', '')) = '';
    Result := Within(A, B) and Within(B, A);
  finally
    Keys.Free;
    Secs.Free;
    Report.Free;
    B.Free;
    A.Free;
  end;
end;

// For VSS 2 / Enhanced: their old checks again, from Spirit's (the rest is
// kept: they skip what they don't know). Report: one line per change.
procedure AddOldChecks(Ini : TCustomIniFile; Report : TStrings);
var IsOn : Boolean;
    N, TMode, TLevel : Integer;
    TValue, Rs : Double;
begin
  if Ini.SectionExists('Line') then
  begin
    IsOn := SecEnabled(Ini, 'Line');
    N := Ini.ReadInteger('Line', 'ParamStrictMaxPerLine', 40);
    Ini.WriteString('Too long line', 'Enabled', IfThen(IsOn, '1', '0'));
    Ini.WriteInteger('Too long line', 'ParamMaxPerLine', N);
    Report.Add('- Line (' + OnOffText(IsOn) + ') -> Too long line, at most ' + IntToStr(N) +
      ' characters per line (Line''s limit for two-line subtitles).');
    N := Ini.ReadInteger('Line', 'ParamMaxLines', 2);
    Ini.WriteString('Too many lines', 'Enabled', IfThen(IsOn, '1', '0'));
    Ini.WriteInteger('Too many lines', 'ParamMaxLines', N);
    Report.Add('- Line (' + OnOffText(IsOn) + ') -> Too many lines, at most ' + IntToStr(N) + ' lines.');
  end;
  if Ini.SectionExists('Tag') then
  begin
    IsOn := SecEnabled(Ini, 'Tag');
    Ini.WriteString('Un-closed tags', 'Enabled', IfThen(IsOn, '1', '0'));
    Report.Add('- Tag (' + OnOffText(IsOn) + ') -> Un-closed tags.');
  end;
  if Ini.SectionExists('Scene change') then
  begin
    IsOn := SecEnabled(Ini, 'Scene change');
    Ini.WriteString('Flashing', 'Enabled', IfThen(IsOn, '1', '0'));
    if Ini.ValueExists('WAVDisplay', 'SceneChangeStartOffset') or
      Ini.ValueExists('WAVDisplay', 'SceneChangeStopOffset') then
    begin
      N := Max(Ini.ReadInteger('WAVDisplay', 'SceneChangeStartOffset', 0),
        Ini.ReadInteger('WAVDisplay', 'SceneChangeStopOffset', 0));
      Ini.WriteInteger('Flashing', 'ParamStrictMargin', N);
      Report.Add('- Scene change (' + OnOffText(IsOn) + ') -> Flashing, margin ' + IntToStr(N) +
        ' ms (the larger side of the safety zone of the preset).');
    end
    else
      Report.Add('- Scene change (' + OnOffText(IsOn) + ') -> Flashing (the preset sets no ' +
        'safety zone: Flashing keeps its own margin).');
  end;
  TMode := 0;
  TValue := 23;
  TLevel := 0;
  if ReadRsTargetKeys(Ini, 'Misc', TMode, TValue, TLevel) then
  begin
    Rs := RsTargetOf(TMode, TValue, TLevel);
    N := Round(Rs);
    Ini.WriteInteger('Speed', 'ParamRsTarget', N);
    Report.Add('- Lengthening target (' + TargetText(TMode, TValue, TLevel) + ') -> Speed, ' +
      'ideal reading speed RS ' + IntToStr(N) + IfThen(N <> Rs, ' (rounded: VSS 2 and ' +
      'Enhanced only take a whole number)', '') + '.');
  end;
  if Ini.ValueExists('Misc', 'MaximumSubtitleDuration') then
  begin
    N := Ini.ReadInteger('Misc', 'MaximumSubtitleDuration', 6000);
    Ini.WriteInteger('Speed', 'ParamMaxDuration', N);
    Report.Add('- Maximum subtitle duration (' + IntToStr(N) + ' ms) -> Speed, limit for ' +
      'lengthening ' + IntToStr(N) + ' ms.');
  end;
  if Ini.SectionExists('Fansubbers.gr Greek typography') then
  begin
    IsOn := SecEnabled(Ini, 'Fansubbers.gr Greek typography');
    Ini.WriteString('Greek typography', 'Enabled', IfThen(IsOn, '1', '0'));
    Report.Add('- Fansubbers.gr Greek typography (' + OnOffText(IsOn) + ') -> also Greek ' +
      'typography, the name of the Greek check in VSS Enhanced.');
  end;
end;

//------------------------------------------------------------------------------
// Editor

// Fork: the settings this version added to presets (none of VSS 2, Enhanced
// or Spirit had them in a preset). The editor hides them unless "Show
// advanced settings" is ticked, so it shows what a preset held before; a
// preset that sets them keeps them all the same.
const
  ADVANCED_CHECKS : array[0..3] of string = ('Style: French', 'Tu / vous: French',
    'VO timing', 'Safe merge');
  ADVANCED_PARAMS : array[0..2] of string = ('Filter inside|ParamLimitStartDelay',
    'Filter inside|ParamMaxStartAdvance', 'Duration|ParamTolerance');

function IsAdvancedCheck(const Name : string) : Boolean;
var i : Integer;
begin
  Result := False;
  for i := 0 to High(ADVANCED_CHECKS) do
    if SameText(ADVANCED_CHECKS[i], Name) then
      Exit(True);
end;

function IsAdvancedParam(const Check, Param : string) : Boolean;
var i : Integer;
begin
  Result := IsAdvancedCheck(Check);
  for i := 0 to High(ADVANCED_PARAMS) do
    if SameText(ADVANCED_PARAMS[i], Check + '|' + Param) then
      Exit(True);
end;

type
  TPluginEdit = class
  public
    Info : TJSPluginInfo;
    State, OrigState : TCheckBoxState;
    Values : TStringList;
    // Fork: the settings the source preset sets, and the values first shown,
    // so a setting the preset left unset is only written if it is changed.
    SetKeys, OrigValues : TStringList;
    constructor Create;
    destructor Destroy; override;
  end;

  TPresetEditorForm = class(TForm)
  private
    FSource, FDest : WideString;
    FPlugins : TObjectList<TPluginEdit>;
    FRowParams : TStringList;
    FRowOptions : TObjectList<TStringList>;
    FCurrent : Integer;
    // Fork: FPlugins index of each line of clbPlugins.
    FShown : TList<Integer>;
    FHasAdvanced : Boolean;
    chkAdvanced : TCheckBox;
    tabTarget : TTabSheet;
    pc : TPageControl;
    cbLanguage, cbDictionary, cbLevel : TComboBox;
    edBlank, edMinDur, edMaxDur, edCps, edSCStart, edSCStop, edSCFilter, edRs : TEdit;
    chkShowSC : TCheckBox;
    rbNone, rbValue, rbLevel : TRadioButton;
    clbPlugins : TCheckListBox;
    lblDesc : TLabel;
    vle : TValueListEditor;
    memHelp : TMemo;
    // Fork: the name of the check whose settings are shown on the right.
    lblCheckName : TLabel;
    // Fork: rows of the settings list that follow the check of the language
    // (ITASA - Row splitter, the Greek check).
    FLockedRows : TList<Integer>;
    function FindPlugin(const Name : string) : TPluginEdit;
    function EditorTypoBlocked : Boolean;
    function EditorLineRiga : Integer;
    function EditorLineLeader : string;
    procedure ApplyLanguageLocks;
    procedure RefreshPluginStates;
    function PluginCaption(PE : TPluginEdit) : string;
    procedure BuildGeneral(Tab : TTabSheet);
    procedure BuildTarget(Tab : TTabSheet);
    procedure BuildChecks(Tab : TTabSheet);
    procedure LoadFrom(const Path : WideString; const Lang : String);
    procedure ShowPlugin(Index : Integer);
    procedure CollectPlugin;
    function Validate : string;
    procedure SaveTo(const Path : WideString);
    procedure TargetClick(Sender : TObject);
    procedure RsButtonClick(Sender : TObject);
    procedure PluginClick(Sender : TObject);
    procedure PluginClickCheck(Sender : TObject);
    procedure ShowParamHelp(Row : Integer);
    procedure vleSelectCell(Sender : TObject; ACol, ARow : Integer; var CanSelect : Boolean);
    procedure vleStringsChange(Sender : TObject);
    procedure vleDrawCell(Sender : TObject; ACol, ARow : Integer; Rect : TRect;
      State : TGridDrawState);
    procedure AdvancedClick(Sender : TObject);
    procedure FillPluginList;
    function PluginLangOK(const Filename : WideString) : Boolean;
    procedure LanguageSelect(Sender : TObject);
    function RowParam(Row : Integer) : PJSPluginParam;
  public
    constructor CreateEditor(const Title, Source, Dest : WideString; const Lang : String);
    destructor Destroy; override;
    function Execute : Boolean;
  end;

constructor TPluginEdit.Create;
begin
  inherited Create;
  Values := TStringList.Create;
  SetKeys := TStringList.Create;
  OrigValues := TStringList.Create;
end;

destructor TPluginEdit.Destroy;
begin
  Values.Free;
  SetKeys.Free;
  OrigValues.Free;
  inherited;
end;

constructor TPresetEditorForm.CreateEditor(const Title, Source, Dest : WideString; const Lang : String);
var Tab : TTabSheet;
begin
  inherited CreateNew(Application);
  FSource := Source;
  FDest := Dest;
  FPlugins := TObjectList<TPluginEdit>.Create(True);
  FRowParams := TStringList.Create;
  FRowOptions := TObjectList<TStringList>.Create(True);
  FShown := TList<Integer>.Create;
  FLockedRows := TList<Integer>.Create;
  FCurrent := -1;
  Caption := Title;
  BorderStyle := bsDialog;
  Position := poMainFormCenter;
  ClientWidth := 860;
  ClientHeight := 540;
  pc := TPageControl.Create(Self);
  pc.Parent := Self;
  pc.SetBounds(8, 8, 844, 488);
  Tab := TTabSheet.Create(Self);
  Tab.PageControl := pc;
  Tab.Caption := 'General';
  BuildGeneral(Tab);
  Tab := TTabSheet.Create(Self);
  Tab.PageControl := pc;
  Tab.Caption := 'Lengthening target';
  BuildTarget(Tab);
  tabTarget := Tab;
  Tab := TTabSheet.Create(Self);
  Tab.PageControl := pc;
  Tab.Caption := 'Checks';
  BuildChecks(Tab);
  pc.ActivePageIndex := 0;
  chkAdvanced := TCheckBox.Create(Self);
  chkAdvanced.Parent := Self;
  chkAdvanced.SetBounds(8, 509, 560, 19);
  AddButton(Self, 686, 506, 80, 'OK', mrOk, nil).Default := True;
  AddButton(Self, 772, 506, 80, 'Cancel', mrCancel, nil).Cancel := True;
  LoadFrom(Source, Lang);
  // Fork: an Italian or Greek preset made before this is shown (and saved)
  // without the checks that undo those of its language.
  ApplyLanguageLocks;
  chkAdvanced.Caption := 'Show advanced settings' +
    StrUtils.IfThen(FHasAdvanced, ' (this preset sets some)', '');
  chkAdvanced.Hint := 'Settings that presets did not hold before (the SW presets of Spirit ' +
    'had none of them):' + #13#10 + 'the lengthening target, the checks Style: French, ' +
    'Tu / vous: French, VO timing and Safe merge, and 3 settings of Filter inside and ' +
    'Duration.' + #13#10 + 'Hidden or not, the preset keeps them.';
  chkAdvanced.ShowHint := True;
  chkAdvanced.OnClick := AdvancedClick;
  AdvancedClick(nil);
end;

// Fork: hides or shows what this version added to presets.
procedure TPresetEditorForm.AdvancedClick(Sender : TObject);
begin
  CollectPlugin;
  tabTarget.TabVisible := chkAdvanced.Checked;
  FillPluginList;
end;

procedure TPresetEditorForm.FillPluginList;
// Fork: an Italian or Greek preset lists first the checks of its language
// and the two checks they change, under a heading, then the others.
var i, k, Keep : Integer;
    Group : TArray<string>;

  function InGroup(const Name : string) : Boolean;
  var g : Integer;
  begin
    Result := False;
    for g := 0 to High(Group) do
      if SameText(Name, Group[g]) then
        Exit(True);
  end;

  function Visible(Index : Integer) : Boolean;
  begin
    Result := chkAdvanced.Checked or not IsAdvancedCheck(FPlugins[Index].Info.Name);
  end;

  procedure AddRow(Index : Integer);
  begin
    clbPlugins.Items.Add(PluginCaption(FPlugins[Index]));
    FShown.Add(Index);
  end;

  procedure AddHeader(const Text : string);
  begin
    clbPlugins.Items.Add(Text);
    clbPlugins.Header[clbPlugins.Items.Count - 1] := True;
    FShown.Add(-1);
  end;

begin
  Keep := FCurrent;
  FShown.Clear;
  Group := LangGroup(ComboLanguageCode(cbLanguage));
  clbPlugins.Items.BeginUpdate;
  try
    clbPlugins.Items.Clear;
    if Length(Group) > 0 then
    begin
      AddHeader(LangGroupHeading(ComboLanguageCode(cbLanguage)));
      for k := 0 to High(Group) do
        for i := 0 to FPlugins.Count - 1 do
          if SameText(FPlugins[i].Info.Name, Group[k]) and Visible(i) then
            AddRow(i);
      AddHeader('Other checks');
    end;
    for i := 0 to FPlugins.Count - 1 do
      if Visible(i) and not InGroup(FPlugins[i].Info.Name) then
        AddRow(i);
  finally
    clbPlugins.Items.EndUpdate;
  end;
  RefreshPluginStates;
  FCurrent := -1; // the rows were collected above
  if (Keep < 0) or (FShown.IndexOf(Keep) < 0) then
  begin
    Keep := -1;
    for i := 0 to FShown.Count - 1 do
      if FShown[i] >= 0 then
      begin
        Keep := FShown[i];
        Break;
      end;
  end;
  if Keep < 0 then
    ShowPlugin(-1)
  else
  begin
    clbPlugins.ItemIndex := FShown.IndexOf(Keep);
    ShowPlugin(Keep);
  end;
end;

// Fork: the name shown in the list of checks.
function TPresetEditorForm.PluginCaption(PE : TPluginEdit) : string;
begin
  Result := PE.Info.Name + PluginOriginTag(PE.Info.Filename);
  if LanguageOnlyPluginNote(PE.Info.Filename) <> '' then
    Result := Result + ' ' + Trim(LanguageOnlyPluginNote(PE.Info.Filename));
  if SameText(PE.Info.Name, 'Typography') and EditorTypoBlocked then
    Result := Result + ' (off with ' + LangTypographyBlocker(ComboLanguageCode(cbLanguage)) + ')'
  else if SameText(PE.Info.Name, 'Line') and (EditorLineRiga > 0) then
    Result := Result + ' (lengths of ' + EditorLineLeader + ')';
end;

// Fork: the names, ticks and greyed checks of the list, from FPlugins.
procedure TPresetEditorForm.RefreshPluginStates;
var i : Integer;
    PE : TPluginEdit;
begin
  for i := 0 to FShown.Count - 1 do
    if FShown[i] >= 0 then
    begin
      PE := FPlugins[FShown[i]];
      if clbPlugins.Items[i] <> PluginCaption(PE) then
        clbPlugins.Items[i] := PluginCaption(PE);
      clbPlugins.State[i] := PE.State;
      clbPlugins.ItemEnabled[i] := PluginLangOK(PE.Info.Filename) and
        not (SameText(PE.Info.Name, 'Typography') and EditorTypoBlocked);
    end;
end;

function TPresetEditorForm.FindPlugin(const Name : string) : TPluginEdit;
var i : Integer;
begin
  Result := nil;
  for i := 0 to FPlugins.Count - 1 do
    if SameText(FPlugins[i].Info.Name, Name) then
      Exit(FPlugins[i]);
end;

// Fork: Italian preset with ITASA - Common errors ticked, Greek preset with
// the Greek check ticked.
function TPresetEditorForm.EditorTypoBlocked : Boolean;
var PE : TPluginEdit;
begin
  Result := False;
  if LangTypographyBlocker(ComboLanguageCode(cbLanguage)) = '' then
    Exit;
  PE := FindPlugin(LangTypographyBlocker(ComboLanguageCode(cbLanguage)));
  Result := Assigned(PE) and (PE.State = cbChecked);
end;

// Fork: the check of the preset's language whose line length Line follows.
function TPresetEditorForm.EditorLineLeader : string;
var MaxParam, SwitchParam : string;
begin
  Result := LangLineLeader(ComboLanguageCode(cbLanguage), MaxParam, SwitchParam);
end;

// Fork: Italian preset with ITASA - Row splitter ticked, Greek preset with
// the Greek check and its line length ticked: that maximum per line, which
// Line follows. Else 0.
function TPresetEditorForm.EditorLineRiga : Integer;
var PE : TPluginEdit;
    Leader, MaxParam, SwitchParam : string;
begin
  Result := 0;
  Leader := LangLineLeader(ComboLanguageCode(cbLanguage), MaxParam, SwitchParam);
  if Leader = '' then
    Exit;
  PE := FindPlugin(Leader);
  if not (Assigned(PE) and (PE.State = cbChecked)) then
    Exit;
  if (SwitchParam <> '') and (StrToIntDef(PE.Values.Values[SwitchParam], 1) = 0) then
    Exit;
  Result := Max(0, StrToIntDef(PE.Values.Values[MaxParam], 0));
end;

// Fork: Typography off, and Line's lengths those of the check of the
// language, as they run on Italian and Greek projects (see LangLineValue
// in main.pas).
procedure TPresetEditorForm.ApplyLanguageLocks;
var PE : TPluginEdit;
    R, j : Integer;
    V : WideString;
    P : PJSPluginParam;
begin
  if EditorTypoBlocked then
  begin
    PE := FindPlugin('Typography');
    if Assigned(PE) then
      PE.State := cbUnchecked;
  end;
  R := EditorLineRiga;
  PE := FindPlugin('Line');
  if (R > 0) and Assigned(PE) then
    for j := 0 to PE.Info.ParamList.Count - 1 do
    begin
      P := PJSPluginParam(PE.Info.ParamList[j]);
      if LangLineValue(ComboLanguageCode(cbLanguage), P.Name, R, V) then
        PE.Values.Values[P.Name] := V;
    end;
end;

// Fork: a check for one language only (ITASA: Italian; Greek; French) can't
// be ticked or set in a preset of another language: it never runs there.
function TPresetEditorForm.PluginLangOK(const Filename : WideString) : Boolean;
var Code : String;
begin
  Code := ComboLanguageCode(cbLanguage);
  if Code = '' then
    Result := True
  else if IsItalianOnlyPlugin(Filename) then
    Result := SameText(Code, 'IT')
  else if IsGreekOnlyPlugin(Filename) then
    Result := SameText(Code, 'EL')
  else if IsFrenchOnlyPlugin(Filename) then
    Result := SameText(Code, 'FR')
  else if IsFrEnOnlyPlugin(Filename) then
    Result := FrEnLanguageOK(Code)
  else
    Result := True;
end;

// Another language: the checks of one language only are shown again.
procedure TPresetEditorForm.LanguageSelect(Sender : TObject);
begin
  if not Assigned(clbPlugins) then
    Exit;
  CollectPlugin;
  ApplyLanguageLocks;
  FillPluginList;
end;

// The setting shown on a row of the table (0 = first row).
function TPresetEditorForm.RowParam(Row : Integer) : PJSPluginParam;
var i : Integer;
    PE : TPluginEdit;
begin
  Result := nil;
  if (FCurrent < 0) or (FCurrent >= FPlugins.Count) or (Row < 0) or (Row >= FRowParams.Count) then
    Exit;
  PE := FPlugins[FCurrent];
  for i := 0 to PE.Info.ParamList.Count - 1 do
    if PJSPluginParam(PE.Info.ParamList[i]).Name = FRowParams[Row] then
      Exit(PJSPluginParam(PE.Info.ParamList[i]));
end;

destructor TPresetEditorForm.Destroy;
begin
  FPlugins.Free;
  FShown.Free;
  FLockedRows.Free;
  FRowParams.Free;
  FRowOptions.Free;
  inherited;
end;

procedure TPresetEditorForm.BuildGeneral(Tab : TTabSheet);
const LX = 12; LW = 330; CX = 350;
var Y : Integer;
begin
  Y := 12;
  AddLabel(Tab, LX, Y, LW, 'Language (mandatory):');
  cbLanguage := AddCombo(Tab, CX, Y, 260);
  cbLanguage.OnChange := LanguageSelect;
  Inc(Y, 30);
  AddLabel(Tab, LX, Y, LW, 'Spelling dictionary:');
  cbDictionary := AddCombo(Tab, CX, Y, 260);
  Inc(Y, 40);
  AddLabel(Tab, LX, Y, LW, 'Blank between subtitles (ms):');
  edBlank := AddEdit(Tab, CX, Y, 80, '');
  Inc(Y, 30);
  AddLabel(Tab, LX, Y, LW, 'Minimum subtitle duration (ms):');
  edMinDur := AddEdit(Tab, CX, Y, 80, '');
  Inc(Y, 30);
  AddLabel(Tab, LX, Y, LW, 'Maximum subtitle duration (ms):');
  edMaxDur := AddEdit(Tab, CX, Y, 80, '');
  Inc(Y, 30);
  AddLabel(Tab, LX, Y, LW, 'Characters per second target (space key):');
  edCps := AddEdit(Tab, CX, Y, 80, '');
  Inc(Y, 40);
  chkShowSC := TCheckBox.Create(Tab);
  chkShowSC.Parent := Tab;
  chkShowSC.SetBounds(LX, Y, 400, 19);
  chkShowSC.AllowGrayed := True;
  chkShowSC.Caption := 'Show scene changes';
  Inc(Y, 30);
  AddLabel(Tab, LX, Y, LW, 'Scene change safety zone, start (ms):');
  edSCStart := AddEdit(Tab, CX, Y, 80, '');
  Inc(Y, 30);
  AddLabel(Tab, LX, Y, LW, 'Scene change safety zone, stop (ms):');
  edSCStop := AddEdit(Tab, CX, Y, 80, '');
  Inc(Y, 30);
  AddLabel(Tab, LX, Y, LW, 'Scene change filter inside a subtitle (ms):');
  edSCFilter := AddEdit(Tab, CX, Y, 80, '');
  Inc(Y, 44);
  AddNote(Tab, LX, Y, 700, 60,
    'An empty field (or a grey tick) is not set by this preset: when the preset is loaded, ' +
    'the current setting is kept. The language selects the spelling dictionary and the checks ' +
    'of that language (French, Greek, Italian checks).');
end;

procedure TPresetEditorForm.BuildTarget(Tab : TTabSheet);
var Y, i : Integer;
    B : TButton;
const RS_BUTTONS : array[0..4] of string = ('VSS 2 / Enhanced: RS 23', 'Spirit, Perfect: RS 20',
    'Spirit, Good: RS 26.95', 'Spirit, A bit fast: RS 30.95', 'Spirit, Fast: RS 34.95');
begin
  Y := 12;
  AddNote(Tab, 12, Y, 710, 36,
    'When a subtitle is too fast, the fixes (Speed check, space key) lengthen it until it reaches ' +
    'this reading speed, without going past the next subtitle, a scene change or the maximum duration.');
  Inc(Y, 44);
  rbNone := TRadioButton.Create(Tab);
  rbNone.Parent := Tab;
  rbNone.SetBounds(12, Y, 700, 19);
  rbNone.Caption := 'Not set by this preset: the target of the Preferences is used';
  rbNone.OnClick := TargetClick;
  Inc(Y, 30);
  rbValue := TRadioButton.Create(Tab);
  rbValue.Parent := Tab;
  rbValue.SetBounds(12, Y, 260, 19);
  rbValue.Caption := 'Lengthen up to a reading speed of RS';
  rbValue.OnClick := TargetClick;
  edRs := AddEdit(Tab, 276, Y - 1, 60, '23');
  Inc(Y, 28);
  for i := 0 to High(RS_BUTTONS) do
  begin
    B := AddButton(Tab, 32 + (i mod 3) * 228, Y + (i div 3) * 30, 220, RS_BUTTONS[i], mrNone, RsButtonClick);
    B.Tag := i;
  end;
  Inc(Y, 70);
  rbLevel := TRadioButton.Create(Tab);
  rbLevel.Parent := Tab;
  rbLevel.SetBounds(12, Y, 260, 19);
  rbLevel.Caption := 'Aim for at least the level';
  rbLevel.OnClick := TargetClick;
  cbLevel := AddCombo(Tab, 276, Y - 1, 220);
  for i := 0 to High(LEVEL_CHOICES) do
    cbLevel.Items.Add(LEVEL_CHOICES[i]);
  cbLevel.ItemIndex := 0;
  Inc(Y, 28);
  AddNote(Tab, 32, Y, 690, 36,
    'Lengthens just enough to enter the level from its fast side (just under RS 23 for Perfect). ' +
    'If another rule stops it, the subtitle stays at the best level it can reach.');
  Inc(Y, 52);
  AddNote(Tab, 12, Y, 710, 36, RS_SCALE);
end;

procedure TPresetEditorForm.BuildChecks(Tab : TTabSheet);
begin
  clbPlugins := TCheckListBox.Create(Tab);
  clbPlugins.Parent := Tab;
  clbPlugins.SetBounds(8, 8, 270, 400);
  clbPlugins.AllowGrayed := True;
  clbPlugins.OnClick := PluginClick;
  clbPlugins.OnClickCheck := PluginClickCheck;
  lblCheckName := AddNote(Tab, 288, 6, 540, 18, '');
  lblCheckName.Font.Style := [fsBold];
  lblDesc := AddNote(Tab, 288, 26, 540, 48, '');
  vle := TValueListEditor.Create(Tab);
  vle.Parent := Tab;
  vle.SetBounds(288, 76, 540, 200);
  vle.TitleCaptions[0] := 'Setting';
  vle.TitleCaptions[1] := 'Value';
  vle.KeyOptions := [];
  vle.ColWidths[0] := 250;
  vle.OnSelectCell := vleSelectCell;
  vle.OnDrawCell := vleDrawCell;
  vle.OnStringsChange := vleStringsChange;
  // The whole explanation of the selected setting (every setting of the
  // check when the check is not set by the preset and the list is greyed).
  memHelp := TMemo.Create(Tab);
  memHelp.Parent := Tab;
  memHelp.SetBounds(288, 282, 540, 126);
  memHelp.ReadOnly := True;
  memHelp.WordWrap := True;
  memHelp.ScrollBars := ssVertical;
  memHelp.ParentColor := True;
  AddNote(Tab, 8, 414, 820, 40,
    'Ticked: the check is on; not ticked: off; grey: not set by this preset (the current setting ' +
    'is kept). Click a check to see its settings on the right. A choice shows the number written ' +
    'in the preset file and its name, with the reading speed (RS) of each level. The box under ' +
    'the settings explains the selected one.');
end;

procedure TPresetEditorForm.LoadFrom(const Path : WideString; const Lang : String);
var Ini : TIniFile;
    i, j, Mode, Level : Integer;
    Value : Double;
    Dict : string;
    Info : TJSPluginInfo;
    PE : TPluginEdit;
    P : PJSPluginParam;
    Checker : THunspellChecker;

  function IntText(const Section, Key : string) : string;
  begin
    if Ini.ValueExists(Section, Key) then
      Result := IntToStr(Ini.ReadInteger(Section, Key, 0))
    else
      Result := '';
  end;

begin
  Ini := TIniFile.Create(Path);
  try
    if Lang <> '' then
      FillLanguageCombo(cbLanguage, Lang)
    else
      FillLanguageCombo(cbLanguage, ReadLanguageCode(Ini, 'Misc'));

    cbDictionary.Items.Add('(none)');
    Checker := MainForm.GetSpellChecker;
    for i := 0 to Checker.GetDictCount - 1 do
      cbDictionary.Items.Add(Checker.GetDict(i));
    Dict := Ini.ReadString('General', 'Dictionary', '');
    if (Dict <> '') and (cbDictionary.Items.IndexOf(Dict) < 0) then
      cbDictionary.Items.Add(Dict);
    cbDictionary.ItemIndex := Max(0, cbDictionary.Items.IndexOf(Dict));

    edBlank.Text := IntText('Misc', 'SpaceKeyBlankBetweenSubtitles');
    edMinDur.Text := IntText('Misc', 'SpaceKeyMinimalDuration');
    edMaxDur.Text := IntText('Misc', 'MaximumSubtitleDuration');
    edCps.Text := IntText('Misc', 'SpaceKeyCPSTarget');
    if Ini.ValueExists('WAVDisplay', 'ShowSceneChange') then
      chkShowSC.Checked := Ini.ReadBool('WAVDisplay', 'ShowSceneChange', True)
    else
      chkShowSC.State := cbGrayed;
    edSCStart.Text := IntText('WAVDisplay', 'SceneChangeStartOffset');
    edSCStop.Text := IntText('WAVDisplay', 'SceneChangeStopOffset');
    edSCFilter.Text := IntText('WAVDisplay', 'SceneChangeFilterOffset');

    Mode := 0;
    Value := 23;
    Level := 0;
    if ReadRsTargetKeys(Ini, 'Misc', Mode, Value, Level) then
    begin
      edRs.Text := FormatFloat('0.##', Value, TFormatSettings.Invariant);
      cbLevel.ItemIndex := Level;
      if Mode = 1 then
        rbLevel.Checked := True
      else
        rbValue.Checked := True;
    end
    else
      rbNone.Checked := True;
    TargetClick(nil);
    FHasAdvanced := not rbNone.Checked;

    for i := 0 to MainForm.ConfigObject.ListJSPlugin.Count - 1 do
    begin
      Info := TJSPluginInfo(MainForm.ConfigObject.ListJSPlugin[i]);
      if IsHiddenDuplicatePlugin(Info.Filename) then
        Continue;
      PE := TPluginEdit.Create;
      PE.Info := Info;
      if Ini.ValueExists(Info.Name, 'Enabled') then
      begin
        if Ini.ReadBool(Info.Name, 'Enabled', True) then
          PE.State := cbChecked
        else
          PE.State := cbUnchecked;
      end
      else
        PE.State := cbGrayed;
      PE.OrigState := PE.State;
      for j := 0 to Info.ParamList.Count - 1 do
      begin
        P := PJSPluginParam(Info.ParamList[j]);
        if Ini.ValueExists(Info.Name, P.Name) then
        begin
          PE.Values.Add(P.Name + '=' + Ini.ReadString(Info.Name, P.Name, ''));
          PE.SetKeys.Add(P.Name);
          if IsAdvancedParam(Info.Name, P.Name) then
            FHasAdvanced := True;
        end
        else
          PE.Values.Add(P.Name + '=' + ParamValueText(P));
      end;
      PE.OrigValues.Assign(PE.Values);
      FPlugins.Add(PE);
      if (PE.State <> cbGrayed) and IsAdvancedCheck(Info.Name) then
        FHasAdvanced := True;
    end;
  finally
    Ini.Free;
  end;
  // The check list is filled by FillPluginList (advanced checks or not).
end;

procedure TPresetEditorForm.TargetClick(Sender : TObject);
begin
  edRs.Enabled := rbValue.Checked;
  cbLevel.Enabled := rbLevel.Checked;
end;

procedure TPresetEditorForm.RsButtonClick(Sender : TObject);
const VALUES : array[0..4] of string = ('23', '20', '26.95', '30.95', '34.95');
begin
  rbValue.Checked := True;
  edRs.Text := VALUES[TButton(Sender).Tag];
  TargetClick(nil);
end;

procedure TPresetEditorForm.ShowPlugin(Index : Integer);
var PE : TPluginEdit;
    i, k : Integer;
    P : PJSPluginParam;
    Opt : TStringList;
    Lbl, Raw : string;
    Used : TStringList;
    LockedValue : WideString;
begin
  CollectPlugin;
  ApplyLanguageLocks;
  FCurrent := Index;
  FRowParams.Clear;
  FRowOptions.Clear;
  FLockedRows.Clear;
  vle.Strings.Clear;
  if (Index < 0) or (Index >= FPlugins.Count) then
  begin
    lblDesc.Caption := '';
    lblCheckName.Caption := '';
    memHelp.Clear;
    Exit;
  end;
  PE := FPlugins[Index];
  lblCheckName.Caption := PE.Info.Name;
  lblDesc.Caption := StringReplace(PE.Info.Description, #10, ' ', [rfReplaceAll]);
  if not PluginLangOK(PE.Info.Filename) then
  begin
    if IsItalianOnlyPlugin(PE.Info.Filename) then
      Lbl := 'Italian'
    else if IsGreekOnlyPlugin(PE.Info.Filename) then
      Lbl := 'Greek'
    else if IsFrEnOnlyPlugin(PE.Info.Filename) then
      Lbl := 'French and English'
    else
      Lbl := 'French';
    lblDesc.Caption := 'Runs only for ' + Lbl + ' projects and this preset is in ' +
      LanguageName(ComboLanguageCode(cbLanguage)) + ', so it cannot be set here. ' +
      lblDesc.Caption;
  end
  else if SameText(PE.Info.Name, 'Typography') and EditorTypoBlocked then
    lblDesc.Caption := 'Off with ' + LangTypographyBlocker(ComboLanguageCode(cbLanguage)) +
      ' (explained below). ' + lblDesc.Caption
  else if SameText(PE.Info.Name, 'Line') and (EditorLineRiga > 0) then
    lblDesc.Caption := 'The greyed settings follow ' + EditorLineLeader + ' (explained below). ' +
      lblDesc.Caption;
  Used := TStringList.Create;
  try
    for i := 0 to PE.Info.ParamList.Count - 1 do
    begin
      P := PJSPluginParam(PE.Info.ParamList[i]);
      if (not chkAdvanced.Checked) and IsAdvancedParam(PE.Info.Name, P.Name) then
        Continue;
      Opt := TStringList.Create;
      ParamOptions(P, Opt);
      // A row name must not hold "=" (the list stores rows as name=value).
      Lbl := StringReplace(ParamLabel(P), '=', ':', [rfReplaceAll]);
      if Used.IndexOf(Lbl) >= 0 then
        Lbl := Lbl + ' [' + P.Name + ']';
      Used.Add(Lbl);
      Raw := PE.Values.Values[P.Name];
      vle.InsertRow(Lbl, OptionName(Opt, Raw), True);
      k := vle.Strings.Count - 1;
      if Opt.Count > 0 then
      begin
        vle.ItemProps[k].EditStyle := esPickList;
        vle.ItemProps[k].PickList.Clear;
        for var j := 0 to Opt.Count - 1 do
          vle.ItemProps[k].PickList.Add(Opt.ValueFromIndex[j]);
      end;
      FRowParams.Add(P.Name);
      FRowOptions.Add(Opt);
      if SameText(PE.Info.Name, 'Line') and (EditorLineRiga > 0) and
        LangLineValue(ComboLanguageCode(cbLanguage), P.Name, EditorLineRiga, LockedValue) then
      begin
        vle.ItemProps[k].EditStyle := esSimple;
        vle.ItemProps[k].ReadOnly := True;
        FLockedRows.Add(k);
      end;
    end;
  finally
    Used.Free;
  end;
  vle.Enabled := (PE.State <> cbGrayed) and PluginLangOK(PE.Info.Filename) and
    not (SameText(PE.Info.Name, 'Typography') and EditorTypoBlocked);
  ShowParamHelp(vle.Row - 1);
end;

procedure TPresetEditorForm.ShowParamHelp(Row : Integer);
var PE : TPluginEdit;
    i : Integer;
    S, Cur, Raw, Lbl : string;
begin
  if (FCurrent < 0) or (FCurrent >= FPlugins.Count) then
  begin
    memHelp.Clear;
    Exit;
  end;
  PE := FPlugins[FCurrent];
  if FRowParams.Count = 0 then
    S := 'This check has no settings.'
  else if (not vle.Enabled) or (RowParam(Row) = nil) then
  begin
    // Greyed list: no row can be selected, so every setting is explained.
    if PE.State = cbGrayed then
      S := 'This check is not set by this preset: loading the preset keeps your current ' +
        'settings for it. Tick it (on) or untick it (off) to set it and change its settings.'
    else
      S := '';
    for i := 0 to FRowParams.Count - 1 do
    begin
      if S <> '' then
        S := S + #13#10#13#10;
      S := S + '--- ' + RowParam(i).Name + ' ---' + #13#10 +
        ParamHelpText(PE.Info.Name, RowParam(i), 2);
    end;
  end
  else
  begin
    // The value as written in the preset file, with its name for a choice.
    Cur := '';
    if Row + 1 < vle.RowCount then
    begin
      Raw := OptionValue(FRowOptions[Row], vle.Cells[1, Row + 1]);
      Cur := Raw;
      if (FRowOptions[Row].Count > 0) and (Raw <> vle.Cells[1, Row + 1]) then
      begin
        Lbl := vle.Cells[1, Row + 1];
        if StartsText(Raw + ' = ', Lbl) then
          Lbl := Copy(Lbl, Length(Raw) + 4, MaxInt);
        Cur := Raw + ' (' + Lbl + ')';
      end;
    end;
    S := ParamHelpText(PE.Info.Name, RowParam(Row),
      Math.IfThen(PE.SetKeys.IndexOf(RowParam(Row).Name) >= 0, 0, 1), Cur);
    if FLockedRows.Contains(Row) then
      S := LangLineNote(ComboLanguageCode(cbLanguage), EditorLineRiga) + #13#10#13#10 + S;
  end;
  if SameText(PE.Info.Name, 'Typography') and EditorTypoBlocked then
    S := LangTypographyNote(ComboLanguageCode(cbLanguage)) + #13#10#13#10 + S;
  memHelp.Text := S;
  memHelp.SelStart := 0;
  memHelp.SelLength := 0;
end;

// A value changed in the list: the box shows the new one.
procedure TPresetEditorForm.vleStringsChange(Sender : TObject);
begin
  if (FCurrent >= 0) and (FCurrent < FPlugins.Count) and
    (vle.Strings.Count = FRowParams.Count) then
    ShowParamHelp(vle.Row - 1);
end;

procedure TPresetEditorForm.vleSelectCell(Sender : TObject; ACol, ARow : Integer;
  var CanSelect : Boolean);
begin
  ShowParamHelp(ARow - 1);
  // Repaint the names: the selected one is highlighted (vleDrawCell).
  vle.Invalidate;
end;

// Fork: the name of the selected setting is highlighted, so the row the box
// explains is easy to see (only its value cell was, and only with the focus).
procedure TPresetEditorForm.vleDrawCell(Sender : TObject; ACol, ARow : Integer;
  Rect : TRect; State : TGridDrawState);
begin
  // Fork: a setting that follows the check of the language is greyed.
  if (ARow >= 1) and vle.Enabled and FLockedRows.Contains(ARow - 1) and
    not ((ACol = 0) and (ARow = vle.Row)) then
  begin
    vle.Canvas.Brush.Color := vle.Color;
    vle.Canvas.Font.Color := clGrayText;
    vle.Canvas.FillRect(Rect);
    vle.Canvas.TextRect(Rect, Rect.Left + 2, Rect.Top + 2, vle.Cells[ACol, ARow]);
    Exit;
  end;
  if (ACol <> 0) or (ARow < 1) or (ARow <> vle.Row) or not vle.Enabled then
    Exit;
  vle.Canvas.Brush.Color := clHighlight;
  vle.Canvas.Font.Color := clHighlightText;
  vle.Canvas.FillRect(Rect);
  vle.Canvas.TextRect(Rect, Rect.Left + 2, Rect.Top + 2, vle.Cells[0, ARow]);
end;

procedure TPresetEditorForm.CollectPlugin;
var PE : TPluginEdit;
    i : Integer;
begin
  if (FCurrent < 0) or (FCurrent >= FPlugins.Count) then
    Exit;
  PE := FPlugins[FCurrent];
  for i := 0 to FRowParams.Count - 1 do
    if i < vle.Strings.Count then
      PE.Values.Values[FRowParams[i]] := OptionValue(FRowOptions[i], vle.Cells[1, i + 1]);
end;

procedure TPresetEditorForm.PluginClick(Sender : TObject);
begin
  if (clbPlugins.ItemIndex >= 0) and (clbPlugins.ItemIndex < FShown.Count) and
    (FShown[clbPlugins.ItemIndex] >= 0) and (FShown[clbPlugins.ItemIndex] <> FCurrent) then
    ShowPlugin(FShown[clbPlugins.ItemIndex]);
end;

procedure TPresetEditorForm.PluginClickCheck(Sender : TObject);
var i, Riga : Integer;
    Typo : Boolean;
begin
  Typo := EditorTypoBlocked;
  Riga := EditorLineRiga;
  for i := 0 to FShown.Count - 1 do
    if FShown[i] >= 0 then
      FPlugins[FShown[i]].State := clbPlugins.State[i];
  // Fork: a check of the language ticked or unticked changes Typography and
  // Line.
  CollectPlugin;
  ApplyLanguageLocks;
  RefreshPluginStates;
  if (FCurrent < 0) or (FCurrent >= FPlugins.Count) then
    Exit;
  if (Typo <> EditorTypoBlocked) or (Riga <> EditorLineRiga) then
    ShowPlugin(FCurrent)
  else
  begin
    vle.Enabled := (FPlugins[FCurrent].State <> cbGrayed) and
      PluginLangOK(FPlugins[FCurrent].Info.Filename) and
      not (SameText(FPlugins[FCurrent].Info.Name, 'Typography') and EditorTypoBlocked);
    ShowParamHelp(vle.Row - 1);
  end;
end;

function TPresetEditorForm.Validate : string;
const
  WHAT : array[0..6] of string = ('Blank between subtitles', 'Minimum duration',
    'Maximum duration', 'Characters per second target', 'Scene change start',
    'Scene change stop', 'Scene change filter');
var Edits : array[0..6] of TEdit;
    i, V : Integer;
begin
  Result := '';
  if cbLanguage.ItemIndex < 0 then
    Exit('Choose the language of the preset (General tab): it is mandatory.');
  Edits[0] := edBlank;
  Edits[1] := edMinDur;
  Edits[2] := edMaxDur;
  Edits[3] := edCps;
  Edits[4] := edSCStart;
  Edits[5] := edSCStop;
  Edits[6] := edSCFilter;
  for i := 0 to High(Edits) do
    if (Trim(Edits[i].Text) <> '') and not (TryStrToInt(Trim(Edits[i].Text), V) and (V >= 0)) then
      Exit(WHAT[i] + ' (General tab): type a whole number, or leave it empty.');
  if rbValue.Checked and (ParseFloatRange(edRs.Text, -1, 5, 60) < 0) then
    Exit('Lengthening target: type a reading speed between 5 and 60 (for example 23).');
end;

procedure TPresetEditorForm.SaveTo(const Path : WideString);
var Ini : TIniFile;
    i, j, Idx : Integer;
    PE : TPluginEdit;
    Target : Double;

  procedure WriteInt(const Section, Key : string; E : TEdit);
  begin
    if Trim(E.Text) = '' then
      Ini.DeleteKey(Section, Key)
    else
      Ini.WriteInteger(Section, Key, StrToInt(Trim(E.Text)));
  end;

  procedure NearestSpiritIndex(T : Double);
  var k : Integer;
  begin
    Idx := 0;
    for k := 1 to High(SPIRIT_RS_TARGETS) do
      if Abs(SPIRIT_RS_TARGETS[k] - T) < Abs(SPIRIT_RS_TARGETS[Idx] - T) then
        Idx := k;
    Ini.WriteInteger('Misc', 'SpaceKeyRSTargetIndex', Idx);
  end;

begin
  CollectPlugin;
  ApplyLanguageLocks;
  Ini := TIniFile.Create(Path);
  try
    Ini.WriteString('Misc', 'TargetLanguage', ComboLanguageCode(cbLanguage));
    if cbDictionary.ItemIndex <= 0 then
      Ini.DeleteKey('General', 'Dictionary')
    else
      Ini.WriteString('General', 'Dictionary', cbDictionary.Text);
    WriteInt('Misc', 'SpaceKeyBlankBetweenSubtitles', edBlank);
    WriteInt('Misc', 'SpaceKeyMinimalDuration', edMinDur);
    WriteInt('Misc', 'MaximumSubtitleDuration', edMaxDur);
    WriteInt('Misc', 'SpaceKeyCPSTarget', edCps);
    if chkShowSC.State = cbGrayed then
      Ini.DeleteKey('WAVDisplay', 'ShowSceneChange')
    else
      Ini.WriteBool('WAVDisplay', 'ShowSceneChange', chkShowSC.Checked);
    WriteInt('WAVDisplay', 'SceneChangeStartOffset', edSCStart);
    WriteInt('WAVDisplay', 'SceneChangeStopOffset', edSCStop);
    WriteInt('WAVDisplay', 'SceneChangeFilterOffset', edSCFilter);

    if rbNone.Checked then
    begin
      Ini.DeleteKey('Misc', 'RsTargetMode');
      Ini.DeleteKey('Misc', 'RsTargetValue');
      Ini.DeleteKey('Misc', 'RsTargetLevel');
      Ini.DeleteKey('Misc', 'SpaceKeyRSTargetIndex');
    end
    else if rbValue.Checked then
    begin
      Target := ParseFloatRange(edRs.Text, 23, 5, 60);
      WriteRsTargetKeys(Ini, 'Misc', 0, Target, Max(0, cbLevel.ItemIndex));
      // Spirit's key too, so Spirit / Enhanced builds get a close target.
      NearestSpiritIndex(Target);
    end
    else
    begin
      WriteRsTargetKeys(Ini, 'Misc', 1, ParseFloatRange(edRs.Text, 23, 5, 60), Max(0, cbLevel.ItemIndex));
      NearestSpiritIndex(RS_LEVEL_TARGETS[Max(0, cbLevel.ItemIndex)]);
    end;

    for i := 0 to FPlugins.Count - 1 do
    begin
      PE := FPlugins[i];
      if PE.State = cbGrayed then
      begin
        // Set before, "not set" now: the preset no longer sets this check.
        if PE.OrigState <> cbGrayed then
          Ini.EraseSection(PE.Info.Name);
        Continue;
      end;
      Ini.WriteBool(PE.Info.Name, 'Enabled', PE.State = cbChecked);
      // FIX: every setting of a check was written, also those the source
      // preset left unset: a preset made "from SW2_US_FR" then held the
      // app's current values for them (maybe from another preset). Only the
      // settings the source sets, and those changed here, are written.
      for j := 0 to PE.Values.Count - 1 do
        if (PE.SetKeys.IndexOf(PE.Values.Names[j]) >= 0) or
          (PE.Values.ValueFromIndex[j] <> PE.OrigValues.Values[PE.Values.Names[j]]) then
          Ini.WriteString(PE.Info.Name, PE.Values.Names[j], PE.Values.ValueFromIndex[j]);
    end;
  finally
    Ini.Free;
  end;
end;

function TPresetEditorForm.Execute : Boolean;
var Err : string;
begin
  Result := False;
  repeat
    if ShowModal <> mrOk then
      Exit;
    Err := Validate;
    if Err <> '' then
      ShowError(Err);
  until Err = '';
  if not SameText(FSource, FDest) then
  begin
    ForceDirectories(ExtractFilePath(FDest));
    if not CopyFile(PChar(String(FSource)), PChar(String(FDest)), True) then
    begin
      ShowError('Could not write ' + FDest + ': ' + SysErrorMessage(GetLastError));
      Exit;
    end;
  end;
  SaveTo(FDest);
  Result := True;
end;

// Creates (Source <> Dest) or changes (Source = Dest) a preset with the
// editor. True when saved.
function EditPreset(const Title, Source, Dest : WideString; const Lang : String) : Boolean;
var F : TPresetEditorForm;
begin
  F := TPresetEditorForm.CreateEditor(Title, Source, Dest, Lang);
  try
    Result := F.Execute;
  finally
    F.Free;
  end;
end;

//------------------------------------------------------------------------------
// Manager

type
  TPresetManagerForm = class(TForm)
  private
    lv : TListView;
    btnNew, btnDuplicate, btnEdit, btnDelete, btnImport, btnExport, btnUse : TButton;
    procedure Refill(const SelectName : string);
    function SelectedName : string;
    procedure UpdateButtons;
    procedure CreateFrom(const Title : string; AllowTemplate : Boolean; const Template : string);
    procedure lvSelectItem(Sender : TObject; Item : TListItem; Selected : Boolean);
    procedure lvDblClick(Sender : TObject);
    procedure NewClick(Sender : TObject);
    procedure DuplicateClick(Sender : TObject);
    procedure EditClick(Sender : TObject);
    procedure DeleteClick(Sender : TObject);
    procedure ImportClick(Sender : TObject);
    procedure ExportClick(Sender : TObject);
    procedure UseClick(Sender : TObject);
  public
    constructor CreateManager;
  end;

constructor TPresetManagerForm.CreateManager;
var Col : TListColumn;
    Y : Integer;
begin
  inherited CreateNew(Application);
  Caption := 'Presets';
  BorderStyle := bsDialog;
  Position := poMainFormCenter;
  ClientWidth := 660;
  ClientHeight := 430;
  lv := TListView.Create(Self);
  lv.Parent := Self;
  lv.SetBounds(8, 8, 500, 360);
  lv.ViewStyle := vsReport;
  lv.ReadOnly := True;
  lv.RowSelect := True;
  lv.HideSelection := False;
  Col := lv.Columns.Add;
  Col.Caption := 'Preset';
  Col.Width := 200;
  Col := lv.Columns.Add;
  Col.Caption := 'Language';
  Col.Width := 120;
  Col := lv.Columns.Add;
  Col.Caption := 'Kind';
  Col.Width := 150;
  lv.OnSelectItem := lvSelectItem;
  lv.OnDblClick := lvDblClick;
  Y := 8;
  btnUse := AddButton(Self, 516, Y, 136, 'Use for this project', mrNone, UseClick);
  Inc(Y, 40);
  btnNew := AddButton(Self, 516, Y, 136, 'New...', mrNone, NewClick);
  Inc(Y, 30);
  btnDuplicate := AddButton(Self, 516, Y, 136, 'Duplicate...', mrNone, DuplicateClick);
  Inc(Y, 30);
  btnEdit := AddButton(Self, 516, Y, 136, 'Edit...', mrNone, EditClick);
  Inc(Y, 30);
  btnDelete := AddButton(Self, 516, Y, 136, 'Delete', mrNone, DeleteClick);
  Inc(Y, 40);
  btnImport := AddButton(Self, 516, Y, 136, 'Import...', mrNone, ImportClick);
  Inc(Y, 30);
  btnExport := AddButton(Self, 516, Y, 136, 'Export...', mrNone, ExportClick);
  AddButton(Self, 516, 343, 136, 'Close', mrCancel, nil).Cancel := True;
  AddNote(Self, 8, 374, 644, 52,
    'Built-in presets can''t be changed or deleted: duplicate one to make your own. ' +
    'Your presets are stored in ' + UserPresetsPath + '. Import and export use the .ini ' +
    'format of VSS, Spirit and Enhanced.');
  Refill(MainForm.ConfigObject.PresetFile);
end;

procedure TPresetManagerForm.Refill(const SelectName : string);
var Names : TStringList;
    i : Integer;
    Item : TListItem;
    Kind : string;
begin
  Names := TStringList.Create;
  lv.Items.BeginUpdate;
  try
    lv.Items.Clear;
    ListPresetNames(Names);
    for i := 0 to Names.Count - 1 do
    begin
      Item := lv.Items.Add;
      Item.Caption := Names[i];
      Item.SubItems.Add(LanguageName(PresetLanguageOf(PresetFilePath(Names[i]))));
      if IsBuiltInPreset(Names[i]) then
        Kind := 'Built-in'
      else
        Kind := 'Yours';
      if SameText(Names[i], MainForm.ConfigObject.PresetFile) then
        Kind := Kind + ', active';
      Item.SubItems.Add(Kind);
      if SameText(Names[i], SelectName) then
      begin
        Item.Selected := True;
        Item.Focused := True;
        Item.MakeVisible(False);
      end;
    end;
  finally
    lv.Items.EndUpdate;
    Names.Free;
  end;
  UpdateButtons;
end;

function TPresetManagerForm.SelectedName : string;
begin
  if Assigned(lv.Selected) then
    Result := lv.Selected.Caption
  else
    Result := '';
end;

procedure TPresetManagerForm.UpdateButtons;
var Sel : Boolean;
begin
  Sel := SelectedName <> '';
  btnUse.Enabled := Sel;
  btnDuplicate.Enabled := Sel;
  btnEdit.Enabled := Sel;
  btnExport.Enabled := Sel;
  btnDelete.Enabled := Sel and not IsBuiltInPreset(SelectedName);
end;

procedure TPresetManagerForm.lvSelectItem(Sender : TObject; Item : TListItem; Selected : Boolean);
begin
  UpdateButtons;
end;

procedure TPresetManagerForm.lvDblClick(Sender : TObject);
begin
  if SelectedName <> '' then
    EditClick(nil);
end;

procedure TPresetManagerForm.CreateFrom(const Title : string; AllowTemplate : Boolean;
  const Template : string);
var Tpl, Name, Lang, Source, TempFile : String;
begin
  Tpl := Template;
  Name := '';
  if (Tpl <> '') and (Tpl <> CURRENT_SETTINGS) then
    Lang := PresetLanguageOf(PresetFilePath(Tpl))
  else
    Lang := UpperCase(MainForm.CurrentLanguage);
  if not AskNewPreset(Title, AllowTemplate, Tpl, Name, Lang) then
    Exit;
  TempFile := '';
  if Tpl = CURRENT_SETTINGS then
  begin
    TempFile := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
      'vss_preset_' + IntToStr(GetTickCount) + '.ini';
    WriteCurrentSettings(TempFile, Lang);
    Source := TempFile;
  end
  else
    Source := PresetFilePath(Tpl);
  try
    if EditPreset('New preset: ' + Name, Source, UserPresetsPath + Name, Lang) then
    begin
      MainForm.PresetsChanged('');
      Refill(Name);
    end;
  finally
    if TempFile <> '' then
      DeleteFile(TempFile);
  end;
end;

procedure TPresetManagerForm.NewClick(Sender : TObject);
var Tpl : string;
begin
  Tpl := SelectedName;
  if Tpl = '' then
    Tpl := CURRENT_SETTINGS;
  CreateFrom('New preset', True, Tpl);
end;

procedure TPresetManagerForm.DuplicateClick(Sender : TObject);
begin
  if SelectedName <> '' then
    CreateFrom('Duplicate ' + SelectedName, False, SelectedName);
end;

procedure TPresetManagerForm.EditClick(Sender : TObject);
var Name, Path, Lang : string;
begin
  Name := SelectedName;
  if Name = '' then
    Exit;
  if IsBuiltInPreset(Name) then
  begin
    if MessageDlg(Name + ' comes with the program and can''t be changed.' + #13#10 +
      'Make your own copy of it?', mtInformation, [mbYes, mbNo], 0) = mrYes then
      DuplicateClick(nil);
    Exit;
  end;
  Path := PresetFilePath(Name);
  Lang := PresetLanguageOf(Path);
  if EditPreset('Edit preset: ' + Name, Path, Path, Lang) then
  begin
    MainForm.PresetsChanged(Name);
    Refill(Name);
  end;
end;

procedure TPresetManagerForm.DeleteClick(Sender : TObject);
var Name, Path : string;
    Op : TSHFileOpStruct;
begin
  Name := SelectedName;
  if (Name = '') or IsBuiltInPreset(Name) then
    Exit;
  Path := PresetFilePath(Name);
  if MessageDlg('Delete the preset ' + Name + '?' + #13#10 +
    'It goes to the Recycle Bin.', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  FillChar(Op, SizeOf(Op), 0);
  Op.Wnd := Handle;
  Op.wFunc := FO_DELETE;
  Op.pFrom := PChar(Path + #0);
  Op.fFlags := FOF_ALLOWUNDO or FOF_NOCONFIRMATION or FOF_SILENT;
  if (SHFileOperation(Op) <> 0) or FileExists(Path) then
  begin
    ShowError('Could not delete ' + Path + '.');
    Exit;
  end;
  if SameText(Name, MainForm.ConfigObject.PresetFile) then
    MainForm.NoActivePreset;
  MainForm.PresetsChanged('');
  Refill('');
end;

procedure TPresetManagerForm.ImportClick(Sender : TObject);
var OD : TOpenDialog;
    Src, Name : string;
begin
  OD := TOpenDialog.Create(nil);
  try
    OD.Title := 'Import a preset';
    OD.Filter := 'Presets (*.ini)|*.ini|All files (*.*)|*.*';
    OD.Options := OD.Options + [ofFileMustExist];
    if not OD.Execute then
      Exit;
    Src := OD.FileName;
  finally
    OD.Free;
  end;
  Name := ImportPreset(Src, '');
  if Name <> '' then
    Refill(Name);
end;

// Fork: export for this version, or for VSS 2 / Enhanced (their old checks
// written back from Spirit's, see AddOldChecks). mrNone: cancelled.
function AskExportKind(const Name : string) : Integer;
var F : TForm;
begin
  F := NewDialog('Export ' + Name, 470, 120);
  try
    AddNote(F, 12, 12, 446, 60, 'Export for this version (the file as it is), or for ' +
      'VSS 2 / VSS Enhanced: the checks they use instead of Line, Tag and Scene change are ' +
      'added, set from those of the preset.');
    AddButton(F, 12, 84, 150, 'For this version', mrYes, nil).Default := True;
    AddButton(F, 170, 84, 190, 'For VSS 2 / Enhanced', mrNo, nil);
    AddButton(F, 368, 84, 90, 'Cancel', mrCancel, nil).Cancel := True;
    Result := F.ShowModal;
    if Result = mrCancel then
      Result := mrNone;
  finally
    F.Free;
  end;
end;

procedure TPresetManagerForm.ExportClick(Sender : TObject);
var SD : TSaveDialog;
    Name : string;
    Mem : TMemIniFile;
    Ini : TIniFile;
    Report : TStringList;
    ForVss2 : Boolean;
    Kind : Integer;
begin
  Name := SelectedName;
  if Name = '' then
    Exit;
  Kind := AskExportKind(Name);
  if Kind = mrNone then
    Exit;
  ForVss2 := Kind = mrNo;
  if ForVss2 then
  begin
    Report := TStringList.Create;
    Mem := TMemIniFile.Create(String(PresetFilePath(Name)));
    try
      AddOldChecks(Mem, Report);
      if not ConfirmChanges('Export ' + Name + ' for VSS 2 / Enhanced',
        'The exported file gets the settings of VSS 2 / Enhanced that this version ' +
        'does differently, set from those of the preset:' + #13#10#13#10 +
        IfThen(Report.Count > 0, Report.Text, '(this preset sets none of them: nothing ' +
        'to add)' + #13#10),
        'Made for VSS 2.0 and VSS Enhanced 1.2.33 as they are today: it is not ' +
        'guaranteed to keep working if they change.' + #13#10#13#10 +
        'Everything else of the preset is kept as it is; VSS 2 and Enhanced skip the ' +
        'settings they don''t know.', 'Export') then
        Exit;
    finally
      Mem.Free;
      Report.Free;
    end;
  end;
  SD := TSaveDialog.Create(nil);
  try
    SD.Title := 'Export ' + Name;
    SD.Filter := 'Presets (*.ini)|*.ini';
    SD.DefaultExt := 'ini';
    if ForVss2 then
      SD.FileName := ChangeFileExt(Name, '') + ' (VSS 2 - Enhanced).ini'
    else
      SD.FileName := Name;
    SD.Options := SD.Options + [ofOverwritePrompt];
    if not SD.Execute then
      Exit;
    if SameText(ExpandFileName(SD.FileName), ExpandFileName(PresetFilePath(Name))) then
      Exit;
    Report := TStringList.Create;
    try
      if not CopyFile(PChar(String(PresetFilePath(Name))), PChar(SD.FileName), False) then
      begin
        ShowError('Could not write ' + SD.FileName + ': ' + SysErrorMessage(GetLastError));
        Exit;
      end;
      if ForVss2 then
      begin
        Ini := TIniFile.Create(SD.FileName);
        try
          AddOldChecks(Ini, Report);
        finally
          Ini.Free;
        end;
      end;
    finally
      Report.Free;
    end;
  finally
    SD.Free;
  end;
end;

procedure TPresetManagerForm.UseClick(Sender : TObject);
begin
  if SelectedName = '' then
    Exit;
  MainForm.UsePreset(SelectedName);
  Refill(SelectedName);
end;

procedure ShowPresetManager;
var F : TPresetManagerForm;
begin
  F := TPresetManagerForm.CreateManager;
  try
    F.ShowModal;
  finally
    F.Free;
  end;
end;

end.
