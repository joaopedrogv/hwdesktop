unit CalculoImpostoSeletivoServiceUnit;

interface

uses
  ImpostoSeletivoModelUnit,
  TipoComunsUnit,
  ItemCalculoInputUnit,
  TratamentoClassificacaoModelUnit,
  AliquotaImpostoSeletivoModelUnit, ITratamentosTributariosRepositoryUnit, IAvaliadorExpressaoAritmeticaServiceUnit;

type
  /// <summary>
  ///   Responsavel pelo calculo do imposto seletivo
  /// </summary>
  ICalculoImpostoSeletivoService = interface
    ['{B0766ED4-997A-4986-817A-25CB53E33D2B}']
    function Calcular(
      const Item: ItemCalculoInput;
      const Tratamento: TratamentoClassificacaoModel;
      const Aliquota: AliquotaImpostoSeletivoModel;
      Data: TDate
    ): ImpostoSeletivoModel;
  end;

  CalculoImpostoSeletivoService = class(TInterfacedObject, ICalculoImpostoSeletivoService)
  private
    FTratamentosTribRepo: ITratamentosTributariosRepository;
    FAvaliador: IAvaliadorExpressaoAritmeticaService;
  public
    constructor Create(
      TratamentosTribRepo: ITratamentosTributariosRepository;
      Avaliador: IAvaliadorExpressaoAritmeticaService
    );

    function Calcular(
      const Item: ItemCalculoInput;
      const Tratamento: TratamentoClassificacaoModel;
      const Aliquota: AliquotaImpostoSeletivoModel;
      Data: TDate
    ): ImpostoSeletivoModel;

  end;

implementation

uses
  SysUtils,
  Math,
  TratamentoTributarioEtdUnit,
  TipoTributoEnumUnit, StringNullableUnit, DoubleNullableUnit, CurrencyNullableUnit,
  DecimalCalculoUnit, ArredondamentoCalculoUnit;

{ CalculoImpostoSeletivoService }

constructor CalculoImpostoSeletivoService.Create(
  TratamentosTribRepo: ITratamentosTributariosRepository;
  Avaliador: IAvaliadorExpressaoAritmeticaService
);
begin
  FTratamentosTribRepo := TratamentosTribRepo;
  FAvaliador := Avaliador;
end;

function CalculoImpostoSeletivoService.Calcular(
  const Item: ItemCalculoInput;
  const Tratamento: TratamentoClassificacaoModel;
  const Aliquota:
  AliquotaImpostoSeletivoModel;
  Data: TDate
  ): ImpostoSeletivoModel;
var
  tratamentoTrib: TratamentoTributarioEtd;
  expressaoAliquota, expressaoBaseCalculo, expressaoAliquotaEfetiva, expressaoTributoCalculado,
  expressaoTributoDevido: StringNullable;
  cst, cClassTrib, unidade: string;
  variaveisBuilder: IVariaveisAvaliadorBuilder;
  variaveis: VariaveisAvaliador;
  resultadoAliquotaDecimal, resultadoAliquotaEfetivaDecimal, resultadoBaseCalculoDecimal,
  resultadoTributoCalculadoDecimal, resultadoTributoDevidoDecimal: DecimalCalculo;

  valorPercentualReducao, valorAliquota, valorAliquotaAdValorem: DoubleNullable;
  valorAjuste, valorRedutor, baseCalculoInformada, quantidade, impostoSeletivoInformado, impostoSeletivoCalculado,
  valorAliquotaPadraoOuReferencia, valorAliquotaReferencia, valorAliquotaAdRem: CurrencyNullable;
  percentualAdValorem, baseCalculoPublicada, tributoCalculadoPublicado, tributoDevidoPublicado,
  aliquotaAdValoremPublicada, aliquotaAdRemPublicada: DecimalCalculo;
  pisEspec, adRemIS: CurrencyNullable;
