unit SimplesNacionalCalculoServiceUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/service/SimplesNacionalCalculoService.java

interface

uses
  SysUtils,
  CurrencyNullableUnit,
  IntegerNullableUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit,
  ArredondamentoCalculoUnit,
  MotivoNaoCalculoSimplesEnumUnit,
  MotivoEstadoSimplesDomainUnit,
  TributosSimplesDomainUnit,
  EstadoItemSimplesEnumUnit,
  DestinoValorSimplesEnumUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit;

type
  InsumoCalculoSimples = record
  private
    FRegime: RegimeApuracaoSimples;
    FTipoReceita: TipoReceitaBrutaSimples;
    FMotivoNaoCalculo: MotivoEstadoSimplesDomain;
    FBaseCalculo: DecimalCalculoNullable;
    FValorImpostoSeletivo: DecimalCalculoNullable;
    FPIBSSN: DecimalCalculoNullable;
    FPCBSSN: DecimalCalculoNullable;
    FTpEnteGov: IntegerNullable;
    FFatorTransicaoCompraGov: DecimalCalculoNullable;
    FCasasAliquotaCalculo: IntegerNullable;
  public
    class function Create(const ARegime: RegimeApuracaoSimples;
      const ATipoReceita: TipoReceitaBrutaSimples;
      const AMotivoNaoCalculo: MotivoEstadoSimplesDomain;
      const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
      APCBSSN: DecimalCalculoNullable;
      const ATpEnteGov: IntegerNullable;
      const AFatorTransicaoCompraGov: DecimalCalculoNullable;
      const ACasasAliquotaCalculo: IntegerNullable): InsumoCalculoSimples; static;
    property Regime: RegimeApuracaoSimples read FRegime;
    property TipoReceita: TipoReceitaBrutaSimples read FTipoReceita;
    property MotivoNaoCalculo: MotivoEstadoSimplesDomain read FMotivoNaoCalculo;
    property BaseCalculo: DecimalCalculoNullable read FBaseCalculo;
    property ValorImpostoSeletivo: DecimalCalculoNullable read FValorImpostoSeletivo;
    property PIBSSN: DecimalCalculoNullable read FPIBSSN;
    property PCBSSN: DecimalCalculoNullable read FPCBSSN;
    property TpEnteGov: IntegerNullable read FTpEnteGov;
    property FatorTransicaoCompraGov: DecimalCalculoNullable
      read FFatorTransicaoCompraGov;
    property CasasAliquotaCalculo: IntegerNullable read FCasasAliquotaCalculo;
  end;

  ResultadoCalculoSimples = record
  private
    FEstado: EstadoItemSimplesEnum;
    FMotivo: MotivoEstadoSimplesDomain;
    FTribCalc: TributosSimplesDomain;
  public
    class function Create(AEstado: EstadoItemSimplesEnum;
      const AMotivo: MotivoEstadoSimplesDomain;
      const ATribCalc: TributosSimplesDomain): ResultadoCalculoSimples; static;
    property Estado: EstadoItemSimplesEnum read FEstado;
    property Motivo: MotivoEstadoSimplesDomain read FMotivo;
    property TribCalc: TributosSimplesDomain read FTribCalc;
  end;

  SimplesNacionalCalculoService = class(TObject)
  private
    class function ArredondarAliquotaDoLeiaute(
      const AAliquota: DecimalCalculoNullable;
      const ACasasAliquotaCalculo: IntegerNullable): DecimalCalculoNullable; static;
    class function ValorTributo(const AReceita, AFator: DecimalCalculo;
      const AAliquota: DecimalCalculoNullable): DecimalCalculo; static;
    class procedure AplicarDeslocamentoCbsIbs(
      const APIBSSN, APCBSSN: DecimalCalculoNullable;
      const ATpEnteGov: IntegerNullable;
      const AFatorTransicaoCompraGov: DecimalCalculoNullable;
      out AResultadoPIBSSN, AResultadoPCBSSN: DecimalCalculoNullable); static;
    class procedure RepartirPorRegime(const ARegime: RegimeApuracaoSimples;
      const AValor: DecimalCalculo; AIndicaPendenteSuspenso: Boolean;
      out ADevido, APendenteSuspenso: DecimalCalculo); static;
  public
    class function CalcularItem(
      const AInsumo: InsumoCalculoSimples): ResultadoCalculoSimples; static;
  end;

implementation

{ InsumoCalculoSimples }

