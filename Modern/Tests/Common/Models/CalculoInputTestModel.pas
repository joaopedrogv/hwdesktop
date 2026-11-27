unit CalculoInputTestModel;

interface

uses
  SysUtils,
  CalcularTributoInputUnit,
  ItemCalculoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  CurrencyNullableUnit,
  AliquotasNominaisInputUnit,
  AliquotasNominaisImpostoSeletivoUnit;

type
  TributacaoRegularTestInput = class
  private
    FCST: string;
    FcClassTrib: string;
  public
    property CST: string read FCST write FCST;
    property cClassTrib: string read FcClassTrib write FcClassTrib;
  end;

  ImpostoSeletivoTestInput = class
  private
    FCst: string;
    FCClassTrib: string;
    FBaseCalculo: Double;
    FQuantidade: Double;
    FUnidade: string;
    FImpostoInformado: Double;
    FSemBaseCalculoIS: Boolean;
    FSemImpostoInformado: Boolean;
  public
    property Cst: string read FCst write FCst;
    property CClassTrib: string read FCClassTrib write FCClassTrib;
    property BaseCalculo: Double read FBaseCalculo write FBaseCalculo;
    property SemBaseCalculoIS: Boolean read FSemBaseCalculoIS write FSemBaseCalculoIS;
    property Quantidade: Double read FQuantidade write FQuantidade;
    property Unidade: string read FUnidade write FUnidade;
    property ImpostoInformado: Double read FImpostoInformado write FImpostoInformado;
    property SemImpostoInformado: Boolean read FSemImpostoInformado write FSemImpostoInformado;
    property ValorImpostoSeletivoInformado: Double read FImpostoInformado write FImpostoInformado;
  end;

  AliquotasNominaisImpostoSeletivoTestInput = class
  private
    FAdValorem: Double;
    FAdRem: Double;
    FSemAdValorem: Boolean;
    FSemAdRem: Boolean;
  public
    property AdValorem: Double read FAdValorem write FAdValorem;
    property AdRem: Double read FAdRem write FAdRem;
    property SemAdValorem: Boolean read FSemAdValorem write FSemAdValorem;
    property SemAdRem: Boolean read FSemAdRem write FSemAdRem;
  end;

  AliquotasNominaisTestInput = class
  private
    FCbs: Double;
    FIbsEstadual: Double;
    FIbsMunicipal: Double;
    FImpostoSeletivo: AliquotasNominaisImpostoSeletivoTestInput;
    FSemCbs: Boolean;
    FSemIbsEstadual: Boolean;
    FSemIbsMunicipal: Boolean;
  public
    destructor Destroy; override;
    property Cbs: Double read FCbs write FCbs;
    property IbsEstadual: Double read FIbsEstadual write FIbsEstadual;
    property IbsMunicipal: Double read FIbsMunicipal write FIbsMunicipal;
    property ImpostoSeletivo: AliquotasNominaisImpostoSeletivoTestInput read FImpostoSeletivo write FImpostoSeletivo;
    property SemCbs: Boolean read FSemCbs write FSemCbs;
    property SemIbsEstadual: Boolean read FSemIbsEstadual write FSemIbsEstadual;
    property SemIbsMunicipal: Boolean read FSemIbsMunicipal write FSemIbsMunicipal;
  end;

  ItemCalculoTestInput = class
  private
    FCSTInt: SmallInt;
    FNBS: string;
    FcClassTrib: string;
    FTributacaoRegular: TributacaoRegularTestInput;
    FNumero: Integer;
    FNCM: string;
    FImpostoSeletivo: ImpostoSeletivoTestInput;
    FUnidade: string;
    FQuantidade: Single;
    FBaseCalculo: Single;
    FCST: string;
    FSemBaseCalculo: Boolean;
    FAliquotasNominais: AliquotasNominaisTestInput;
  public
    destructor Destroy; override;
    property Numero: Integer read FNumero write FNumero;
    property NCM: string read FNCM write FNCM;
    property NBS: string read FNBS write FNBS;
    property CST: string read FCST write FCST;
    property cClassTrib: string read FcClassTrib write FcClassTrib;
    property BaseCalculo: Single read FBaseCalculo write FBaseCalculo;
    property SemBaseCalculo: Boolean read FSemBaseCalculo write FSemBaseCalculo;
    property Quantidade: Single read FQuantidade write FQuantidade;
    property Unidade: string read FUnidade write FUnidade;
    property ImpostoSeletivo: ImpostoSeletivoTestInput read FImpostoSeletivo write FImpostoSeletivo;
    property TributacaoRegular: TributacaoRegularTestInput read FTributacaoRegular write FTributacaoRegular;
    property CSTInt: SmallInt read FCSTInt write FCSTInt;
    property AliquotasNominais: AliquotasNominaisTestInput read FAliquotasNominais write FAliquotasNominais;
  end;

  (*
  "gCompraGov": {
    "tpEnteGov": 7,
    "tpOperGov": 1
  }
  *)
  CompraGovTestInput = class
  private
    FTpEnteGov: Integer;
    FTpOperGov: Integer;
  public
    property TpEnteGov: Integer read FTpEnteGov write FTpEnteGov;
    property TpOperGov: Integer read FTpOperGov write FTpOperGov;
  end;

  CalcularTributoTestInput = class
  private
    FDataHoraEmissao: TDateTime;
    FDhFatoGerador: TDateTime;
    FUF: string;
    FItens: TArray<ItemCalculoTestInput>;
    FMunicipio: Integer;
    FGCompraGov: CompraGovTestInput;
  public
    destructor Destroy; override;

    property DataHoraEmissao: TDateTime read FDataHoraEmissao write FDataHoraEmissao;
    property DhFatoGerador: TDateTime read FDhFatoGerador write FDhFatoGerador;
    property Municipio: Integer read FMunicipio write FMunicipio;
    property UF: string read FUF write FUF;
    property Itens: TArray<ItemCalculoTestInput> read FItens write FItens;
    property GCompraGov: CompraGovTestInput read FGCompraGov write FGCompraGov;
  end;

  TCalculoInputConverter = class
  public
    class function ToInput(AInput: CalcularTributoTestInput): CalcularTributoInput; static;
  end;

