unit Teste_AliquotaImpostoSeletivoAnalise;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  AliquotaImpostoSeletivoAnaliseUnit,
  AliquotaImpostoSeletivoModelUnit,
  AliquotaAdRemModelUnit,
  AliquotaAdValoremDTOUnit,
  IAliquotaAdValoremProdutoRepositoryUnit,
  IAliquotaAdValoremServicoRepositoryUnit,
  IAliquotaAdRemProdutoRepositoryUnit,
  ItemCalculoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  AliquotasNominaisInputUnit,
  AliquotasNominaisImpostoSeletivoUnit,
  CurrencyNullableUnit,
  TipoTributoEnumUnit;

type
  TFakeAliquotaAdValoremProdutoRepository = class(IAliquotaAdValoremProdutoRepository)
  private
    FAliquota: CurrencyNullable;
    FExiste: Boolean;
  public
    constructor Create(const AAliquota: CurrencyNullable; const AExiste: Boolean = False); reintroduce;
    function ObterAliquota(const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate): CurrencyNullable; override;
    function ExisteNcmAdValorem(const Ncm: string; Data: TDate): Boolean; override;
    function BuscarAliquotaAdValorem(const Ncm: string; Data: TDate): AliquotaAdValoremDTO; override;
  end;

  TFakeAliquotaAdValoremServicoRepository = class(IAliquotaAdValoremServicoRepository)
  private
    FAliquota: CurrencyNullable;
    FExiste: Boolean;
  public
    constructor Create(const AAliquota: CurrencyNullable; const AExiste: Boolean = False); reintroduce;
    function ObterAliquotaAdValorem(
      const Nbs: string; TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
    ): CurrencyNullable; override;
    function ObterAliquotaAdValoremPorClassificacaoTributaria(
      TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
    ): CurrencyNullable; override;
    function ExisteNbsAdValorem(const Nbs: string; Data: TDate): Boolean; override;
    function BuscarAliquotaAdValorem(const Nbs: string; Data: TDate): AliquotaAdValoremDTO; override;
  end;

  TFakeAliquotaAdRemProdutoRepository = class(IAliquotaAdRemProdutoRepository)
  private
    FAdRem: AliquotaAdRemModel;
    FExiste: Boolean;
  public
    constructor Create(const AAdRem: AliquotaAdRemModel; const AExiste: Boolean = False); reintroduce;
    function ObterAliquotaAdRem(const Ncm: string; TipoTributo: TipoTributoEnum; Data: TDate): AliquotaAdRemModel; override;
    function ExisteAliquotaAdRem(const Ncm: string; Data: TDate): Boolean; override;
  end;

  [TestFixture]
  TTeste_AliquotaImpostoSeletivoAnalise = class
  private
    FAnalise: AliquotaImpostoSeletivoAnalise;
    FAliqAdValoremProdRepo: TFakeAliquotaAdValoremProdutoRepository;
    FAliqAdValoremServRepo: TFakeAliquotaAdValoremServicoRepository;
    FAliqAdRemProdRepo: TFakeAliquotaAdRemProdutoRepository;

    procedure CriarAnalise(
      const AAdValoremProduto, AAdValoremServico: CurrencyNullable;
      const AAdRemProduto: AliquotaAdRemModel;
      const AExisteNcm: Boolean = False;
      const AExisteNbs: Boolean = False;
      const AExisteAdRem: Boolean = False
    );
    function CriarItem(const ANCM, ANBS: string; const AImpostoSeletivo: ImpostoSeletivoInput;
      const AUnidade: string; const ANominais: AliquotasNominaisInput): ItemCalculoInput;
    function ImpostoSeletivoDoItem(const AUnidade: string): ImpostoSeletivoInput;
    function NominaisComIS(const AAdValorem, AAdRem: CurrencyNullable): AliquotasNominaisInput;
  public
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_AdValoremEAdRemDoBanco;

    [Test]
    procedure teste_SoAdValoremDoBanco;

    [Test]
    procedure teste_AdRemIsoladaDoBanco;

    [Test]
    procedure teste_NominalPrevaleceSobreBanco;

    [Test]
    procedure teste_NominalSoAdValorem_AdRemDoBanco;

    [Test]
    procedure teste_NominalSemGrupoImpostoSeletivo_Ignorada;

    [Test]
    procedure teste_SemCadastroNemNominal_RetornaNulo;

    [Test]
    procedure teste_Nbs_UsaAdValoremDoServico;

    [Test]
    procedure teste_SemNcmNemNbs_RetornaNulo;

    [Test]
    procedure teste_ExisteIncidencia_NcmPorAdValorem;

    [Test]
    procedure teste_ExisteIncidencia_NcmPorAdRem;

    [Test]
    procedure teste_ExisteIncidencia_Nbs;

    [Test]
    procedure teste_ExisteIncidencia_NcmTemPrecedenciaSobreNbs;

    [Test]
    procedure teste_ExisteIncidencia_ForaDosTamanhos;
  end;

