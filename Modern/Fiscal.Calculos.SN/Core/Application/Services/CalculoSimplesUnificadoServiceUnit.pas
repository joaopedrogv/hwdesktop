unit CalculoSimplesUnificadoServiceUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/service/CalculoSimplesUnificadoService.java

interface

uses
  SysUtils,
  TipoComunsUnit,
  IntegerNullableUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  CodigoValidacaoSimplesUnit,
  VocabularioRegimeSimplesEnumUnit,
  RegimeApuracaoSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  ParametroCalculoSimplesServiceUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  LinhaAliquotasSimplesUnit,
  OperacaoSimplesNaoAssistidaInputUnit,
  ErroDetalheUnit,
  OperacaoSimplesDomainUnit,
  ResolucaoAliquotaItemDomainUnit,
  ResolucaoAliquotasNaoAssistidoDomainUnit,
  TotalSimplesDomainUnit,
  ObservabilidadeSimplesDomainUnit;

type
  // Java: CalculoSimplesUnificadoService.FonteLinhaAliquotasSimples
  IFonteRequisicaoSimples = interface
    ['{8F2C4D61-3A97-4B58-9E04-6D1B7A5C2F83}']
    // Java: obter (erros da fonte sao globais: VSN-039, VSN-005/007)
    function Obter(AData: TDateTime; var AErros: ErroDetalheArray;
      out ALinha: LinhaAliquotasSimples): Boolean;
    // Java: montarResolucao
    function MontarResolucao(const ALinha: LinhaAliquotasSimples;
      const AItens: ResolucaoAliquotaItemDomainArray;
      const AAvisos: TArrayString): ResolucaoAliquotasNaoAssistidoDomain;
  end;

  CalculoSimplesUnificadoService = class(TObject)
  private
    FParametrizacao: IParametrizacaoSimplesNacionalRepository;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
    procedure AdicionarErro(var AErros: ErroDetalheArray;
      ACodigo: CodigoValidacaoSimples; const ACampo, ADetalhe: string);
    function ValidarCamposGlobais(const AEntrada: OperacaoSimplesNaoAssistidaInput;
      out AData: TDateTime; var AErros: ErroDetalheArray): Boolean;
    function ValidarGuardaDocumento(
      const AEntrada: OperacaoSimplesNaoAssistidaInput;
      var AErros: ErroDetalheArray): Boolean;
    function ValidarDocumento(
      const AEntrada: OperacaoSimplesNaoAssistidaInput; AData: TDateTime;
      const AParametros: ParametroCalculoSimplesService;
      var AErros: ErroDetalheArray;
      out ADocumento: TipoDfeCalculoSimples): Boolean;
    procedure ValidarRegime(const AEntrada: OperacaoSimplesNaoAssistidaInput;
      var AErros: ErroDetalheArray);
    procedure ValidarQuantidadeItens(
      const AEntrada: OperacaoSimplesNaoAssistidaInput;
      const ADocumento: TipoDfeCalculoSimples; var AErros: ErroDetalheArray);
    function MensagemForaDoEscopo(
      const AEntrada: OperacaoSimplesNaoAssistidaInput; AData: TDateTime): string;
    function DescreverRegime(
      const AEntrada: OperacaoSimplesNaoAssistidaInput): string;
    function AvisosDaOperacao(
      const AEntrada: OperacaoSimplesNaoAssistidaInput;
      const ARegime: RegimeApuracaoSimples;
      const ALinha: LinhaAliquotasSimples;
      ACalculaTributos: Boolean): TArrayString;
    function Rejeitar(const AEntrada: OperacaoSimplesNaoAssistidaInput;
      const AErros: ErroDetalheArray): ObservabilidadeSimplesDomain;
  public
    constructor Create(
      const AParametrizacao: IParametrizacaoSimplesNacionalRepository;
      const AClassificacao: IClassificacaoTributariaSimplesRepository);
    // Java: processar
    function Processar(const AEntrada: OperacaoSimplesNaoAssistidaInput;
      const AFonte: IFonteRequisicaoSimples): ObservabilidadeSimplesDomain;
  end;

