unit RegimeApuracaoIbsCbsSNEnumUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/input/basecalculo/enumeration/RegimeApuracaoIbsCbsSN.java
// Mapeamento: raicsnNaoDefinido representa o null do Java e nao e produzido por DeCodigo.

interface

type
  RegimeApuracaoIbsCbsSN = (
    raicsnNaoDefinido = 0,
    raicsnIbsCbsPeloSN = 1,
    raicsnCbsPeloSNIbsRegular = 2,
    raicsnAmbosRegulares = 3
  );

function RegimeApuracaoIbsCbsSNDeCodigo(
  ACodigo: Integer): RegimeApuracaoIbsCbsSN;
function RegimeApuracaoIbsCbsSNCodigo(
  ARegime: RegimeApuracaoIbsCbsSN): Integer;
function RegimeApuracaoIbsCbsSNDescricao(
  ARegime: RegimeApuracaoIbsCbsSN): string;
function RegimeApuracaoIbsCbsSNCalculaBaseSN(
  ARegime: RegimeApuracaoIbsCbsSN): Boolean;

implementation

uses
  SysUtils;

function RegimeApuracaoIbsCbsSNDeCodigo(
  ACodigo: Integer): RegimeApuracaoIbsCbsSN;
begin
  case ACodigo of
    1: Result := raicsnIbsCbsPeloSN;
    2: Result := raicsnCbsPeloSNIbsRegular;
    3: Result := raicsnAmbosRegulares;
  else
    raise Exception.CreateFmt(
      'Código inválido para RegimeApuracaoIbsCbsSN: %d', [ACodigo]);
  end;
end;

function RegimeApuracaoIbsCbsSNCodigo(
  ARegime: RegimeApuracaoIbsCbsSN): Integer;
begin
  case ARegime of
    raicsnIbsCbsPeloSN: Result := 1;
    raicsnCbsPeloSNIbsRegular: Result := 2;
    raicsnAmbosRegulares: Result := 3;
  else
    Result := 0;
  end;
end;

function RegimeApuracaoIbsCbsSNDescricao(
  ARegime: RegimeApuracaoIbsCbsSN): string;
begin
  case ARegime of
    raicsnIbsCbsPeloSN: Result := 'IBS+CBS pelo SN';
    raicsnCbsPeloSNIbsRegular: Result := 'CBS pelo SN + IBS regular';
    raicsnAmbosRegulares: Result := 'Ambos regulares';
  else
    Result := '';
  end;
end;

function RegimeApuracaoIbsCbsSNCalculaBaseSN(
  ARegime: RegimeApuracaoIbsCbsSN): Boolean;
begin
  Result := (ARegime <> raicsnNaoDefinido) and
    (ARegime <> raicsnAmbosRegulares);
end;

end.