begin
  tratamentoTrib := FTratamentosTribRepo.ObterTratamentoTributario( Tratamento.IdTratamentoTributario );

  expressaoAliquota              := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoAliquota.Value);
  expressaoBaseCalculo           := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoBaseCalculo);
  expressaoAliquotaEfetiva       := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoAliquotaEfetiva.Value);
  expressaoTributoCalculado      := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoTributoCalculado);
  expressaoTributoDevido         := StringNullable.CreateOrNull(tratamentoTrib.ExpressaoTributoDevido);
  // String expressaoPercentualDiferimento = tratamentoTributario.getExpressaoPercentualDiferimento();
  // String expressaoValorDiferimento = tratamentoTributario.getExpressaoValorDiferimento();
  // Boolean incompativelComSuspensao = tratamentoTributario.isInIncompativelComSuspensao();
  // Boolean incompativelComSuspensaoDiferimento = tratamentoTributario.isInExigeGrupoDesoneracao();
  // Boolean possuiPercentualReducao = tratamentoTributario.isInPossuiPercentualReducao();
  // Boolean possuiAjuste = tratamentoTributario.isInPossuiAjuste();
  // Boolean possuiRedutor = tratamentoTributario.isInPossuiRedutor();

  valorPercentualReducao.SetNull();
  valorAjuste.SetNull();
  valorRedutor.SetNull();

  cst := Item.ImpostoSeletivo.Cst;
  cClassTrib := Item.ImpostoSeletivo.CClassTrib;
  unidade := Item.ImpostoSeletivo.Unidade;
  baseCalculoInformada := Item.ImpostoSeletivo.BaseCalculo;
  quantidade := Item.ImpostoSeletivo.Quantidade;
  impostoSeletivoInformado.SetValue( Item.ImpostoSeletivo.ValorImpostoSeletivoInformado );
  impostoSeletivoCalculado.SetNull();

  /////////////////////////////////
  valorAliquotaPadraoOuReferencia.SetNull();
  valorAliquotaReferencia.SetNull();
  valorAliquotaAdValorem.SetNull();
  valorAliquotaAdRem.SetNull();
  valorAliquota.SetNull();
  aliquotaAdValoremPublicada := DecimalCalculo.Zero;
  aliquotaAdRemPublicada := DecimalCalculo.Zero;
  pisEspec.SetNull();
  adRemIS.SetNull();
  /////////////////////////////////

  // As aliquotas publicadas (4 casas) sao as que entram na conta.
  if Aliquota.AliquotaAdValorem.HasValue then
  begin
    aliquotaAdValoremPublicada := ArredondamentoCalculo.AliquotaPublicada(
      DecimalCalculo.DeCurrency(Aliquota.AliquotaAdValorem.Value));
    percentualAdValorem := ArredondamentoCalculo.PercentualParaFracao(aliquotaAdValoremPublicada);
    valorAliquotaAdValorem.SetValue(percentualAdValorem.ParaDouble);
  end;
  if Aliquota.AliquotaAdRem.HasValue then
  begin
    aliquotaAdRemPublicada := ArredondamentoCalculo.AliquotaPublicada(
      DecimalCalculo.DeCurrency(Aliquota.AliquotaAdRem.Value));
    valorAliquotaAdRem.SetValue(aliquotaAdRemPublicada.ParaDouble);
    adRemIS.SetValue(aliquotaAdRemPublicada.ParaCurrency);
    pisEspec.SetValue(aliquotaAdRemPublicada.ParaCurrency);
  end;

  /////////////////////////////
  resultadoAliquotaDecimal := DecimalCalculo.Zero;
  resultadoAliquotaEfetivaDecimal := DecimalCalculo.Zero;
  resultadoTributoDevidoDecimal := DecimalCalculo.Zero;
  /////////////////////////////

  variaveisBuilder := VariaveisAvaliadorBuilder.Create()
    .Quantidade(quantidade.Value)
    .Aliquota(valorAliquota.Value)
    .PercentualReducao(valorPercentualReducao.Value)
    .AliquotaPadraoOuReferencia(valorAliquotaPadraoOuReferencia.Value)
    .AliquotaReferencia(valorAliquotaReferencia.Value)
    .AliquotaAdValorem(valorAliquotaAdValorem.Value)
    .AliquotaAdRem(valorAliquotaAdRem.Value)
    .Ajuste(valorAjuste.Value)
    .Redutor(valorRedutor.Value);

  {$REGION 'Aliquota'}
  if not expressaoAliquota.IsNullOrWhiteSpace() then
  begin
    variaveis := variaveisBuilder.Build();
    resultadoAliquotaDecimal := FAvaliador.Evaluate(expressaoAliquota.Value, variaveis);
  end;
  // if (!isNullOrEmpty(expressaoAliquota)) {
  //     var variaveis0 = ofEntries(
  //             entry(ALIQUOTA, valorAliquota)),
  //             entry(QUANTIDADE, quantidade)),
  //             entry(PERCENTUAL_REDUCAO, valorPercentualReducao)),
  //             entry(ALIQUOTA_PADRAO_OU_REFERENCIA, valorAliquotaPadraoOuReferencia)),
  //             entry(ALIQUOTA_REFERENCIA, valorAliquotaReferencia)),
  //             entry(ALIQUOTA_AD_VALOREM, valorAliquotaAdValorem)),
  //             entry(ALIQUOTA_AD_REM, valorAliquotaAdRem)),
  //             entry(AJUSTE, valorAjuste)),
  //             entry(REDUTOR, valorRedutor)));
  //     resultadoAliquota = avaliador.evaluate(expressaoAliquota, variaveis0, 4);
  // }
  {$ENDREGION}

  {$REGION 'AliquotaEfetiva'}
  if not expressaoAliquotaEfetiva.IsNullOrWhiteSpace() then
  begin
    variaveis := variaveisBuilder.Build();
    resultadoAliquotaEfetivaDecimal := FAvaliador.Evaluate(expressaoAliquotaEfetiva.Value, variaveis);
  end;
  // if (!isNullOrEmpty(expressaoAliquotaEfetiva)) {
  //     var variaveis1 = ofEntries(
  //             entry(QUANTIDADE, quantidade),
  //             entry(ALIQUOTA, resultadoAliquota),
  //             entry(PERCENTUAL_REDUCAO, valorPercentualReducao),
  //             entry(ALIQUOTA_PADRAO_OU_REFERENCIA, valorAliquotaPadraoOuReferencia),
  //             entry(ALIQUOTA_REFERENCIA, valorAliquotaReferencia),
  //             entry(ALIQUOTA_AD_VALOREM, valorAliquotaAdValorem),
  //             entry(ALIQUOTA_AD_REM, valorAliquotaAdRem),
  //             entry(AJUSTE, valorAjuste),
  //             entry(REDUTOR, valorRedutor));
  //     resultadoAliquotaEfetiva = avaliador.evaluate(expressaoAliquotaEfetiva, variaveis1, 4);
  // }
  {$ENDREGION}

  variaveisBuilder.SetAliquota(resultadoAliquotaDecimal);
  variaveisBuilder.SetAliquotaEfetiva(resultadoAliquotaEfetivaDecimal);

  {$REGION 'BaseCalculo'}
  variaveisBuilder
    .ImpostoSeletivoInformado(impostoSeletivoInformado.Value)
    .BaseCalculoInformada(baseCalculoInformada.Value )
    .ImpostoSeletivoCalculado(impostoSeletivoCalculado.Value);

  variaveis := variaveisBuilder.Build();
  resultadoBaseCalculoDecimal := FAvaliador.Evaluate( expressaoBaseCalculo.Value, variaveis);
  baseCalculoPublicada := ArredondamentoCalculo.ValorFiscal(resultadoBaseCalculoDecimal);
  if baseCalculoPublicada.MenorQue(DecimalCalculo.Zero) then
  begin
    baseCalculoPublicada := DecimalCalculo.Zero;
            // aqui deveria ser lançada uma exceção
            // flexibilidade para a plataforma
  end;

  variaveisBuilder.SetBaseCalculo(baseCalculoPublicada);
  {$ENDREGION}

  {$REGION 'TributoCalculado'}
  variaveis := variaveisBuilder.Build();
  resultadoTributoCalculadoDecimal := FAvaliador.Evaluate(
    expressaoTributoCalculado.Value, variaveis
  );
  tributoCalculadoPublicado := ArredondamentoCalculo.ValorFiscal(
    resultadoTributoCalculadoDecimal);
  if tributoCalculadoPublicado.MenorQue(DecimalCalculo.Zero) then
    tributoCalculadoPublicado := DecimalCalculo.Zero;

  variaveisBuilder.SetTributoCalculado(tributoCalculadoPublicado);
  {$ENDREGION}

  {$REGION 'TributoDevido'}
  if not ExpressaoTributoDevido.IsNullOrWhiteSpace() then
  begin
    variaveis := variaveisBuilder.Build();
    resultadoTributoDevidoDecimal := FAvaliador.Evaluate(expressaoTributoDevido.Value, variaveis);
  end;
  {$ENDREGION}

  tributoDevidoPublicado := ArredondamentoCalculo.ValorFiscal(resultadoTributoDevidoDecimal);

  Result := ImpostoSeletivoModel.Create(
    Item.CSTInt,
    item.cClassTrib,
    baseCalculoPublicada.ParaCurrency,
    aliquotaAdValoremPublicada.ParaCurrency,
    pisEspec,
    adRemIS,
    unidade,
    quantidade.Value,
    tributoDevidoPublicado.ParaCurrency,
    ''
  );
end;

end.