implementation

uses
  StringNullableUnit,
  DecimalCalculoNullableUnit,
  AtividadeSimplesNacionalUnit,
  TipoAliquotaSimplesEnumUnit,
  RegraAliquotaSimplesEnumUnit,
  MotivoResolucaoAliquotaUnit,
  ObjetoSimplesDomainUnit,
  ProcessadorItemSimplesUnit,
  EscolhaParAliquotasServiceUnit;

const
  MSG_TPDOC_NAO_SUPORTADO =
      'Tipo de documento não suportado pelo cálculo do Simples Nacional, ' +
      'recebido: ''%s''.';

  // Java: nome do enum CodigoRegimeApuracaoSimplesEnum no aviso da operacao
  NOME_CODIGO_REGIME: array[CodigoRegimeApuracaoSimplesEnum] of string = (
    'SN_PLENO',
    'SN_SUBLIMITE',
    'PENDENTE',
    'PENDENTE_SUBLIMITE',
    'SOMENTE_RECEITA',
    'DESCONHECIDO'
  );

type
  // Java: classe anonima de CalculoSimplesUnificadoService.resolvedor
  TResolvedorAliquotasItem = class(TInterfacedObject,
    IResolvedorAliquotasItem)
  private
    FItem: ItemSimplesUnificadoInput;
    FLinha: LinhaAliquotasSimples;
    FEscolha: EscolhaParAliquotasService;
    FTpDoc: Integer;
    function SemPar(const ACAtivSN: StringNullable;
      AMotivo: MotivoResolucaoAliquota): AliquotasItemSimples;
    procedure Exigir(AExigida: Boolean;
      const AAliquota: DecimalCalculoNullable;
      ACodigo: CodigoValidacaoSimples; const ACampo: string;
      const AEscolha: EscolhaParAliquotas;
      const AColetor: ItemCollectorSimples);
  public
    constructor Create(const AItem: ItemSimplesUnificadoInput;
      const ALinha: LinhaAliquotasSimples;
      const AEscolha: EscolhaParAliquotasService; ATpDoc: Integer);
    function Resolver(const ADados: DadosAliquotasItem;
      const AColetor: ItemCollectorSimples): AliquotasItemSimples;
    function NaoAvaliado: ResolucaoAliquotaItemDomain;
  end;

procedure OrdenarObjetos(var AObjetos: ObjetoSimplesDomainArray);
var
  I, J: Integer;
  Atual: ObjetoSimplesDomain;
begin
  for I := 1 to High(AObjetos) do
  begin
    Atual := AObjetos[I];
    J := I;
    while (J > 0) and (AObjetos[J - 1].NObj > Atual.NObj) do
    begin
      AObjetos[J] := AObjetos[J - 1];
      Dec(J);
    end;
    AObjetos[J] := Atual;
  end;
end;

constructor TResolvedorAliquotasItem.Create(
  const AItem: ItemSimplesUnificadoInput;
  const ALinha: LinhaAliquotasSimples;
  const AEscolha: EscolhaParAliquotasService; ATpDoc: Integer);
begin
  inherited Create;
  FItem := AItem;
  FLinha := ALinha;
  FEscolha := AEscolha;
  FTpDoc := ATpDoc;
end;

function TResolvedorAliquotasItem.SemPar(const ACAtivSN: StringNullable;
  AMotivo: MotivoResolucaoAliquota): AliquotasItemSimples;
begin
  Result := AliquotasItemSimples.Create(DecimalCalculoNullable.Nulo,
    DecimalCalculoNullable.Nulo,
    ResolucaoAliquotaItemDomain.Create(FItem.Numero, ACAtivSN,
      StringNullable.NullInstance, talUnassigned, rgaUnassigned,
      DecimalCalculoNullable.Nulo, DecimalCalculoNullable.Nulo, AMotivo, nil));
