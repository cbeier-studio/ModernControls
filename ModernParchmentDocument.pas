// { ParchmentDocument - modelo de documento no formato Parchment.

//   Convenções (idênticas ao Parchment/Fleather):
//    * O documento é um Delta só de inserts, terminado por #10.
//    * Atributos INLINE ficam nos trechos de texto:  b i u s c a fg bg
//    * Atributos de LINHA ficam no #10 que fecha a linha:
//        heading (1..6)  block (ul|ol|cl|code|quote)  alignment (center|right|justify)
//        indent (n)  checked (bool)  direction
//    * Embeds (hr, image...) são objetos {"_type":"hr","_inline":false}, com 1 posição
//      de comprimento (aparecem como #$FFFC no texto puro). }
unit ModernParchmentDocument;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs, fpjson, ModernParchmentDelta;

const
  EmbedChar = WideChar($FFFC);

type
  { Trecho com atributos iguais dentro de uma linha }
  TParchRun = class
  public
    Start, Len: Integer;
    Text: UnicodeString;
    Embed: TJSONObject;
    Attrs: TJSONObject;
    destructor Destroy; override;
  end;

  TParchLine = class
  public
    Start, Len: Integer;       // Len NÃO inclui o #10
    Attrs: TJSONObject;        // atributos do #10 (estilo de linha)
    Runs: TObjectList;
    constructor Create;
    destructor Destroy; override;
    function StrAttr(const Key: string): string;
    function IntAttr(const Key: string): Integer;
    function BoolAttr(const Key: string): Boolean;
  end;

  TParchDocument = class
  private
    FDelta: TDelta;
    FText: UnicodeString;
    FUndo, FRedo: TObjectList;
    FGroupDepth: Integer;
    FGroupPushed: Boolean;
    FOnChange: TNotifyEvent;
    procedure Rebuild;
    procedure Apply(Change: TDelta; Coalesce: Boolean);
    procedure Normalize;
    function GetTextLength: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure LoadFromJSON(const S: string);
    function SaveToJSON: string;
    procedure LoadFromFile(const FileName: string);
    procedure SaveToFile(const FileName: string);

    { Consultas }
    function LineStartAt(Index: Integer): Integer;
    function LineEndAt(Index: Integer): Integer;       // posição do #10 da linha
    function AttrsAt(Index: Integer): TJSONObject;     // cópia; liberar. Pode ser nil
    function LineAttrsAt(Index: Integer): TJSONObject; // atributos de linha herdáveis
    function PlainText(Index, ALen: Integer): UnicodeString;
    function AttrRangeAt(Index: Integer; const Key: string; out S, E: Integer): Boolean;
    function GetSlice(Index, ALen: Integer): TDelta;
    procedure BuildLines(List: TObjectList);

    { Edição }
    procedure Replace(Index, ALen: Integer; const S: UnicodeString;
      InlineAttrs: TJSONObject = nil; Coalesce: Boolean = False);
    procedure InsertDelta(Index, ALen: Integer; Slice: TDelta);
    procedure InsertEmbedLine(Index: Integer; Embed: TJSONObject; out NewCaret: Integer);
    function InsertLineBreak(Index: Integer): Integer;
    { Block = False: atributos inline nos caracteres do intervalo.
      Block = True : atributos de linha, nos #10 das linhas tocadas pelo intervalo.
      Valores JSON null removem o atributo. }
    procedure FormatAttrs(Index, ALen: Integer; Attrs: TJSONObject; Block: Boolean;
      Coalesce: Boolean = False);

    { Histórico }
    procedure BeginGroup;
    procedure EndGroup;
    function CanUndo: Boolean;
    function CanRedo: Boolean;
    procedure Undo;
    procedure Redo;

    property Delta: TDelta read FDelta;
    property Text: UnicodeString read FText;
    property TextLength: Integer read GetTextLength;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

function IsBlockKey(const Key: string): Boolean;
function FilterAttrs(A: TJSONObject; BlockOnly: Boolean; DropChecked: Boolean): TJSONObject;
function AttrIsTrue(A: TJSONObject; const Key: string): Boolean;

implementation

const
  MaxUndo = 300;

function IsBlockKey(const Key: string): Boolean;
begin
  Result := (Key = 'block') or (Key = 'heading') or (Key = 'alignment') or
    (Key = 'indent') or (Key = 'checked') or (Key = 'direction');
end;

function FilterAttrs(A: TJSONObject; BlockOnly: Boolean; DropChecked: Boolean): TJSONObject;
var
  I: Integer;
