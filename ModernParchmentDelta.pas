{ ParchmentDelta - implementação de Delta (formato Quill Delta / Parchment) para FPC.

  Um Delta é uma lista de operações: insert, retain, delete, cada uma com
  atributos opcionais. Um *documento* Parchment é um Delta que só contém
  inserts e termina sempre com #10.

  Comprimentos são medidos em unidades UTF-16 (UnicodeString), igual ao
  Quill/Dart; embeds ocupam exatamente 1 posição. }
unit ModernParchmentDelta;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs, fpjson, jsonparser;

type
  TDeltaOpKind = (dokInsert, dokRetain, dokDelete);

  TDeltaOp = class
  public
    Kind: TDeltaOpKind;
    Len: Integer;
    Text: UnicodeString;     // insert de texto
    Embed: TJSONObject;      // insert de embed (Len = 1)
    Attrs: TJSONObject;      // atributos (nil = nenhum)
    constructor Create(AKind: TDeltaOpKind; ALen: Integer);
    destructor Destroy; override;
    function IsEmbed: Boolean;
    function Slice(Offset, ALen: Integer): TDeltaOp;
  end;

  TDelta = class
  private
    FOps: TObjectList;
    function GetCount: Integer;
    function GetOp(I: Integer): TDeltaOp;
    procedure Push(Op: TDeltaOp);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(Source: TDelta);
    function Clone: TDelta;
    { Os atributos passados são COPIADOS; o chamador continua dono deles. }
    procedure Insert(const AText: UnicodeString; AAttrs: TJSONObject = nil);
    procedure InsertEmbed(AEmbed: TJSONObject; AAttrs: TJSONObject = nil);
    procedure Retain(ALen: Integer; AAttrs: TJSONObject = nil);
    procedure Delete(ALen: Integer);
    procedure Chop;
    function Compose(Other: TDelta): TDelta;
    function DocLength: Integer;
    function ToJSONArray: TJSONArray;
    function ToJSON: string;
    procedure LoadFromJSONArray(Arr: TJSONArray);
    procedure LoadFromJSON(const S: string);
    property Count: Integer read GetCount;
    property Ops[I: Integer]: TDeltaOp read GetOp; default;
  end;

function AttrsEqual(A, B: TJSONObject): Boolean;
{ Mescla B sobre A. Se KeepNull = False remove chaves nulas. Retorna nil se vazio. }
function ComposeAttrs(A, B: TJSONObject; KeepNull: Boolean): TJSONObject;
function CloneAttrs(A: TJSONObject): TJSONObject;

implementation

function CloneAttrs(A: TJSONObject): TJSONObject;
begin
  if (A = nil) or (A.Count = 0) then Result := nil
  else Result := TJSONObject(A.Clone);
end;

function AttrsEqual(A, B: TJSONObject): Boolean;
var
  I: Integer;
  V: TJSONData;
begin
  if (A = nil) or (A.Count = 0) then Exit((B = nil) or (B.Count = 0));
  if (B = nil) or (B.Count <> A.Count) then Exit(False);
  for I := 0 to A.Count - 1 do
  begin
    V := B.Find(A.Names[I]);
    if (V = nil) or (V.AsJSON <> A.Items[I].AsJSON) then Exit(False);
  end;
  Result := True;
end;

function ComposeAttrs(A, B: TJSONObject; KeepNull: Boolean): TJSONObject;
var
  I, Idx: Integer;
begin
  Result := TJSONObject.Create;
  if A <> nil then
    for I := 0 to A.Count - 1 do
      Result.Add(A.Names[I], A.Items[I].Clone);
  if B <> nil then
    for I := 0 to B.Count - 1 do
    begin
      Idx := Result.IndexOfName(B.Names[I]);
      if Idx >= 0 then Result.Delete(Idx);
      Result.Add(B.Names[I], B.Items[I].Clone);
    end;
  if not KeepNull then
    for I := Result.Count - 1 downto 0 do
      if Result.Items[I].JSONType = jtNull then Result.Delete(I);
  if Result.Count = 0 then FreeAndNil(Result);
end;

{ TDeltaOp }

constructor TDeltaOp.Create(AKind: TDeltaOpKind; ALen: Integer);
begin
  inherited Create;
  Kind := AKind;
  Len := ALen;
end;

destructor TDeltaOp.Destroy;
begin
  Embed.Free;
  Attrs.Free;
  inherited Destroy;
end;

function TDeltaOp.IsEmbed: Boolean;
begin
  Result := Embed <> nil;
end;

function TDeltaOp.Slice(Offset, ALen: Integer): TDeltaOp;
begin
  Result := TDeltaOp.Create(Kind, ALen);
  if Embed <> nil then
    Result.Embed := TJSONObject(Embed.Clone)
  else if Kind = dokInsert then
    Result.Text := Copy(Text, Offset + 1, ALen);
  if Attrs <> nil then
    Result.Attrs := TJSONObject(Attrs.Clone);
