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
//
// Split subtitle (equal number of lines).
//
// This form only collects and validates the user's input (number of parts,
// base filename). The actual splitting/selection/saving logic lives in
// main.pas (TMainForm.MenuItemSplitSubtitleClick), following the same
// pattern already used by TDelayForm: the dialog hands back plain values,
// the main form does the work using the existing vtvSubsList selection
// mechanism and SaveSubtitles (so every already-supported output format is
// reused as-is, nothing is reimplemented here).
//
// ENCODING NOTE: this source file carries no UTF-8 BOM (matching every
// other unit in the project), so a plain UTF-8 Greek literal typed directly
// in code would get read back as the wrong codepage - exactly the mojibake
// seen in the "Split subtitle" dialog before this fix. Every Greek string
// below is therefore written as a WideString constant built from #NNN
// Unicode code-point escapes, which compiles correctly no matter what
// codepage the compiler assumes for the file's raw bytes. If you need to
// add more Greek text later, generate the #NNN form rather than typing
// Greek directly into this file.
//
unit SplitSubtitleFormUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, TntCompatUnit;

type
  TSplitSubtitleForm = class(TForm)
    lblInfo: TTntLabel;
    lblNumParts: TTntLabel;
    edNumParts: TTntEdit;
    lblBaseName: TTntLabel;
    edBaseName: TTntEdit;
    lblPreview: TTntLabel;
    bttSplit: TTntButton;
    bttCancel: TTntButton;
    procedure FormShow(Sender: TObject);
    procedure edNumPartsChange(Sender: TObject);
    procedure edBaseNameChange(Sender: TObject);
    procedure bttSplitClick(Sender: TObject);
    procedure bttCancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    { Private declarations }
    FTotalSubtitles : Integer;
    FExt : WideString;
    procedure UpdatePreview;
    function SanitizeFileNamePart(const S : WideString) : WideString;
  public
    { Public declarations }
    // ATotalSubtitles: total subtitle count in the currently loaded file
    //   (used only to validate that NumParts stays <= subtitle count).
    // ADefaultNumParts: number of parts to pre-fill the field with - main.pas
    //   passes in whatever was used last time (persisted in the .ini),
    //   already clamped to ATotalSubtitles, so it's always a valid, ready-
    //   to-go value.
    // ADefaultBaseName: pre-filled, editable "base" filename (without
    //   extension) - defaults to the current subtitle filename, but the
    //   user is free to type any other name.
    // AExt: current subtitle file extension (e.g. '.srt'), shown in the
    //   preview and used unchanged for every part, since parts are always
    //   saved in the same format as the currently loaded file.
    procedure Initialize(ATotalSubtitles, ADefaultNumParts : Integer; ADefaultBaseName, AExt : WideString);
    function GetNumParts : Integer;
    function GetBaseName : WideString;
  end;

var
  SplitSubtitleForm: TSplitSubtitleForm;

implementation

{$R *.dfm}

const
  // 'Σύνολο υποτίτλων στο αρχείο: '
  S_Total : WideString = #931#973#957#959#955#959' '#965#960#959#964#943#964#955#969#957' '#963#964#959' '#945#961#967#949#943#959': ';
  // 'Ο αριθμός τμημάτων δεν μπορεί να είναι μεγαλύτερος από τον αριθμό υποτίτλων ('
  S_TooManyParts1 : WideString = #927' '#945#961#953#952#956#972#962' '#964#956#951#956#940#964#969#957' '#948#949#957' '#956#960#959#961#949#943' '#957#945' '#949#943#957#945#953' '#956#949#947#945#955#973#964#949#961#959#962' '#945#960#972' '#964#959#957' '#945#961#953#952#956#972' '#965#960#959#964#943#964#955#969#957' (';
  // ').'
  S_TooManyParts2 : WideString = ').';
  // 'π.χ.: '
  S_Example : WideString = #960'.'#967'.: ';
  // '  (και '
  S_AndMore1 : WideString = '  ('#954#945#953' ';
  // ' ακόμα αρχεία)'
  S_AndMore2 : WideString = ' '#945#954#972#956#945' '#945#961#967#949#943#945')';

{ TSplitSubtitleForm }

procedure TSplitSubtitleForm.Initialize(ATotalSubtitles, ADefaultNumParts: Integer;
  ADefaultBaseName, AExt: WideString);
begin
  FTotalSubtitles := ATotalSubtitles;
  FExt := AExt;
  lblInfo.Caption := S_Total + IntToStr(ATotalSubtitles);
  edNumParts.Text := IntToStr(ADefaultNumParts);
  edBaseName.Text := ADefaultBaseName;
  UpdatePreview;
end;

function TSplitSubtitleForm.GetNumParts: Integer;
begin
  Result := StrToIntDef(Trim(edNumParts.Text), 0);
end;

function TSplitSubtitleForm.GetBaseName: WideString;
begin
  Result := SanitizeFileNamePart(Trim(edBaseName.Text));
end;

// Replaces characters that are illegal in Windows filenames with '_', so a
// stray ':' or '?' typed into the base name can't produce a bad path when
// we build "<dir>\<basename>_<NN><ext>" later in main.pas.
function TSplitSubtitleForm.SanitizeFileNamePart(const S: WideString): WideString;
const
  InvalidChars : array[0..8] of WideChar = ('\','/',':','*','?','"','<','>','|');
var
  i, j : Integer;
  Bad : Boolean;
begin
  Result := S;
  for i := 1 to Length(Result) do
  begin
    Bad := False;
    for j := Low(InvalidChars) to High(InvalidChars) do
      if Result[i] = InvalidChars[j] then
      begin
        Bad := True;
        Break;
      end;
    if Bad then Result[i] := '_';
  end;
end;

// Live preview + validation: keeps "Split!" disabled until NumParts and
// BaseName are both usable, so main.pas never has to re-validate.
procedure TSplitSubtitleForm.UpdatePreview;
var
  N, PadLen : Integer;
  BaseNm, PartStr, Sample : WideString;
begin
  N := GetNumParts;
  BaseNm := GetBaseName;

  if (N < 1) or (BaseNm = '') then
  begin
    lblPreview.Caption := '';
    bttSplit.Enabled := False;
    Exit;
  end;

  if N > FTotalSubtitles then
  begin
    lblPreview.Caption := S_TooManyParts1 + IntToStr(FTotalSubtitles) + S_TooManyParts2;
    bttSplit.Enabled := False;
    Exit;
  end;

  bttSplit.Enabled := True;
  PadLen := Length(IntToStr(N));
  PartStr := '1';
  while Length(PartStr) < PadLen do
    PartStr := '0' + PartStr;
  Sample := PartStr + '. ' + BaseNm + FExt;
  if N > 1 then
    lblPreview.Caption := S_Example + Sample + S_AndMore1 + IntToStr(N - 1) + S_AndMore2
  else
    lblPreview.Caption := S_Example + Sample;
end;

procedure TSplitSubtitleForm.edNumPartsChange(Sender: TObject);
begin
  UpdatePreview;
end;

procedure TSplitSubtitleForm.edBaseNameChange(Sender: TObject);
begin
  UpdatePreview;
end;

procedure TSplitSubtitleForm.FormShow(Sender: TObject);
begin
  edNumParts.SetFocus;
  edNumParts.SelectAll;
end;

procedure TSplitSubtitleForm.bttSplitClick(Sender: TObject);
begin
  if not bttSplit.Enabled then Exit;
  ModalResult := mrOk;
end;

procedure TSplitSubtitleForm.bttCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TSplitSubtitleForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    ModalResult := mrCancel;
end;

end.
