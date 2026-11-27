unit BaseCalculoUnificadaNfseOutputUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/output/basecalculo/BaseCalculoUnificadaNfseOutput.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/model/output/basecalculo/ErroBaseCalculoNfse.java
// Mapeamento: baseRG/baseSN publicadas em CurrencyNullable (sempre presentes, podendo ser nulas);
// avisos e erros preservam a ordem de emissao.

interface

uses
  CurrencyNullableUnit;

type
  ErroBaseCalculoNfse = record
  private
    FCodigo: string;
    FMensagem: string;
  public
    class function Create(const ACodigo, AMensagem: string): ErroBaseCalculoNfse;
      static;

    property Codigo: string read FCodigo;
    property Mensagem: string read FMensagem;
  end;

  AvisosNfse = array of string;
  ErroBaseCalculoNfseList = array of ErroBaseCalculoNfse;

  BaseCalculoUnificadaNfseOutput = record
  private
    FBaseRG: CurrencyNullable;
    FBaseSN: CurrencyNullable;
    FAvisos: AvisosNfse;
    FErros: ErroBaseCalculoNfseList;
  public
    class function Create(const ABaseRG, ABaseSN: CurrencyNullable;
      const AAvisos: AvisosNfse;
      const AErros: ErroBaseCalculoNfseList): BaseCalculoUnificadaNfseOutput;
      static;

    property BaseRG: CurrencyNullable read FBaseRG;
    property BaseSN: CurrencyNullable read FBaseSN;
    property Avisos: AvisosNfse read FAvisos;
    property Erros: ErroBaseCalculoNfseList read FErros;
  end;

implementation

class function ErroBaseCalculoNfse.Create(const ACodigo,
  AMensagem: string): ErroBaseCalculoNfse;
begin
  Result.FCodigo := ACodigo;
  Result.FMensagem := AMensagem;
end;

class function BaseCalculoUnificadaNfseOutput.Create(
  const ABaseRG, ABaseSN: CurrencyNullable; const AAvisos: AvisosNfse;
  const AErros: ErroBaseCalculoNfseList): BaseCalculoUnificadaNfseOutput;
begin
  Result.FBaseRG := ABaseRG;
  Result.FBaseSN := ABaseSN;
  Result.FAvisos := AAvisos;
  Result.FErros := AErros;
end;

end.
