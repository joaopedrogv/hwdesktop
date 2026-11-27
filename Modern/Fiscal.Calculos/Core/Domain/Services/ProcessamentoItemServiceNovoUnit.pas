unit ProcessamentoItemServiceNovoUnit;

interface

uses
  IPreparacaoCalculoServiceUnit, CalcularTributoInputUnit, TipoComunsUnit, ValidacaoOutputUnit, ValidacaoItemOutputUnit,
  ITributoSituacaoTributariaRepositoryUnit, ITratamentoClassificacaoRepositoryUnit,
  IClassificacaoTributariaRepositoryUnit, ItemCalculoInputUnit, PreparacaoResultadoUnit, TipoTributoEnumUnit,
  TratamentoOperacaoModelUnit, ClassificacaoTributariaEtdUnit, TratamentoClassificacaoEtdUnit,
  INcmsRepositoryUnit, INbsRepositoryUnit, IAliquotaAdValoremProdutoRepositoryUnit,
  IAliquotaAdValoremServicoRepositoryUnit, IAliquotaAdRemProdutoRepositoryUnit, AliquotaImpostoSeletivoModelUnit,
  ICalculoTributoServiceUnit, NcmAplicavelServiceUnit, NbsAplicavelServiceUnit, IClassificacaoTributariaServiceUnit,
  ClassificacaoTributariaModelUnit, TratamentoClassificacaoModelUnit, RedutorCompraGovernamentalServiceUnit,
  TipoEnteGovernamentalEnumUnit, IBaseCalculoUnificadaServiceUnit, IntegerNullableUnit, TipoDfeEtdUnit,
  TipoDfeClassificacaoServiceUnit, ValidacaoNomenclaturaServiceUnit, ModoValidacaoNomenclaturaEnumUnit;