implementation

{ ItemCalculoTestInput }

uses CompraGovernamentalInputUnit, TipoEnteGovernamentalEnumUnit,
  TipoOperacaoGovernamentalEnumUnit;

destructor ItemCalculoTestInput.Destroy;
begin
  if Assigned(FTributacaoRegular) then
    FTributacaoRegular.Free;
  if Assigned(FImpostoSeletivo) then
    FImpostoSeletivo.Free;
  if Assigned(FAliquotasNominais) then
    FAliquotasNominais.Free;
  inherited;
end;

{ AliquotasNominaisTestInput }

destructor AliquotasNominaisTestInput.Destroy;
begin
  if Assigned(FImpostoSeletivo) then
    FImpostoSeletivo.Free;
  inherited;
end;

{ CalcularTributoTestInput }

destructor CalcularTributoTestInput.Destroy;
var
  i: Integer;
begin
  for i := Low(FItens) to High(FItens) do
    if Assigned(FItens[i]) then
      FItens[i].Free;
  if Assigned(FGCompraGov) then
    FGCompraGov.Free;
  inherited;
end;

{ TCalculoInputConverter }

class function TCalculoInputConverter.ToInput(AInput: CalcularTributoTestInput): CalcularTributoInput;
var
  i: Integer;
  itens: ItensCalculoInput;
  reg: TributacaoRegularInput;
  sel: ImpostoSeletivoInput;
  baseCalculo, baseCalculoIS, impostoInformadoIS: CurrencyNullable;
  cbs, ibsEstadual, ibsMunicipal, adValorem, adRem: CurrencyNullable;
  aliquotasNominaisIS: AliquotasNominaisImpostoSeletivo;
  aliquotasNominais: AliquotasNominaisInput;
  CompraGov: CompraGovernamentalInput;
  TpEnteGov: TipoEnteGovernamental;
  TpOperGov: TipoOperacaoGovernamental;
  sNCMouNBS: string;