end;

procedure TResolvedorAliquotasItem.Exigir(AExigida: Boolean;
  const AAliquota: DecimalCalculoNullable; ACodigo: CodigoValidacaoSimples;
  const ACampo: string; const AEscolha: EscolhaParAliquotas;
  const AColetor: ItemCollectorSimples);
begin
  if (not AExigida) or AAliquota.HasValue then
    Exit;
  AColetor.AdicionarErroNoPonteiro(ACodigo, '#/aliquotasEfetivas/' +
    AEscolha.CaminhoPar.Value + '/' + ACampo, Format(
    'A alíquota %s do anexo %s é exigida para o cálculo do item e não está ' +
    'na linha de alíquotas.', [ACampo, AEscolha.Anexo.Value]));
end;

function TResolvedorAliquotasItem.Resolver(const ADados: DadosAliquotasItem;
  const AColetor: ItemCollectorSimples): AliquotasItemSimples;
var
  Escolha: EscolhaParAliquotas;
  PIbs, PCbs: DecimalCalculoNullable;
begin
  if not ADados.Atividade.TemAtividade then
  begin
    Result := SemPar(ADados.Atividade.CAtivSN, mraAtividadeDesconhecida);
    Exit;
  end;
  Escolha := FEscolha.Escolher(ADados.Atividade.Atividade,
    ADados.Atividade.Admissivel, FTpDoc, FLinha);
  PIbs := Escolha.Par.PIBSSN;
  PCbs := Escolha.Par.PCBSSN;
  if not Escolha.CaminhoPar.IsNull then
  begin
    Exigir(ADados.CbsExigida, PCbs, cvsVsn004, 'pCBSSN', Escolha, AColetor);
    Exigir(ADados.IbsExigida, PIbs, cvsVsn006, 'pIBSSN', Escolha, AColetor);
  end;
  Result := AliquotasItemSimples.Create(PIbs, PCbs,
    ResolucaoAliquotaItemDomain.Create(FItem.Numero,
      ADados.Atividade.CAtivSN, Escolha.Anexo, Escolha.TipoAliquota,
      Escolha.Regra, PIbs, PCbs, Escolha.Motivo, nil));
end;

function TResolvedorAliquotasItem.NaoAvaliado: ResolucaoAliquotaItemDomain;
begin
  Result := SemPar(ProcessadorItemSimples.NormalizarCAtivSN(FItem.CAtivSN),
    mraItemNaoImplementado).Resolucao;
end;

constructor CalculoSimplesUnificadoService.Create(
  const AParametrizacao: IParametrizacaoSimplesNacionalRepository;
  const AClassificacao: IClassificacaoTributariaSimplesRepository);
begin
  inherited Create;
  FParametrizacao := AParametrizacao;
  FClassificacao := AClassificacao;
end;

procedure CalculoSimplesUnificadoService.AdicionarErro(
  var AErros: ErroDetalheArray; ACodigo: CodigoValidacaoSimples;
  const ACampo, ADetalhe: string);
var
  Posicao: Integer;
begin
  Posicao := Length(AErros);
  SetLength(AErros, Posicao + 1);
  AErros[Posicao] := ErroDetalhe.Create(ACodigo,
    TITULO_VALIDACAO_SIMPLES[ACodigo], '#/' + ACampo, ADetalhe);
end;

// Java: validarCamposGlobais (sem id e versao: DA-11)
function CalculoSimplesUnificadoService.ValidarCamposGlobais(
  const AEntrada: OperacaoSimplesNaoAssistidaInput; out AData: TDateTime;
  var AErros: ErroDetalheArray): Boolean;
