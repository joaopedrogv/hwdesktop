unit ObservabilidadeSimplesDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/ObservabilidadeSimplesDomain.java

interface

uses
  ErroDetalheUnit,
  OperacaoSimplesDomainUnit,
  ResolucaoAliquotasNaoAssistidoDomainUnit,
  ObjetoSimplesDomainUnit,
  TotalSimplesDomainUnit;

type
  ObservabilidadeSimplesDomain = record
  private
    FErros: ErroDetalheArray;
    FOper: OperacaoSimplesDomain;
    FResolucao: ResolucaoAliquotasNaoAssistidoDomain;
    FObjetos: ObjetoSimplesDomainArray;
    FTotal: TotalSimplesDomain;
    function GetRejeitada: Boolean;
  public
    class function Create(const AErros: ErroDetalheArray;
      const AOper: OperacaoSimplesDomain;
      const AResolucao: ResolucaoAliquotasNaoAssistidoDomain;
      const AObjetos: ObjetoSimplesDomainArray;
      const ATotal: TotalSimplesDomain): ObservabilidadeSimplesDomain; static;
    // Rejeicao global: os erros da operacao e nenhum resultado por item.
    class function Rejeitar(const AOper: OperacaoSimplesDomain;
      const AErros: ErroDetalheArray): ObservabilidadeSimplesDomain; static;
    // Java: erros globais da operacao; Rejeitada = Length(Erros) > 0
    property Erros: ErroDetalheArray read FErros;
    property Rejeitada: Boolean read GetRejeitada;
    property Oper: OperacaoSimplesDomain read FOper;
    property Resolucao: ResolucaoAliquotasNaoAssistidoDomain read FResolucao;
    property Objetos: ObjetoSimplesDomainArray read FObjetos;
    property Total: TotalSimplesDomain read FTotal;
  end;

implementation

class function ObservabilidadeSimplesDomain.Create(const AErros: ErroDetalheArray;
  const AOper: OperacaoSimplesDomain;
  const AResolucao: ResolucaoAliquotasNaoAssistidoDomain;
  const AObjetos: ObjetoSimplesDomainArray;
  const ATotal: TotalSimplesDomain): ObservabilidadeSimplesDomain;
begin
  Result.FErros := AErros;
  Result.FOper := AOper;
  Result.FResolucao := AResolucao;
  Result.FObjetos := AObjetos;
  Result.FTotal := ATotal;
end;

class function ObservabilidadeSimplesDomain.Rejeitar(
  const AOper: OperacaoSimplesDomain;
  const AErros: ErroDetalheArray): ObservabilidadeSimplesDomain;
begin
  Result := ObservabilidadeSimplesDomain.Create(AErros, AOper,
    ResolucaoAliquotasNaoAssistidoDomain.NullInstance, nil,
    TotalSimplesDomain.NullInstance);
end;

function ObservabilidadeSimplesDomain.GetRejeitada: Boolean;
begin
  Result := Length(FErros) > 0;
end;

end.
