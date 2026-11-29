// -----------------------------------------------------------------------------
//  VisualSubSync
// -----------------------------------------------------------------------------
//  Copyright (C) 2003-2009 Christophe Paris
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
// VisualSubSync_Baguette: the fork's name and origins (VSS 2, Spirit), no
// donate button (it was for VSS 2's maintainers), every contributor
// (Spirit and the plugin authors added), lines no longer cut.
// -----------------------------------------------------------------------------

unit AboutFormUnit;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, TntCompatUnit, ExtCtrls;

type
  TAboutForm = class(TForm)
    TntLabel1: TTntLabel;
    Bevel1: TBevel;
    bttOk: TTntButton;
    TntLabel2: TTntLabel;
    LabelVersion: TTntLabel;
    Bevel2: TBevel;
    TntLabel4: TTntLabel;
    lblVTV: TTntLabel;
    TntLabel6: TTntLabel;
    lblJS: TTntLabel;
    TntLabel8: TTntLabel;
    TntLabel5: TTntLabel;
    TntLabelFansubbers: TTntLabel;
    TntLabelItaliansubs: TTntLabel;
    TntLabelCredits: TTntLabel;
    TntLabelContributors: TTntLabel;
    TntLabel10: TTntLabel;
    TntLabel12: TTntLabel;
    TntLabel14: TTntLabel;
    TntLabel15: TTntLabel;
    TntLabel16: TTntLabel;
    TntLabel18: TTntLabel;
    TntLabel19: TTntLabel;
    TntLabel7: TTntLabel;
    TntLabelSpirit: TTntLabel;
    TntLabelPlugins: TTntLabel;
    procedure bttOkClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure TntLabel1Click(Sender: TObject);
    procedure TntLabelFansubbersClick(Sender: TObject);
    procedure panelCrashTestClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
    procedure FitWidth;
  public
    { Public declarations }
  end;


implementation

uses ShellAPI, Math, MiscToolsUnit, GlobalUnit, js15decl, VirtualTrees, VirtualTrees.Types;

{$R *.dfm}

procedure TAboutForm.bttOkClick(Sender: TObject);
begin
  ModalResult := mrOK;
end;

procedure TAboutForm.FormCreate(Sender: TObject);
begin
  // FIX: was using the padded VersionString ("2.0.0.02"), same bug already
  // fixed in the window title - use the clean DisplayVersionString instead
  // ("2.0.0.2"). VersionString itself stays as-is elsewhere, the
  // update-checker needs the padded form.
  LabelVersion.Caption := 'Version : ' + AppVersionText;
  lblVTV.Hint := 'Virtual TreeView';
  lblVTV.ShowHint := True;
  lblJS.Hint := JS_GetImplementationVersion;
  lblJS.ShowHint := True;
  FitWidth;
end;

// FIX: some lines were cut on the right (component list, Italiansubs
// line): every left-aligned line now takes the width of its text, and the
// window, its separators, centred titles and OK button follow the longest.
procedure TAboutForm.FitWidth;
var i, W : Integer;
begin
  W := ClientWidth;
  for i := 0 to ControlCount - 1 do
    if (Controls[i] is TLabel) and (TLabel(Controls[i]).Alignment = taLeftJustify) then
    begin
      TLabel(Controls[i]).AutoSize := True;
      W := Max(W, Controls[i].Left + Controls[i].Width + Controls[i].Left);
    end;
  TntLabel1.Width := W;
  TntLabelFansubbers.Width := W;
  Bevel1.Width := W;
  Bevel2.Width := W;
  bttOk.Width := W - 2 * bttOk.Left;
end;

procedure TAboutForm.TntLabel1Click(Sender: TObject);
var s : string;
begin
  if Sender = TntLabel1 then
  	s := 'https://github.com/ChippedW/VisualSubSync_Baguette'
  else
    s := TTntLabel(Sender).Caption;
  ShellExecute(Handle, 'open', PChar(s), '', '', SW_SHOWNORMAL);
end;

procedure TAboutForm.TntLabelFansubbersClick(Sender: TObject);
begin
  ShellExecute(Handle, 'open', PChar('https://www.fansubbers.gr'), '', '', SW_SHOWNORMAL);
end;

procedure TAboutForm.panelCrashTestClick(Sender: TObject);
var DummyPointer : PInteger;
begin
  // To test the exception hook
  DummyPointer := nil;
  DummyPointer^ := 0;
end;

procedure TAboutForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) then
  begin
    Close;
  end;
end;

end.