begin
  Result := nil;
  if A = nil then Exit;
  Result := TJSONObject.Create;
  for I := 0 to A.Count - 1 do
    if (IsBlockKey(A.Names[I]) = BlockOnly) and
       not (DropChecked and (A.Names[I] = 'checked')) then
      Result.Add(A.Names[I], A.Items[I].Clone);
  if Result.Count = 0 then FreeAndNil(Result);
end;

function AttrIsTrue(A: TJSONObject; const Key: string): Boolean;
var
  V: TJSONData;
begin
  Result := False;
  if A = nil then Exit;
  V := A.Find(Key);
  if V = nil then Exit;
  case V.JSONType of
    jtBoolean: Result := V.AsBoolean;
    jtNull: Result := False;
    jtString: Result := V.AsString <> '';
  else
    Result := True;
  end;
end;

{ TParchRun / TParchLine }

destructor TParchRun.Destroy;
begin
  Embed.Free;
  Attrs.Free;
  inherited Destroy;
end;

constructor TParchLine.Create;
begin
  inherited Create;
  Runs := TObjectList.Create(True);
end;

destructor TParchLine.Destroy;
begin
  Runs.Free;
  Attrs.Free;
  inherited Destroy;
end;

function TParchLine.StrAttr(const Key: string): string;
var
  V: TJSONData;
begin
  Result := '';
  if Attrs = nil then Exit;
  V := Attrs.Find(Key);
  if (V <> nil) and (V.JSONType = jtString) then Result := V.AsString;
end;

function TParchLine.IntAttr(const Key: string): Integer;
var
  V: TJSONData;
begin
  Result := 0;
  if Attrs = nil then Exit;
  V := Attrs.Find(Key);
  if (V <> nil) and (V.JSONType = jtNumber) then Result := V.AsInteger;
end;

function TParchLine.BoolAttr(const Key: string): Boolean;
begin
  Result := AttrIsTrue(Attrs, Key);
end;

{ TParchDocument }

constructor TParchDocument.Create;
begin
  inherited Create;
  FDelta := TDelta.Create;
  FUndo := TObjectList.Create(True);
  FRedo := TObjectList.Create(True);
  Clear;
end;

destructor TParchDocument.Destroy;
begin
  FDelta.Free;
  FUndo.Free;
  FRedo.Free;
  inherited Destroy;
end;

procedure TParchDocument.Normalize;
var
  I: Integer;
  Last: TDeltaOp;
  Clean: TDelta;