end;

{ Iterador interno usado por Compose }

type
  TDeltaIter = class
  private
    FDelta: TDelta;
    FIdx, FOff: Integer;
  public
    constructor Create(ADelta: TDelta);
    function HasNext: Boolean;
    function PeekKind: TDeltaOpKind;
    function PeekLen: Integer;
    function Next(ALen: Integer): TDeltaOp;
  end;

constructor TDeltaIter.Create(ADelta: TDelta);
begin
  inherited Create;
  FDelta := ADelta;
end;

function TDeltaIter.HasNext: Boolean;
begin
  Result := FIdx < FDelta.Count;
end;

function TDeltaIter.PeekKind: TDeltaOpKind;
begin
  if HasNext then Result := FDelta[FIdx].Kind else Result := dokRetain;
end;

function TDeltaIter.PeekLen: Integer;
begin
  if HasNext then Result := FDelta[FIdx].Len - FOff else Result := MaxInt;
end;

function TDeltaIter.Next(ALen: Integer): TDeltaOp;
var
  Op: TDeltaOp;
  Rem: Integer;
begin
  if not HasNext then Exit(TDeltaOp.Create(dokRetain, ALen));
  Op := FDelta[FIdx];
  Rem := Op.Len - FOff;
  if ALen > Rem then ALen := Rem;
  Result := Op.Slice(FOff, ALen);
  Inc(FOff, ALen);
  if FOff >= Op.Len then
  begin
    Inc(FIdx);
    FOff := 0;
  end;
end;

{ TDelta }

constructor TDelta.Create;
begin
  inherited Create;
  FOps := TObjectList.Create(True);
end;

destructor TDelta.Destroy;
begin
  FOps.Free;
  inherited Destroy;
end;

procedure TDelta.Clear;
begin
  FOps.Clear;
end;

procedure TDelta.Assign(Source: TDelta);
var
  I: Integer;
begin
  Clear;
  for I := 0 to Source.Count - 1 do
    FOps.Add(Source[I].Slice(0, Source[I].Len));
end;

function TDelta.Clone: TDelta;
begin
  Result := TDelta.Create;
  Result.Assign(Self);
end;

function TDelta.GetCount: Integer;
begin
  Result := FOps.Count;
end;

function TDelta.GetOp(I: Integer): TDeltaOp;
begin
  Result := TDeltaOp(FOps[I]);
end;

function TryMerge(A, B: TDeltaOp): Boolean;
begin
  Result := False;
  if A.Kind <> B.Kind then Exit;
  if (A.Kind = dokInsert) and (A.IsEmbed or B.IsEmbed) then Exit;
  if not AttrsEqual(A.Attrs, B.Attrs) then Exit;
  Inc(A.Len, B.Len);
  if A.Kind = dokInsert then A.Text := A.Text + B.Text;
  Result := True;
end;

procedure TDelta.Push(Op: TDeltaOp);
var
  Last: TDeltaOp;
  Idx: Integer;
begin
  if Op.Len <= 0 then
  begin
    Op.Free;
    Exit;
  end;
  if FOps.Count > 0 then
  begin
    Last := GetOp(FOps.Count - 1);
    if (Last.Kind = dokDelete) and (Op.Kind = dokInsert) then
    begin
      // mantém "insert" antes de "delete" (forma canônica)
      Idx := FOps.Count - 1;
      if (Idx > 0) and TryMerge(GetOp(Idx - 1), Op) then Op.Free
      else FOps.Insert(Idx, Op);
      Exit;
    end;
    if TryMerge(Last, Op) then
    begin
      Op.Free;
      Exit;
    end;
  end;
  FOps.Add(Op);
end;

procedure TDelta.Insert(const AText: UnicodeString; AAttrs: TJSONObject);
var
  Op: TDeltaOp;
begin
  if AText = '' then Exit;
  Op := TDeltaOp.Create(dokInsert, System.Length(AText));
  Op.Text := AText;
  Op.Attrs := ComposeAttrs(AAttrs, nil, False);
  Push(Op);
end;

procedure TDelta.InsertEmbed(AEmbed: TJSONObject; AAttrs: TJSONObject);
var
  Op: TDeltaOp;
begin
  Op := TDeltaOp.Create(dokInsert, 1);
  Op.Embed := TJSONObject(AEmbed.Clone);
  Op.Attrs := ComposeAttrs(AAttrs, nil, False);
  Push(Op);
end;

procedure TDelta.Retain(ALen: Integer; AAttrs: TJSONObject);
var
  Op: TDeltaOp;
begin
  if ALen <= 0 then Exit;
  Op := TDeltaOp.Create(dokRetain, ALen);
  Op.Attrs := CloneAttrs(AAttrs);
  Push(Op);
end;

