unit TipoDfeClassificacaoServiceUnit;

interface

uses
  TipoComunsUnit,
  TipoDfeEtdUnit,
  TipoDfeClassificacaoEtdUnit,
  ITipoDfeClassificacaoRepositoryUnit;

type
  TipoDfeClassificacaoService = class
  private
    FRepository: ITipoDfeClassificacaoRepository;
  public
    constructor Create(Repository: ITipoDfeClassificacaoRepository);

    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList;
    procedure ValidarVinculo(
      const TipoDfe: TipoDfeEtd;
      ClassificacaoId: Integer;
      const CClassTrib, Tributos: string;
      Data: TDate
    );
  end;

implementation

uses
  SysUtils,
  CodigosErroValidacao,
  EValidacaoRTCUnit;

{ TipoDfeClassificacaoService }

constructor TipoDfeClassificacaoService.Create(Repository: ITipoDfeClassificacaoRepository);
begin
  FRepository := Repository;
end;

function TipoDfeClassificacaoService.Buscar(
  ClassificacaoId: Integer;
  Data: TDate
): TipoDfeClassificacaoEtdList;
begin
  Result := FRepository.Buscar(ClassificacaoId, Data);
end;

procedure TipoDfeClassificacaoService.ValidarVinculo(
  const TipoDfe: TipoDfeEtd;
  ClassificacaoId: Integer;
  const CClassTrib, Tributos: string;
  Data: TDate
);
var
  Vinculos: TipoDfeClassificacaoEtdList;
  I: Integer;
begin
  if TipoDfe.IsNull then
    Exit;

  Vinculos := FRepository.Buscar(ClassificacaoId, Data);
  try
    for I := 0 to Vinculos.Count - 1 do
      if TipoDfeClassificacaoEtd(Vinculos.Items[I]).TipoDfe.Id = TipoDfe.Id then
        Exit;

    raise EValidacaoRTC.Create(CODIGO_CLASSIFICACAO_NAO_VINCULADA_TIPO_DFE, Format(
      'Classificação Tributária de código %s não vinculada ao tipo de documento fiscal (tpDoc) %d (%s)',
      [CClassTrib, TipoDfe.Tipo.Value, Tributos]));
  finally
    Vinculos.Free();
  end;
end;

end.