type
  ProcessamentoItemService = class(TInterfacedObject, IProcessamentoItemService)
  private
    FCalculoTributoService: ICalculoTributoService;
    FNcmRepo: INcmsRepository;
    FNbsRepo: INbsRepository;
    FTributoSituacaoTributariaRepo: ITributoSituacaoTributariaRepository;
    FClassificaoTribRepo: IClassificacaoTributariaRepository;
    FTratamentoClassRepo: ITratamentoClassificacaoRepository;
    FNcmAplicavelService: INcmAplicavelService;
    FNbsAplicavelService: INbsAplicavelService;
    FAliqAdValoremProdRepo: IAliquotaAdValoremProdutoRepository;
    FAliqAdValoremServRepo: IAliquotaAdValoremServicoRepository;
    FAliqAdRemProdRepo: IAliquotaAdRemProdutoRepository;
    FRedutorCompraGovService: IRedutorCompraGovernamentalService;
    FClassificacaoTributariaService: IClassificacaoTributariaService;
    FBaseCalculoUnificadaService: IBaseCalculoUnificadaService;
    FTipoDfeClassificacaoService: TipoDfeClassificacaoService;
    FValidacaoNomenclaturaService: ValidacaoNomenclaturaService;
    FValidacao: ValidacaoOutput;
    //FClassificacaoRepo: IClassificacaoTributariaRepository;
  private
    procedure ValidarNcmNbs(const Item: ItemCalculoInput; const NCM, NBS: string; Data: TDate);
    procedure ValidarCST(const Item: ItemCalculoInput; TributoId: TipoTributoEnum; Data: TDate);
    procedure ValidarAliquotasNominais(const Item: ItemCalculoInput; Data: TDate);
    procedure ValidarQuantidadeEUnidade(const Item: ItemCalculoInput; Aliquota: AliquotaImpostoSeletivoModel);
    procedure ValidarDigitos(const Item: ItemCalculoInput);
    class function DentroLimitesDigitos(const Valor: Double; const MaxInt, MaxFrac: Integer): Boolean; static;
    function ValidarClassificacaoTributariaCbsIbs(const ClassificacaTrib: ClassificacaoTributariaModel; const cst, ncm, nbs, cClassTrib: string): Boolean;
    function ValidarTratamentoClassificacao(
      const TratamentoClass: TratamentoClassificacaoModel; ClassTribId: Integer; Data: TDate
    ): Boolean;
    procedure ValidarClassificacaoTributariaIS(const ClassificacaTrib: ClassificacaoTributariaModel; const cst: string);
    procedure ValidarVinculoTipoDfe(const TipoDfe: TipoDfeEtd; const Classificacao: ClassificacaoTributariaModel;
      Data: TDate);
    procedure ValidarNomenclaturaCbsIbs(const TipoDfe: TipoDfeEtd; const Classificacao: ClassificacaoTributariaModel;
      const Ncm, Nbs: string; Data: TDate);
  private
    function ObterTratamentoOperacao(const Item: ItemCalculoInput; Data: TDate;
      const TipoDfe: TipoDfeEtd): TratamentoOperacaoModel;
    function AnalisarAliquotaImpostoSeletivo(const Item: ItemCalculoInput; Data: TDate): AliquotaImpostoSeletivoModel;
    function BuscarValorRedutorFromService(TpEnteGov: TipoEnteGovernamental; const Data: TDate): Currency;
    function ProcessarItemInterno(const Documento: CalcularTributoInput; const Item: ItemCalculoInput;
      Data: TDate; const TipoDfe: TipoDfeEtd; const TipoDocumento: IntegerNullable): ProcessamentoItemResult;
  public
    constructor Create(
      ACalculoTributoService: ICalculoTributoService;
      NcmRepo: INcmsRepository;
      NbsRepo: INbsRepository;
      TributoSituacaoTributariaRepo: ITributoSituacaoTributariaRepository;
      ClassificaoTribRepo: IClassificacaoTributariaRepository;
      TratamentoClassRepo: ITratamentoClassificacaoRepository;
      NcmAplicavelService: INcmAplicavelService;
      NbsAplicavelService: INbsAplicavelService;
      AliqAdValoremProdRepo: IAliquotaAdValoremProdutoRepository;
      AliqAdValoremServRepo: IAliquotaAdValoremServicoRepository;
      AliqAdRemProdRepo: IAliquotaAdRemProdutoRepository;
      RedutorCompraGovService: IRedutorCompraGovernamentalService;
      ClassificacaoTributariaService: IClassificacaoTributariaService;
      BaseCalculoUnificadaService: IBaseCalculoUnificadaService;
      TipoDfeClassificacaoService: TipoDfeClassificacaoService;
      ValidacaoNomenclaturaService: ValidacaoNomenclaturaService
    );
    destructor Destroy; override;
    function ProcessarItem(const Documento: CalcularTributoInput; const Item: ItemCalculoInput; Data: TDate): ProcessamentoItemResult; overload;
    function ProcessarItem(const Documento: CalcularTributoInput; const Item: ItemCalculoInput; Data: TDate;
      const TipoDocumento: IntegerNullable): ProcessamentoItemResult; overload;
    function ProcessarItem(const Documento: CalcularTributoInput; const Item: ItemCalculoInput; Data: TDate;
      const TipoDfe: TipoDfeEtd): ProcessamentoItemResult; overload;
    function ValidarBaseCalculoComComponentes(const Documento: CalcularTributoInput;
      const Item: ItemCalculoInput; const TipoDocumento: IntegerNullable): ItemCalculoInput;
  end;

implementation

uses
  SysUtils, StrUtils, DateUtils,
  CodigosErroValidacao, MunicipioEtdUnit, TributoSituacaoTributariaEtdUnit, OperacaoTributacaoModelUnit,
  DoubleNullableUnit, NcmEtdUnit, NbsEtdUnit, CurrencyNullableUnit, AliquotaAdRemModelUnit, EValidacaoRTCUnit,
  AliquotasNominaisImpostoSeletivoUnit, EstadosServiceUnit, ValidacaoBaseCalculoComponentesUnit;

{ ProcessamentoItemService }

function ProcessamentoItemService.AnalisarAliquotaImpostoSeletivo(
  const Item: ItemCalculoInput; Data: TDate
): AliquotaImpostoSeletivoModel;
var
  ncm, nbs, unidadeMedida: string;
  aliqAdValorem: CurrencyNullable;
  aliqAdRem: CurrencyNullable;
  aliquotasIS: AliquotasNominaisImpostoSeletivo;
  aliquota: AliquotaAdRemModel;