begin
  Result := False;
  AData := 0;
  if AEntrada.Data.IsNull then
    AdicionarErro(AErros, cvsVsn012, 'data',
      'A data do fato gerador é obrigatória.')
  else
  begin
    AData := AEntrada.Data.Value;
    Result := True;
  end;
  if AEntrada.TpEnteGov.HasValue and
    ((AEntrada.TpEnteGov.Value < 1) or (AEntrada.TpEnteGov.Value > 4)) then
    AdicionarErro(AErros, cvsVsn024, 'tpEnteGov', Format(
      'Tipo de ente governamental inválido, recebido: ''%s'' ' +
      '(esperado 1, 2, 3 ou 4).', [AEntrada.TpEnteGov.ToText]));
  if Length(AEntrada.Itens) = 0 then
    AdicionarErro(AErros, cvsVsn011, 'itens',
      'A lista de itens é obrigatória e não pode estar vazia.');
end;

// Java: validarDocumento (guarda do recorte 55/65, antes da carga)
function CalculoSimplesUnificadoService.ValidarGuardaDocumento(
  const AEntrada: OperacaoSimplesNaoAssistidaInput;
  var AErros: ErroDetalheArray): Boolean;
begin
  Result := False;
  if AEntrada.TpDoc.IsNull then
  begin
    AdicionarErro(AErros, cvsVsn014, 'tpDoc',
      'O tipo de documento fiscal (tpDoc) é obrigatório e não foi informado.');
    Exit;
  end;
  if (AEntrada.TpDoc.Value <> 55) and (AEntrada.TpDoc.Value <> 65) then
  begin
    AdicionarErro(AErros, cvsVsn015, 'tpDoc', Format(MSG_TPDOC_NAO_SUPORTADO,
      [AEntrada.TpDoc.ToText]));
    Exit;
  end;
  Result := True;
end;

// Java: validarDocumento (demais ramos, com a parametrizacao carregada)
function CalculoSimplesUnificadoService.ValidarDocumento(
  const AEntrada: OperacaoSimplesNaoAssistidaInput; AData: TDateTime;
  const AParametros: ParametroCalculoSimplesService;
  var AErros: ErroDetalheArray;
  out ADocumento: TipoDfeCalculoSimples): Boolean;
begin
  if AParametros.TipoDfeSemTratamento(AEntrada.TpDoc.Value, AData) then
  begin
    AdicionarErro(AErros, cvsVsn015, 'tpDoc', Format(
      'Tipo de documento fiscal (tpDoc) de código %d ainda não possui ' +
      'tratamento implementado no cálculo do Simples Nacional.',
      [AEntrada.TpDoc.Value]));
    Result := False;
    Exit;
  end;
  Result := AParametros.TipoDfeCalculo(AEntrada.TpDoc.Value, AData,
    ADocumento);
  if not Result then
    AdicionarErro(AErros, cvsVsn015, 'tpDoc',
      Format(MSG_TPDOC_NAO_SUPORTADO, [AEntrada.TpDoc.ToText]));
end;

// Java: validarRegimeCrt
procedure CalculoSimplesUnificadoService.ValidarRegime(
  const AEntrada: OperacaoSimplesNaoAssistidaInput;
  var AErros: ErroDetalheArray);
var
  Crt, TpRegime: Integer;
  TextoCrt: string;
