{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit moderncontrols;

{$warn 5023 off : no warning about unused units}
interface

uses
  ModernControlsReg, LazarusPackageIntf;

implementation

procedure Register;
begin
  RegisterUnit('ModernControlsReg', @ModernControlsReg.Register);
end;

initialization
  RegisterPackage('moderncontrols', @Register);
end.
