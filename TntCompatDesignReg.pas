unit TntCompatDesignReg;

// Design-time registration for the TTnt* compatibility classes defined in
// TntCompatUnit.pas. TntCompatUnit's own RegisterClasses call only teaches
// the *runtime* .dfm-streaming system how to find these classes by name
// (which is why the compiled app already runs fine) - it does nothing for
// the IDE's Form Designer, which needs a proper installed design-time
// package with a Register procedure to recognise these class names when
// opening a form visually. This unit exists purely to provide that.

interface

procedure Register;

implementation

uses
  Classes, TntCompatUnit;

procedure Register;
begin
  RegisterComponents('VSS Tnt Compat', [
    TTntButton, TTntCheckBox, TTntComboBox, TTntEdit, TTntLabel, TTntPanel,
    TTntRichEdit, TTntSpeedButton, TTntSplitter, TTntTrackBar, TTntUpDown,
    TTntMainMenu, TTntMenuItem, TTntPopupMenu, TTntOpenDialog, TTntSaveDialog,
    TTntActionList, TTntAction, TTntEditCut, TTntEditDelete, TTntEditSelectAll,
    TTntBevel, TTntCheckListBox, TTntGroupBox, TTntListBox, TTntListView,
    TTntMemo, TTntPageControl, TTntProgressBar, TTntRadioButton, TTntRadioGroup,
    TTntShape, TTntStaticText, TTntStatusBar, TTntTabSheet, TTntForm
  ]);
end;

end.
