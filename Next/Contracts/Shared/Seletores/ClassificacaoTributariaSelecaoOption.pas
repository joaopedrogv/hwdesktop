unit ClassificacaoTributariaSelecaoOption;

interface

uses
  System.SysUtils;

type
  // Codigo sem mascara; Texto ja inclui a classificacao formatada e a descricao.
  TClassificacaoTributariaSelecaoOption = record
    Codigo: string;
    Texto: string;
    Descricao: string;
    TemFimVigencia: Boolean;
    InicioVigencia: TDate;
    FimVigencia: TDate;
  end;

  TClassificacaoTributariaSelecaoOptions = TArray<TClassificacaoTributariaSelecaoOption>;

  // ACodigoAtual garante a classificacao ja vinculada mesmo fora da lista vigente; a falha devolve False e nenhuma opcao
  // parcial.
  TCarregarClassificacaoTributariaSelecao = reference to function(const ACodigoAtual: string;
    out AOpcoes: TClassificacaoTributariaSelecaoOptions): Boolean;

  // A data de referencia vem da preparacao do cadastro e acompanha o codigo consultado.
  TConsultarDetalhesClassificacao = reference to function(const ACodigo: string;
    ADataReferencia: TDate): string;

implementation

end.
