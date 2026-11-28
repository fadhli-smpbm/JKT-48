unit uParser;
{$mode objfpc}{$H+}

interface
procedure EvalExpr;
procedure ExecStmt;
procedure ExecGunakan;

implementation
uses uLexer, uVM, uError, uImport, SysUtils, Classes;

var
  HasilExpr: Integer;

function BacaFile(FN: string): string;
var L: TStringList;
begin
  L := TStringList.Create;
  try
    if FileExists(FN) then L.LoadFromFile(FN);
    Result := L.Text;
  finally
    L.Free;
  end;
end;

procedure EvalExpr;
begin
  if AdaError = 1 then Exit;
  if CurToken = 30 then
  begin
    HasilExpr := StrKeAngka(CurText);
    NextToken;
  end
  else if CurToken = 99 then
  begin
    HasilExpr := AmbilVar(CurText);
    NextToken;
  end
  else TampilError('Diharapkan angka atau variabel, tapi ketemu: ' + CurText, Baris, Kolom);
end;

procedure ExecGunakan;
var
  NamaModul: string;
  PathFile: string;
  KodeImport: string;
  SimpanKode: string;
  SimpanI, SimpanPanjang, SimpanBaris, SimpanKolom: Integer;
begin
  // CurToken sekarang = 60 (ꦒꦸꦤꦏꦏꦺ)
  NextToken;
  if (CurToken = 31) or (CurToken = 99) then
    NamaModul := CurText
  else begin
    TampilError('Setelah ꦒꦸꦤꦏꦏꦺ harus ada nama file, contoh: ꦒꦸꦤꦏꦏꦺ ''src/lexer.jkf'';', Baris, Kolom);
    Exit;
  end;
  NextToken;
  CekToken(41, CurToken, 'Setelah ꦒꦸꦤꦏꦏꦺ harus ada ;', Baris, Kolom);
  if AdaError = 1 then Exit;
  NextToken;
  if SudahDiImport(NamaModul) then Exit;
  PathFile := CariFileModul(NamaModul);
  if PathFile = '' then begin
    TampilError('File modul tidak ditemukan: ' + NamaModul, Baris, Kolom);
    Exit;
  end;
  TandaiDiImport(NamaModul);
  SimpanKode := Kode; SimpanI := I; SimpanPanjang := Panjang;
  SimpanBaris := Baris; SimpanKolom := Kolom;
  KodeImport := BacaFile(PathFile);
  InitLexer(KodeImport);
  NextToken;
  while (CurToken <> 0) and (AdaError = 0) do
  begin
    ExecStmt;
    if CurToken = 41 then NextToken;
    if CurToken = 0 then Break;
  end;
  Kode := SimpanKode; I := SimpanI; Panjang := SimpanPanjang;
  Baris := SimpanBaris; Kolom := SimpanKolom;
end;

procedure ExecStmt;
var NamaVar: string;
begin
  if AdaError = 1 then Exit;
  if CurToken = 60 then
  begin
    ExecGunakan;
    ExecStmt;
    Exit;
  end;
  if CurToken = 10 then // ꦩꦸꦭꦶ
  begin
    NextToken;
    ExecStmt;
    if CurToken = 41 then NextToken;
    ExecStmt;
  end
  else if CurToken = 20 then // ꦠꦸꦭꦶꦱ꧀
  begin
    NextToken;
    CekToken(45, CurToken, 'Setelah ꦠꦸꦭꦶꦱ꧀ harus ada (', Baris, Kolom);
    if AdaError = 1 then Exit;
    NextToken;
    EvalExpr;
    CekToken(46, CurToken, 'Setelah ekspresi di ꦠꦸꦭꦶꦱ꧀ harus ada )', Baris, Kolom);
    if AdaError = 1 then Exit;
    NextToken;
    WriteLn(HasilExpr);
  end
  else if CurToken = 99 then // variabel := expr
  begin
    NamaVar := CurText;
    NextToken;
    CekToken(40, CurToken, 'Setelah nama variabel harus ada :=', Baris, Kolom);
    if AdaError = 1 then Exit;
    NextToken;
    EvalExpr;
    SimpanVar(NamaVar, HasilExpr);
  end
  else if CurToken = 11 then // ꦫꦩ꧀ꦥꦸꦁ
  begin
    // berhenti, jangan error
  end
  else if CurToken = 0 then
  begin
    // EOF
  end
  else TampilError('Statement tidak dikenal, mungkin lupa ꦩꦸꦭꦶ atau salah ketik keyword', Baris, Kolom);
end;

end.