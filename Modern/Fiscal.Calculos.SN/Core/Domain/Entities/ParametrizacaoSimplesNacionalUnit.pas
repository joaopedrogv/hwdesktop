unit ParametrizacaoSimplesNacionalUnit;

// Java: sem classe correspondente; agregado das linhas da carga (Port A)

interface

uses
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  EnquadramentoRegimeSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  TipoDfeAtividadeSimplesNacionalUnit,
  TransicaoAliquotaCompraGovSimplesUnit;

const
  // Faixa de versao da carga suportada pelo motor; o adapter de producao
  // confronta este valor com a versao sincronizada da base.
  VERSAO_CARGA_SIMPLES_SUPORTADA = 74;

type
  ParametrizacaoSimplesNacional = record
  private
    FVersaoCarga: Integer;
    FTiposReceita: TipoReceitaBrutaSimplesArray;
    FRegimes: RegimeApuracaoSimplesArray;
    FEnquadramentos: EnquadramentoRegimeSimplesArray;
    FTiposDfeCalculo: TipoDfeCalculoSimplesArray;
    FAtividades: AtividadeSimplesNacionalArray;
    FTiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
    FTransicoes: TransicaoAliquotaCompraGovSimplesArray;
  public
    class function Create(AVersaoCarga: Integer;
      const ATiposReceita: TipoReceitaBrutaSimplesArray;
      const ARegimes: RegimeApuracaoSimplesArray;
      const AEnquadramentos: EnquadramentoRegimeSimplesArray;
      const ATiposDfeCalculo: TipoDfeCalculoSimplesArray;
      const AAtividades: AtividadeSimplesNacionalArray;
      const ATiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
      const ATransicoes: TransicaoAliquotaCompraGovSimplesArray):
      ParametrizacaoSimplesNacional; static;
    property VersaoCarga: Integer read FVersaoCarga;
    property TiposReceita: TipoReceitaBrutaSimplesArray read FTiposReceita;
    property Regimes: RegimeApuracaoSimplesArray read FRegimes;
    property Enquadramentos: EnquadramentoRegimeSimplesArray
      read FEnquadramentos;
    property TiposDfeCalculo: TipoDfeCalculoSimplesArray read FTiposDfeCalculo;
    property Atividades: AtividadeSimplesNacionalArray read FAtividades;
    property TiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray
      read FTiposDfeAtividade;
    property Transicoes: TransicaoAliquotaCompraGovSimplesArray
      read FTransicoes;
  end;

implementation

class function ParametrizacaoSimplesNacional.Create(AVersaoCarga: Integer;
  const ATiposReceita: TipoReceitaBrutaSimplesArray;
  const ARegimes: RegimeApuracaoSimplesArray;
  const AEnquadramentos: EnquadramentoRegimeSimplesArray;
  const ATiposDfeCalculo: TipoDfeCalculoSimplesArray;
  const AAtividades: AtividadeSimplesNacionalArray;
  const ATiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
  const ATransicoes: TransicaoAliquotaCompraGovSimplesArray):
  ParametrizacaoSimplesNacional;
begin
  Result.FVersaoCarga := AVersaoCarga;
  Result.FTiposReceita := ATiposReceita;
  Result.FRegimes := ARegimes;
  Result.FEnquadramentos := AEnquadramentos;
  Result.FTiposDfeCalculo := ATiposDfeCalculo;
  Result.FAtividades := AAtividades;
  Result.FTiposDfeAtividade := ATiposDfeAtividade;
  Result.FTransicoes := ATransicoes;
end;

end.
