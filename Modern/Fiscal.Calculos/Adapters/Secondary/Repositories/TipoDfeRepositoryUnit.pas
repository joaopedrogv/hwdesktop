unit TipoDfeRepositoryUnit;

interface

uses
  ITipoDfeRepositoryUnit,
  TipoDfeEtdUnit,
  ParameterValueUnit,
  TipoComunsUnit;

type
  TipoDfeRepository = class(ITipoDfeRepository)
  private
    function ObterPorSQL(const SQL: string; const Params: ParametersValues): TipoDfeEtd;
  public
    function BuscarPorTipo(Tipo: Integer; Data: TDate): TipoDfeEtd; override;
    function BuscarPorId(Id: Integer): TipoDfeEtd; override;
  end;

implementation

uses
  SysUtils;

function TipoDfeRepository.ObterPorSQL(const SQL: string; const Params: ParametersValues): TipoDfeEtd;
begin
  with FConnection.CreateQuery(SQL, Params) do
  try
    if IsEmpty then
      Result := TipoDfeEtd.NullInstance()

    else
      Result := TipoDfeEtd.CreateEtd(
        FieldAsInteger('TPDF_ID'),
        FieldAsIntNullable('TPDF_TIPO'),
        FieldAsString('TPDF_SIGLA'),
        FieldAsString('TPDF_DESCRICAO'),
        FieldAsDate('TPDF_INICIO_VIGENCIA'),
        FieldAsDateNullable('TPDF_FIM_VIGENCIA'),
        FieldAsInteger('TPDF_B_PERMITE_NCM_ZERO') <> 0,
        FieldAsInteger('TPDF_B_POSSUI_TRATAMENTO_CALCULADORA') <> 0
      );

  finally
    FreeQueryResult();
  end;
end;

function TipoDfeRepository.BuscarPorTipo(Tipo: Integer; Data: TDate): TipoDfeEtd;
begin
  Result := ObterPorSQL(
    'SELECT TPDF_ID, TPDF_TIPO, TPDF_SIGLA, TPDF_DESCRICAO, TPDF_INICIO_VIGENCIA, ' +
    '       TPDF_FIM_VIGENCIA, TPDF_B_PERMITE_NCM_ZERO, TPDF_B_POSSUI_TRATAMENTO_CALCULADORA ' +
    'FROM RTC_TIPO_DFE ' +
    'WHERE TPDF_TIPO = :TIPO ' +
    'AND TPDF_INICIO_VIGENCIA <= :DATA ' +
    'AND (TPDF_FIM_VIGENCIA IS NULL OR TPDF_FIM_VIGENCIA >= :DATA) ',
    ParametersBuilder.Create(2)
      .ByName('TIPO', Tipo)
      .ByName('DATA', Data)
      .Build()
  );
end;

function TipoDfeRepository.BuscarPorId(Id: Integer): TipoDfeEtd;
begin
  Result := ObterPorSQL(
    'SELECT TPDF_ID, TPDF_TIPO, TPDF_SIGLA, TPDF_DESCRICAO, TPDF_INICIO_VIGENCIA, ' +
    '       TPDF_FIM_VIGENCIA, TPDF_B_PERMITE_NCM_ZERO, TPDF_B_POSSUI_TRATAMENTO_CALCULADORA ' +
    'FROM RTC_TIPO_DFE ' +
    'WHERE TPDF_ID = :ID ',
    ParametersBuilder.Create(1)
      .ByName('ID', Id)
      .Build()
  );
end;

end.