unit Teste_BaseCalculoUnificadaNfseService;

interface

uses
  DUnitX.TestFramework,
  BaseCalculoUnificadaNfseServiceUnit;

type
  [TestFixture]
  TTeste_BaseCalculoUnificadaNfseService = class
  private
    FService: IBaseCalculoUnificadaNfseService;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_cenario1_comum_nao_optante;
    [Test]
    procedure teste_cenario2_salaoParceiro_nao_optante;
    [Test]
    procedure teste_cenario3_locacao_nao_optante;
    [Test]
    procedure teste_cenario4_baseNegativa;
    [Test]
    procedure teste_cenario5_locacao_optante_com_erro;
    [Test]
    procedure teste_cenario6_salaoParceiro_regAp3;
    [Test]
    procedure teste_cenario7_salaoParceiro_docTipo102;
    [Test]
    procedure teste_cenario8_salaoParceiro_docTipo102_e_9;
    [Test]
    procedure teste_campoFaltante_opSimpNac_null;
    [Test]
    procedure teste_camposZerados;
    [Test]
    procedure teste_ano2027_pisCofinsForaVigencia;
    [Test]
    procedure teste_ano2033_issqnExtinto;
    [Test]
    procedure teste_e1534_somaAjustesExcedeServico;
    [Test]
    procedure teste_mei_retornoAntecipado;
    [Test]
    procedure teste_regApObrigatorio;
    [Test]
    procedure teste_locacaoSemGrupoLocacao;
    [Test]
    procedure teste_tipo199SemDescricao;
    [Test]
    procedure teste_tipo199ComDescricao;
    [Test]
    procedure teste_locacao_mei_com_docs_vedado;
    [Test]
    procedure teste_camposNulos_tratadosComoZero;
    [Test]
    procedure teste_cenario_sucesso_comum_optante_regAp1;
    [Test]
    procedure teste_cenario_sucesso_comum_optante_regAp2_docTipo9;
    [Test]
    procedure teste_cenario_sucesso_salaoParceiro_regAp1_docTipo9;
    [Test]
    procedure teste_cenario_sucesso_optante_pendente;
    [Test]
    procedure teste_cenario_sucesso_locacao_optante_regAp1_vs_2;
    [Test]
    procedure teste_cenario_sucesso_todos_cinzeros;
    [Test]
    procedure teste_cenario_sucesso_multiplos_docs;
    [Test]
    procedure teste_cenario_sucesso_locacao_optante_docs_ignored;
    [Test]
    procedure teste_cenario_sucesso_tipo0_ajuste;
    [Test]
    procedure teste_cenario_sucesso_arredondamento_3_decimais;
    [Test]
    procedure teste_rg12BaseUnificadaNfse;
  end;

implementation

uses
  SysUtils,
  CurrencyNullableUnit,
  StringNullableUnit,
  DecimalCalculoUnit,
  OpcaoSimplesNacionalEnumUnit,
  RegimeApuracaoIbsCbsSNEnumUnit,
  SituacaoOperacaoNfseEnumUnit,
  DocumentoAjusteNfseInputUnit,
  LocacaoNfseInputUnit,
  BaseCalculoUnificadaNfseInputUnit,
  BaseCalculoUnificadaNfseOutputUnit,
  EValidacaoRTCUnit;

