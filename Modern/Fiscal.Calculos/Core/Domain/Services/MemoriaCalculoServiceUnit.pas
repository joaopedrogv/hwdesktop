unit MemoriaCalculoServiceUnit;

interface

uses
  TratamentoClassificacaoModelUnit,
  TipoComunsUnit,
  ResultadoCbsIbsUnit,
  ImpostoSeletivoModelUnit,
  TokenizerServiceUnit,
  IFundamentacaoClassificacaoRepositoryUnit,
  ITratamentosTributariosRepositoryUnit,
  CurrencyNullableUnit;

type
  IMemoriaCalculoService = interface
    ['{B29E55CA-85D3-4587-A4AE-47983CB105C7}']

    function GerarMemoriaCalculoCbsIbs(
      TratamentoClassificacao: TratamentoClassificacaoModel;
      Tributo: ResultadoCbsIbs;
      BaseCalculoInformada: CurrencyNullable;
      Quantidade: Currency;
      Unidade: string;
      Data: TDate
    ): string;

    function GerarMemoriaCalculoImpostoSeletivo(
      TratamentoClassificacao: TratamentoClassificacaoModel;
      Tributo: ImpostoSeletivoModel;
      Quantidade: Currency;
      Unidade: string;
      Data: TDate
    ): string;

  end;

  MemoriaCalculoService = class(TInterfacedObject, IMemoriaCalculoService)
  private
    FFundamentacaoClassRepo: IFundamentacaoClassificacaoRepository;
    FTratamentosTribRepo: ITratamentosTributariosRepository;
  public
    constructor Create(
      FundamentacaoClassRepo: IFundamentacaoClassificacaoRepository;
      TratamentosTribRepo: ITratamentosTributariosRepository
    );

    function GerarMemoriaCalculoCbsIbs(
      TratamentoClassificacao: TratamentoClassificacaoModel;
      Tributo: ResultadoCbsIbs;
      BaseCalculoInformada: CurrencyNullable;
      Quantidade: Currency;
      Unidade: string;
      Data: TDate
    ): string;

    function GerarMemoriaCalculoImpostoSeletivo(
      TratamentoClassificacao: TratamentoClassificacaoModel;
      Tributo: ImpostoSeletivoModel;
      Quantidade: Currency;
      Unidade: string;
      Data: TDate
    ): string;
  end;

implementation

{ MemoriaCalculoService }

uses
  SysUtils,
  DecimalCalculoUnit,
  ArredondamentoCalculoUnit,
  FundamentacaoClassificacaoModelUnit,
  SimpleStringDictionaryUnit,
  TratamentoTributarioEtdUnit;

function MoedaPtBr(const AValor: CurrencyNullable): string;
begin
  if AValor.IsNull then
    Result := ArredondamentoCalculo.FormatarMoedaPtBr(DecimalCalculo.Zero)
  else
    Result := ArredondamentoCalculo.FormatarMoedaPtBr(DecimalCalculo.DeCurrency(AValor.Value));
end;

function PercentualPtBr(const AValor: Currency): string;
begin
  Result := ArredondamentoCalculo.FormatarPercentualPtBr(DecimalCalculo.DeCurrency(AValor));
end;

constructor MemoriaCalculoService.Create(
  FundamentacaoClassRepo: IFundamentacaoClassificacaoRepository;
  TratamentosTribRepo: ITratamentosTributariosRepository
);
begin
  FFundamentacaoClassRepo := FundamentacaoClassRepo;
  FTratamentosTribRepo := TratamentosTribRepo;
end;

function MemoriaCalculoService.GerarMemoriaCalculoCbsIbs(
  TratamentoClassificacao: TratamentoClassificacaoModel;
  Tributo: ResultadoCbsIbs;
  BaseCalculoInformada: CurrencyNullable;
  Quantidade: Currency;
  Unidade: string;
  Data: TDate
): string;
var
  fundamentacao: FundamentacaoClassificacaoModel;
  tratamentoTrib: TratamentoTributarioEtd;
  baseCalculo: CurrencyNullable;
  aliquotaAdValorem, aliquotaAdRem, percentualReducao: Currency;
  percentualDiferimento, valorDiferimento: Currency;
  valores: SimpleStringDictionary;