begin
  ncm := Trim(Item.NCM);
  nbs := Trim(Item.NBS);
  aliqAdRem.SetNull();
  unidadeMedida := '';

  // O grupo impostoSeletivo do item condiciona o uso das nominais do IS
  // (ProcessamentoItemService.obterAliquotasNominaisImpostoSeletivo).
  if Item.ImpostoSeletivo.IsNull then
    aliquotasIS := AliquotasNominaisImpostoSeletivo.NullInstance()
  else
    aliquotasIS := Item.AliquotasNominais.ImpostoSeletivo;

  if aliquotasIS.IsNull then
    aliqAdValorem := CurrencyNullable.NullInstance()
  else
  begin
    aliqAdValorem := aliquotasIS.AdValorem;
    if not aliquotasIS.AdRem.IsNull then
    begin
      aliqAdRem := aliquotasIS.AdRem;
      unidadeMedida := Item.ImpostoSeletivo.Unidade;
    end;
  end;

  if Length(ncm) = 8 then
  begin
    if aliqAdValorem.IsNull then
      aliqAdValorem := FAliqAdValoremProdRepo.ObterAliquota(ncm, tbtIS, Data);

    if aliqAdRem.IsNull then
    begin
      aliquota := FAliqAdRemProdRepo.ObterAliquotaAdRem(ncm, tbtIS, Data);

      if not aliquota.IsNull() then
      begin
        aliqAdRem.SetValue( aliquota.Valor );
        unidadeMedida := aliquota.UnidadeMedida;
      end;
    end;

    // Qualquer componente, do request ou do banco, habilita o calculo.
    if not aliqAdValorem.IsNull or not aliqAdRem.IsNull then
      Result := AliquotaImpostoSeletivoModel.Create(aliqAdValorem, aliqAdRem, unidadeMedida)
    else
      Result := AliquotaImpostoSeletivoModel.NullInstance();
  end

  else if Length(nbs) = 9 then
  begin
    if aliqAdValorem.IsNull then
      aliqAdValorem := FAliqAdValoremServRepo.ObterAliquotaAdValorem(nbs, tbtIS, {null} 0, Data);

    if not aliqAdValorem.IsNull or not aliqAdRem.IsNull then
      Result := AliquotaImpostoSeletivoModel.Create(aliqAdValorem, aliqAdRem, unidadeMedida)
    else
      Result := AliquotaImpostoSeletivoModel.NullInstance();
  end

  else
    Result := AliquotaImpostoSeletivoModel.NullInstance();
end;

function ProcessamentoItemService.BuscarValorRedutorFromService(TpEnteGov: TipoEnteGovernamental;
  const Data: TDate): Currency;
begin
  try

    Result := FRedutorCompraGovService.BuscarValorRedutor(TpEnteGov, Data);

  except
    on E: EValidacaoRTC do
      FValidacao.Add(E.Message);

    on E: Exception do
      raise;
  end;
end;

constructor ProcessamentoItemService.Create(
  ACalculoTributoService: ICalculoTributoService;
  NcmRepo: INcmsRepository;
  NbsRepo: INbsRepository;
  TributoSituacaoTributariaRepo: ITributoSituacaoTributariaRepository;
  ClassificaoTribRepo: IClassificacaoTributariaRepository;
  TratamentoClassRepo: ITratamentoClassificacaoRepository;
  NcmAplicavelService: INcmAplicavelService;
  NbsAplicavelService: INbsAplicavelService;
  AliqAdValoremProdRepo: IAliquotaAdValoremProdutoRepository;
  AliqAdValoremServRepo: IAliquotaAdValoremServicoRepository;
  AliqAdRemProdRepo: IAliquotaAdRemProdutoRepository;
  RedutorCompraGovService: IRedutorCompraGovernamentalService;
  ClassificacaoTributariaService: IClassificacaoTributariaService;
  BaseCalculoUnificadaService: IBaseCalculoUnificadaService;
  TipoDfeClassificacaoService: TipoDfeClassificacaoService;
  ValidacaoNomenclaturaService: ValidacaoNomenclaturaService
);
begin
  FCalculoTributoService := ACalculoTributoService;
  FNcmRepo := NcmRepo;
  FNbsRepo := NbsRepo;
  FTributoSituacaoTributariaRepo := TributoSituacaoTributariaRepo;
  FClassificaoTribRepo := ClassificaoTribRepo;
  FTratamentoClassRepo := TratamentoClassRepo;
  FNcmAplicavelService := NcmAplicavelService;
  FNbsAplicavelService := NbsAplicavelService;
  FAliqAdValoremProdRepo := AliqAdValoremProdRepo;
  FAliqAdValoremServRepo := AliqAdValoremServRepo;
  FAliqAdRemProdRepo := AliqAdRemProdRepo;
  FRedutorCompraGovService := RedutorCompraGovService;
  FClassificacaoTributariaService := ClassificacaoTributariaService;
  FBaseCalculoUnificadaService := BaseCalculoUnificadaService;
  FTipoDfeClassificacaoService := TipoDfeClassificacaoService;
  FValidacaoNomenclaturaService := ValidacaoNomenclaturaService;