begin
  // só inserts são válidos em documentos
  Clean := TDelta.Create;
  try
    for I := 0 to FDelta.Count - 1 do
      if FDelta[I].Kind = dokInsert then
      begin
        if FDelta[I].IsEmbed then Clean.InsertEmbed(FDelta[I].Embed, FDelta[I].Attrs)
        else Clean.Insert(FDelta[I].Text, FDelta[I].Attrs);
      end;
    FDelta.Assign(Clean);
  finally
    Clean.Free;
  end;
  if FDelta.Count = 0 then
    FDelta.Insert(#10)
  else
  begin
    Last := FDelta[FDelta.Count - 1];
    if Last.IsEmbed or (Last.Text[Length(Last.Text)] <> #10) then
      FDelta.Insert(#10);
  end;
end;

procedure TParchDocument.Rebuild;
var
  I, P, N: Integer;
  Op: TDeltaOp;
begin
  SetLength(FText, FDelta.DocLength);
  P := 1;
  for I := 0 to FDelta.Count - 1 do
  begin
    Op := FDelta[I];
    if Op.Kind <> dokInsert then Continue;
    if Op.IsEmbed then
    begin
      FText[P] := EmbedChar;
      Inc(P);
    end
    else
    begin
      N := Length(Op.Text);
      Move(Op.Text[1], FText[P], N * SizeOf(WideChar));
      Inc(P, N);
    end;
  end;
end;

procedure TParchDocument.Clear;
begin
  FDelta.Clear;
  FDelta.Insert(#10);
  FUndo.Clear;
  FRedo.Clear;
  Rebuild;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TParchDocument.LoadFromJSON(const S: string);
begin
  FDelta.LoadFromJSON(S);
  Normalize;
  FUndo.Clear;
  FRedo.Clear;
  Rebuild;
  if Assigned(FOnChange) then FOnChange(Self);
end;

function TParchDocument.SaveToJSON: string;
begin
  Result := FDelta.ToJSON;
end;

procedure TParchDocument.LoadFromFile(const FileName: string);
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.LoadFromFile(FileName);
    LoadFromJSON(SL.Text);
  finally
    SL.Free;
  end;
end;

procedure TParchDocument.SaveToFile(const FileName: string);
var
  SL: TStringList;
begin
  SL := TStringList.Create;
  try
    SL.Text := SaveToJSON;
    SL.SaveToFile(FileName);
  finally
    SL.Free;
  end;
end;

function TParchDocument.GetTextLength: Integer;
begin
  Result := Length(FText);
end;

{ ---- consultas ---- }

function TParchDocument.LineStartAt(Index: Integer): Integer;
begin
  Result := Index;
  if Result > Length(FText) - 1 then Result := Length(FText) - 1;
  while (Result > 0) and (FText[Result] <> #10) do Dec(Result);
end;

function TParchDocument.LineEndAt(Index: Integer): Integer;
begin
  Result := Index;
  if Result < 0 then Result := 0;
  while (Result < Length(FText) - 1) and (FText[Result + 1] <> #10) do Inc(Result);
end;

function TParchDocument.AttrsAt(Index: Integer): TJSONObject;
var
  I, Pos: Integer;
begin
  Result := nil;
  Pos := 0;
  for I := 0 to FDelta.Count - 1 do
  begin
    if Index < Pos + FDelta[I].Len then
    begin
      Result := CloneAttrs(FDelta[I].Attrs);
      Exit;
    end;
    Inc(Pos, FDelta[I].Len);
  end;
end;

function TParchDocument.LineAttrsAt(Index: Integer): TJSONObject;
var
  A: TJSONObject;
begin
  A := AttrsAt(LineEndAt(Index));
  try
    Result := FilterAttrs(A, True, True);
  finally
    A.Free;
  end;
end;

function TParchDocument.PlainText(Index, ALen: Integer): UnicodeString;
var
  I: Integer;
begin
  Result := Copy(FText, Index + 1, ALen);
  for I := Length(Result) downto 1 do
    if Result[I] = EmbedChar then Delete(Result, I, 1);
end;

function OpAttrJSON(Op: TDeltaOp; const Key: string): string;
var
  V: TJSONData;
begin
  Result := '';
  if (Op.Attrs = nil) then Exit;
  V := Op.Attrs.Find(Key);
  if (V <> nil) and (V.JSONType <> jtNull) then Result := V.AsJSON;
end;

function TParchDocument.AttrRangeAt(Index: Integer; const Key: string;
  out S, E: Integer): Boolean;
var
  I, Pos, Oi, StartPos: Integer;
  Val: string;
begin
  Result := False;
  Pos := 0;
  Oi := -1;
  for I := 0 to FDelta.Count - 1 do
  begin
    if Index < Pos + FDelta[I].Len then
    begin
      Oi := I;
      StartPos := Pos;
      Break;
    end;
    Inc(Pos, FDelta[I].Len);
  end;
  if Oi < 0 then Exit;
  Val := OpAttrJSON(FDelta[Oi], Key);
  if (Val = '') or (FDelta[Oi].Kind <> dokInsert) then Exit;
  S := StartPos;
  E := StartPos + FDelta[Oi].Len;
  I := Oi - 1;
  while (I >= 0) and (OpAttrJSON(FDelta[I], Key) = Val) do
  begin
    Dec(S, FDelta[I].Len);
    Dec(I);
  end;
  I := Oi + 1;
  while (I < FDelta.Count) and (OpAttrJSON(FDelta[I], Key) = Val) do
  begin
    Inc(E, FDelta[I].Len);
    Inc(I);
  end;
  Result := True;
end;

function TParchDocument.GetSlice(Index, ALen: Integer): TDelta;
var
  I, Pos, A, B: Integer;
  Op: TDeltaOp;
begin
  Result := TDelta.Create;
  Pos := 0;
  for I := 0 to FDelta.Count - 1 do
  begin
    Op := FDelta[I];
    A := Index - Pos;
    if A < 0 then A := 0;
    B := Index + ALen - Pos;
    if B > Op.Len then B := Op.Len;
    if B > A then
    begin
      if Op.IsEmbed then Result.InsertEmbed(Op.Embed, Op.Attrs)
      else Result.Insert(Copy(Op.Text, A + 1, B - A), Op.Attrs);
    end;
    Inc(Pos, Op.Len);
    if Pos >= Index + ALen then Break;
  end;
end;

procedure AddRun(Line: TParchLine; Start, Len: Integer; const S: UnicodeString;
  Embed, Attrs: TJSONObject);
var
  R: TParchRun;
begin
  R := TParchRun.Create;
  R.Start := Start;
  R.Len := Len;
  R.Text := S;
  if Embed <> nil then R.Embed := TJSONObject(Embed.Clone);
  R.Attrs := CloneAttrs(Attrs);
  Line.Runs.Add(R);
end;

procedure TParchDocument.BuildLines(List: TObjectList);
var
  Line: TParchLine;
  I, K, Start, Pos: Integer;
  Op: TDeltaOp;
  S: UnicodeString;
begin
  List.Clear;
  Pos := 0;
  Line := TParchLine.Create;
  for I := 0 to FDelta.Count - 1 do
  begin
    Op := FDelta[I];
    if Op.Kind <> dokInsert then Continue;
    if Op.IsEmbed then
    begin
      AddRun(Line, Pos, 1, '', Op.Embed, Op.Attrs);
      Inc(Pos);
      Continue;
    end;
    S := Op.Text;
    Start := 1;
    for K := 1 to Length(S) do
      if S[K] = #10 then
      begin
        if K > Start then
          AddRun(Line, Pos + Start - 1, K - Start, Copy(S, Start, K - Start), nil, Op.Attrs);
        Line.Len := (Pos + K - 1) - Line.Start;
        Line.Attrs := CloneAttrs(Op.Attrs);
        List.Add(Line);
        Line := TParchLine.Create;
        Line.Start := Pos + K;
        Start := K + 1;
      end;
    if Start <= Length(S) then
      AddRun(Line, Pos + Start - 1, Length(S) - Start + 1, Copy(S, Start, MaxInt), nil, Op.Attrs);
    Inc(Pos, Length(S));
  end;
  if Line.Runs.Count > 0 then
  begin
    Line.Len := Pos - Line.Start;
    List.Add(Line);
  end
  else
    Line.Free;
end;

{ ---- histórico ---- }

procedure TParchDocument.BeginGroup;
begin
  if FGroupDepth = 0 then FGroupPushed := False;
  Inc(FGroupDepth);
end;

procedure TParchDocument.EndGroup;
begin
  if FGroupDepth > 0 then Dec(FGroupDepth);
end;

procedure TParchDocument.Apply(Change: TDelta; Coalesce: Boolean);
var
  NewD: TDelta;
  Push: Boolean;
begin
  NewD := FDelta.Compose(Change);
  if FGroupDepth > 0 then
  begin
    Push := not FGroupPushed;
    FGroupPushed := True;
  end
  else
    Push := not (Coalesce and (FUndo.Count > 0));
  if Push then
  begin
    FUndo.Add(FDelta);
    if FUndo.Count > MaxUndo then FUndo.Delete(0);
  end
  else
    FDelta.Free;
  FDelta := NewD;
  FRedo.Clear;
  Rebuild;
  if Assigned(FOnChange) then FOnChange(Self);
end;

function TParchDocument.CanUndo: Boolean;
begin
  Result := FUndo.Count > 0;
end;

function TParchDocument.CanRedo: Boolean;
begin
  Result := FRedo.Count > 0;
end;

procedure TParchDocument.Undo;
var
  D: TDelta;
begin
  if FUndo.Count = 0 then Exit;
  D := TDelta(FUndo.Extract(FUndo[FUndo.Count - 1]));
  FRedo.Add(FDelta);
  FDelta := D;
  Rebuild;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TParchDocument.Redo;
var
  D: TDelta;
begin
  if FRedo.Count = 0 then Exit;
  D := TDelta(FRedo.Extract(FRedo[FRedo.Count - 1]));
  FUndo.Add(FDelta);
  FDelta := D;
  Rebuild;
  if Assigned(FOnChange) then FOnChange(Self);
end;

{ ---- edição ---- }

procedure TParchDocument.Replace(Index, ALen: Integer; const S: UnicodeString;
  InlineAttrs: TJSONObject; Coalesce: Boolean);
var
  Change: TDelta;
  LA: TJSONObject;
  Last, I, Start: Integer;
begin
  Last := Length(FText) - 1;           // índice do #10 final (nunca é apagado)
  if Index < 0 then Index := 0;
  if Index > Last then Index := Last;
  if ALen < 0 then ALen := 0;
  if Index + ALen > Last then ALen := Last - Index;
  if (ALen = 0) and (S = '') then Exit;
  LA := LineAttrsAt(Index);
  Change := TDelta.Create;
  try
    Change.Retain(Index);
    Change.Delete(ALen);
    Start := 1;
    for I := 1 to Length(S) do
      if S[I] = #10 then
      begin
        if I > Start then Change.Insert(Copy(S, Start, I - Start), InlineAttrs);
        Change.Insert(#10, LA);
        Start := I + 1;
      end;
    if Start <= Length(S) then Change.Insert(Copy(S, Start, MaxInt), InlineAttrs);
    Apply(Change, Coalesce);
  finally
    Change.Free;
    LA.Free;
  end;
end;

procedure TParchDocument.InsertDelta(Index, ALen: Integer; Slice: TDelta);
var
  Change: TDelta;
  I, Last: Integer;
begin
  Last := Length(FText) - 1;
  if Index < 0 then Index := 0;
  if Index > Last then Index := Last;
  if ALen < 0 then ALen := 0;
  if Index + ALen > Last then ALen := Last - Index;
  Change := TDelta.Create;
  try
    Change.Retain(Index);
    Change.Delete(ALen);
    for I := 0 to Slice.Count - 1 do
      if Slice[I].Kind = dokInsert then
      begin
        if Slice[I].IsEmbed then Change.InsertEmbed(Slice[I].Embed, Slice[I].Attrs)
        else Change.Insert(Slice[I].Text, Slice[I].Attrs);
      end;
    Apply(Change, False);
  finally
    Change.Free;
  end;
end;

procedure TParchDocument.FormatAttrs(Index, ALen: Integer; Attrs: TJSONObject;
  Block: Boolean; Coalesce: Boolean);
var
  Change: TDelta;
  Pos, Q, EndPos, Last: Integer;
begin
  Last := Length(FText) - 1;
  if Index < 0 then Index := 0;
  if Index > Last then Index := Last;
  if ALen < 0 then ALen := 0;
  Change := TDelta.Create;
  try
    if Block then
    begin
      Pos := Index;
      EndPos := Index + ALen;
      Change.Retain(Index);
      repeat
        Q := LineEndAt(Pos);
        Change.Retain(Q - Pos);
        Change.Retain(1, Attrs);
        Pos := Q + 1;
      until (Pos >= EndPos) or (Pos > Last);
    end
    else
    begin
      EndPos := Index + ALen;
      if EndPos > Length(FText) then EndPos := Length(FText);
      if EndPos <= Index then Exit;
      Change.Retain(Index);
      Pos := Index;
      while Pos < EndPos do
      begin
        Q := Pos;
        if FText[Pos + 1] = #10 then
        begin
          while (Q < EndPos) and (FText[Q + 1] = #10) do Inc(Q);
          Change.Retain(Q - Pos);
        end
        else
        begin
          while (Q < EndPos) and (FText[Q + 1] <> #10) do Inc(Q);
          Change.Retain(Q - Pos, Attrs);
        end;
        Pos := Q;
      end;
    end;
    Apply(Change, Coalesce);
  finally
    Change.Free;
  end;
end;

function TParchDocument.InsertLineBreak(Index: Integer): Integer;
var
  LS, LE: Integer;
  LA, Clr: TJSONObject;
begin
  LS := LineStartAt(Index);
  LE := LineEndAt(Index);
  LA := LineAttrsAt(Index);
  BeginGroup;
  try
    // Enter numa linha vazia de lista/citação/código: sai do bloco
    if (LS = LE) and (LA <> nil) and (LA.Find('block') <> nil) then
    begin
      Clr := TJSONObject.Create;
      try
        Clr.Add('block', TJSONNull.Create);
        Clr.Add('indent', TJSONNull.Create);
        FormatAttrs(Index, 0, Clr, True);
      finally
        Clr.Free;
      end;
      Exit(Index);
    end;
    Replace(Index, 0, #10);
    // Enter no fim de um título: a nova linha vira parágrafo comum
    if (LA <> nil) and (LA.Find('heading') <> nil) and (Index = LE) then
    begin
      Clr := TJSONObject.Create;
      try
        Clr.Add('heading', TJSONNull.Create);
        Clr.Add('alignment', TJSONNull.Create);
        FormatAttrs(Index + 1, 0, Clr, True);
      finally
        Clr.Free;
      end;
    end;
    Result := Index + 1;
  finally
    EndGroup;
    LA.Free;
  end;
end;

procedure TParchDocument.InsertEmbedLine(Index: Integer; Embed: TJSONObject;
  out NewCaret: Integer);
var
  Change: TDelta;
  LS: Integer;
begin
  BeginGroup;
  try
    LS := LineStartAt(Index);
    if Index <> LS then
    begin
      Replace(Index, 0, #10);   // divide a linha; o embed entra entre as metades
      LS := Index + 1;
    end;
    Change := TDelta.Create;
    try
      Change.Retain(LS);
      Change.InsertEmbed(Embed);
      Change.Insert(#10);
      Apply(Change, False);
    finally
      Change.Free;
    end;
    NewCaret := LS + 2;
  finally
    EndGroup;
  end;
end;

end.
