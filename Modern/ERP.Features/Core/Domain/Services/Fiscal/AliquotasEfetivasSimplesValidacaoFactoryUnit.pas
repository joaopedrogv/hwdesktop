unit AliquotasEfetivasSimplesValidacaoFactoryUnit;

interface

uses
  IEntityValidatorUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  AliquotasEfetivasSimplesValidacaoFactory = class
  public
    class function Build(const AAliquotas: AliquotasEfetivasSimplesEtd): IEntityValidator; static;
  end;

implementation

uses
  SysUtils,
  EntityValidatorFactoryUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesMetadataUnit;

function PeriodoValido(const APeriodo: string): Boolean;
var
  indice: Integer;
  ano: Integer;
  mes: Integer;
begin
  Result := Length(APeriodo) = 6;

  if not Result then
    Exit;

  for indice := 1 to Length(APeriodo) do
    if (APeriodo[indice] < '0') or (APeriodo[indice] > '9') then
    begin
      Result := False;
      Exit;
    end;

  ano := StrToInt(Copy(APeriodo, 1, 4));
  mes := StrToInt(Copy(APeriodo, 5, 2));
  Result := (ano >= 2000) and (ano <= 2999) and (mes >= 1) and (mes <= 12);
end;

procedure ValidarPar(const AValidator: IEntityValidator; const AAtributo: string;
  const APar: ParAliquotasSimples);
begin
  AValidator.Field(AAtributo + '.PCBS', APar.PCBS).HasMinValue(0).HasMaxValue(999.9999);
  AValidator.Field(AAtributo + '.PIBS', APar.PIBS).HasMinValue(0).HasMaxValue(999.9999);
end;

{ AliquotasEfetivasSimplesValidacaoFactory }

class function AliquotasEfetivasSimplesValidacaoFactory.Build(
  const AAliquotas: AliquotasEfetivasSimplesEtd): IEntityValidator;
begin
  Result := EntityValidatorFactory.Builder(TAliquotasEfetivasSimplesMetadata.GetMetadata());

  if AAliquotas = nil then
  begin
    Result.Add('Periodo', 'Informe a linha de alíquotas efetivas.');
    Exit;
  end;

  if not PeriodoValido(AAliquotas.Periodo) then
    Result.Add('Periodo', 'Informe o período no formato AAAAMM, com mês entre 01 e 12 e ano entre 2000 e 2999.');

  ValidarPar(Result, 'AnexoI', AAliquotas.AnexoI);
  ValidarPar(Result, 'AnexoII', AAliquotas.AnexoII);
  ValidarPar(Result, 'AnexoIII', AAliquotas.AnexoIII);
  ValidarPar(Result, 'AnexoIIISemRedistribuicao', AAliquotas.AnexoIIISemRedistribuicao);
  ValidarPar(Result, 'AnexoIV', AAliquotas.AnexoIV);
  ValidarPar(Result, 'AnexoIVSemRedistribuicao', AAliquotas.AnexoIVSemRedistribuicao);
  ValidarPar(Result, 'AnexoV', AAliquotas.AnexoV);
  ValidarPar(Result, 'AnexoVSemRedistribuicao', AAliquotas.AnexoVSemRedistribuicao);
end;

end.