end;

destructor ProcessamentoItemService.Destroy;
begin
  FValidacaoNomenclaturaService.Free();
  FTipoDfeClassificacaoService.Free();

  inherited;
end;

function ProcessamentoItemService.ValidarClassificacaoTributariaCbsIbs(
  const ClassificacaTrib: ClassificacaoTributariaModel; const cst, ncm, nbs, cClassTrib: string): Boolean;
begin
  Result := True;

  if (ncm = '') and (nbs = '') then
    Exit;

  if ClassificacaTrib.IsNull then
  begin
    FValidacao.Add(ValidacaoItemOutput.CreateFmt(ECOD_CLASSTRIB_NAO_ENCONTRADA,
      '[cClassTrib %s]', [ cClassTrib ]
    ));
    Result := False; // Sem cClassTrib nao tem como continuar
    Exit;
  end;

  if ClassificacaTrib.CST <> cst then
    FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
      ECOD_CLASSTRIB_NAO_VINCULADA_COM_CST, 'cClassTrib %s - CST %s - CBS e IBS', [ClassificacaTrib.Codigo, cst]
    ));
end;

procedure ProcessamentoItemService.ValidarClassificacaoTributariaIS(const ClassificacaTrib: ClassificacaoTributariaModel;
  const cst: string);
begin
  if ClassificacaTrib.CST <> cst then
    FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
      ECOD_CLASSTRIB_NAO_VINCULADA_COM_CST, 'cClassTrib %s - CST %s - IS', [ClassificacaTrib.CST, cst]
    ));
end;

procedure ProcessamentoItemService.ValidarCST(const Item: ItemCalculoInput; TributoId: TipoTributoEnum; Data: TDate);
var
  sitTrib: TributoSituacaoTributariaEtd;
begin
  sitTrib := FTributoSituacaoTributariaRepo.Obter(Item.CST, TributoId, Data);
  try
    if (sitTrib = nil) or sitTrib.SituacaoTributaria.IsNull() or (sitTrib.SituacaoTributaria.Codigo = '') then
      FValidacao.Add(
        ValidacaoItemOutput.Create(ECOD_SITUACAO_TRI_NAO_EXISTE,
          Format('[Item %d]', [Item.Numero])
        )
      );
  finally
    sitTrib.Free();
  end;
end;

procedure ProcessamentoItemService.ValidarAliquotasNominais(const Item: ItemCalculoInput; Data: TDate);
var
  sitTrib: TributoSituacaoTributariaEtd;
  cstExigeGrupo: Boolean;
begin
  if YearOf(Data) < 2027 then
  begin
    if Item.AliquotasNominais.HasAnyValue then
      raise EValidacaoRTC.Create(CODIGO_ALIQUOTAS_NOMINAIS_INDEVIDAS,
        'As alíquotas nominais não podem ser informadas para operações com fato gerador anterior a ' +
        '01/01/2027, pois a calculadora resolve as alíquotas vigentes');
    Exit;
  end;

  sitTrib := FTributoSituacaoTributariaRepo.Obter(Item.CST, tbtCBS, Data);
  try
    cstExigeGrupo := (sitTrib <> nil) and not sitTrib.SituacaoTributaria.IsNull()
      and (sitTrib.SituacaoTributaria.Codigo <> '') and sitTrib.SituacaoTributaria.InGrupoIbsCbs;
  finally
    sitTrib.Free();
  end;

  if not cstExigeGrupo then
    Exit;

  if Item.AliquotasNominais.Cbs.IsNull or Item.AliquotasNominais.IbsEstadual.IsNull
    or Item.AliquotasNominais.IbsMunicipal.IsNull then
    raise EValidacaoRTC.Create(CODIGO_ALIQUOTAS_NOMINAIS_NAO_INFORMADAS,
      'As alíquotas nominais (os três campos cbs, ibsEstadual e ibsMunicipal) devem ser informadas ' +
      'para operações com fato gerador a partir de 01/01/2027');
end;

procedure ProcessamentoItemService.ValidarNcmNbs(const Item: ItemCalculoInput;
  const NCM, NBS: string; Data: TDate);
var
  ncmObj: NcmEtd;
  nbsObj: NbsEtd;
