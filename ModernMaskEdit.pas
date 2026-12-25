unit ModernMaskEdit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, ModernEdit;

type
  TCustomModernMaskEdit = class(TModernEdit)
  private
  type
    TMaskPart = record
      Token: Char;
      Literal: string;
      LetterCase: Char;
      Required, Negated: Boolean;
      Members: TSysCharSet;
    end;
    TMaskParts = array of TMaskPart;
    TSlots = array of string;
  private
    FEditMask, FBlankChar: string;
    FSaveLiterals, FShowBlanks, FTrimLeft: Boolean;
    FParts: TMaskParts;
    FSettingsOffset: Integer;
    procedure SetBlankChar(const Value: string);
    procedure SetSaveLiterals(Value: Boolean);
    procedure SyncMaskSettings;
    function ParseSet(const Mask: string; var Position: Integer): TMaskPart;
    function ReadSlots(const Input: string; var Slots: TSlots; var Position: Integer;
      Limit: Integer; SkipOptional: Boolean; ReadLiterals: Boolean = True): Boolean;
    function Decode(const Input: string; out Slots: TSlots): Boolean;
    function Render(const Slots: TSlots; IncludeLiterals, ShowBlanks: Boolean): string;
    function GetUnmaskedText: string;
    function GetEditValue: string;
    function RenderEditValue(const Slots: TSlots): string;
  protected
    procedure SetEditMask(const AValue: string);
    procedure ApplyEditMask(const AValue, Candidate: string; PreserveInvalid: Boolean = False);
    property EditMask: string read FEditMask write SetEditMask;
    procedure RealSetText(const AValue: TCaption); override;
    function ApplyCharCase(const AValue: string): string; override;
    function DeleteTarget(Position, Target: Integer): Integer; override;
    function LimitReplacementLength: Boolean; override;
    function PrepareReplacement(const Input: string; var Source, Value: string; var Caret: Integer): Boolean;
      override;
    function ValidateCandidate(const Value: string; var ErrorText: string): Boolean; override;
  public
    constructor Create(AOwner: TComponent); override;
    function TryFormatValue(const Input: string; out Value: string): Boolean;
    property UnmaskedText: string read GetUnmaskedText;
    property EditValue: string read GetEditValue;
    property SaveLiterals: Boolean read FSaveLiterals write SetSaveLiterals default True;
    property BlankChar: string read FBlankChar write SetBlankChar;
  end;

  TModernMaskEdit = class(TCustomModernMaskEdit)
  published
    property EditMask;
    property BlankChar;
    property SaveLiterals;
  end;

implementation

uses
  Character, LazUTF8, Math;

resourcestring
  rsIncompleteMask = 'Complete the required positions in the mask.';
  rsInvalidMask    = 'Invalid edit mask: %s';

constructor TCustomModernMaskEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSaveLiterals := True;
  FBlankChar    := '_';
end;

