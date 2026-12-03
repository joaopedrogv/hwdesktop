unit FakeFonteRequisicaoSimplesUnit;

interface

uses
  TipoComunsUnit,
  BooleanNullableUnit,
  AliquotasAnexoSimplesUnit,
  LinhaAliquotasSimplesUnit,
  ResolucaoAliquotaItemDomainUnit,
  ResolucaoAliquotasNaoAssistidoDomainUnit,
  ErroDetalheUnit,
  CalculoSimplesUnificadoServiceUnit;

type
  FakeFonteRequisicaoSimples = class(TInterfacedObject,
    IFonteRequisicaoSimples)
  private
    FLinhaPresente: Boolean;
    FErros: ErroDetalheArray;
    FChamadasObter: Integer;
  public
    constructor Create(ALinhaPresente: Boolean;
      const AErros: ErroDetalheArray);
    function Obter(AData: TDateTime; var AErros: ErroDetalheArray;
      out ALinha: LinhaAliquotasSimples): Boolean;
    function MontarResolucao(const ALinha: LinhaAliquotasSimples;
      const AItens: ResolucaoAliquotaItemDomainArray;
      const AAvisos: TArrayString): ResolucaoAliquotasNaoAssistidoDomain;
    property ChamadasObter: Integer read FChamadasObter;
  end;

implementation

constructor FakeFonteRequisicaoSimples.Create(ALinhaPresente: Boolean;
  const AErros: ErroDetalheArray);
begin
  inherited Create;
  FLinhaPresente := ALinhaPresente;
  FErros := AErros;
end;

function FakeFonteRequisicaoSimples.Obter(AData: TDateTime;
  var AErros: ErroDetalheArray; out ALinha: LinhaAliquotasSimples): Boolean;
var
  Posicao, I: Integer;
begin
  Inc(FChamadasObter);
  Result := FLinhaPresente;
  if FLinhaPresente then
    ALinha := LinhaAliquotasSimples.Create(BooleanNullable.NullInstance, False,
      AliquotasAnexoSimples.NullInstance, AliquotasAnexoSimples.NullInstance,
      AliquotasAnexoSimples.NullInstance, AliquotasAnexoSimples.NullInstance,
      AliquotasAnexoSimples.NullInstance)
  else
    ALinha := LinhaAliquotasSimples.NullInstance;
  for I := 0 to High(FErros) do
  begin
    Posicao := Length(AErros);
    SetLength(AErros, Posicao + 1);
    AErros[Posicao] := FErros[I];
  end;
end;

function FakeFonteRequisicaoSimples.MontarResolucao(
  const ALinha: LinhaAliquotasSimples;
  const AItens: ResolucaoAliquotaItemDomainArray;
  const AAvisos: TArrayString): ResolucaoAliquotasNaoAssistidoDomain;
begin
  Result := ResolucaoAliquotasNaoAssistidoDomain.Create(ALinha.FatorR,
    ALinha.ImpedimentoSublimite, AItens, AAvisos);
end;

end.