class function InsumoCalculoSimples.Create(const ARegime: RegimeApuracaoSimples;
  const ATipoReceita: TipoReceitaBrutaSimples;
  const AMotivoNaoCalculo: MotivoEstadoSimplesDomain;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
  APCBSSN: DecimalCalculoNullable;
  const ATpEnteGov: IntegerNullable;
  const AFatorTransicaoCompraGov: DecimalCalculoNullable;
  const ACasasAliquotaCalculo: IntegerNullable): InsumoCalculoSimples;
begin
  Result.FRegime := ARegime;
  Result.FTipoReceita := ATipoReceita;
  Result.FMotivoNaoCalculo := AMotivoNaoCalculo;
  Result.FBaseCalculo := ABaseCalculo;
  Result.FValorImpostoSeletivo := AValorImpostoSeletivo;
  Result.FPIBSSN := APIBSSN;
  Result.FPCBSSN := APCBSSN;
  Result.FTpEnteGov := ATpEnteGov;
  Result.FFatorTransicaoCompraGov := AFatorTransicaoCompraGov;
  Result.FCasasAliquotaCalculo := ACasasAliquotaCalculo;
end;

{ ResultadoCalculoSimples }

class function ResultadoCalculoSimples.Create(AEstado: EstadoItemSimplesEnum;
  const AMotivo: MotivoEstadoSimplesDomain;
  const ATribCalc: TributosSimplesDomain): ResultadoCalculoSimples;
begin
  Result.FEstado := AEstado;
  Result.FMotivo := AMotivo;
  Result.FTribCalc := ATribCalc;
end;

{ SimplesNacionalCalculoService }

class function SimplesNacionalCalculoService.ArredondarAliquotaDoLeiaute(
  const AAliquota: DecimalCalculoNullable;
  const ACasasAliquotaCalculo: IntegerNullable): DecimalCalculoNullable;
begin
  if (not AAliquota.HasValue) or (not ACasasAliquotaCalculo.HasValue) then
  begin
    Result := AAliquota;
    Exit;
  end;
  Result := DecimalCalculoNullable.Create(
    ArredondamentoCalculo.Aliquota(AAliquota.Value, ACasasAliquotaCalculo.Value));
end;

class function SimplesNacionalCalculoService.ValorTributo(const AReceita,
  AFator: DecimalCalculo; const AAliquota: DecimalCalculoNullable): DecimalCalculo;
var
  ValorTributado: DecimalCalculo;
begin
  if (not AAliquota.HasValue) or AFator.EhZero then
  begin
    Result := DecimalCalculo.Zero;
    Exit;
  end;
  ValorTributado := AReceita.Multiplicar(AFator);
  Result := ValorTributado.Multiplicar(
    ArredondamentoCalculo.PercentualParaFracao(AAliquota.Value));
end;

// Java: aplicarDeslocamentoCbsIbs
class procedure SimplesNacionalCalculoService.AplicarDeslocamentoCbsIbs(
  const APIBSSN, APCBSSN: DecimalCalculoNullable;
  const ATpEnteGov: IntegerNullable;
  const AFatorTransicaoCompraGov: DecimalCalculoNullable;
  out AResultadoPIBSSN, AResultadoPCBSSN: DecimalCalculoNullable);
var
  PIbs, PCbs, Fator, Um, AcrescimoIbs, ComplementoFator: DecimalCalculo;
begin
  if (not ATpEnteGov.HasValue) or
    ((not APIBSSN.HasValue) and (not APCBSSN.HasValue)) then
  begin
    AResultadoPIBSSN := APIBSSN;
    AResultadoPCBSSN := APCBSSN;
    Exit;
  end;

  if APIBSSN.HasValue then
    PIbs := APIBSSN.Value
  else
    PIbs := DecimalCalculo.Zero;
  if APCBSSN.HasValue then
    PCbs := APCBSSN.Value
  else
    PCbs := DecimalCalculo.Zero;

  if ATpEnteGov.Value = 1 then
  begin
    AResultadoPIBSSN := DecimalCalculoNullable.Create(DecimalCalculo.Zero);
    AResultadoPCBSSN := DecimalCalculoNullable.Create(PCbs.Somar(PIbs));
    Exit;
  end;

  if not AFatorTransicaoCompraGov.HasValue then
    raise Exception.Create(Format('Fator de transição de compra governamental ' +
      'não resolvido para tpEnteGov %d', [ATpEnteGov.Value]));

  Fator := AFatorTransicaoCompraGov.Value;
  AcrescimoIbs := Fator.Multiplicar(PCbs);
  AResultadoPIBSSN := DecimalCalculoNullable.Create(PIbs.Somar(AcrescimoIbs));
  Um := DecimalCalculo.DeInteiro(1);
  ComplementoFator := Um.Subtrair(Fator);
  AResultadoPCBSSN := DecimalCalculoNullable.Create(
    ComplementoFator.Multiplicar(PCbs));
