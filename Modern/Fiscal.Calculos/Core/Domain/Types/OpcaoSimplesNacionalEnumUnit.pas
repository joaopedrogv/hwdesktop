unit OpcaoSimplesNacionalEnumUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/input/basecalculo/enumeration/OpcaoSimplesNacional.java
// Mapeamento: osnNaoDefinido representa o null do Java e nao e produzido por DeCodigo.

interface

type
  OpcaoSimplesNacional = (
    osnNaoDefinido = 0,
    osnNaoOptante = 1,
    osnMei = 2,
    osnOptanteMeEpp = 3,
    osnOptantePendente = 4
  );

function OpcaoSimplesNacionalDeCodigo(ACodigo: Integer): OpcaoSimplesNacional;
function OpcaoSimplesNacionalCodigo(AOpcao: OpcaoSimplesNacional): Integer;
function OpcaoSimplesNacionalDescricao(AOpcao: OpcaoSimplesNacional): string;
function OpcaoSimplesNacionalEhOptante(AOpcao: OpcaoSimplesNacional): Boolean;
function OpcaoSimplesNacionalEhMei(AOpcao: OpcaoSimplesNacional): Boolean;
function OpcaoSimplesNacionalExigeRegimeApuracao(
  AOpcao: OpcaoSimplesNacional): Boolean;
function OpcaoSimplesNacionalProibeRegimeApuracao(
  AOpcao: OpcaoSimplesNacional): Boolean;
function OpcaoSimplesNacionalEhPendente(AOpcao: OpcaoSimplesNacional): Boolean;
function OpcaoSimplesNacionalVedaLocacao(AOpcao: OpcaoSimplesNacional): Boolean;
function OpcaoSimplesNacionalBaseSNInaplicavel(
  AOpcao: OpcaoSimplesNacional): Boolean;

implementation

uses
  SysUtils;

function OpcaoSimplesNacionalDeCodigo(ACodigo: Integer): OpcaoSimplesNacional;
begin
  case ACodigo of
    1: Result := osnNaoOptante;
    2: Result := osnMei;
    3: Result := osnOptanteMeEpp;
    4: Result := osnOptantePendente;
  else
    raise Exception.CreateFmt('Código inválido para OpcaoSimplesNacional: %d',
      [ACodigo]);
  end;
end;

function OpcaoSimplesNacionalCodigo(AOpcao: OpcaoSimplesNacional): Integer;
begin
  case AOpcao of
    osnNaoOptante: Result := 1;
    osnMei: Result := 2;
    osnOptanteMeEpp: Result := 3;
    osnOptantePendente: Result := 4;
  else
    Result := 0;
  end;
end;

function OpcaoSimplesNacionalDescricao(AOpcao: OpcaoSimplesNacional): string;
begin
  case AOpcao of
    osnNaoOptante: Result := 'Não Optante';
    osnMei: Result := 'MEI';
    osnOptanteMeEpp: Result := 'Optante ME/EPP';
    osnOptantePendente: Result := 'Optante Pendente';
  else
    Result := '';
  end;
end;

function OpcaoSimplesNacionalEhOptante(
  AOpcao: OpcaoSimplesNacional): Boolean;
begin
  Result := (AOpcao = osnOptanteMeEpp) or (AOpcao = osnOptantePendente);
end;

function OpcaoSimplesNacionalEhMei(AOpcao: OpcaoSimplesNacional): Boolean;
begin
  Result := AOpcao = osnMei;
end;

function OpcaoSimplesNacionalExigeRegimeApuracao(
  AOpcao: OpcaoSimplesNacional): Boolean;
begin
  Result := OpcaoSimplesNacionalEhOptante(AOpcao);
end;

function OpcaoSimplesNacionalProibeRegimeApuracao(
  AOpcao: OpcaoSimplesNacional): Boolean;
begin
  Result := AOpcao = osnNaoOptante;
end;

function OpcaoSimplesNacionalEhPendente(
  AOpcao: OpcaoSimplesNacional): Boolean;
begin
  Result := AOpcao = osnOptantePendente;
end;

function OpcaoSimplesNacionalVedaLocacao(
  AOpcao: OpcaoSimplesNacional): Boolean;
begin
  Result := (AOpcao = osnMei) or (AOpcao = osnOptanteMeEpp);
end;

function OpcaoSimplesNacionalBaseSNInaplicavel(
  AOpcao: OpcaoSimplesNacional): Boolean;
begin
  Result := (AOpcao = osnNaoOptante) or (AOpcao = osnMei);
end;

end.