procedure TDelta.Delete(ALen: Integer);
begin
  if ALen <= 0 then Exit;
  Push(TDeltaOp.Create(dokDelete, ALen));
end;

procedure TDelta.Chop;
var
  Last: TDeltaOp;
begin
  if FOps.Count = 0 then Exit;
  Last := GetOp(FOps.Count - 1);
  if (Last.Kind = dokRetain) and (Last.Attrs = nil) then
    FOps.Delete(FOps.Count - 1);
end;

function TDelta.DocLength: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to Count - 1 do
    if GetOp(I).Kind = dokInsert then Inc(Result, GetOp(I).Len);
end;

function TDelta.Compose(Other: TDelta): TDelta;
var
  A, B: TDeltaIter;
  N: Integer;
  OA, OB: TDeltaOp;
  R: TJSONObject;
begin
  Result := TDelta.Create;
  A := TDeltaIter.Create(Self);
  B := TDeltaIter.Create(Other);
  try
    while A.HasNext or B.HasNext do
    begin
      if B.HasNext and (B.PeekKind = dokInsert) then
        Result.Push(B.Next(MaxInt))
      else if A.HasNext and (A.PeekKind = dokDelete) then
        Result.Push(A.Next(MaxInt))
      else
      begin
        N := A.PeekLen;
        if B.PeekLen < N then N := B.PeekLen;
        OA := A.Next(N);
        OB := B.Next(N);
        try
          if OB.Kind = dokRetain then
          begin
            R := ComposeAttrs(OA.Attrs, OB.Attrs, OA.Kind = dokRetain);
            try
              if OA.Kind = dokRetain then Result.Retain(N, R)
              else if OA.IsEmbed then Result.InsertEmbed(OA.Embed, R)
              else Result.Insert(OA.Text, R);
            finally
              R.Free;
            end;
          end
          else if (OB.Kind = dokDelete) and (OA.Kind = dokRetain) then
            Result.Delete(N);
          // delete sobre insert: os dois somem
        finally
          OA.Free;
          OB.Free;
        end;
      end;
    end;
    Result.Chop;
  finally
    A.Free;
    B.Free;
  end;
end;

function TDelta.ToJSONArray: TJSONArray;
var
  I: Integer;
  Op: TDeltaOp;
  O: TJSONObject;
  S: string;
begin
  Result := TJSONArray.Create;
  for I := 0 to Count - 1 do
  begin
    Op := GetOp(I);
    O := TJSONObject.Create;
    case Op.Kind of
      dokInsert:
        if Op.IsEmbed then O.Add('insert', Op.Embed.Clone)
        else
        begin
          S := UTF8Encode(Op.Text);
          O.Add('insert', S);
        end;
      dokRetain: O.Add('retain', Op.Len);
      dokDelete: O.Add('delete', Op.Len);
    end;
    if Op.Attrs <> nil then O.Add('attributes', Op.Attrs.Clone);
    Result.Add(O);
  end;
end;

function TDelta.ToJSON: string;
var
  Arr: TJSONArray;
begin
  Arr := ToJSONArray;
  try
    Result := Arr.AsJSON;
  finally
    Arr.Free;
  end;
end;

procedure TDelta.LoadFromJSONArray(Arr: TJSONArray);
var
  I: Integer;
  O: TJSONObject;
  V, AV: TJSONData;
  At: TJSONObject;
begin
  Clear;
  for I := 0 to Arr.Count - 1 do
  begin
    if not (Arr.Items[I] is TJSONObject) then Continue;
    O := TJSONObject(Arr.Items[I]);
    At := nil;
    AV := O.Find('attributes');
    if (AV <> nil) and (AV is TJSONObject) then At := TJSONObject(AV);
    V := O.Find('insert');
    if V <> nil then
    begin
      if V.JSONType = jtString then Insert(UTF8Decode(V.AsString), At)
      else if V is TJSONObject then InsertEmbed(TJSONObject(V), At);
      Continue;
    end;
    V := O.Find('retain');
    if V <> nil then
    begin
      Retain(V.AsInteger, At);
      Continue;
    end;
    V := O.Find('delete');
    if V <> nil then Delete(V.AsInteger);
  end;
end;

procedure TDelta.LoadFromJSON(const S: string);
var
  D: TJSONData;
  aOps: TJSONData;
begin
  D := GetJSON(S);
  try
    if D is TJSONArray then
      LoadFromJSONArray(TJSONArray(D))
    else if D is TJSONObject then
    begin
      aOps := TJSONObject(D).Find('ops'); // formato {"ops":[...]} do Quill
      if (aOps <> nil) and (aOps is TJSONArray) then
        LoadFromJSONArray(TJSONArray(aOps))
      else
        raise Exception.Create('Delta JSON inválido');
    end
    else
      raise Exception.Create('Delta JSON inválido');
  finally
    D.Free;
  end;
end;

end.