implementation

{ TFakeAliquotaAdValoremProdutoRepository }

constructor TFakeAliquotaAdValoremProdutoRepository.Create(const AAliquota: CurrencyNullable;
  const AExiste: Boolean);
begin
  inherited Create(nil);
  FAliquota := AAliquota;
  FExiste := AExiste;
end;

function TFakeAliquotaAdValoremProdutoRepository.ObterAliquota(const Ncm: string;
  TipoTributo: TipoTributoEnum; Data: TDate): CurrencyNullable;
begin
  Result := FAliquota;
end;

function TFakeAliquotaAdValoremProdutoRepository.ExisteNcmAdValorem(const Ncm: string;
  Data: TDate): Boolean;
begin
  Result := FExiste;
end;

function TFakeAliquotaAdValoremProdutoRepository.BuscarAliquotaAdValorem(const Ncm: string;
  Data: TDate): AliquotaAdValoremDTO;
begin
  if FAliquota.IsNull then
    Result := AliquotaAdValoremDTO.NullInstance()
  else
    Result := AliquotaAdValoremDTO.Create(FAliquota);
end;

{ TFakeAliquotaAdValoremServicoRepository }

constructor TFakeAliquotaAdValoremServicoRepository.Create(const AAliquota: CurrencyNullable;
  const AExiste: Boolean);
begin
  inherited Create(nil);
  FAliquota := AAliquota;
  FExiste := AExiste;
end;

function TFakeAliquotaAdValoremServicoRepository.ObterAliquotaAdValorem(
  const Nbs: string; TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
): CurrencyNullable;
begin
  Result := FAliquota;
end;

function TFakeAliquotaAdValoremServicoRepository.ObterAliquotaAdValoremPorClassificacaoTributaria(
  TipoTributo: TipoTributoEnum; ClassifiscacaoTributariaId: Integer; Data: TDate
): CurrencyNullable;
begin
  Result := CurrencyNullable.NullInstance();
end;

function TFakeAliquotaAdValoremServicoRepository.ExisteNbsAdValorem(const Nbs: string;
  Data: TDate): Boolean;
begin
  Result := FExiste;
end;

function TFakeAliquotaAdValoremServicoRepository.BuscarAliquotaAdValorem(const Nbs: string;
  Data: TDate): AliquotaAdValoremDTO;
begin
  if FAliquota.IsNull then
    Result := AliquotaAdValoremDTO.NullInstance()
  else
    Result := AliquotaAdValoremDTO.Create(FAliquota);
end;

{ TFakeAliquotaAdRemProdutoRepository }

constructor TFakeAliquotaAdRemProdutoRepository.Create(const AAdRem: AliquotaAdRemModel;
  const AExiste: Boolean);
begin
  inherited Create(nil);
  FAdRem := AAdRem;
  FExiste := AExiste;
end;

function TFakeAliquotaAdRemProdutoRepository.ObterAliquotaAdRem(const Ncm: string;
  TipoTributo: TipoTributoEnum; Data: TDate): AliquotaAdRemModel;
begin
  Result := FAdRem;
end;

function TFakeAliquotaAdRemProdutoRepository.ExisteAliquotaAdRem(const Ncm: string;
  Data: TDate): Boolean;
begin
  Result := FExiste;
end;

{ TTeste_AliquotaImpostoSeletivoAnalise }

