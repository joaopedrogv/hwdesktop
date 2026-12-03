unit AliquotasSimplesTypesUnit;

interface

uses
  CurrencyNullableUnit;

type
  ParAliquotasSimples = record
  private
    FPCBS: CurrencyNullable;
    FPIBS: CurrencyNullable;
  public
    class function Create(const APCBS, APIBS: CurrencyNullable): ParAliquotasSimples; static;
    class function Vazio: ParAliquotasSimples; static;

    function TemValor: Boolean;

    property PCBS: CurrencyNullable read FPCBS write FPCBS;
    property PIBS: CurrencyNullable read FPIBS write FPIBS;
  end;

function PeriodoSimplesExibicao(const APeriodo: string): string;
function AvisoIbsComRegimeRegular(const APeriodoExibicao: string): string;
function AvisoRegimeRegularNoMes(const APeriodoExibicao: string): string;

implementation

{ ParAliquotasSimples }

class function ParAliquotasSimples.Create(const APCBS, APIBS: CurrencyNullable): ParAliquotasSimples;
begin
  Result.FPCBS := APCBS;
  Result.FPIBS := APIBS;
end;

class function ParAliquotasSimples.Vazio: ParAliquotasSimples;
begin
  Result.FPCBS := CurrencyNullable.NullInstance();
  Result.FPIBS := CurrencyNullable.NullInstance();
end;

function ParAliquotasSimples.TemValor: Boolean;
begin
  Result := FPCBS.HasValue or FPIBS.HasValue;
end;

function PeriodoSimplesExibicao(const APeriodo: string): string;
begin
  if Length(APeriodo) = 6 then
    Result := Copy(APeriodo, 5, 2) + '/' + Copy(APeriodo, 1, 4)
  else
    Result := APeriodo;
end;

function AvisoIbsComRegimeRegular(const APeriodoExibicao: string): string;
begin
  Result := 'Período ' + APeriodoExibicao + ': há alíquotas de IBS preenchidas, mas o regime IBS/CBS do ' +
    'Simples Nacional é IBS regular e CBS no DAS. Confira os valores.';
end;

function AvisoRegimeRegularNoMes(const APeriodoExibicao: string): string;
begin
  Result := 'Período ' + APeriodoExibicao + ': o regime IBS/CBS do Simples Nacional é IBS e CBS no regime ' +
    'regular em todo o mês; a linha de alíquotas não é necessária.';
end;

end.