const
  MSG_LOCACAO_OBRIGATORIA =
    'Campo locacao obrigatório quando situacao é locacao9903';
  MSG_REGAP_OBRIGATORIO =
    'Campo regApIBSCBSSN obrigatório para optante do Simples Nacional';
  MSG_LOCACAO_SIMPLES =
    'Locação de imóveis incompatível com optante do Simples Nacional';
  MSG_DESCRICAO_OBRIGATORIA =
    'Campo xTpAjusteBC obrigatório para tipo de ajuste 199';
  MSG_DOCUMENTOS_IGNORADOS =
    'Documentos de ajuste ignorados em contexto de locação de imóveis';
  MSG_MEI = 'E1302: Operação MEI: bases de cálculo não aplicáveis';
  MSG_DOCUMENTOS_MEI = 'Documentos de ajuste não são permitidos para MEI';
  MSG_OPTANTE_PENDENTE =
    'Optante pendente: cálculo realizado com ressalva';
  MSG_BASE_NEGATIVA_RG = 'Base de cálculo RG negativa: -1.31';
  MSG_BASE_NEGATIVA_RG_E1534 = 'Base de cálculo RG negativa: -10.00';
  MSG_BASE_NEGATIVA_SN_E1534 = 'Base de cálculo SN negativa: -10.00';
  MSG_E1534 =
    'Soma dos ajustes (50.00) excede ou iguala o valor do serviço (50.00)';
  MSG_TIPO_0_DESCONHECIDO =
    'Tipo de ajuste ''0'' desconhecido: documento ignorado';

function Moeda(const ATexto: string): CurrencyNullable;
var
  valor: DecimalCalculo;
begin
  valor := DecimalCalculo.DeTexto(ATexto);
  Result := CurrencyNullable.Create(valor.ParaCurrency);
end;

function Exato(const ATexto: string): DecimalCalculo;
begin
  Result := DecimalCalculo.DeTexto(ATexto);
end;

function CriarInput(AAno: Integer; AOpcao: OpcaoSimplesNacional;
  ASituacao: SituacaoOperacaoNfse): BaseCalculoUnificadaNfseInput;
begin
  Result := BaseCalculoUnificadaNfseInput.Create();
  Result.AnoFatoGerador := AAno;
  Result.OpSimpNac := AOpcao;
  Result.Situacao := ASituacao;
end;

function CriarDocumento(const ATipo, AValor: string): DocumentoAjusteNfseInput;
begin
  Result := DocumentoAjusteNfseInput.Create();
  Result.TpAjusteBC := ATipo;
  Result.VAjusteAplic := Exato(AValor);
end;

function CriarDocumentoComDescricao(const ATipo, AValor,
  ADescricao: string): DocumentoAjusteNfseInput;
begin
  Result := CriarDocumento(ATipo, AValor);
  Result.XTpAjusteBC := StringNullable.Create(ADescricao);
end;

function CriarLocacao(const APCopropriedade, AVTotOper, AVDescIncondTot,
  ASomaAjustesLocImoveis: string): LocacaoNfseInput;
begin
  Result := LocacaoNfseInput.Create();
  Result.PCopropriedade := Exato(APCopropriedade);
  Result.VTotOper := Exato(AVTotOper);
  Result.VDescIncondTot := Exato(AVDescIncondTot);
  Result.SomaAjustesLocImoveis := Exato(ASomaAjustesLocImoveis);
end;

procedure AdicionarDocumento(var AInput: BaseCalculoUnificadaNfseInput;
  const ADocumento: DocumentoAjusteNfseInput);
var
  documentos: DocumentoAjusteNfseInputList;
begin
  documentos := AInput.Documentos;
  SetLength(documentos, Length(documentos) + 1);
  documentos[High(documentos)] := ADocumento;
  AInput.Documentos := documentos;
end;

procedure AssertBase(const AEsperado: string; const AAtual: CurrencyNullable;
  const AMensagem: string);
var
  esperado, obtido: DecimalCalculo;
begin
  Assert.IsFalse(AAtual.IsNull, AMensagem + ': base nula');
  esperado := DecimalCalculo.DeTexto(AEsperado);
  obtido := DecimalCalculo.DeCurrency(AAtual.Value);
  Assert.IsTrue(obtido.Comparar(esperado) = 0,
    AMensagem + ': esperado ' + AEsperado + ', obtido ' + obtido.ParaTexto(4));
end;

procedure AssertBaseNula(const AAtual: CurrencyNullable;
  const AMensagem: string);
begin
  Assert.IsTrue(AAtual.IsNull, AMensagem + ': base deveria ser nula');
end;