procedure TTeste_AliquotaImpostoSeletivoAnalise.TearDown;
begin
  FAnalise.Free;
  FAnalise := nil;
  FAliqAdRemProdRepo.Free;
  FAliqAdValoremServRepo.Free;
  FAliqAdValoremProdRepo.Free;
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.CriarAnalise(
  const AAdValoremProduto, AAdValoremServico: CurrencyNullable;
  const AAdRemProduto: AliquotaAdRemModel;
  const AExisteNcm: Boolean;
  const AExisteNbs: Boolean;
  const AExisteAdRem: Boolean
);
begin
  FAliqAdValoremProdRepo := TFakeAliquotaAdValoremProdutoRepository.Create(AAdValoremProduto, AExisteNcm);
  FAliqAdValoremServRepo := TFakeAliquotaAdValoremServicoRepository.Create(AAdValoremServico, AExisteNbs);
  FAliqAdRemProdRepo := TFakeAliquotaAdRemProdutoRepository.Create(AAdRemProduto, AExisteAdRem);

  FAnalise := AliquotaImpostoSeletivoAnalise.Create(
    FAliqAdValoremProdRepo,
    FAliqAdValoremServRepo,
    FAliqAdRemProdRepo
  );
end;

function TTeste_AliquotaImpostoSeletivoAnalise.CriarItem(
  const ANCM, ANBS: string; const AImpostoSeletivo: ImpostoSeletivoInput;
  const AUnidade: string; const ANominais: AliquotasNominaisInput
): ItemCalculoInput;
begin
  Result := ItemCalculoInput.Create(
    1, ANCM, ANBS, '000001', '000', AImpostoSeletivo, TributacaoRegularInput.NullInstance(),
    200, 1, AUnidade
  );
  Result.AliquotasNominais := ANominais;
end;

function TTeste_AliquotaImpostoSeletivoAnalise.ImpostoSeletivoDoItem(
  const AUnidade: string): ImpostoSeletivoInput;
begin
  Result := ImpostoSeletivoInput.Create(
    '000', '000002', CurrencyNullable.Create(200), CurrencyNullable.Create(1), AUnidade,
    CurrencyNullable.NullInstance()
  );
end;

function TTeste_AliquotaImpostoSeletivoAnalise.NominaisComIS(
  const AAdValorem, AAdRem: CurrencyNullable): AliquotasNominaisInput;
begin
  Result := AliquotasNominaisInput.Create(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotasNominaisImpostoSeletivo.Create(AAdValorem, AAdRem)
  );
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_AdValoremEAdRemDoBanco;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.Create(13),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.Create(21.30, 'UN')
  );

  item := CriarItem('24021000', '', ImpostoSeletivoDoItem('UN'), 'UN',
    AliquotasNominaisInput.NullInstance());

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.IsFalse(resultado.IsNull, 'ad valorem e ad rem do banco habilitam o calculo');
  Assert.AreEqual(13.0, resultado.AliquotaAdValorem.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.AliquotaAdRem.Value, 0.0001);
  Assert.AreEqual('UN', resultado.UnidadeMedida);
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_SoAdValoremDoBanco;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.Create(5),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.NullInstance()
  );

  item := CriarItem('24021000', '', ImpostoSeletivoDoItem('UN'), 'UN',
    AliquotasNominaisInput.NullInstance());

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.IsFalse(resultado.IsNull, 'somente ad valorem ja habilita o calculo');
  Assert.AreEqual(5.0, resultado.AliquotaAdValorem.Value, 0.0001);
  Assert.IsTrue(resultado.AliquotaAdRem.IsNull, 'sem ad rem no banco o componente fica nulo');
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_AdRemIsoladaDoBanco;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.Create(21.30, 'KG')
  );

  item := CriarItem('24021000', '', ImpostoSeletivoDoItem(''), '',
    AliquotasNominaisInput.NullInstance());

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.IsFalse(resultado.IsNull, 'ad rem isolada habilita o calculo');
  Assert.IsTrue(resultado.AliquotaAdValorem.IsNull, 'sem ad valorem o componente fica nulo');
  Assert.AreEqual(21.30, resultado.AliquotaAdRem.Value, 0.0001);
  Assert.AreEqual('KG', resultado.UnidadeMedida);
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_NominalPrevaleceSobreBanco;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.Create(5),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.Create(1, 'KG')
  );

  item := CriarItem('24021000', '', ImpostoSeletivoDoItem('UN'), 'UN',
    NominaisComIS(CurrencyNullable.Create(13), CurrencyNullable.Create(21.30)));

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.IsFalse(resultado.IsNull);
  Assert.AreEqual(13.0, resultado.AliquotaAdValorem.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.AliquotaAdRem.Value, 0.0001);
  Assert.AreEqual('UN', resultado.UnidadeMedida, 'ad rem nominal usa a unidade do item');
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_NominalSoAdValorem_AdRemDoBanco;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.Create(5),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.Create(21.30, 'KG')
  );

  item := CriarItem('24021000', '', ImpostoSeletivoDoItem('UN'), 'UN',
    NominaisComIS(CurrencyNullable.Create(13), CurrencyNullable.NullInstance()));

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.AreEqual(13.0, resultado.AliquotaAdValorem.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.AliquotaAdRem.Value, 0.0001);
  Assert.AreEqual('KG', resultado.UnidadeMedida, 'ad rem do banco traz a unidade');
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_NominalSemGrupoImpostoSeletivo_Ignorada;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.Create(5),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.Create(1, 'UN')
  );

  item := CriarItem('24021000', '', ImpostoSeletivoInput.NullInstance(), 'UN',
    NominaisComIS(CurrencyNullable.Create(13), CurrencyNullable.Create(21.30)));

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.AreEqual(5.0, resultado.AliquotaAdValorem.Value, 0.0001);
  Assert.AreEqual(1.0, resultado.AliquotaAdRem.Value, 0.0001);
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_SemCadastroNemNominal_RetornaNulo;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.NullInstance()
  );

  item := CriarItem('24021000', '', ImpostoSeletivoDoItem('UN'), 'UN',
    AliquotasNominaisInput.NullInstance());

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.IsTrue(resultado.IsNull, 'sem cadastro e sem nominal nao ha aliquota resolvida');
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_Nbs_UsaAdValoremDoServico;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.Create(99),
    CurrencyNullable.Create(8.4),
    AliquotaAdRemModel.NullInstance()
  );

  item := CriarItem('', '123456789', ImpostoSeletivoDoItem('UN'), 'UN',
    AliquotasNominaisInput.NullInstance());

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.IsFalse(resultado.IsNull);
  Assert.AreEqual(8.4, resultado.AliquotaAdValorem.Value, 0.0001);
  Assert.IsTrue(resultado.AliquotaAdRem.IsNull);
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_SemNcmNemNbs_RetornaNulo;
var
  item: ItemCalculoInput;
  resultado: AliquotaImpostoSeletivoModel;
