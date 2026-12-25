unit ModernEditUnicode;

{$mode objfpc}{$H+}

interface

type
  { Offsets count Unicode code points, matching TModernEdit selection offsets. }
  TModernGraphemeBoundaries = array of Integer;

function ModernGraphemeBoundaries(const AText: string): TModernGraphemeBoundaries;
function ModernBoundaryIndex(const ABounds: TModernGraphemeBoundaries; APosition: Integer;
  ARoundUp: Boolean): Integer;

implementation

uses LazUTF8;

type
  TGraphemeClass = (gbOther, gbCR, gbLF, gbControl, gbExtend, gbZWJ, gbRI,
    gbPrepend, gbSpacingMark, gbL, gbV, gbT, gbLV, gbLVT);
  TIndicClass = (icNone, icConsonant, icExtend, icLinker);

  TGraphemeRange = record
    First, Last: Cardinal;
    Value: TGraphemeClass;
  end;

  TIndicRange = record
    First, Last: Cardinal;
    Value: TIndicClass;
  end;

  TPictographicRange = record
    First, Last: Cardinal;
    Value: Boolean;
  end;

  {$I unicode/grapheme_tables.inc}

function GraphemeClass(C: Cardinal): TGraphemeClass;
var
  L, R, M: Integer;
begin
  if (C >= $AC00) and (C <= $D7A3) then
  begin
    if (C - $AC00) mod 28 = 0 then
      Result := gbLV
    else
      Result := gbLVT;
    Exit;
  end;
  L := 0;
  R := High(GraphemeRanges);
  while L <= R do
  begin
    M := L + (R - L) div 2;
    if C < GraphemeRanges[M].First then
      R := M - 1
    else
    if C > GraphemeRanges[M].Last then
      L := M + 1
    else
      Exit(GraphemeRanges[M].Value);
  end;
  Result := gbOther;
end;

function IndicClass(C: Cardinal): TIndicClass;
var
  L, R, M: Integer;
begin
  L := 0;
  R := High(IndicRanges);
  while L <= R do
  begin
    M := L + (R - L) div 2;
    if C < IndicRanges[M].First then
      R := M - 1
    else
    if C > IndicRanges[M].Last then
      L := M + 1
    else
      Exit(IndicRanges[M].Value);
  end;
  Result := icNone;
end;

function IsPictographic(C: Cardinal): Boolean;
var
  L, R, M: Integer;
begin
  L := 0;
  R := High(PictographicRanges);
  while L <= R do
  begin
    M := L + (R - L) div 2;
    if C < PictographicRanges[M].First then
      R := M - 1
    else
    if C > PictographicRanges[M].Last then
      L := M + 1
    else
      Exit(PictographicRanges[M].Value);
  end;
  Result := False;
end;

function ModernGraphemeBoundaries(const AText: string): TModernGraphemeBoundaries;
var
  ByteIndex, ByteCount, Position, Used, RICount, IndicState: Integer;
  C: Cardinal;
  Current, Previous: TGraphemeClass;
  Indic: TIndicClass;
  BreakHere, Pictographic, EPSequence, ZWJAfterEP: Boolean;
begin
  { One scan with bounded state implements default extended grapheme rules
    GB3..GB13 / GB999, Unicode 17 UAX #29 revision 47. No shaping/normalization. }
  Result := nil;
  SetLength(Result, Length(AText) + 1);  { upper bound, one offset per byte }
  Result[0] := 0;
  Used      := 1;
  Position  := 0;
  ByteIndex := 1;
  Previous  := gbOther;
  RICount   := 0;
  IndicState := 0;
  EPSequence := False;
  ZWJAfterEP := False;
  while ByteIndex <= Length(AText) do
  begin
    C := UTF8CodepointToUnicode(@AText[ByteIndex], ByteCount);
    if (ByteCount <= 0) or (ByteCount > Length(AText) - ByteIndex + 1) then
    begin
      C := $FFFD;
      ByteCount := 1;
    end;
    Current   := GraphemeClass(C);
    Indic     := IndicClass(C);
    Pictographic := IsPictographic(C);
    BreakHere := True;
    if (Previous = gbCR) and (Current = gbLF) then
      BreakHere := False
    else
    if (Previous in [gbCR, gbLF, gbControl]) or (Current in [gbCR, gbLF, gbControl]) then
      BreakHere := True
    else
    if (Previous = gbL) and (Current in [gbL, gbV, gbLV, gbLVT]) then
      BreakHere := False
    else
    if (Previous in [gbLV, gbV]) and (Current in [gbV, gbT]) then
      BreakHere := False
    else
    if (Previous in [gbLVT, gbT]) and (Current = gbT) then
      BreakHere := False
    else
    if Current in [gbExtend, gbZWJ, gbSpacingMark] then
      BreakHere := False
    else
    if Previous = gbPrepend then
      BreakHere := False
    else
    if (Indic = icConsonant) and (IndicState = 2) then
      BreakHere := False
    else
    if Pictographic and (Previous = gbZWJ) and ZWJAfterEP then
      BreakHere := False
    else
    if (Previous = gbRI) and (Current = gbRI) and Odd(RICount) then
      BreakHere := False;
    if (Position > 0) and BreakHere then
    begin
      Result[Used] := Position;
      Inc(Used);
    end;

    case Indic of
      icConsonant:
        IndicState := 1;
      icLinker:
        if IndicState > 0 then
          IndicState := 2;
      icExtend: ;
      else
        IndicState := 0;
    end;
    ZWJAfterEP := (Current = gbZWJ) and EPSequence;
    if Pictographic then
      EPSequence := True
    else
    if Current <> gbExtend then
      EPSequence := False;
    if Current = gbRI then
      Inc(RICount)
    else
      RICount := 0;
    Previous  := Current;
    Inc(ByteIndex, ByteCount);
    Inc(Position);
  end;
  if Position > 0 then
  begin
    Result[Used] := Position;
    Inc(Used);
  end;
  SetLength(Result, Used);
end;

function ModernBoundaryIndex(const ABounds: TModernGraphemeBoundaries; APosition: Integer;
  ARoundUp: Boolean): Integer;
var
  L, R, M: Integer;
begin
  { Lower bound, optionally returning the preceding boundary for interior offsets. }
  if Length(ABounds) = 0 then
    Exit(-1);
  L := 0;
  R := High(ABounds);
  while L < R do
  begin
    M := L + (R - L) div 2;
    if ABounds[M] < APosition then
      L := M + 1
    else
      R := M;
  end;
  if not ARoundUp and (ABounds[L] > APosition) and (L > 0) then
    Dec(L);
  Result := L;
end;

end.