procedure AssertPrimeiroErro(const ACodigo: string;
  const AErros: ErroBaseCalculoNfseList; const AMensagem: string);
begin
  Assert.IsTrue(Length(AErros) > 0, AMensagem + ': sem erros');
  Assert.AreEqual(ACodigo, AErros[0].Codigo, AMensagem + ': primeiro erro');
end;

procedure AssertErro(const ACodigo, AMensagemErro: string;
  const AErros: ErroBaseCalculoNfseList; const AMensagem: string);
var
  I: Integer;
begin
  for I := 0 to Length(AErros) - 1 do
    if AErros[I].Codigo = ACodigo then
    begin
      Assert.AreEqual(AMensagemErro, AErros[I].Mensagem,
        AMensagem + ': mensagem do erro ' + ACodigo);
      Exit;
    end;
  Assert.Fail(AMensagem + ': erro ausente: ' + ACodigo);
end;

procedure AssertOrdemErros(const ACodigos: array of string;
  const AErros: ErroBaseCalculoNfseList; const AMensagem: string);
var
  I: Integer;
begin
  Assert.AreEqual(Length(ACodigos), Length(AErros),
    AMensagem + ': quantidade de erros');
  for I := Low(ACodigos) to High(ACodigos) do
    Assert.AreEqual(ACodigos[I], AErros[I].Codigo,
      AMensagem + ': erro na posicao ' + IntToStr(I));
end;

procedure AssertAvisos(const AEsperados: array of string;
  const AObtidos: AvisosNfse; const AMensagem: string);
var
  I: Integer;
begin
  Assert.AreEqual(Length(AEsperados), Length(AObtidos),
    AMensagem + ': quantidade de avisos');
  for I := Low(AEsperados) to High(AEsperados) do
    Assert.AreEqual(AEsperados[I], AObtidos[I],
      AMensagem + ': aviso na posicao ' + IntToStr(I));
end;

{ TTeste_BaseCalculoUnificadaNfseService }

procedure TTeste_BaseCalculoUnificadaNfseService.Setup;
begin
  FService := BaseCalculoUnificadaNfseService.Create();
end;