begin
  if (Trim(NCM) <> '') and (Trim(NBS) <> '') then
    FValidacao.AddDistinct(ValidacaoItemOutput.Create(ECOD_NCM_E_NBS_SIMULTANEOS));

  if (Trim(NCM) <> '') then
  begin
    ncmObj := FNcmRepo.ObterNcm(NCM, Data);
    try
    if (ncmObj = nil) or (ncmObj.Codigo = '') then
      FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
        ECOD_NCM_NAO_ENCONTRADO, 'Item %d NCM %s - Data %s', [Item.Numero, NCM, FormatDateTime('dd/MM/yyyy', Data)]
      ));
    finally
      ncmObj.Free();
    end;
  end;

  if (Trim(NBS) <> '') then
  begin
    nbsObj := FNbsRepo.ObterNbs(NBS, Data);
    try
      if (nbsObj = nil) or (nbsObj.Codigo = '') then
        FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
          ECOD_NBS_NAO_ENCONTRADO, 'NBS %s - Data %s', [NBS, FormatDateTime('dd/MM/yyyy', Data)]
        ));
    finally
      nbsObj.Free();
    end;
  end;
end;

procedure ProcessamentoItemService.ValidarQuantidadeEUnidade(const Item: ItemCalculoInput;
  Aliquota: AliquotaImpostoSeletivoModel);
begin
  // C08-03: validacao global de quantidade positiva do item (antes restrita ao bloco ad rem).
  // No RTC a quantidade ausente assume 1 antes desta validacao (ProcessamentoItemService:96).
  if not Item.Quantidade.IsNull and (Item.Quantidade.Value <= 0) then
    FValidacao.Add(
      ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A quantidade do item deve ser maior do que zero')
    );

  // C08-02: para IS com aliquota ad rem, a quantidade e a unidade validadas sao as do
  // Imposto Seletivo (espelho de ProcessamentoItemService.validarQuantidadeEUnidade).
  if not Aliquota.IsNull() and Aliquota.AliquotaAdRem.HasValue and not Item.ImpostoSeletivo.IsNull() then
  begin
    if Item.ImpostoSeletivo.Quantidade.IsNull then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A quantidade do Imposto Seletivo deve ser informada para alíquota ad rem')
      )
    else if (Item.ImpostoSeletivo.Quantidade.Value <= 0) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A quantidade do Imposto Seletivo deve ser maior do que zero para alíquota ad rem')
      );

    if (Trim(Item.ImpostoSeletivo.Unidade) = '') then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_GENERICA, 'A unidade de medida do Imposto Seletivo deve ser informada para alíquota ad rem')
      );

    if (Trim(Item.ImpostoSeletivo.Unidade) <> Trim(Aliquota.UnidadeMedida)) then
      FValidacao.Add(
        ValidacaoItemOutput.CreateFmt(
          ECOD_VALIDACAO_GENERICA,
          'A unidade de medida informada %s é diferente da unidade de medida da alíquota %s',
          [ Item.ImpostoSeletivo.Unidade, Aliquota.UnidadeMedida ]
        )
      );
  end;
end;

class function ProcessamentoItemService.DentroLimitesDigitos(
  const Valor: Double; const MaxInt, MaxFrac: Integer
): Boolean;
var
  valorStr: string;
  ponto, intDig, fracDig: Integer;
begin
  // @Digits(integer, fraction): o sinal nao conta e apenas os algarismos sao contados.
  // Valores tao grandes/pequenos que o Delphi representa em notacao cientifica excedem
  // necessariamente os limites aceitos (>= 1e15 inteiros ou < 1e-4 fracionarios).
  valorStr := Trim(FloatToStr(Abs(Valor)));

  if Pos('E', UpperCase(valorStr)) > 0 then
  begin
    Result := False;
    Exit;
  end;

  ponto := Pos(',', valorStr);
  if ponto = 0 then
  begin
    intDig := Length(valorStr);
    fracDig := 0;
  end
  else
  begin
    intDig := ponto - 1;
    fracDig := Length(valorStr) - ponto;
  end;

  Result := (intDig <= MaxInt) and (fracDig <= MaxFrac);
end;

