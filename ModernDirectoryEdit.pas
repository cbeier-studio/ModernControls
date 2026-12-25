unit ModernDirectoryEdit;

{$mode objfpc}{$H+}

interface

uses Classes, Dialogs, EditBtn, ModernEditButton, ModernButton;

type
  TModernDirectoryEdit = class(TModernEditButton)
  private
    FDialogTitle, FRootDir: string;
    FDialogOptions: TOpenOptions;
    FDialogOptionsEx: TOpenOptionsEx;
    FShowHidden, FRunning: Boolean;
    FOnAcceptDirectory: TAcceptFileNameEvent;
    function GetDirectory: string;
    procedure SetDirectory(const Value: string);
  protected
    function CreateButton: TModernButton; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure RunDialog; virtual;
  published
    property DirectInput: Boolean read GetDirectInput write SetDirectInput default True;
    property Directory: string read GetDirectory write SetDirectory stored False;
    property RootDir: string read FRootDir write FRootDir;
    property DialogOptionsEx: TOpenOptionsEx read FDialogOptionsEx write FDialogOptionsEx default [];
    property DialogTitle: string read FDialogTitle write FDialogTitle;
    property DialogOptions: TOpenOptions read FDialogOptions write FDialogOptions default DefaultOpenDialogOptions;
    property ShowHidden: Boolean read FShowHidden write FShowHidden default False;
    property OnAcceptDirectory: TAcceptFileNameEvent read FOnAcceptDirectory write FOnAcceptDirectory;
  end;

implementation

uses SysUtils, ModernComponentGuard;

type
  TDirectoryPickerButton = class(TModernEditEmbeddedButton)
  protected
    procedure Activate; override;
  end;

procedure TDirectoryPickerButton.Activate;
var
  Guard: TModernComponentGuard;
begin
  Guard := TModernComponentGuard.Create(Owner);
  try
    inherited Activate;
    if Guard.Target <> nil then TModernDirectoryEdit(Guard.Target).RunDialog;
  finally
    Guard.Free;
  end;
end;

constructor TModernDirectoryEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDialogOptions := DefaultOpenDialogOptions;
end;

function TModernDirectoryEdit.CreateButton: TModernButton;
begin
  Result := TDirectoryPickerButton.Create(Self);
end;

function TModernDirectoryEdit.GetDirectory: string;
begin
  Result := Text;
end;

procedure TModernDirectoryEdit.SetDirectory(const Value: string);
begin
  Text := Value;
end;

procedure TModernDirectoryEdit.RunDialog;
var
  Dialog: TSelectDirectoryDialog;
  Guard: TModernComponentGuard;
  Candidate: string;
begin
  if FRunning or ReadOnly or not IsEnabled or
    (ComponentState * [csLoading, csDesigning, csDestroying] <> []) then Exit;
  Dialog := TSelectDirectoryDialog.Create(nil);
  Guard := TModernComponentGuard.Create(Self);
  FRunning := True;
  try
    Dialog.Options := DialogOptions;
    Dialog.OptionsEx := DialogOptionsEx;
    if ShowHidden then Dialog.Options := Dialog.Options + [ofForceShowHidden];
    if DialogTitle <> '' then Dialog.Title := DialogTitle;
    Dialog.InitialDir := RootDir;
    if DirectoryExists(Directory) then Dialog.InitialDir := Directory
    else Dialog.FileName := Directory;
    if not Dialog.Execute or (Guard.Target = nil) then Exit;
    Candidate := Dialog.FileName;
    if Assigned(FOnAcceptDirectory) then FOnAcceptDirectory(Self, Candidate);
    if (Guard.Target <> nil) and (Candidate <> '') then Directory := Candidate;
  finally
    if Guard.Target <> nil then FRunning := False;
    Guard.Free;
    Dialog.Free;
  end;
end;

end.
