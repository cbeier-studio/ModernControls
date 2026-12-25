{ ParchmentCodec - exporta um TParchDocument para HTML e texto puro. }
unit ModernParchmentCodec;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs, fpjson, ModernParchmentDocument;

function DocumentToHTML(Doc: TParchDocument): string;
function DocumentToPlainText(Doc: TParchDocument): string;

implementation

function HtmlEscape(const S: UnicodeString): string;
var
  I: Integer;
  R: UnicodeString;
begin
  R := '';
  for I := 1 to Length(S) do
    case S[I] of
      '&': R := R + '&amp;';
      '<': R := R + '&lt;';
      '>': R := R + '&gt;';
      '"': R := R + '&quot;';
    else
      R := R + S[I];
    end;
  Result := UTF8Encode(R);
end;

function ARGBToCss(V: Int64): string;
begin
  Result := '#' + IntToHex((V shr 16) and $FF, 2) + IntToHex((V shr 8) and $FF, 2) +
    IntToHex(V and $FF, 2);
end;

function RunToHTML(R: TParchRun): string;
var
  A: TJSONObject;
  Css, Url: string;
begin
  if R.Embed <> nil then
  begin
    if R.Embed.Get('_type', '') = 'image' then
      Exit('<img src="' + HtmlEscape(UTF8Decode(R.Embed.Get('source', ''))) + '" style="max-width:100%">');
    Exit('');
  end;
  Result := HtmlEscape(R.Text);
  A := R.Attrs;
  if A = nil then Exit;
  if AttrIsTrue(A, 'c') then Result := '<code>' + Result + '</code>';
  if AttrIsTrue(A, 'b') then Result := '<strong>' + Result + '</strong>';
  if AttrIsTrue(A, 'i') then Result := '<em>' + Result + '</em>';
  if AttrIsTrue(A, 'u') then Result := '<u>' + Result + '</u>';
  if AttrIsTrue(A, 's') then Result := '<s>' + Result + '</s>';
  Css := '';
  if A.Find('fg') <> nil then Css := Css + 'color:' + ARGBToCss(A.Find('fg').AsInt64) + ';';
  if A.Find('bg') <> nil then Css := Css + 'background:' + ARGBToCss(A.Find('bg').AsInt64) + ';';
  if Css <> '' then Result := '<span style="' + Css + '">' + Result + '</span>';
  if (A.Find('a') <> nil) and (A.Find('a').JSONType = jtString) then
  begin
    Url := A.Find('a').AsString;
    Result := '<a href="' + HtmlEscape(UTF8Decode(Url)) + '">' + Result + '</a>';
  end;
end;

function CheckStyle(const Blk: string): string;
begin
  if Blk = 'cl' then Result := ' style="list-style:none;padding-left:1em"' else Result := '';
end;

function DocumentToHTML(Doc: TParchDocument): string;
var
  Lines: TObjectList;
  I, J: Integer;
  L: TParchLine;
  Inner, Blk, OpenBlk, Tag, Style, Al: string;
  H: Integer;

  procedure CloseBlock;
  begin
    if OpenBlk = '' then Exit;
    if OpenBlk = 'ol' then Result := Result + '</ol>' + LineEnding
    else if (OpenBlk = 'ul') or (OpenBlk = 'cl') then Result := Result + '</ul>' + LineEnding
    else if OpenBlk = 'quote' then Result := Result + '</blockquote>' + LineEnding
    else if OpenBlk = 'code' then Result := Result + '</pre>' + LineEnding;
    OpenBlk := '';
  end;

begin
  Result := '';
  OpenBlk := '';
  Lines := TObjectList.Create(True);
  try
    Doc.BuildLines(Lines);
    for I := 0 to Lines.Count - 1 do
    begin
      L := TParchLine(Lines[I]);
      Blk := L.StrAttr('block');
      H := L.IntAttr('heading');
      Al := L.StrAttr('alignment');
      Style := '';
      if (Al <> '') and (Al <> 'left') then Style := 'text-align:' + Al + ';';
      if L.IntAttr('indent') > 0 then Style := Style + 'margin-left:' + IntToStr(L.IntAttr('indent') * 2) + 'em;';
      if Style <> '' then Style := ' style="' + Style + '"';

      if (L.Runs.Count = 1) and (TParchRun(L.Runs[0]).Embed <> nil) and
         (TParchRun(L.Runs[0]).Embed.Get('_type', '') = 'hr') then
      begin
        CloseBlock;
        Result := Result + '<hr>' + LineEnding;
        Continue;
      end;

      Inner := '';
      for J := 0 to L.Runs.Count - 1 do
        Inner := Inner + RunToHTML(TParchRun(L.Runs[J]));

      if Blk <> OpenBlk then
      begin
        CloseBlock;
        if Blk = 'ol' then Result := Result + '<ol>' + LineEnding
        else if (Blk = 'ul') or (Blk = 'cl') then Result := Result + '<ul' +
          CheckStyle(Blk) + '>' + LineEnding
        else if Blk = 'quote' then Result := Result + '<blockquote>' + LineEnding
        else if Blk = 'code' then Result := Result + '<pre>';
        OpenBlk := Blk;
      end;

      if (Blk = 'ul') or (Blk = 'ol') then
        Result := Result + '<li' + Style + '>' + Inner + '</li>' + LineEnding
      else if Blk = 'cl' then
      begin
        if L.BoolAttr('checked') then Tag := '&#9745; ' else Tag := '&#9744; ';
        Result := Result + '<li' + Style + '>' + Tag + Inner + '</li>' + LineEnding;
      end
      else if Blk = 'code' then
        Result := Result + Inner + LineEnding
      else if Blk = 'quote' then
        Result := Result + '<p' + Style + '>' + Inner + '</p>' + LineEnding
      else if H > 0 then
        Result := Result + '<h' + IntToStr(H) + Style + '>' + Inner + '</h' + IntToStr(H) + '>' + LineEnding
      else
        Result := Result + '<p' + Style + '>' + Inner + '</p>' + LineEnding;
    end;
    CloseBlock;
  finally
    Lines.Free;
  end;
end;

function DocumentToPlainText(Doc: TParchDocument): string;
begin
  Result := UTF8Encode(Doc.PlainText(0, Doc.TextLength - 1));
end;

end.