begin
  CriarAnalise(
    CurrencyNullable.Create(13),
    CurrencyNullable.Create(8.4),
    AliquotaAdRemModel.Create(21.30, 'UN')
  );

  item := CriarItem('', '', ImpostoSeletivoDoItem('UN'), 'UN',
    AliquotasNominaisInput.NullInstance());

  resultado := FAnalise.Analisar(item, EncodeDate(2027, 1, 1));

  Assert.IsTrue(resultado.IsNull, 'sem NCM de 8 nem NBS de 9 nao consulta os repositorios');
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_ExisteIncidencia_NcmPorAdValorem;
begin
  CriarAnalise(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.NullInstance(),
    True, False, False
  );

  Assert.IsTrue(FAnalise.ExisteIncidencia('24021000', '', EncodeDate(2027, 1, 1)));
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_ExisteIncidencia_NcmPorAdRem;
begin
  CriarAnalise(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.NullInstance(),
    False, False, True
  );

  Assert.IsTrue(FAnalise.ExisteIncidencia('24021000', '', EncodeDate(2027, 1, 1)));
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_ExisteIncidencia_Nbs;
begin
  CriarAnalise(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.NullInstance(),
    False, True, False
  );

  Assert.IsTrue(FAnalise.ExisteIncidencia('', '123456789', EncodeDate(2027, 1, 1)));
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_ExisteIncidencia_NcmTemPrecedenciaSobreNbs;
begin
  CriarAnalise(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.NullInstance(),
    False, True, False
  );

  Assert.IsFalse(FAnalise.ExisteIncidencia('24021000', '123456789', EncodeDate(2027, 1, 1)),
    'NCM completo resolve a incidencia sem consultar a NBS');
end;

procedure TTeste_AliquotaImpostoSeletivoAnalise.teste_ExisteIncidencia_ForaDosTamanhos;
begin
  CriarAnalise(
    CurrencyNullable.NullInstance(),
    CurrencyNullable.NullInstance(),
    AliquotaAdRemModel.NullInstance(),
    True, True, True
  );

  Assert.IsFalse(FAnalise.ExisteIncidencia('2402100', '12345678', EncodeDate(2027, 1, 1)));
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_AliquotaImpostoSeletivoAnalise);

end.