procedure ProcessamentoItemService.ValidarDigitos(const Item: ItemCalculoInput);
begin
  // C02-01: valores monetarios (13 inteiros / 2 fracionarios).
  if not DentroLimitesDigitos(Item.BaseCalculo.Value, 13, 2) then
    FValidacao.Add(
      ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo baseCalculo deve ter no máximo 13 dígitos inteiros e 2 decimais')
    );

  // C02-02: quantidade (11 inteiros / 4 fracionarios).
  if not DentroLimitesDigitos(Item.Quantidade.Value, 11, 4) then
    FValidacao.Add(
      ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo quantidade deve ter no máximo 11 dígitos inteiros e 4 decimais')
    );

  if not Item.ImpostoSeletivo.IsNull() then
  begin
    if not DentroLimitesDigitos(Item.ImpostoSeletivo.BaseCalculo.Value, 13, 2) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo baseCalculo do Imposto Seletivo deve ter no máximo 13 dígitos inteiros e 2 decimais')
      );

    if not DentroLimitesDigitos(Item.ImpostoSeletivo.Quantidade.Value, 11, 4) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo quantidade do Imposto Seletivo deve ter no máximo 11 dígitos inteiros e 4 decimais')
      );

    if not DentroLimitesDigitos(Item.ImpostoSeletivo.ImpostoInformado.Value, 13, 2) then
      FValidacao.Add(
        ValidacaoItemOutput.Create( ECOD_VALIDACAO_DIGITOS, 'O campo impostoInformado do Imposto Seletivo deve ter no máximo 13 dígitos inteiros e 2 decimais')
      );
  end;
end;

function ProcessamentoItemService.ValidarTratamentoClassificacao(
  const TratamentoClass: TratamentoClassificacaoModel; ClassTribId: Integer; Data: TDate
): Boolean;
begin
  Result := not TratamentoClass.IsNull;
  if TratamentoClass.IsNull then
    FValidacao.Add('Tratamento tributário não encontrado para classificação tributária com id %d e data %s',
      [ClassTribId, DateToStr(Date)]
    );
end;

procedure ProcessamentoItemService.ValidarVinculoTipoDfe(
  const TipoDfe: TipoDfeEtd;
  const Classificacao: ClassificacaoTributariaModel;
  Data: TDate
);
begin
  if TipoDfe.IsNull then
    Exit;

  FTipoDfeClassificacaoService.ValidarVinculo(
    TipoDfe, Classificacao.Id, Classificacao.Codigo, 'CBS e IBS', Data);
end;

procedure ProcessamentoItemService.ValidarNomenclaturaCbsIbs(
  const TipoDfe: TipoDfeEtd;
  const Classificacao: ClassificacaoTributariaModel;
  const Ncm, Nbs: string;
  Data: TDate
);
begin
  if TipoDfe.IsNull then
  begin
    if (Ncm = '') and (Nbs = '') then
    begin
      FNcmAplicavelService.Validar(Ncm, Classificacao.Id, Data, 'CBS e IBS');
      FNbsAplicavelService.Validar(Nbs, Classificacao.Id, Data, 'CBS e IBS');
    end;

    if Trim(Ncm) <> '' then
      FNcmAplicavelService.Validar(Ncm, Classificacao.Id, Data, 'CBS e IBS');

    if Trim(Nbs) <> '' then
      FNbsAplicavelService.Validar(Nbs, Classificacao.Id, Data, 'CBS e IBS');

    Exit;
  end;

  FValidacaoNomenclaturaService.Validar(
    TipoDfe.Sigla, Classificacao.Id, Classificacao.Codigo, Ncm, Nbs, 'CBS e IBS', Data, PERMISSIVO);
end;

function ProcessamentoItemService.ObterTratamentoOperacao(
  const Item: ItemCalculoInput;
  Data: TDate;
  const TipoDfe: TipoDfeEtd
): TratamentoOperacaoModel;
var
  {
  classificacalCbsIbs: ClassificacaoTributariaEtd;
  classificacaoIS: ClassificacaoTributariaEtd;
  tratamentoCbsIbs: TratamentoClassificacaoEtd;
  tratamentoIS: TratamentoClassificacaoEtd;
  tratamentoDeson: TratamentoClassificacaoEtd;
  }
  classificacalCbsIbs: ClassificacaoTributariaModel;
  classificacaoRegular: ClassificacaoTributariaModel;
  classificacaoIS: ClassificacaoTributariaModel;
  tratamentoCbsIbs: TratamentoClassificacaoModel;
  tratamentoIS: TratamentoClassificacaoModel;
  tratamentoDeson: TratamentoClassificacaoModel;
  aliqImpostoSel: AliquotaImpostoSeletivoModel;
  temDeson: Boolean;
  cst, cClassTrib, ncm, nbs: string;
