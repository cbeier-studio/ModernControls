unit ModernFileNameEdit;

{$mode objfpc}{$H+}

interface

uses Classes, Dialogs, EditBtn, ModernEditButton, ModernButton;

type
  TModernFileNameEdit = class(TModernEditButton)
  private
    FDialogKind: TDialogKind;
    FDialogOptions: TOpenOptions;
    FDialogOptionsEx: TOpenOptionsEx;
    FDialogTitle, FInitialDir, FFilter, FDefaultExt: string;
    FFilterIndex: Integer;
    FDialogFiles: TStringList;
    FOnAcceptFileName: TAcceptFileNameEvent;
    FRunning: Boolean;
    function GetFileName: string;
    procedure SetFileName(const Value: string);
    function GetDialogFiles: TStrings;
  protected
    function CreateButton: TModernButton; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure RunDialog; virtual;
    property DialogFiles: TStrings read GetDialogFiles;
  published
    property DirectInput: Boolean read GetDirectInput write SetDirectInput default True;
    property FileName: string read GetFileName write SetFileName stored False;
    property DialogKind: TDialogKind read FDialogKind write FDialogKind default dkOpen;
    property DialogOptions: TOpenOptions read FDialogOptions write FDialogOptions default DefaultOpenDialogOptions;
    property DialogOptionsEx: TOpenOptionsEx read FDialogOptionsEx write FDialogOptionsEx default [];
    property DialogTitle: string read FDialogTitle write FDialogTitle;
    property InitialDir: string read FInitialDir write FInitialDir;
    property Filter: string read FFilter write FFilter;
    property FilterIndex: Integer read FFilterIndex write FFilterIndex default 1;
    property DefaultExt: string read FDefaultExt write FDefaultExt;
    property OnAcceptFileName: TAcceptFileNameEvent read FOnAcceptFileName write FOnAcceptFileName;
  end;

implementation

uses SysUtils, ExtDlgs, ModernComponentGuard;

type
  TFilePickerButton = class(TModernEditEmbeddedButton)
  protected
    procedure Activate; override;
  end;

procedure TFilePickerButton.Activate;
var
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Owner);
  try
    inherited Activate;
    if Guard.Target <> nil then TModernFileNameEdit(Guard.Target).RunDialog;
  finally
    Guard.Free;
  end;
end;

constructor TModernFileNameEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDialogOptions := DefaultOpenDialogOptions;
  FFilterIndex := 1;
  FDialogFiles := TStringList.Create;
end;

destructor TModernFileNameEdit.Destroy;
begin
  FDialogFiles.Free;
  inherited Destroy;
end;

function TModernFileNameEdit.CreateButton: TModernButton;
begin
  Result := TFilePickerButton.Create(Self);
end;

function TModernFileNameEdit.GetFileName: string;
begin
  Result := Text;
end;

procedure TModernFileNameEdit.SetFileName(const Value: string);
begin
  Text := Value;
end;

function TModernFileNameEdit.GetDialogFiles: TStrings;
begin
  Result := FDialogFiles;
end;

procedure TModernFileNameEdit.RunDialog;
var
  Dialog: TOpenDialog;
  Guard: TModernComponentGuard;
  Candidate: string;
begin
  if FRunning or ReadOnly or not IsEnabled or
    (ComponentState * [csLoading, csDesigning, csDestroying] <> []) then Exit;
  case FDialogKind of
    dkSave: Dialog := TSaveDialog.Create(nil);
    dkPictureOpen: Dialog := TOpenPictureDialog.Create(nil);
    dkPictureSave: Dialog := TSavePictureDialog.Create(nil);
    else Dialog := TOpenDialog.Create(nil);
  end;
  Guard := TModernComponentGuard.Create(Self);
  FRunning := True;
  try
    Dialog.Options := DialogOptions;
    Dialog.OptionsEx := DialogOptionsEx;
    if DialogTitle <> '' then Dialog.Title := DialogTitle;
    if Filter <> '' then Dialog.Filter := Filter;
    Dialog.FilterIndex := FilterIndex;
    Dialog.InitialDir := InitialDir;
    Dialog.DefaultExt := DefaultExt;
    if DirectoryExists(ExtractFilePath(FileName)) then Dialog.FileName := FileName
    else Dialog.FileName := ExtractFileName(FileName);
    if not Dialog.Execute or (Guard.Target = nil) then Exit;
    Candidate := Dialog.FileName;
    if Assigned(FOnAcceptFileName) then FOnAcceptFileName(Self, Candidate);
    if (Guard.Target = nil) or (Candidate = '') then Exit;
    FDialogFiles.Assign(Dialog.Files);
    FFilterIndex := Dialog.FilterIndex;
    FileName := Candidate;
  finally
    if Guard.Target <> nil then FRunning := False;
    Guard.Free;
    Dialog.Free;
  end;
end;

end.
