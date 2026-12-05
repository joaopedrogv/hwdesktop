unit TipoReceitaBrutaSimplesNacionalEtdUnit;

// Fonte: TIPO_RECEITA_BRUTA_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  StringNullableUnit,
  DateAndTimeNullableUnit;

type
  TipoReceitaBrutaSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FCd: Integer;
    FDescricao: string;
    FInCompoeReceita: Boolean;
    FInIsCompoeReceita: Boolean;
    FFatorReceita: Currency;
    FInPendenteSuspenso: Boolean;
    FInExigeAliquota: Boolean;
    FInVedadoNaoTributavel: Boolean;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FVocabularioRegime: StringNullable;
  public
    class function NullInstance(): TipoReceitaBrutaSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      ACd: Integer;
      const ADescricao: string;
      AInCompoeReceita: Boolean;
      AInIsCompoeReceita: Boolean;
      AFatorReceita: Currency;
      AInPendenteSuspenso: Boolean;
      AInExigeAliquota: Boolean;
      AInVedadoNaoTributavel: Boolean;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable;
      const AVocabularioRegime: StringNullable
    ): TipoReceitaBrutaSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property Cd: Integer read FCd;
    property Descricao: string read FDescricao;
    property InCompoeReceita: Boolean read FInCompoeReceita;
    property InIsCompoeReceita: Boolean read FInIsCompoeReceita;
    property FatorReceita: Currency read FFatorReceita;
    property InPendenteSuspenso: Boolean read FInPendenteSuspenso;
    property InExigeAliquota: Boolean read FInExigeAliquota;
    property InVedadoNaoTributavel: Boolean read FInVedadoNaoTributavel;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
    property VocabularioRegime: StringNullable read FVocabularioRegime;
  end;

  TiposReceitaBrutaSimplesNacionalEtd = array of TipoReceitaBrutaSimplesNacionalEtd;

implementation

{ TipoReceitaBrutaSimplesNacionalEtd }

class function TipoReceitaBrutaSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  ACd: Integer;
  const ADescricao: string;
  AInCompoeReceita: Boolean;
  AInIsCompoeReceita: Boolean;
  AFatorReceita: Currency;
  AInPendenteSuspenso: Boolean;
  AInExigeAliquota: Boolean;
  AInVedadoNaoTributavel: Boolean;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable;
  const AVocabularioRegime: StringNullable
): TipoReceitaBrutaSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FCd := ACd;
  Result.FDescricao := ADescricao;
  Result.FInCompoeReceita := AInCompoeReceita;
  Result.FInIsCompoeReceita := AInIsCompoeReceita;
  Result.FFatorReceita := AFatorReceita;
  Result.FInPendenteSuspenso := AInPendenteSuspenso;
  Result.FInExigeAliquota := AInExigeAliquota;
  Result.FInVedadoNaoTributavel := AInVedadoNaoTributavel;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
  Result.FVocabularioRegime := AVocabularioRegime;
end;

function TipoReceitaBrutaSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function TipoReceitaBrutaSimplesNacionalEtd.NullInstance: TipoReceitaBrutaSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