end;

class procedure SimplesNacionalCalculoService.RepartirPorRegime(
  const ARegime: RegimeApuracaoSimples; const AValor: DecimalCalculo;
  AIndicaPendenteSuspenso: Boolean;
  out ADevido, APendenteSuspenso: DecimalCalculo);
var
  Destino: DestinoValorSimplesEnum;
begin
  if AIndicaPendenteSuspenso then
    Destino := ARegime.DestinoPendenteSuspenso.Value
  else
    Destino := ARegime.DestinoDevido.Value;

  case Destino of
    dvsDevido:
      begin
        ADevido := AValor;
        APendenteSuspenso := DecimalCalculo.Zero;
      end;
    dvsPendenteSuspenso:
      begin
        ADevido := DecimalCalculo.Zero;
        APendenteSuspenso := AValor;
      end;
    dvsZero:
      begin
        ADevido := DecimalCalculo.Zero;
        APendenteSuspenso := DecimalCalculo.Zero;
      end;
  end;
end;

// Java: calcularItem
class function SimplesNacionalCalculoService.CalcularItem(
  const AInsumo: InsumoCalculoSimples): ResultadoCalculoSimples;
var
  TipoReceita: TipoReceitaBrutaSimples;
  Regime: RegimeApuracaoSimples;
  Motivo: MotivoEstadoSimplesDomain;
  SomaReceita, ReceitaBruta, FatorReceita, BaseCalculo: DecimalCalculo;
  ValorIbs, ValorCbs, ValorIs, TotalItem: DecimalCalculo;
  IbsDevido, IbsPendente, CbsDevido, CbsPendente: DecimalCalculo;
  AliquotaIbs, AliquotaCbs: DecimalCalculoNullable;
  AliquotaPublicada: DecimalCalculo;
  ImpostoSeletivo: ImpostoSeletivoSimplesDomain;
  VRBSNitemMoeda, VBCMoeda, PIBSSNMoeda, VIBSSNMoeda, VIBSPendSuspMoeda,
    PCBSSNMoeda, VCBSSNMoeda, VCBSPendSuspMoeda, TotalItemMoeda: CurrencyNullable;