begin
  if not Assigned(AInput) then
    Exit(Default(CalcularTributoInput));

  SetLength(itens, Length(AInput.Itens));
  for i := Low(AInput.Itens) to High(AInput.Itens) do
  begin
    if Assigned(AInput.Itens[i].TributacaoRegular) then
      reg := TributacaoRegularInput.Create(AInput.Itens[i].TributacaoRegular.CST, AInput.Itens[i].TributacaoRegular.cClassTrib)
    else
      reg := TributacaoRegularInput.NullInstance;

    if Assigned(AInput.Itens[i].ImpostoSeletivo) then
    begin
      if AInput.Itens[i].ImpostoSeletivo.SemBaseCalculoIS then
        baseCalculoIS := CurrencyNullable.NullInstance()
      else
        baseCalculoIS := CurrencyNullable.Create(AInput.Itens[i].ImpostoSeletivo.BaseCalculo);

      if AInput.Itens[i].ImpostoSeletivo.SemImpostoInformado then
        impostoInformadoIS := CurrencyNullable.NullInstance()
      else
        impostoInformadoIS := CurrencyNullable.Create(AInput.Itens[i].ImpostoSeletivo.ImpostoInformado);

      sel := ImpostoSeletivoInput.Create(
        AInput.Itens[i].ImpostoSeletivo.Cst,
        AInput.Itens[i].ImpostoSeletivo.CClassTrib,
        baseCalculoIS,
        CurrencyNullable.Create(AInput.Itens[i].ImpostoSeletivo.Quantidade),
        AInput.Itens[i].ImpostoSeletivo.Unidade,
        impostoInformadoIS
      )
    end
    else
      sel := ImpostoSeletivoInput.NullInstance;

    sNCMouNBS := AInput.Itens[i].NCM;
    if sNCMouNBS = '' then
      sNCMouNBS := AInput.Itens[i].NBS;

    if AInput.Itens[i].SemBaseCalculo then
      baseCalculo := CurrencyNullable.NullInstance()
    else
      baseCalculo := CurrencyNullable.Create(AInput.Itens[i].BaseCalculo);

    itens[i] := ItemCalculoInput.Create(
      AInput.Itens[i].Numero,
      sNCMouNBS,
      AInput.Itens[i].cClassTrib,
      AInput.Itens[i].CST,
      sel,
      reg,
      baseCalculo,
      CurrencyNullable.Create(AInput.Itens[i].Quantidade),
      AInput.Itens[i].Unidade
    );

    if Assigned(AInput.Itens[i].AliquotasNominais) then
    begin
      if AInput.Itens[i].AliquotasNominais.SemCbs then
        cbs := CurrencyNullable.NullInstance()
      else
        cbs := CurrencyNullable.Create(AInput.Itens[i].AliquotasNominais.Cbs);

      if AInput.Itens[i].AliquotasNominais.SemIbsEstadual then
        ibsEstadual := CurrencyNullable.NullInstance()
      else
        ibsEstadual := CurrencyNullable.Create(AInput.Itens[i].AliquotasNominais.IbsEstadual);

      if AInput.Itens[i].AliquotasNominais.SemIbsMunicipal then
        ibsMunicipal := CurrencyNullable.NullInstance()
      else
        ibsMunicipal := CurrencyNullable.Create(AInput.Itens[i].AliquotasNominais.IbsMunicipal);

      if Assigned(AInput.Itens[i].AliquotasNominais.ImpostoSeletivo) then
      begin
        if AInput.Itens[i].AliquotasNominais.ImpostoSeletivo.SemAdValorem then
          adValorem := CurrencyNullable.NullInstance()
        else
          adValorem := CurrencyNullable.Create(AInput.Itens[i].AliquotasNominais.ImpostoSeletivo.AdValorem);

        if AInput.Itens[i].AliquotasNominais.ImpostoSeletivo.SemAdRem then
          adRem := CurrencyNullable.NullInstance()
        else
          adRem := CurrencyNullable.Create(AInput.Itens[i].AliquotasNominais.ImpostoSeletivo.AdRem);

        aliquotasNominaisIS := AliquotasNominaisImpostoSeletivo.Create(adValorem, adRem);
      end
      else
        aliquotasNominaisIS := AliquotasNominaisImpostoSeletivo.NullInstance();

      aliquotasNominais := AliquotasNominaisInput.Create(cbs, ibsEstadual, ibsMunicipal, aliquotasNominaisIS);
    end
    else
      aliquotasNominais := AliquotasNominaisInput.NullInstance();

    itens[i].AliquotasNominais := aliquotasNominais;
  end;

  if Assigned(AInput.GCompraGov) then
    CompraGov := CompraGovernamentalInput.Create(
      TipoEnteGovernamental(AInput.GCompraGov.TpEnteGov), TipoOperacaoGovernamental(AInput.GCompraGov.TpOperGov)
    )
  else
    CompraGov := CompraGovernamentalInput.NullInstance();

  Result := CalcularTributoInput.Create(
    AInput.DataHoraEmissao,
    AInput.Municipio,
    AInput.UF,
    itens,
    CompraGov,
    AInput.DhFatoGerador
  );
end;

end.