function TCustomModernMaskEdit.ParseSet(const Mask: string; var Position: Integer): TMaskPart;
var
  Count: Integer;
  First, Last, Member: Char;

  function ReadMember: Char;
  var
    Ch: string;
  begin
    Ch := UTF8Copy(Mask, Position, 1);
    Inc(Position);
    if Ch = '\' then
    begin
      Ch := UTF8Copy(Mask, Position, 1);
      Inc(Position);
    end;
    if (Length(Ch) <> 1) or not (Ch[1] in [#32..#126]) then
      raise EConvertError.CreateFmt(rsInvalidMask, [Mask]);
    Result := Ch[1];
  end;

begin
  Result := Default(TMaskPart);
  Result.Token := '[';
  Result.Required := UTF8Copy(Mask, Position, 1) <> '|';
  Result.Negated := UTF8Copy(Mask, Position, 1) = '!';
  if Result.Negated or not Result.Required then
    Inc(Position);
  Count := UTF8Length(Mask);
  while (Position <= Count) and (UTF8Copy(Mask, Position, 1) <> ']') do
  begin
    First := ReadMember;
    Last  := First;
    if (UTF8Copy(Mask, Position, 1) = '-') and (UTF8Copy(Mask, Position + 1, 1) <> ']') then
    begin
      Inc(Position);
      if UTF8Copy(Mask, Position, 1) = '-' then
        raise EConvertError.CreateFmt(rsInvalidMask, [Mask]);
      Last := ReadMember;
      if Last < First then
        raise EConvertError.CreateFmt(rsInvalidMask, [Mask]);
    end;
    for Member := First to Last do
      Include(Result.Members, Member);
  end;
  if (Position > Count) or (Result.Members = []) then
    raise EConvertError.CreateFmt(rsInvalidMask, [Mask]);
  Inc(Position);
end;

procedure TCustomModernMaskEdit.SetEditMask(const AValue: string);
begin
  ApplyEditMask(AValue, Text);
end;

procedure TCustomModernMaskEdit.ApplyEditMask(const AValue, Candidate: string;
  PreserveInvalid: Boolean);
var
  Parts: TMaskParts;
  Part: TMaskPart;
  I, Count, PartCount, SettingsOffset: Integer;
  Ch, Settings, NewBlank, OldText: string;
  LetterCase: Char;
  Save, ShowBlanks, TrimLeft: Boolean;
  Slots: TSlots;
begin
  if FEditMask = AValue then
  begin
    if Candidate <> Text then
    begin
      if PreserveInvalid and (AValue <> '') and not Decode(Candidate, Slots) then
        inherited RealSetText(Candidate)
      else
        RealSetText(Candidate);
    end;
    Exit;
  end;
  LetterCase := #0;
  Save     := FSaveLiterals;
  SettingsOffset := 0;
  ShowBlanks := False;
  TrimLeft := False;
  NewBlank := FBlankChar;
  Count    := UTF8Length(AValue);
  SetLength(Parts, Count);
  I := 1;
  PartCount := 0;
  while I <= Count do
  begin
    Ch := UTF8Copy(AValue, I, 1);
    Inc(I);
    if Ch = ';' then
    begin
      SettingsOffset := Length(UTF8Copy(AValue, 1, I - 1));
      Settings := UTF8Copy(AValue, I, MaxInt);
      if (Settings = '') or not (Settings[1] in ['0', '1']) or ((Length(Settings) > 1) and
        (Settings[2] <> ';')) then
        raise EConvertError.CreateFmt(rsInvalidMask, [AValue]);
      Save := Settings[1] = '1';
      ShowBlanks := True;
      if Length(Settings) > 2 then
        NewBlank := Copy(Settings, 3, MaxInt);
      if (UTF8Length(NewBlank) <> 1) or ((Length(NewBlank) = 1) and (NewBlank[1] in [#0..#31, #127])) then
        raise EConvertError.CreateFmt(rsInvalidMask, [AValue]);
      Break;
    end;
    if (Ch = '>') or (Ch = '<') then
    begin
      if (Ch = '<') and (LetterCase = '>') then
        LetterCase := #0
      else
        LetterCase := Ch[1];
      Continue;
    end;
    if Ch = '!' then
    begin
      TrimLeft := True;
      Continue;
    end;
    Part := Default(TMaskPart);
    if Ch = '\' then
    begin
      if I > Count then
        raise EConvertError.CreateFmt(rsInvalidMask, [AValue]);
      Part.Literal := UTF8Copy(AValue, I, 1);
      Inc(I);
    end
    else
    if (Length(Ch) = 1) and (Ch[1] in ['0', '9', '#', 'L', 'l', 'A', 'a', 'C', 'c', 'H', 'h', 'B', 'b']) then
    begin
      Part.Token      := Ch[1];
      Part.Required   := Part.Token in ['0', 'L', 'A', 'C', 'H', 'B'];
      Part.LetterCase := LetterCase;
    end
    else
    if Ch = '[' then
      Part := ParseSet(AValue, I)
    else
    if Ch = '/' then
      Part.Literal := DefaultFormatSettings.DateSeparator
    else
    if Ch = ':' then
      Part.Literal := DefaultFormatSettings.TimeSeparator
    else
      Part.Literal := Ch;
    if (Length(Part.Literal) = 1) and (Part.Literal[1] in [#0..#31, #127]) then
      raise EConvertError.CreateFmt(rsInvalidMask, [AValue]);
    Parts[PartCount] := Part;
    Inc(PartCount);
  end;
  SetLength(Parts, PartCount);
  OldText     := Candidate;
  FParts      := Parts;
  FEditMask   := AValue;
  FSettingsOffset := SettingsOffset;
  FSaveLiterals := Save;
  FShowBlanks := ShowBlanks;
  FBlankChar  := NewBlank;
  FTrimLeft   := TrimLeft;
  ClearUndo;
  ValidationChanged;
  if AValue <> '' then
  begin
    if Decode(OldText, Slots) then
      OldText := Render(Slots, True, FShowBlanks)
    else if not PreserveInvalid then
      OldText := '';
  end;
  inherited RealSetText(OldText);
end;

procedure TCustomModernMaskEdit.SyncMaskSettings;
begin
  if FSettingsOffset > 0 then
    FEditMask := Copy(FEditMask, 1, FSettingsOffset) + IntToStr(Ord(FSaveLiterals)) +
      ';' + FBlankChar;
end;

procedure TCustomModernMaskEdit.SetSaveLiterals(Value: Boolean);
begin
  if FSaveLiterals = Value then Exit;
  FSaveLiterals := Value;
  SyncMaskSettings;
end;

procedure TCustomModernMaskEdit.SetBlankChar(const Value: string);
var
  Slots: TSlots;
  HasSlots: Boolean;
begin
  if FBlankChar = Value then Exit;
  if (UTF8Length(Value) <> 1) or
    ((Length(Value) = 1) and (Value[1] in [#0..#31, #127])) then
    raise EConvertError.CreateFmt(rsInvalidMask, [Value]);
  HasSlots := (FEditMask <> '') and Decode(Text, Slots);
  FBlankChar := Value;
  SyncMaskSettings;
  if HasSlots then inherited RealSetText(Render(Slots, True, FShowBlanks));
  Invalidate;
end;

function TCustomModernMaskEdit.ApplyCharCase(const AValue: string): string;
begin
  if FEditMask = '' then
    Result := inherited ApplyCharCase(AValue)
  else
    Result := AValue;
end;

function TCustomModernMaskEdit.ReadSlots(const Input: string; var Slots: TSlots;
  var Position: Integer; Limit: Integer; SkipOptional: Boolean; ReadLiterals: Boolean): Boolean;
var
  Index, Count: Integer;
  Ch: string;
  Part: TMaskPart;
  IsDigit, IsLetter, Matches: Boolean;
begin
  Index := 1;
  Count := UTF8Length(Input);
  while (Index <= Count) and (Position < Limit) do
  begin
    Ch   := UTF8Copy(Input, Index, 1);
    Part := FParts[Position];
    if Part.Token = #0 then
    begin
      if ReadLiterals and (Ch = Part.Literal) then
        Inc(Index);
    end
    else
    if Ch = FBlankChar then
    begin
      Slots[Position] := '';
      Inc(Index);
    end
    else
    begin
      IsDigit  := (Length(Ch) = 1) and (Ch[1] in ['0'..'9']);
      IsLetter := TCharacter.IsLetter(UTF8Decode(Ch), 1);
      case Part.Token of
        '[':
          Matches := ((Length(Ch) = 1) and (Ch[1] in Part.Members)) xor Part.Negated;
        '0', '9':
          Matches := IsDigit;
        '#':
          Matches := IsDigit or (Ch = '+') or (Ch = '-');
        'L', 'l':
          Matches := IsLetter;
        'A', 'a':
          Matches := IsLetter or IsDigit;
        'H', 'h':
          Matches := (Length(Ch) = 1) and (Ch[1] in ['0'..'9', 'a'..'f', 'A'..'F']);
        'B', 'b':
          Matches := (Ch = '0') or (Ch = '1');
        else
          Matches := (Length(Ch) <> 1) or not (Ch[1] in [#0..#31, #127]);
      end;
      if Part.Token = '[' then
        Matches := Matches and ((Length(Ch) <> 1) or not (Ch[1] in [#0..#31, #127]));
      if Matches then
      begin
        case Part.LetterCase of
          '>':
            Ch := UTF8UpperCase(Ch);
          '<':
            Ch := UTF8LowerCase(Ch);
        end;
        if UTF8Length(Ch) <> 1 then
          Exit(False);
        Slots[Position] := Ch;
        Inc(Index);
      end
      else
      if Part.Required or not SkipOptional then
        Exit(False);
    end;
    Inc(Position);
  end;
  Result := Index > Count;
end;

function TCustomModernMaskEdit.Decode(const Input: string; out Slots: TSlots): Boolean;
var
  Position, I, Missing: Integer;
  Parsed: TSlots;
  Raw: string;
begin
  SetLength(Slots, Length(FParts));
  Position := 0;
  Result   := ReadSlots(Input, Slots, Position, Length(FParts), True);
  if Result and ((Input = '') or (Input = Render(Slots, True, FShowBlanks))) then
    Exit;
  if FTrimLeft and not FSaveLiterals then
  begin
    Missing := -UTF8Length(Input);
    for I := 0 to High(FParts) do
      if FParts[I].Token <> #0 then
        Inc(Missing);
    if Missing > 0 then
    begin
      Raw := Input;
      for I := 1 to Missing do
        Raw := FBlankChar + Raw;
      SetLength(Parsed, Length(FParts));
      Position := 0;
      if ReadSlots(Raw, Parsed, Position, Length(FParts), True, False) then
      begin
        Slots := Parsed;
        Exit(True);
      end;
    end;
  end;
  if Result then
    Exit;
  Slots := nil;
  SetLength(Slots, Length(FParts));
  Position := 0;
  Result   := ReadSlots(Input, Slots, Position, Length(FParts), True, False);
end;

function TCustomModernMaskEdit.Render(const Slots: TSlots; IncludeLiterals, ShowBlanks: Boolean): string;
var
  Last, I: Integer;
begin
  Result := '';
  Last   := High(Slots);
  while (Last >= 0) and (Slots[Last] = '') do
    Dec(Last);
  if Last < 0 then
    Exit;
  if ShowBlanks then
    Last := High(Slots)
  else
    while (Last < High(Slots)) and (FParts[Last + 1].Token = #0) do
      Inc(Last);
  for I := 0 to Last do
    if FParts[I].Token = #0 then
    begin
      if IncludeLiterals then
        Result := Result + FParts[I].Literal;
    end
    else
    if Slots[I] <> '' then
      Result := Result + Slots[I]
    else
    if ShowBlanks or IncludeLiterals then
      Result := Result + FBlankChar;
end;

procedure TCustomModernMaskEdit.RealSetText(const AValue: TCaption);
var
  Slots: TSlots;
begin
  if FEditMask = '' then
    inherited RealSetText(AValue)
  else
  if Decode(AValue, Slots) then
    inherited RealSetText(Render(Slots, True, FShowBlanks));
end;

function TCustomModernMaskEdit.LimitReplacementLength: Boolean;
begin
  Result := FEditMask = '';
end;

function TCustomModernMaskEdit.DeleteTarget(Position, Target: Integer): Integer;
begin
  Result := Target;
  if FEditMask = '' then
    Exit;
  if Target < Position then
    while (Result > 0) and (Result < Length(FParts)) and (FParts[Result].Token = #0) do
      Dec(Result)
  else
  if Target > Position then
    while (Result < Length(FParts)) and (FParts[Result - 1].Token = #0) do
      Inc(Result);
end;

function TCustomModernMaskEdit.PrepareReplacement(const Input: string; var Source, Value: string;
  var Caret: Integer): Boolean;
var
  Slots: TSlots;
  Position, Limit, I: Integer;
begin
  if FEditMask = '' then
    Exit(inherited PrepareReplacement(Input, Source, Value, Caret));
  Position := SelStart;
  Limit    := Position + SelLength;
  if not Decode(Text, Slots) then
  begin
    if (Position <> 0) or (Limit <> UTF8Length(Text)) then
      Exit(False);
    Slots := nil;
    SetLength(Slots, Length(FParts));
    Limit := 0;
  end;
  for I := Position to Limit - 1 do
    Slots[I] := '';
  if not ReadSlots(Input, Slots, Position, Length(FParts), True) then
    Exit(False);
  while (Position < Length(FParts)) and (FParts[Position].Token = #0) do
    Inc(Position);
  Value := Render(Slots, True, FShowBlanks);
  if (MaxLength > 0) and (UTF8Length(Value) > MaxLength) then
    Exit(False);
  Source := Value;
  Caret  := Min(Position, Integer(UTF8Length(Value)));
  Result := True;
end;

function TCustomModernMaskEdit.ValidateCandidate(const Value: string; var ErrorText: string): Boolean;
var
  Formatted: string;
begin
  Result := TryFormatValue(Value, Formatted);
  if not Result then
    ErrorText := rsIncompleteMask;
end;

function TCustomModernMaskEdit.TryFormatValue(const Input: string; out Value: string): Boolean;
var
  Slots: TSlots;
  I: Integer;
begin
  if FEditMask = '' then
  begin
    Value := Input;
    Exit(True);
  end;
  Result := Decode(Input, Slots);
  Value  := '';
  if not Result then
    Exit;
  for I := 0 to High(FParts) do
    if FParts[I].Required and (Slots[I] = '') then
      Exit(False);
  Value  := RenderEditValue(Slots);
  Result := True;
end;

function TCustomModernMaskEdit.RenderEditValue(const Slots: TSlots): string;
begin
  if FSaveLiterals then
    Exit(Render(Slots, True, FShowBlanks));
  Result := Render(Slots, False, True);
  if FTrimLeft then
  begin
    while Copy(Result, 1, Length(FBlankChar)) = FBlankChar do
      Delete(Result, 1, Length(FBlankChar));
  end
  else
    while (Result <> '') and (Copy(Result, Length(Result) - Length(FBlankChar) + 1, MaxInt) = FBlankChar) do
      Delete(Result, Length(Result) - Length(FBlankChar) + 1, Length(FBlankChar));
end;

function TCustomModernMaskEdit.GetUnmaskedText: string;
var
  Slots: TSlots;
begin
  if FEditMask = '' then
    Exit(Text);
  if Decode(Text, Slots) then
    Result := Render(Slots, False, False)
  else
    Result := '';
end;

function TCustomModernMaskEdit.GetEditValue: string;
var
  Slots: TSlots;
begin
  if FEditMask = '' then
    Exit(Text);
  if Decode(Text, Slots) then
    Result := RenderEditValue(Slots)
  else
    Result := '';
end;

end.
