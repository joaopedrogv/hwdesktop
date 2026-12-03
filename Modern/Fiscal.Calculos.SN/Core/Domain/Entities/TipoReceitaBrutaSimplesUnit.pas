unit TipoReceitaBrutaSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/entity/TipoReceitaBrutaSimples.java

interface

uses
  DateAndTimeNullableUnit,
  DecimalCalculoUnit,
  VocabularioRegimeSimplesEnumUnit;

type
  TipoReceitaBrutaSimples = record
  private
    FCodigo: Integer;
    FVocabulario: VocabularioRegimeSimplesEnum;
    FVocabularioInformado: Boolean;
    FDescricao: string;
    FCompoeReceita: Boolean;
    FFatorReceita: DecimalCalculo;
    FPendenteSuspenso: Boolean;
    FExigeAliquota: Boolean;
    FVedadoNaoTributavel: Boolean;
    FImpostoSeletivoCompoeReceita: Boolean;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(ACodigo: Integer;
      AVocabulario: VocabularioRegimeSimplesEnum; AVocabularioInformado: Boolean;
      const ADescricao: string; ACompoeReceita: Boolean;
      const AFatorReceita: DecimalCalculo; APendenteSuspenso: Boolean;
      AExigeAliquota: Boolean; AVedadoNaoTributavel: Boolean;
      AImpostoSeletivoCompoeReceita: Boolean;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): TipoReceitaBrutaSimples; static;
    property Codigo: Integer read FCodigo;
    property Vocabulario: VocabularioRegimeSimplesEnum read FVocabulario;
    property VocabularioInformado: Boolean read FVocabularioInformado;
    property Descricao: string read FDescricao;
    property CompoeReceita: Boolean read FCompoeReceita;
    property FatorReceita: DecimalCalculo read FFatorReceita;
    property PendenteSuspenso: Boolean read FPendenteSuspenso;
    property ExigeAliquota: Boolean read FExigeAliquota;
    property VedadoNaoTributavel: Boolean read FVedadoNaoTributavel;
    property ImpostoSeletivoCompoeReceita: Boolean read FImpostoSeletivoCompoeReceita;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  TipoReceitaBrutaSimplesArray = array of TipoReceitaBrutaSimples;

implementation

class function TipoReceitaBrutaSimples.Create(ACodigo: Integer;
  AVocabulario: VocabularioRegimeSimplesEnum; AVocabularioInformado: Boolean;
  const ADescricao: string; ACompoeReceita: Boolean;
  const AFatorReceita: DecimalCalculo; APendenteSuspenso: Boolean;
  AExigeAliquota: Boolean; AVedadoNaoTributavel: Boolean;
  AImpostoSeletivoCompoeReceita: Boolean;
  AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): TipoReceitaBrutaSimples;
begin
  Result.FCodigo := ACodigo;
  Result.FVocabulario := AVocabulario;
  Result.FVocabularioInformado := AVocabularioInformado;
  Result.FDescricao := ADescricao;
  Result.FCompoeReceita := ACompoeReceita;
  Result.FFatorReceita := AFatorReceita;
  Result.FPendenteSuspenso := APendenteSuspenso;
  Result.FExigeAliquota := AExigeAliquota;
  Result.FVedadoNaoTributavel := AVedadoNaoTributavel;
  Result.FImpostoSeletivoCompoeReceita := AImpostoSeletivoCompoeReceita;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
