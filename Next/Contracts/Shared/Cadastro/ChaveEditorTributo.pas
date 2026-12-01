unit ChaveEditorTributo;

interface

uses
  TipoTributoFiscalEnumUnit;

// A chave da aba identifica o tributo e, na alteracao, o registro: inclusao:<tributo> e <tributo>:<Id>.
function ChaveInclusaoTributo(ATributo: TipoTributoFiscalEnum): string;
function ChaveRegistroTributo(ATributo: TipoTributoFiscalEnum; const AId: string): string;
// Leitor unico dos dois formatos; chave invalida interrompe antes de qualquer editor.
procedure LerChaveEditor(const AChave: string; out ATributo: TipoTributoFiscalEnum; out AId: string);

implementation

uses
  System.SysUtils;

const
  Separador = ':';
  PrefixoInclusao = 'inclusao';
  ChaveInvalida = 'Chave de editor inválida: ';

function ChaveInclusaoTributo(ATributo: TipoTributoFiscalEnum): string;
begin
  Result := PrefixoInclusao + Separador + IntToStr(Ord(ATributo));
end;

function ChaveRegistroTributo(ATributo: TipoTributoFiscalEnum; const AId: string): string;
begin
  Result := IntToStr(Ord(ATributo)) + Separador + Trim(AId);
end;

procedure LerChaveEditor(const AChave: string; out ATributo: TipoTributoFiscalEnum; out AId: string);
var
  Texto: string;
  Posicao: Integer;
  Codigo: Integer;
  Token: string;
begin
  Texto := Trim(AChave);
  Posicao := Pos(Separador, Texto);
  if Posicao = 0 then
    raise Exception.Create(ChaveInvalida + AChave);

  Token := Copy(Texto, 1, Posicao - 1);
  AId := '';

  // Somente o formato de alteracao exige identificador.
  if SameText(Token, PrefixoInclusao) then
    Token := Copy(Texto, Posicao + 1, Length(Texto))
  else
  begin
    AId := Trim(Copy(Texto, Posicao + 1, Length(Texto)));
    if AId = '' then
      raise Exception.Create(ChaveInvalida + AChave);
  end;

  Codigo := StrToIntDef(Trim(Token), Ord(tfIndefinido));
  if (Codigo <> Ord(tfIBSCBS)) and (Codigo <> Ord(tfIS)) then
    raise Exception.Create(ChaveInvalida + AChave);

  ATributo := TipoTributoFiscalEnum(Codigo);
end;

end.
