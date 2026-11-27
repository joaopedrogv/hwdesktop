unit TipoDfeServiceUnit;

interface

uses
  TipoComunsUnit,
  IntegerNullableUnit,
  TipoDfeEtdUnit,
  ITipoDfeRepositoryUnit;

type
  ITipoDfeService = interface
    ['{3B0B1D3E-5C3E-4A6B-9E1F-2D7C8A4F6B12}']
    function BuscarPorTipo(const Tipo: IntegerNullable; Data: TDate): TipoDfeEtd;
  end;

  TipoDfeService = class(TInterfacedObject, ITipoDfeService)
  private
    FRepository: ITipoDfeRepository;
  public
    constructor Create(Repository: ITipoDfeRepository);
    function BuscarPorTipo(const Tipo: IntegerNullable; Data: TDate): TipoDfeEtd;
  end;

implementation

uses
  SysUtils,
  CodigosErroValidacao,
  EValidacaoRTCUnit;

{ TipoDfeService }

constructor TipoDfeService.Create(Repository: ITipoDfeRepository);
begin
  FRepository := Repository;
end;

function TipoDfeService.BuscarPorTipo(const Tipo: IntegerNullable; Data: TDate): TipoDfeEtd;
begin
  if Tipo.IsNull then
  begin
    Result := TipoDfeEtd.NullInstance();
    Exit;
  end;

  Result := FRepository.BuscarPorTipo(Tipo.Value, Data);

  if Result.IsNull then
    raise EValidacaoRTC.Create(
      CODIGO_TIPO_DFE_NAO_ENCONTRADO,
      Format('Tipo de documento fiscal (tpDoc) de código %d não encontrado ou fora de vigência na data %s',
        [Tipo.Value, FormatDateTime('yyyy-MM-dd', Data)]));

  if not Result.PossuiTratamento then
    raise EValidacaoRTC.Create(
      CODIGO_TIPO_DFE_NAO_TRATADO,
      Format('Tipo de documento fiscal (tpDoc) de código %d (%s) não possui tratamento implementado na calculadora',
        [Result.Tipo.Value, Result.Sigla]));
end;

end.