begin

  Result := TratamentoOperacaoModel.NullInstance();

  tratamentoDeson := TratamentoClassificacaoModel.NullInstance();
  tratamentoIS := TratamentoClassificacaoModel.NullInstance();
  classificacaoIS := ClassificacaoTributariaModel.NullInstance();

  cClassTrib := Item.cClassTrib;
  cst := Item.CST;
  ncm := item.NCM;
  nbs := item.NBS;
  temDeson := False;

  classificacalCbsIbs := FClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(Item.cClassTrib, Data);
  if not ValidarClassificacaoTributariaCbsIbs(classificacalCbsIbs, cst, ncm, nbs, cClassTrib) then
    Exit;

  ValidarVinculoTipoDfe(TipoDfe, classificacalCbsIbs, Data);

  tratamentoCbsIbs := FTratamentoClassRepo.ObterTratamentoClassificacaomodel(classificacalCbsIbs.Id, Data);
  if not ValidarTratamentoClassificacao(tratamentoCbsIbs, classificacalCbsIbs.Id, Data) then
    Exit;

  if tratamentoCbsIbs.InExigeGrupoDesoneracao then
  begin
    if Item.TributacaoRegular.cClassTrib = '' then
      FValidacao.Add(ValidacaoItemOutput.Create(ECOD_TRIB_REGULAR_NAO_IFNFO_EM_DESON,
        Format('[Item %d]', [Item.Numero])
      ))

    else
    begin

      cClassTrib := Item.TributacaoRegular.cClassTrib;
      cst := Item.TributacaoRegular.CST;
      ncm := item.NCM;
      nbs := item.NBS;

      tratamentoDeson := tratamentoCbsIbs;

      classificacalCbsIbs := FClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(cClassTrib, Data);
      if not ValidarClassificacaoTributariaCbsIbs(classificacalCbsIbs, cst, ncm, nbs, cClassTrib) then
        Exit;

      ValidarVinculoTipoDfe(TipoDfe, classificacalCbsIbs, Data);

      tratamentoCbsIbs := FTratamentoClassRepo.ObterTratamentoClassificacaomodel(classificacalCbsIbs.Id, Data);
      if not ValidarTratamentoClassificacao(tratamentoCbsIbs, classificacalCbsIbs.Id, Data) then
        Exit;

      if tratamentoCbsIbs.InIncompativelComSuspensao then
        FValidacao.Add(ValidacaoItemOutput.Create(ECOD_CLASSTRIB_INCOMPATIVEL_SUSPENSAO,
          Format('[Item %d]', [Item.Numero])
        ))

      else
         temDeson := True;
    end;
  enD

  else
  begin
    //if (item.getTributacaoRegular() != null)
        //throw new DesoneracaoInformadaIndevidamenteException(cClassTrib, cst);
    // O grupo regular nao participa do calculo; seu vinculo e validado quando o tpDoc e informado.
    if (Item.TributacaoRegular.cClassTrib <> '') and not TipoDfe.IsNull then
    begin
      classificacaoRegular := FClassificacaoTributariaService.ObterClassificacaoTributariaCbsIbs(
        Item.TributacaoRegular.cClassTrib, Data);
      if not classificacaoRegular.IsNull then
        ValidarVinculoTipoDfe(TipoDfe, classificacaoRegular, Data);
    end;
  end;

  ValidarNomenclaturaCbsIbs(TipoDfe, classificacalCbsIbs, ncm, nbs, Data);

  aliqImpostoSel := AnalisarAliquotaImpostoSeletivo( Item, Data );

  if YearOf(Data) >= 2027 then
  begin
    if not aliqImpostoSel.IsNull() then
    begin
      if not item.ImpostoSeletivo.IsValid then
        FValidacao.AddDistinct(ValidacaoItemOutput.CreateFmt(
          ECOD_IMPOSTO_IS_NAO_INFORMADO, '%s %s - Data %s', [
            IfThen(ncm <> '', 'NCM', 'NBS'),
            IfThen(ncm <> '', ncm, nbs),
            FormatDateTime('dd/MM/yyyy', Data)
          ]
        ))

      else
      begin
        ValidarQuantidadeEUnidade(item, aliqImpostoSel);
        ValidarCST( Item, tbtIS, Data );
        classificacaoIS := FClassificacaoTributariaService.ObterClassificacaoTributariaImpostoSeletivo(
          Item.ImpostoSeletivo.CClassTrib, Data
        );
        ValidarClassificacaoTributariaIS( classificacaoIS, Item.ImpostoSeletivo.Cst );
        tratamentoIS := FTratamentoClassRepo.ObterTratamentoClassificacaomodel( classificacaoIS.Id, Data );
        if not ValidarTratamentoClassificacao(tratamentoIS, classificacaoIS.Id, Data) then
          Exit;
      end;
    end

    else if aliqImpostoSel.IsNull() and not Item.ImpostoSeletivo.IsNull() then
    begin
      //throw new ImpostoSeletivoInformadoIndevidamenteException(ncm, data);
    end;

  end;

  Result := TratamentoOperacaoModel.Create(
    tratamentoCbsIbs,
    tratamentoIS,
    tratamentoDeson,
    aliqImpostoSel,
    temDeson
  );