procedure TTeste_BaseCalculoUnificadaNfseService.TearDown;
begin
  FService := nil;
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario1_comum_nao_optante;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonComum);
  input.VServ := Moeda('100.00');
  input.VDescIncond := Moeda('5.00');
  input.VISSQN := Moeda('5.00');
  input.VPIS := Moeda('5.00');
  input.VCOFINS := Moeda('5.00');

  resultado := FService.Calcular(input);

  AssertBase('80.00', resultado.BaseRG, 'cenario1 baseRG');
  AssertBaseNula(resultado.BaseSN, 'cenario1 baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'cenario1 erros');
  Assert.AreEqual(0, Length(resultado.Avisos), 'cenario1 avisos');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario2_salaoParceiro_nao_optante;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonSalaoParceiro);
  input.VServ := Moeda('100.00');
  input.VDescIncond := Moeda('5.00');
  input.VISSQN := Moeda('5.00');
  input.VPIS := Moeda('5.00');
  input.VCOFINS := Moeda('5.00');

  resultado := FService.Calcular(input);

  AssertBase('80.00', resultado.BaseRG, 'cenario2 baseRG');
  AssertBaseNula(resultado.BaseSN, 'cenario2 baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'cenario2 erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario3_locacao_nao_optante;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonLocacao9903);
  input.Locacao := CriarLocacao('10.00', '1000.00', '5.00', '5.00');
  input.VPIS := Moeda('5.00');
  input.VCOFINS := Moeda('5.00');

  resultado := FService.Calcular(input);

  AssertBase('89.00', resultado.BaseRG, 'cenario3 baseRG');
  AssertBaseNula(resultado.BaseSN, 'cenario3 baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'cenario3 erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario4_baseNegativa;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonComum);
  AdicionarDocumento(input, CriarDocumento('101', '0'));
  input.VServ := Moeda('0');
  input.VDescIncond := Moeda('1.313');

  resultado := FService.Calcular(input);

  AssertBase('-1.31', resultado.BaseRG, 'cenario4 baseRG');
  AssertBaseNula(resultado.BaseSN, 'cenario4 baseSN');
  AssertOrdemErros(['BASE-NEGATIVA'], resultado.Erros, 'cenario4');
  AssertErro('BASE-NEGATIVA', MSG_BASE_NEGATIVA_RG, resultado.Erros,
    'cenario4');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario5_locacao_optante_com_erro;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonLocacao9903);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  input.Locacao := CriarLocacao('10.00', '1000.00', '5.00', '5.00');
  input.VPIS := Moeda('5.00');
  input.VCOFINS := Moeda('5.00');

  resultado := FService.Calcular(input);

  AssertBase('89.00', resultado.BaseRG, 'cenario5 baseRG');
  AssertBase('99.50', resultado.BaseSN, 'cenario5 baseSN');
  AssertOrdemErros(['EXXX-LOC-SN'], resultado.Erros, 'cenario5');
  AssertErro('EXXX-LOC-SN', MSG_LOCACAO_SIMPLES, resultado.Erros,
    'cenario5');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario6_salaoParceiro_regAp3;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonSalaoParceiro);
  input.RegApIBSCBSSN := raicsnAmbosRegulares;
  input.VServ := Moeda('100');
  input.VDescIncond := Moeda('5');
  input.VISSQN := Moeda('5');
  input.VPIS := Moeda('5');
  input.VCOFINS := Moeda('5');

  resultado := FService.Calcular(input);

  AssertBase('80.00', resultado.BaseRG, 'cenario6 baseRG');
  AssertBase('95.00', resultado.BaseSN, 'cenario6 baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'cenario6 erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario7_salaoParceiro_docTipo102;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonSalaoParceiro);
  input.RegApIBSCBSSN := raicsnAmbosRegulares;
  AdicionarDocumento(input, CriarDocumento('102', '5'));
  input.VServ := Moeda('100');
  input.VDescIncond := Moeda('5');
  input.VISSQN := Moeda('5');
  input.VPIS := Moeda('5');
  input.VCOFINS := Moeda('5');

  resultado := FService.Calcular(input);

  AssertBase('75.00', resultado.BaseRG, 'cenario7 baseRG');
  AssertBase('90.00', resultado.BaseSN, 'cenario7 baseSN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario8_salaoParceiro_docTipo102_e_9;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonSalaoParceiro);
  input.RegApIBSCBSSN := raicsnAmbosRegulares;
  AdicionarDocumento(input, CriarDocumento('102', '5'));
  AdicionarDocumento(input, CriarDocumento('9', '3'));
  input.VServ := Moeda('100');
  input.VDescIncond := Moeda('5');
  input.VISSQN := Moeda('5');
  input.VPIS := Moeda('5');
  input.VCOFINS := Moeda('5');

  resultado := FService.Calcular(input);

  AssertBase('75.00', resultado.BaseRG, 'cenario8 baseRG');
  AssertBase('90.00', resultado.BaseSN, 'cenario8 baseSN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_campoFaltante_opSimpNac_null;
begin
  Assert.WillRaiseWithMessage(
    procedure
    begin
      OpcaoSimplesNacionalDeCodigo(0);
    end,
    Exception,
    'Código inválido para OpcaoSimplesNacional: 0');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_camposZerados;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonComum);
  input.VServ := Moeda('0');
  input.VDescIncond := Moeda('0');

  resultado := FService.Calcular(input);

  AssertBase('0.00', resultado.BaseRG, 'camposZerados baseRG');
  AssertBaseNula(resultado.BaseSN, 'camposZerados baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'camposZerados erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_ano2027_pisCofinsForaVigencia;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2027, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  input.VServ := Moeda('100');
  input.VDescIncond := Moeda('10');
  input.VPIS := Moeda('5');
  input.VCOFINS := Moeda('5');

  resultado := FService.Calcular(input);

  AssertBase('90.00', resultado.BaseRG, 'ano2027 baseRG');
  AssertBase('90.00', resultado.BaseSN, 'ano2027 baseSN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_ano2033_issqnExtinto;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2033, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  input.VServ := Moeda('100');
  input.VDescIncond := Moeda('10');
  input.VISSQN := Moeda('15');

  resultado := FService.Calcular(input);

  AssertBase('90.00', resultado.BaseRG, 'ano2033 baseRG');
  AssertBase('90.00', resultado.BaseSN, 'ano2033 baseSN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_e1534_somaAjustesExcedeServico;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  AdicionarDocumento(input, CriarDocumento('101', '50'));
  input.VServ := Moeda('50');
  input.VDescIncond := Moeda('10');

  resultado := FService.Calcular(input);

  AssertBase('-10.00', resultado.BaseRG, 'e1534 baseRG');
  AssertBase('-10.00', resultado.BaseSN, 'e1534 baseSN');
  AssertOrdemErros(['E1534', 'BASE-NEGATIVA', 'BASE-NEGATIVA'],
    resultado.Erros, 'e1534');
  AssertErro('E1534', MSG_E1534, resultado.Erros, 'e1534');
  Assert.AreEqual(MSG_BASE_NEGATIVA_RG_E1534, resultado.Erros[1].Mensagem,
    'e1534: mensagem BASE-NEGATIVA RG');
  Assert.AreEqual(MSG_BASE_NEGATIVA_SN_E1534, resultado.Erros[2].Mensagem,
    'e1534: mensagem BASE-NEGATIVA SN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_mei_retornoAntecipado;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnMei, sonComum);
  input.VServ := Moeda('1000');

  resultado := FService.Calcular(input);

  AssertBaseNula(resultado.BaseRG, 'mei baseRG');
  AssertBaseNula(resultado.BaseSN, 'mei baseSN');
  AssertAvisos([MSG_MEI], resultado.Avisos, 'mei');
  Assert.AreEqual(0, Length(resultado.Erros), 'mei erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_regApObrigatorio;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.VServ := Moeda('100');

  resultado := FService.Calcular(input);

  AssertBase('100.00', resultado.BaseRG, 'regApObrigatorio baseRG');
  AssertBaseNula(resultado.BaseSN, 'regApObrigatorio baseSN');
  AssertOrdemErros(['EXXX-REGAP'], resultado.Erros, 'regApObrigatorio');
  AssertErro('EXXX-REGAP', MSG_REGAP_OBRIGATORIO, resultado.Erros,
    'regApObrigatorio');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_locacaoSemGrupoLocacao;
var
  input: BaseCalculoUnificadaNfseInput;
begin
  input := CriarInput(2026, osnNaoOptante, sonLocacao9903);

  Assert.WillRaiseWithMessage(
    procedure
    begin
      FService.Calcular(input);
    end,
    EValidacaoRTC,
    MSG_LOCACAO_OBRIGATORIA);
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_tipo199SemDescricao;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  AdicionarDocumento(input, CriarDocumento('199', '10'));
  input.VServ := Moeda('100');

  resultado := FService.Calcular(input);

  AssertBase('100.00', resultado.BaseRG, 'tipo199SemDescricao baseRG');
  AssertBase('100.00', resultado.BaseSN, 'tipo199SemDescricao baseSN');
  AssertOrdemErros(['LEIAUTE-XTP'], resultado.Erros, 'tipo199SemDescricao');
  AssertErro('LEIAUTE-XTP', MSG_DESCRICAO_OBRIGATORIA, resultado.Erros,
    'tipo199SemDescricao');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_tipo199ComDescricao;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonComum);
  AdicionarDocumento(input, CriarDocumentoComDescricao('199', '10',
    'Ajuste personalizado'));
  input.VServ := Moeda('100');

  resultado := FService.Calcular(input);

  AssertBase('90.00', resultado.BaseRG, 'tipo199ComDescricao baseRG');
  AssertBaseNula(resultado.BaseSN, 'tipo199ComDescricao baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'tipo199ComDescricao erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_locacao_mei_com_docs_vedado;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnMei, sonLocacao9903);
  input.Locacao := CriarLocacao('100', '1000', '0', '0');
  AdicionarDocumento(input, CriarDocumento('101', '5'));

  resultado := FService.Calcular(input);

  AssertBaseNula(resultado.BaseRG, 'locacao_mei baseRG');
  AssertBaseNula(resultado.BaseSN, 'locacao_mei baseSN');
  AssertOrdemErros(['EXXX-LOC-SN', 'E0436'], resultado.Erros, 'locacao_mei');
  AssertAvisos([MSG_MEI], resultado.Avisos, 'locacao_mei');
  AssertErro('E0436', MSG_DOCUMENTOS_MEI, resultado.Erros, 'locacao_mei');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_camposNulos_tratadosComoZero;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonComum);

  resultado := FService.Calcular(input);

  AssertBase('0.00', resultado.BaseRG, 'camposNulos baseRG');
  AssertBaseNula(resultado.BaseSN, 'camposNulos baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'camposNulos erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_comum_optante_regAp1;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  input.VServ := Moeda('500');
  input.VDescIncond := Moeda('20');
  input.VISSQN := Moeda('15');
  input.VPIS := Moeda('0.65');
  input.VCOFINS := Moeda('3.00');

  resultado := FService.Calcular(input);

  AssertBase('461.35', resultado.BaseRG, 'comum optante regAp1 baseRG');
  AssertBase('480.00', resultado.BaseSN, 'comum optante regAp1 baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'comum optante regAp1 erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_comum_optante_regAp2_docTipo9;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnCbsPeloSNIbsRegular;
  AdicionarDocumento(input, CriarDocumento('9', '15'));
  input.VServ := Moeda('500');
  input.VDescIncond := Moeda('20');
  input.VISSQN := Moeda('15');
  input.VPIS := Moeda('0.65');
  input.VCOFINS := Moeda('3.00');

  resultado := FService.Calcular(input);

  AssertBase('461.35', resultado.BaseRG, 'comum regAp2 doc9 baseRG');
  AssertBase('480.00', resultado.BaseSN, 'comum regAp2 doc9 baseSN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_salaoParceiro_regAp1_docTipo9;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonSalaoParceiro);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  AdicionarDocumento(input, CriarDocumento('9', '15'));
  input.VServ := Moeda('500');
  input.VDescIncond := Moeda('20');
  input.VISSQN := Moeda('15');
  input.VPIS := Moeda('0.65');
  input.VCOFINS := Moeda('3.00');

  resultado := FService.Calcular(input);

  AssertBase('461.35', resultado.BaseRG, 'salao regAp1 doc9 baseRG');
  AssertBase('465.00', resultado.BaseSN, 'salao regAp1 doc9 baseSN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_optante_pendente;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptantePendente, sonComum);
  input.VServ := Moeda('200');
  input.VDescIncond := Moeda('10');

  resultado := FService.Calcular(input);

  AssertBase('190.00', resultado.BaseRG, 'optante pendente baseRG');
  AssertBaseNula(resultado.BaseSN, 'optante pendente baseSN');
  AssertOrdemErros(['EXXX-REGAP'], resultado.Erros, 'optante pendente');
  AssertAvisos([MSG_OPTANTE_PENDENTE], resultado.Avisos,
    'optante pendente');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_locacao_optante_regAp1_vs_2;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonLocacao9903);
  input.RegApIBSCBSSN := raicsnCbsPeloSNIbsRegular;
  input.Locacao := CriarLocacao('50', '800', '80', '10');
  input.VPIS := Moeda('0.65');
  input.VCOFINS := Moeda('3.00');

  resultado := FService.Calcular(input);

  AssertBase('351.35', resultado.BaseRG, 'locacao regAp2 baseRG');
  AssertBase('360.00', resultado.BaseSN, 'locacao regAp2 baseSN');
  AssertOrdemErros(['EXXX-LOC-SN'], resultado.Erros, 'locacao regAp2');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_todos_cinzeros;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  input.VServ := Moeda('0');
  input.VDescIncond := Moeda('0');
  input.VISSQN := Moeda('0');
  input.VPIS := Moeda('0');
  input.VCOFINS := Moeda('0');

  resultado := FService.Calcular(input);

  AssertBase('0.00', resultado.BaseRG, 'todos cinzeros baseRG');
  AssertBase('0.00', resultado.BaseSN, 'todos cinzeros baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'todos cinzeros erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_multiplos_docs;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  AdicionarDocumento(input, CriarDocumento('101', '10'));
  AdicionarDocumento(input, CriarDocumento('102', '5'));
  AdicionarDocumento(input, CriarDocumento('9', '8'));
  input.VServ := Moeda('500');
  input.VDescIncond := Moeda('20');

  resultado := FService.Calcular(input);

  AssertBase('465.00', resultado.BaseRG, 'multiplos docs baseRG');
  AssertBase('465.00', resultado.BaseSN, 'multiplos docs baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'multiplos docs erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_locacao_optante_docs_ignored;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonLocacao9903);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  input.Locacao := CriarLocacao('10', '1000', '5', '5');
  AdicionarDocumento(input, CriarDocumento('101', '50'));
  input.VPIS := Moeda('5');
  input.VCOFINS := Moeda('5');

  resultado := FService.Calcular(input);

  AssertBase('89.00', resultado.BaseRG, 'locacao docs ignored baseRG');
  AssertBase('99.50', resultado.BaseSN, 'locacao docs ignored baseSN');
  AssertAvisos([MSG_DOCUMENTOS_IGNORADOS], resultado.Avisos,
    'locacao docs ignored');
  AssertErro('EXXX-LOC-SN', MSG_LOCACAO_SIMPLES, resultado.Erros,
    'locacao docs ignored');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_tipo0_ajuste;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  AdicionarDocumento(input, CriarDocumento('0', '20'));
  input.VServ := Moeda('100');

  resultado := FService.Calcular(input);

  AssertBase('100.00', resultado.BaseRG, 'tipo0 baseRG');
  AssertBase('100.00', resultado.BaseSN, 'tipo0 baseSN');
  AssertAvisos([MSG_TIPO_0_DESCONHECIDO], resultado.Avisos, 'tipo0');
  Assert.AreEqual(0, Length(resultado.Erros), 'tipo0 erros');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_cenario_sucesso_arredondamento_3_decimais;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnOptanteMeEpp, sonComum);
  input.RegApIBSCBSSN := raicsnIbsCbsPeloSN;
  input.VServ := Moeda('100.777');
  input.VDescIncond := Moeda('5.444');

  resultado := FService.Calcular(input);

  AssertBase('95.33', resultado.BaseRG, '3 decimais baseRG');
  AssertBase('95.33', resultado.BaseSN, '3 decimais baseSN');
end;

procedure TTeste_BaseCalculoUnificadaNfseService.teste_rg12BaseUnificadaNfse;
var
  input: BaseCalculoUnificadaNfseInput;
  resultado: BaseCalculoUnificadaNfseOutput;
begin
  input := CriarInput(2026, osnNaoOptante, sonLocacao9903);
  input.VServ := Moeda('1000.0');
  input.VDescIncond := Moeda('0');
  input.VISSQN := Moeda('0');
  input.VPIS := Moeda('0');
  input.VCOFINS := Moeda('0');
  input.Locacao := CriarLocacao('33.33', '1000.05', '0', '0');

  resultado := FService.Calcular(input);

  AssertBase('333.32', resultado.BaseRG, 'rg12 baseRG');
  AssertBaseNula(resultado.BaseSN, 'rg12 baseSN');
  Assert.AreEqual(0, Length(resultado.Erros), 'rg12 erros');
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_BaseCalculoUnificadaNfseService);

end.