begin
  if AEntrada.Crt.IsNull then
    TextoCrt := 'null'
  else
    TextoCrt := AEntrada.Crt.ToText;
  if AEntrada.Crt.IsNull or (AEntrada.Crt.Value < 1) or
    (AEntrada.Crt.Value > 4) then
  begin
    AdicionarErro(AErros, cvsVsn016, 'CRT', Format(
      'O Código de Regime Tributário (CRT) é obrigatório e deve ser 1, 2, 3 ' +
      'ou 4, recebido: ''%s''.', [TextoCrt]));
    Exit;
  end;
  Crt := AEntrada.Crt.Value;
  if AEntrada.TpRegimeIbsCbs.IsNull then
    Exit;
  TpRegime := AEntrada.TpRegimeIbsCbs.Value;
  if (TpRegime <> 1) and (TpRegime <> 2) then
  begin
    AdicionarErro(AErros, cvsVsn017, 'tpRegimeIBSCBS', Format(
      'Tipo de regime de apuração do IBS/CBS inválido, recebido: ''%s'' ' +
      '(esperado 1 ou 2).', [AEntrada.TpRegimeIbsCbs.ToText]));
    Exit;
  end;
  if Crt = 4 then
  begin
    if TpRegime = 2 then
      AdicionarErro(AErros, cvsVsn018, 'tpRegimeIBSCBS',
        'CRT=4 (MEI) não admite tpRegimeIBSCBS algum (regras C21a-10 e ' +
        'C21a-30 da NT 2026.005).')
    else
      AdicionarErro(AErros, cvsVsn018, 'tpRegimeIBSCBS',
        'CRT=4 (MEI) não admite tpRegimeIBSCBS algum (regra C21a-30 da ' +
        'NT 2026.005).');
  end
  else if ((Crt = 1) or (Crt = 2)) and (TpRegime = 2) then
    AdicionarErro(AErros, cvsVsn018, 'tpRegimeIBSCBS', Format(
      'CRT=%d não admite tpRegimeIBSCBS=2 (regra C21a-10 da NT 2026.005).',
      [Crt]))
  else if (Crt = 3) and (TpRegime = 1) then
    AdicionarErro(AErros, cvsVsn018, 'tpRegimeIBSCBS',
      'CRT=3 não admite tpRegimeIBSCBS=1 (regra C21a-20 da NT 2026.005).');
end;

// Java: validarQuantidadeItens
procedure CalculoSimplesUnificadoService.ValidarQuantidadeItens(
  const AEntrada: OperacaoSimplesNaoAssistidaInput;
  const ADocumento: TipoDfeCalculoSimples; var AErros: ErroDetalheArray);
var
  Maximo: Integer;
begin
  if ADocumento.MaximoItens.IsNull then
    Exit;
  Maximo := ADocumento.MaximoItens.Value;
  if Length(AEntrada.Itens) <= Maximo then
    Exit;
  if Maximo = 1 then
    AdicionarErro(AErros, cvsVsn034, 'itens', Format(
      'O documento %s admite exatamente 1 item, recebidos %d.',
      [AEntrada.TpDoc.ToText, Length(AEntrada.Itens)]))
  else
    AdicionarErro(AErros, cvsVsn034, 'itens', Format(
      'O documento %s admite no máximo %d itens, recebidos %d.',
      [AEntrada.TpDoc.ToText, Maximo, Length(AEntrada.Itens)]));
end;

// Java: erroForaDoEscopo
function CalculoSimplesUnificadoService.MensagemForaDoEscopo(
  const AEntrada: OperacaoSimplesNaoAssistidaInput; AData: TDateTime): string;
var
  Motivo, TextoRegime: string;
begin
  if AEntrada.Crt.Value = 4 then
    Motivo := 'MEI (CRT=4) está fora do Evento de Tributação do Simples Nacional'
  else if (AEntrada.Crt.Value = 3) and AEntrada.TpRegimeIbsCbs.IsNull then
    Motivo := 'CRT=3 sem tpRegimeIBSCBS=2 (regime normal puro) não é Simples Nacional'
  else
  begin
    if AEntrada.TpRegimeIbsCbs.IsNull then
      TextoRegime := Format('CRT=%d', [AEntrada.Crt.Value])
    else
      TextoRegime := Format('CRT=%d, tpRegimeIBSCBS=%d',
        [AEntrada.Crt.Value, AEntrada.TpRegimeIbsCbs.Value]);
    Motivo := Format('não há enquadramento vigente na data ''%s'' para %s',
      [FormatDateTime('yyyy-mm-dd', AData), TextoRegime]);
  end;
  Result := 'Operação fora do escopo do cálculo do Simples Nacional: ' +
    Motivo + '.';
end;

// Java: descreverRegime (familia CRT)
function CalculoSimplesUnificadoService.DescreverRegime(
  const AEntrada: OperacaoSimplesNaoAssistidaInput): string;