end;

function ProcessamentoItemService.ProcessarItem(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  Data: TDate
): ProcessamentoItemResult;
begin
  Result := ProcessarItem(Documento, Item, Data, Documento.TpDoc);
end;

function ProcessamentoItemService.ProcessarItem(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  Data: TDate;
  const TipoDfe: TipoDfeEtd
): ProcessamentoItemResult;
var
  tipoDocumento: IntegerNullable;
begin
  tipoDocumento := Documento.TpDoc;
  if not TipoDfe.IsNull then
    tipoDocumento := TipoDfe.Tipo;

  Result := ProcessarItemInterno(Documento, Item, Data, TipoDfe, tipoDocumento);
end;

function ProcessamentoItemService.ProcessarItem(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  Data: TDate;
  const TipoDocumento: IntegerNullable
): ProcessamentoItemResult;
begin
  Result := ProcessarItemInterno(Documento, Item, Data, TipoDfeEtd.NullInstance(), TipoDocumento);
end;

function ProcessamentoItemService.ProcessarItemInterno(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  Data: TDate;
  const TipoDfe: TipoDfeEtd;
  const TipoDocumento: IntegerNullable
): ProcessamentoItemResult;
var
  tratamentoOp: TratamentoOperacaoModel;
  operacao: OperacaoTributacaoModel;
  codigoUF: Integer;
  itemAjustado: ItemCalculoInput;
begin
  FValidacao := ValidacaoOutput.Create();

  ValidarDigitos( Item );

  itemAjustado := Item;
  itemAjustado.AjustarNcm(TipoDfe);

  if itemAjustado.Quantidade.IsNull then
    itemAjustado.Quantidade := CurrencyNullable.Create(1);

  if itemAjustado.HasGComponentesBC and itemAjustado.GComponentesBC.PossuiComponentes then
    itemAjustado := ValidarBaseCalculoComComponentes(Documento, itemAjustado, TipoDocumento)
  else
    itemAjustado := ValidacaoBaseCalculoComponentes.AjustarBaseLegado(itemAjustado);

  ValidarNcmNbs( itemAjustado, itemAjustado.NCM, itemAjustado.NBS, Documento.GetFatoGeradorAplicavel() );

  ValidarCST( itemAjustado, tbtCBS, Documento.GetFatoGeradorAplicavel() );

  ValidarAliquotasNominais( itemAjustado, Documento.GetFatoGeradorAplicavel() );

  tratamentoOp := ObterTratamentoOperacao(itemAjustado, Documento.GetFatoGeradorAplicavel(), TipoDfe);

  codigoUF := EstadosService.UfToCodigoIBGE(Documento.UF);

  operacao := OperacaoTributacaoModel.Create(
      Documento.GetFatoGeradorAplicavel(),
      Documento.Municipio,
      codigoUF,
      itemAjustado.NCM,
      itemAjustado.NBS,
      itemAjustado,
      tratamentoOp,
      Documento.GetTpEnteGov(),
      BuscarValorRedutorFromService(Documento.GetTpEnteGov(), Data)
    );

  Result := ProcessamentoItemResult.Create(
    FCalculoTributoService.Calcular(operacao),
    FValidacao
  );
end;

function ProcessamentoItemService.ValidarBaseCalculoComComponentes(
  const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput;
  const TipoDocumento: IntegerNullable
): ItemCalculoInput;
begin
  Result := ValidacaoBaseCalculoComponentes.AjustarItem(
    Documento, Item, TipoDocumento, FBaseCalculoUnificadaService);
end;

end.