begin
  TipoReceita := AInsumo.TipoReceita;
  Regime := AInsumo.Regime;

  // Java: calcularItem - receita bruta do item (campo P26)
  if not TipoReceita.CompoeReceita then
    ReceitaBruta := DecimalCalculo.Zero
  else
  begin
    SomaReceita := DecimalCalculo.Zero;
    if AInsumo.BaseCalculo.HasValue then
      SomaReceita := SomaReceita.Somar(AInsumo.BaseCalculo.Value);
    if TipoReceita.ImpostoSeletivoCompoeReceita and
      AInsumo.ValorImpostoSeletivo.HasValue then
      SomaReceita := SomaReceita.Somar(AInsumo.ValorImpostoSeletivo.Value);
    ReceitaBruta := ArredondamentoCalculo.ValorFiscal(SomaReceita);
  end;

  // Java: calcularItem - curto-circuito de regime que não calcula (o regime tem precedência)
  if not Regime.CalculaTributos then
    Motivo := MotivoEstadoSimplesDomain.Create(mncRegimeSomenteReceita,
      DescreverMotivoNaoCalculo(mncRegimeSomenteReceita, []))
  else
    Motivo := AInsumo.MotivoNaoCalculo;

  if not Motivo.IsNull then
  begin
    Result := ResultadoCalculoSimples.Create(eisNaoCalculado, Motivo,
      TributosSimplesDomain.Create(
        CurrencyNullable.Create(ReceitaBruta.ParaCurrency),
        TipoReceita.Codigo, TipoReceita.Descricao,
        CurrencyNullable.NullInstance, CurrencyNullable.NullInstance,
        CurrencyNullable.NullInstance, CurrencyNullable.NullInstance,
        CurrencyNullable.NullInstance, CurrencyNullable.NullInstance,
        CurrencyNullable.NullInstance,
        ImpostoSeletivoSimplesDomain.NullInstance,
        CurrencyNullable.NullInstance));
    Exit;
  end;

  // Java: calcularItem - deslocamento CBS/IBS da compra governamental
  AplicarDeslocamentoCbsIbs(AInsumo.PIBSSN, AInsumo.PCBSSN,
    AInsumo.TpEnteGov, AInsumo.FatorTransicaoCompraGov, AliquotaIbs,
    AliquotaCbs);

  // Java: calcularItem - arredondarAliquotasDoLeiaute (só quando o documento exige casas)
  AliquotaIbs := ArredondarAliquotaDoLeiaute(AliquotaIbs,
    AInsumo.CasasAliquotaCalculo);
  AliquotaCbs := ArredondarAliquotaDoLeiaute(AliquotaCbs,
    AInsumo.CasasAliquotaCalculo);

  FatorReceita := TipoReceita.FatorReceita;
  BaseCalculo := ArredondamentoCalculo.ValorFiscal(
    ReceitaBruta.Multiplicar(FatorReceita));
  ValorIbs := ArredondamentoCalculo.ValorFiscal(
    ValorTributo(ReceitaBruta, FatorReceita, AliquotaIbs));
  ValorCbs := ArredondamentoCalculo.ValorFiscal(
    ValorTributo(ReceitaBruta, FatorReceita, AliquotaCbs));

  if Regime.GeraIbs.Value then
    RepartirPorRegime(Regime, ValorIbs, TipoReceita.PendenteSuspenso,
      IbsDevido, IbsPendente)
  else
  begin
    IbsDevido := DecimalCalculo.Zero;
    IbsPendente := DecimalCalculo.Zero;
  end;
  RepartirPorRegime(Regime, ValorCbs, TipoReceita.PendenteSuspenso,
    CbsDevido, CbsPendente);

  if AInsumo.ValorImpostoSeletivo.HasValue then
  begin
    ValorIs := AInsumo.ValorImpostoSeletivo.Value;
    ImpostoSeletivo := ImpostoSeletivoSimplesDomain.Create(
      CurrencyNullable.Create(ValorIs.ParaCurrency));
  end
  else
  begin
    ValorIs := DecimalCalculo.Zero;
    ImpostoSeletivo := ImpostoSeletivoSimplesDomain.NullInstance;
  end;

  TotalItem := CbsDevido;
  if Regime.GeraIbs.Value then
    TotalItem := TotalItem.Somar(IbsDevido);
  if AInsumo.ValorImpostoSeletivo.HasValue then
    TotalItem := TotalItem.Somar(ValorIs);

  VRBSNitemMoeda := CurrencyNullable.Create(ReceitaBruta.ParaCurrency);
  VBCMoeda := CurrencyNullable.Create(BaseCalculo.ParaCurrency);

  if AliquotaIbs.HasValue then
  begin
    AliquotaPublicada := ArredondamentoCalculo.AliquotaPublicada(AliquotaIbs.Value);
    PIBSSNMoeda := CurrencyNullable.Create(AliquotaPublicada.ParaCurrency);
  end
  else
    PIBSSNMoeda := CurrencyNullable.NullInstance;

  if AliquotaCbs.HasValue then
  begin
    AliquotaPublicada := ArredondamentoCalculo.AliquotaPublicada(AliquotaCbs.Value);
    PCBSSNMoeda := CurrencyNullable.Create(AliquotaPublicada.ParaCurrency);
  end
  else
    PCBSSNMoeda := CurrencyNullable.NullInstance;

  if Regime.GeraIbs.Value then
  begin
    VIBSSNMoeda := CurrencyNullable.Create(IbsDevido.ParaCurrency);
    VIBSPendSuspMoeda := CurrencyNullable.Create(IbsPendente.ParaCurrency);
  end
  else
  begin
    PIBSSNMoeda := CurrencyNullable.NullInstance;
    VIBSSNMoeda := CurrencyNullable.NullInstance;
    VIBSPendSuspMoeda := CurrencyNullable.NullInstance;
  end;

  VCBSSNMoeda := CurrencyNullable.Create(CbsDevido.ParaCurrency);
  VCBSPendSuspMoeda := CurrencyNullable.Create(CbsPendente.ParaCurrency);
  TotalItemMoeda := CurrencyNullable.Create(TotalItem.ParaCurrency);

  Result := ResultadoCalculoSimples.Create(eisCalculado,
    MotivoEstadoSimplesDomain.NullInstance,
    TributosSimplesDomain.Create(VRBSNitemMoeda, TipoReceita.Codigo,
      TipoReceita.Descricao, VBCMoeda, PIBSSNMoeda, VIBSSNMoeda,
      VIBSPendSuspMoeda, PCBSSNMoeda, VCBSSNMoeda, VCBSPendSuspMoeda,
      ImpostoSeletivo, TotalItemMoeda));
end;

end.