begin
  if AEntrada.TpRegimeIbsCbs.IsNull then
    Result := Format('CRT=%d', [AEntrada.Crt.Value])
  else
    Result := Format('CRT=%d, tpRegimeIBSCBS=%d',
      [AEntrada.Crt.Value, AEntrada.TpRegimeIbsCbs.Value]);
end;

// Java: avisosDaOperacao (so a divergencia com impedimentoSublimite no recorte)
function CalculoSimplesUnificadoService.AvisosDaOperacao(
  const AEntrada: OperacaoSimplesNaoAssistidaInput;
  const ARegime: RegimeApuracaoSimples;
  const ALinha: LinhaAliquotasSimples;
  ACalculaTributos: Boolean): TArrayString;
var
  TextoImpedimento: string;
begin
  Result := nil;
  if not ACalculaTributos then
    Exit;
  if ARegime.GeraIbs.Value = ALinha.ImpedimentoSublimite then
  begin
    if ALinha.ImpedimentoSublimite then
      TextoImpedimento := 'true'
    else
      TextoImpedimento := 'false';
    SetLength(Result, 1);
    Result[0] := Format('Regime de apuração %s (%s) diverge do indicador de ' +
      'impedimento por sublimite da linha de alíquotas (%s)',
      [NOME_CODIGO_REGIME[ARegime.Codigo], DescreverRegime(AEntrada),
       TextoImpedimento]);
  end;
end;

function CalculoSimplesUnificadoService.Rejeitar(
  const AEntrada: OperacaoSimplesNaoAssistidaInput;
  const AErros: ErroDetalheArray): ObservabilidadeSimplesDomain;
begin
  Result := ObservabilidadeSimplesDomain.Rejeitar(
    OperacaoSimplesDomain.Create(AEntrada.Data, AEntrada.TpDoc, AEntrada.Crt,
      AEntrada.TpRegimeIbsCbs, AEntrada.TpEnteGov, craUnassigned), AErros);
end;

// Java: processar
function CalculoSimplesUnificadoService.Processar(
  const AEntrada: OperacaoSimplesNaoAssistidaInput;
  const AFonte: IFonteRequisicaoSimples): ObservabilidadeSimplesDomain;
var
  Erros: ErroDetalheArray;
  Data: TDateTime;
  DataValida: Boolean;
  Documento: TipoDfeCalculoSimples;
  DocumentoValido: Boolean;
  Parametros: ParametroCalculoSimplesService;
  Regime: RegimeApuracaoSimples;
  Linha: LinhaAliquotasSimples;
  LinhaObtida: Boolean;
  FatorTransicao: DecimalCalculoNullable;
  Avisos: TArrayString;
  Contexto: ContextoItemSimples;
  Escolha: EscolhaParAliquotasService;
  Processador: ProcessadorItemSimples;
  Itens: ItemProcessadoSimplesArray;
  Resolucoes: ResolucaoAliquotaItemDomainArray;
  Objetos: ObjetoSimplesDomainArray;
  Resolucao: ResolucaoAliquotasNaoAssistidoDomain;
  Resolvedor: IResolvedorAliquotasItem;
  I: Integer;