begin
  tratamentoTrib := FTratamentosTribRepo.ObterTratamentoTributario( TratamentoClassificacao.IdTratamentoTributario );
  if tratamentoTrib.IsNull then
    Exit;

  fundamentacao := FFundamentacaoClassRepo.ObterPorClassificacaoTributariaId(
    TratamentoClassificacao.IdClassificacaoTributaria, Data
  );
  if fundamentacao.IsNull then
    Exit;

  aliquotaAdValorem := 0;
  aliquotaAdRem := 0;
  percentualReducao := 0;
  percentualDiferimento := 0;
  valorDiferimento := 0;

  // CST sem gIBSCBS (ex.: imunidade): apenas a base informada; aliquota e grupos valem zero.
  if Tributo.IsNull() then
    baseCalculo := BaseCalculoInformada
  else
  begin
    baseCalculo := Tributo.BaseCalculo;
    aliquotaAdValorem := Tributo.Aliquota;

    if (not Tributo.GrupoMonofasia.IsNull()) and (not Tributo.GrupoMonofasia.TributoMonofasico.IsNull()) then
      aliquotaAdRem := Tributo.GrupoMonofasia.TributoMonofasico.AliquotaAdRem;

    if not Tributo.GrupoReducao.IsNull() then
      percentualReducao := Tributo.GrupoReducao.PRedAliq;

    if not Tributo.GrupoDiferimento.IsNull() then
    begin
      percentualDiferimento := Tributo.GrupoDiferimento.PDif;
      valorDiferimento := Tributo.GrupoDiferimento.VDif;
    end;
  end;

  valores := SimpleStringDictionary.Create();
  try
    valores.Add('norma', fundamentacao.TextoCurto);
    valores.Add('tratamento', tratamentoTrib.Descricao);
    valores.Add('base_calculo', MoedaPtBr(baseCalculo));
    valores.Add('aliquota_ad_valorem', PercentualPtBr(aliquotaAdValorem));
    valores.Add('aliquota_ad_rem', PercentualPtBr(aliquotaAdRem));
    // Divergencia aceita: o Java publica BigDecimal.toString(); aqui a quantidade
    // sai no formato pt-BR de 2 casas, preservando a saida anterior.
    valores.Add('quantidade', ArredondamentoCalculo.FormatarMoedaPtBr(DecimalCalculo.DeCurrency(Quantidade)));
    valores.Add('unidade', unidade);
    valores.Add('percentual_reducao', PercentualPtBr(percentualReducao));
    valores.Add('percentual_diferimento', PercentualPtBr(percentualDiferimento));
    valores.Add('valor_diferimento', ArredondamentoCalculo.FormatarMoedaPtBr(DecimalCalculo.DeCurrency(valorDiferimento)));
    valores.Add('aliquota_desoneracao', PercentualPtBr(0));
    valores.Add('montante_desoneracao', ArredondamentoCalculo.FormatarMoedaPtBr(DecimalCalculo.Zero));

    if Trim(fundamentacao.MemoriaCalculo) = '' then
      Result := 'Texto de memória de cálculo não encontrado'
    else
      Result := TokenizerService.SubstituirPlaceholders( fundamentacao.MemoriaCalculo, valores );
  finally
    valores.Free();
  end;
end;

function MemoriaCalculoService.GerarMemoriaCalculoImpostoSeletivo(
  TratamentoClassificacao: TratamentoClassificacaoModel;
  Tributo: ImpostoSeletivoModel;
  Quantidade: Currency;
  Unidade: string;
  Data: TDate
): string;
var
  fundamentacao: FundamentacaoClassificacaoModel;
  tratamentoTrib: TratamentoTributarioEtd;
  aliquotaAdRem: Currency;
  texto: string;
  valores: SimpleStringDictionary;
begin
  tratamentoTrib := FTratamentosTribRepo.ObterTratamentoTributario( TratamentoClassificacao.IdTratamentoTributario );
  if tratamentoTrib.IsNull then
    Exit;

  fundamentacao := FFundamentacaoClassRepo.ObterPorClassificacaoTributariaId(
    TratamentoClassificacao.IdClassificacaoTributaria, Data
  );
  if fundamentacao.IsNull then
    Exit;

  aliquotaAdRem := 0;
  if not Tributo.AdRemIS.IsNull then
    aliquotaAdRem := Tributo.AdRemIS.Value;

  valores := SimpleStringDictionary.Create();
  try
    valores.Add('norma', fundamentacao.TextoCurto);
    valores.Add('tratamento', tratamentoTrib.Descricao);
    valores.Add('base_calculo', ArredondamentoCalculo.FormatarMoedaPtBr(DecimalCalculo.DeCurrency(Tributo.VBCIS)));
    valores.Add('aliquota_ad_valorem', PercentualPtBr(Tributo.PIS));
    valores.Add('aliquota_ad_rem', PercentualPtBr(aliquotaAdRem));
    valores.Add('quantidade', ArredondamentoCalculo.FormatarMoedaPtBr(DecimalCalculo.DeCurrency(Quantidade)));
    valores.Add('unidade', unidade);

    texto := Trim(fundamentacao.MemoriaCalculo);
    if (texto = '') then
      Result := 'Texto de memória de cálculo não encontrado'
    else
      Result := TokenizerService.SubstituirPlaceholders( texto, valores );

  finally
    valores.Free();
  end;
end;

end.