begin
  Erros := nil;
  Linha := LinhaAliquotasSimples.NullInstance;
  FatorTransicao := DecimalCalculoNullable.Nulo;
  DataValida := ValidarCamposGlobais(AEntrada, Data, Erros);
  DocumentoValido := ValidarGuardaDocumento(AEntrada, Erros);
  if (not DocumentoValido) or (not DataValida) then
  begin
    Result := Rejeitar(AEntrada, Erros);
    Exit;
  end;

  Parametros := ParametroCalculoSimplesService.Create(
    FParametrizacao.Carregar, FClassificacao);
  try
    DocumentoValido := ValidarDocumento(AEntrada, Data, Parametros, Erros,
      Documento);
    if DocumentoValido then
    begin
      ValidarRegime(AEntrada, Erros);
      ValidarQuantidadeItens(AEntrada, Documento, Erros);
    end;
    if Length(Erros) > 0 then
    begin
      Result := Rejeitar(AEntrada, Erros);
      Exit;
    end;

    if not Parametros.Enquadramento(Documento.Vocabulario, AEntrada.Crt,
      AEntrada.TpRegimeIbsCbs, Data, Regime) then
    begin
      AdicionarErro(Erros, cvsVsn019, 'CRT',
        MensagemForaDoEscopo(AEntrada, Data));
      Result := Rejeitar(AEntrada, Erros);
      Exit;
    end;

    if AEntrada.TpEnteGov.HasValue and (AEntrada.TpEnteGov.Value <> 1) then
    begin
      FatorTransicao := Parametros.FatorTransicao(Data);
      if not FatorTransicao.HasValue then
      begin
        AdicionarErro(Erros, cvsVsn025, 'tpEnteGov', Format(
          'Não há parametrização de transição de compra governamental ' +
          'vigente para a data ''%s''.',
          [FormatDateTime('yyyy-mm-dd', Data)]));
        Result := Rejeitar(AEntrada, Erros);
        Exit;
      end;
    end;

    if Regime.CalculaTributos then
    begin
      LinhaObtida := AFonte.Obter(Data, Erros, Linha);
      if Length(Erros) > 0 then
      begin
        Result := Rejeitar(AEntrada, Erros);
        Exit;
      end;
      if not LinhaObtida then
        raise Exception.Create('Fonte de requisição inconsistente: nenhuma ' +
          'linha de alíquotas obtida e nenhum erro global informado.');
    end;

    Avisos := AvisosDaOperacao(AEntrada, Regime, Linha,
      Regime.CalculaTributos);
    Contexto := ContextoItemSimples.Create(Data, AEntrada.TpDoc.Value,
      Regime, AEntrada.TpEnteGov, FatorTransicao, Documento.Vocabulario,
      Documento.AdmiteImpostoSeletivo, Documento.CasasAliquotaCalculo,
      Parametros.SiglaTipoDfe(AEntrada.TpDoc.Value, Data));

    Escolha := EscolhaParAliquotasService.Create;
    try
      Processador := ProcessadorItemSimples.Create(Parametros, FClassificacao);
      try
        SetLength(Itens, Length(AEntrada.Itens));
        for I := 0 to High(AEntrada.Itens) do
        begin
          Resolvedor := nil;
          if Regime.CalculaTributos then
            Resolvedor := TResolvedorAliquotasItem.Create(AEntrada.Itens[I],
              Linha, Escolha, Contexto.TpDoc);
          Itens[I] := Processador.ProcessarItem(AEntrada.Itens[I], I,
            Contexto, Resolvedor);
        end;
      finally
        Processador.Free;
      end;
    finally
      Escolha.Free;
    end;
    Resolvedor := nil;

    if Regime.CalculaTributos then
    begin
      SetLength(Resolucoes, Length(Itens));
      for I := 0 to High(Itens) do
        Resolucoes[I] := Itens[I].Resolucao;
    end;
    SetLength(Objetos, Length(Itens));
    for I := 0 to High(Itens) do
      Objetos[I] := Itens[I].Objeto;
    OrdenarObjetos(Objetos);
    if Regime.CalculaTributos then
      Resolucao := AFonte.MontarResolucao(Linha, Resolucoes, Avisos)
    else
      Resolucao := ResolucaoAliquotasNaoAssistidoDomain.NullInstance;

    Result := ObservabilidadeSimplesDomain.Create(nil,
      OperacaoSimplesDomain.Create(AEntrada.Data, AEntrada.TpDoc,
        AEntrada.Crt, AEntrada.TpRegimeIbsCbs, AEntrada.TpEnteGov,
        Regime.Codigo),
      Resolucao, Objetos, TotalSimplesDomain.Totalizar(Objetos));
  finally
    Parametros.Free;
  end;
end;

end.
