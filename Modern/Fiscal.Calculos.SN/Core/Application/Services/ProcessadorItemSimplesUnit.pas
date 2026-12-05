unit ProcessadorItemSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/service/ProcessadorItemSimples.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/collector/ItemCollectorSimples.java
// Sem NCM/NBS e sem Imposto Seletivo nao admitido (DA-09); sem FALHA_TECNICA (DA-13 (a)).

interface

uses
  SysUtils,
  TipoComunsUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit,
  EstadoItemSimplesEnumUnit,
  VocabularioRegimeSimplesEnumUnit,
  MotivoNaoCalculoSimplesEnumUnit,
  MotivoEstadoSimplesDomainUnit,
  TributosSimplesDomainUnit,
  AtividadeSimplesNacionalUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  ClassificacaoTributariaSimplesUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  ParametroCalculoSimplesServiceUnit,
  SimplesNacionalCalculoServiceUnit,
  SimplesNacionalForaDoRecorteUnit,
  CodigoValidacaoSimplesUnit,
  ErroDetalheUnit,
  ObjetoSimplesDomainUnit,
  ResolucaoAliquotaItemDomainUnit,
  OperacaoSimplesNaoAssistidaInputUnit;

const
  // Java: ProcessadorItemSimples.DESCRICAO_FORMATO_ALIQUOTA
  DESCRICAO_FORMATO_ALIQUOTA =
    'até 3 dígitos inteiros e até 34 casas decimais, sem notação científica ' +
    '(ex.: 1.6839)';

type
  // Java: ProcessadorItemSimples.ContextoItemSimples
  ContextoItemSimples = record
  private
    FData: TDateTime;
    FTpDoc: Integer;
    FRegime: RegimeApuracaoSimples;
    FTpEnteGov: IntegerNullable;
    FFatorTransicaoCompraGov: DecimalCalculoNullable;
    FVocabulario: VocabularioRegimeSimplesEnum;
    FAdmiteImpostoSeletivo: Boolean;
    FCasasAliquotaCalculo: IntegerNullable;
    FSiglaDfe: StringNullable;
  public
    class function Create(AData: TDateTime; ATpDoc: Integer;
      const ARegime: RegimeApuracaoSimples;
      const ATpEnteGov: IntegerNullable;
      const AFatorTransicaoCompraGov: DecimalCalculoNullable;
      AVocabulario: VocabularioRegimeSimplesEnum;
      AAdmiteImpostoSeletivo: Boolean;
      const ACasasAliquotaCalculo: IntegerNullable;
      const ASiglaDfe: StringNullable): ContextoItemSimples; static;
    property Data: TDateTime read FData;
    property TpDoc: Integer read FTpDoc;
    property Regime: RegimeApuracaoSimples read FRegime;
    property TpEnteGov: IntegerNullable read FTpEnteGov;
    property FatorTransicaoCompraGov: DecimalCalculoNullable
      read FFatorTransicaoCompraGov;
    property Vocabulario: VocabularioRegimeSimplesEnum read FVocabulario;
    property AdmiteImpostoSeletivo: Boolean read FAdmiteImpostoSeletivo;
    property CasasAliquotaCalculo: IntegerNullable read FCasasAliquotaCalculo;
    property SiglaDfe: StringNullable read FSiglaDfe;
  end;

  // Java: ProcessadorItemSimples.AtividadeItemSimples
  AtividadeItemSimples = record
  private
    FCAtivSN: StringNullable;
    FAtividade: AtividadeSimplesNacional;
    FTemAtividade: Boolean;
    FAdmissivel: Boolean;
  public
    class function Create(const ACAtivSN: StringNullable;
      const AAtividade: AtividadeSimplesNacional; ATemAtividade,
      AAdmissivel: Boolean): AtividadeItemSimples; static;
    class function Ausente: AtividadeItemSimples; static;
    function Valida: Boolean;
    property CAtivSN: StringNullable read FCAtivSN;
    property Atividade: AtividadeSimplesNacional read FAtividade;
    property TemAtividade: Boolean read FTemAtividade;
    property Admissivel: Boolean read FAdmissivel;
  end;

  // Java: collector/ItemCollectorSimples
  ItemCollectorSimples = class(TObject)
  private
    FIndex: Integer;
    FEstado: EstadoItemSimplesEnum;
    FErros: ErroDetalheArray;
  public
    constructor Create(AIndex: Integer);
    procedure AdicionarErro(ACodigo: CodigoValidacaoSimples;
      const ACampo, ADetalhe: string);
    procedure AdicionarErroNoPonteiro(ACodigo: CodigoValidacaoSimples;
      const APonteiro, ADetalhe: string);
    procedure MarcarNaoImplementado(ACodigo: CodigoValidacaoSimples;
      const ACampo, ADetalhe: string);
    function TemErros: Boolean;
    property Estado: EstadoItemSimplesEnum read FEstado;
    property Erros: ErroDetalheArray read FErros;
  end;

  // Java: ProcessadorItemSimples.DadosAliquotasItem
  DadosAliquotasItem = record
  private
    FAtividade: AtividadeItemSimples;
    FCbsExigida: Boolean;
    FIbsExigida: Boolean;
  public
    class function Create(const AAtividade: AtividadeItemSimples;
      ACbsExigida, AIbsExigida: Boolean): DadosAliquotasItem; static;
    property Atividade: AtividadeItemSimples read FAtividade;
    property CbsExigida: Boolean read FCbsExigida;
    property IbsExigida: Boolean read FIbsExigida;
  end;

  // Java: ProcessadorItemSimples.AliquotasItemSimples
  AliquotasItemSimples = record
  private
    FPIBSSN: DecimalCalculoNullable;
    FPCBSSN: DecimalCalculoNullable;
    FResolucao: ResolucaoAliquotaItemDomain;
  public
    class function Create(const APIBSSN,
      APCBSSN: DecimalCalculoNullable;
      const AResolucao: ResolucaoAliquotaItemDomain): AliquotasItemSimples; static;
    property PIBSSN: DecimalCalculoNullable read FPIBSSN;
    property PCBSSN: DecimalCalculoNullable read FPCBSSN;
    property Resolucao: ResolucaoAliquotaItemDomain read FResolucao;
  end;

  // Java: ProcessadorItemSimples.ResolvedorAliquotasItem
  IResolvedorAliquotasItem = interface
    ['{A7E4C2D8-6F31-4B95-8C0A-5D9E3F1B7A42}']
    function Resolver(const ADados: DadosAliquotasItem;
      const AColetor: ItemCollectorSimples): AliquotasItemSimples;
    function NaoAvaliado: ResolucaoAliquotaItemDomain;
  end;

  // Java: ProcessadorItemSimples.ItemProcessadoSimples
  ItemProcessadoSimples = record
  private
    FObjeto: ObjetoSimplesDomain;
    FResolucao: ResolucaoAliquotaItemDomain;
  public
    class function Create(const AObjeto: ObjetoSimplesDomain;
      const AResolucao: ResolucaoAliquotaItemDomain): ItemProcessadoSimples; static;
    property Objeto: ObjetoSimplesDomain read FObjeto;
    property Resolucao: ResolucaoAliquotaItemDomain read FResolucao;
  end;

  ItemProcessadoSimplesArray = array of ItemProcessadoSimples;

  ProcessadorItemSimples = class(TObject)
  private
    FParametros: ParametroCalculoSimplesService;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
    function ClassificacaoNaoImplementada(const ACClassTrib: StringNullable;
      AData: TDateTime; const AColetor: ItemCollectorSimples): Boolean;
    function ValidarValor(const AValor: CurrencyNullable;
      const AColetor: ItemCollectorSimples; const ACampo: string;
      ACodigoAusente, ACodigoInvalido: CodigoValidacaoSimples): DecimalCalculoNullable;
    function ResolverTipoReceitaBruta(const ACClassTrib: StringNullable;
      const AContexto: ContextoItemSimples;
      const AColetor: ItemCollectorSimples;
      out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
    function ValidarCAtivSN(const ACAtivSN: StringNullable;
      const ATipoReceita: TipoReceitaBrutaSimples;
      ATipoReceitaEncontrada: Boolean; const AContexto: ContextoItemSimples;
      const AColetor: ItemCollectorSimples): AtividadeItemSimples;
    function MotivoNaoCalculo(const AAtividade: AtividadeItemSimples;
      const AContexto: ContextoItemSimples): MotivoEstadoSimplesDomain;
  public
    constructor Create(const AParametros: ParametroCalculoSimplesService;
      const AClassificacao: IClassificacaoTributariaSimplesRepository);
    // Java: normalizarCAtivSN(cAtivSN, true)
    class function NormalizarCAtivSN(
      const ACAtivSN: StringNullable): StringNullable; static;
    // Java: processarItem
    function ProcessarItem(const AItem: ItemSimplesUnificadoInput;
      AIndex: Integer; const AContexto: ContextoItemSimples;
      const AResolvedor: IResolvedorAliquotasItem): ItemProcessadoSimples;
  end;

implementation

const
  DESCRICAO_FORMATO_VALOR =
    'até 13 dígitos inteiros e até 2 casas decimais, sem notação científica ' +
    '(ex.: 1000.00)';

function TextoDecimal(const AValor: DecimalCalculo): string;
begin
  Result := AValor.ParaTexto(AValor.Escala);
end;

function AtividadeVazia: AtividadeSimplesNacional;
begin
  Result := AtividadeSimplesNacional.Create(0, StringNullable.NullInstance, '',
    StringNullable.NullInstance, StringNullable.NullInstance, False, 0,
    DateNullable.NullInstance);
end;

function FormatoMonetarioValido(const AValor: DecimalCalculo): Boolean;
var
  Magnitude: DecimalCalculo;
begin
  Magnitude := AValor.Absoluto;
  Result := (AValor.Escala <= 2) and
    Magnitude.MenorQue(DecimalCalculo.DeInteiro(10000000000000));
end;

function DecimalDeCurrency(const AValor: Currency): DecimalCalculo;
var
  Bruto: Int64;
begin
  Move(AValor, Bruto, SizeOf(Bruto));
  if Bruto = Low(Int64) then
    // O Currency mínimo não pode ser negado como Int64; usa a representação exata.
    Result := DecimalCalculo.DeTexto('-922337203685477.5808')
  else
    Result := DecimalCalculo.DeCurrency(AValor);
end;

{ ContextoItemSimples }

class function ContextoItemSimples.Create(AData: TDateTime; ATpDoc: Integer;
  const ARegime: RegimeApuracaoSimples;
  const ATpEnteGov: IntegerNullable;
  const AFatorTransicaoCompraGov: DecimalCalculoNullable;
  AVocabulario: VocabularioRegimeSimplesEnum;
  AAdmiteImpostoSeletivo: Boolean;
  const ACasasAliquotaCalculo: IntegerNullable;
  const ASiglaDfe: StringNullable): ContextoItemSimples;
begin
  Result.FData := AData;
  Result.FTpDoc := ATpDoc;
  Result.FRegime := ARegime;
  Result.FTpEnteGov := ATpEnteGov;
  Result.FFatorTransicaoCompraGov := AFatorTransicaoCompraGov;
  Result.FVocabulario := AVocabulario;
  Result.FAdmiteImpostoSeletivo := AAdmiteImpostoSeletivo;
  Result.FCasasAliquotaCalculo := ACasasAliquotaCalculo;
  Result.FSiglaDfe := ASiglaDfe;
end;

{ AtividadeItemSimples }

class function AtividadeItemSimples.Create(const ACAtivSN: StringNullable;
  const AAtividade: AtividadeSimplesNacional; ATemAtividade,
  AAdmissivel: Boolean): AtividadeItemSimples;
begin
  Result.FCAtivSN := ACAtivSN;
  Result.FAtividade := AAtividade;
  Result.FTemAtividade := ATemAtividade;
  Result.FAdmissivel := AAdmissivel;
end;

class function AtividadeItemSimples.Ausente: AtividadeItemSimples;
begin
  Result.FCAtivSN := StringNullable.NullInstance;
  Result.FAtividade := AtividadeVazia;
  Result.FTemAtividade := False;
  Result.FAdmissivel := False;
end;

function AtividadeItemSimples.Valida: Boolean;
begin
  Result := FTemAtividade and FAdmissivel;
end;

{ ItemCollectorSimples }

constructor ItemCollectorSimples.Create(AIndex: Integer);
begin
  inherited Create;
  FIndex := AIndex;
  FEstado := eisCalculado;
end;

procedure ItemCollectorSimples.AdicionarErro(ACodigo: CodigoValidacaoSimples;
  const ACampo, ADetalhe: string);
begin
  AdicionarErroNoPonteiro(ACodigo, '#/itens/' + IntToStr(FIndex) + '/' + ACampo,
    ADetalhe);
end;

procedure ItemCollectorSimples.AdicionarErroNoPonteiro(
  ACodigo: CodigoValidacaoSimples; const APonteiro, ADetalhe: string);
var
  Posicao: Integer;
begin
  if FEstado = eisCalculado then
    FEstado := eisInconsistenciaEntrada;
  Posicao := Length(FErros);
  SetLength(FErros, Posicao + 1);
  FErros[Posicao] := ErroDetalhe.Create(ACodigo,
    TITULO_VALIDACAO_SIMPLES[ACodigo], APonteiro, ADetalhe);
end;

procedure ItemCollectorSimples.MarcarNaoImplementado(
  ACodigo: CodigoValidacaoSimples; const ACampo, ADetalhe: string);
var
  Posicao: Integer;
begin
  FEstado := eisNaoImplementado;
  Posicao := Length(FErros);
  SetLength(FErros, Posicao + 1);
  FErros[Posicao] := ErroDetalhe.Create(ACodigo,
    TITULO_VALIDACAO_SIMPLES[ACodigo],
    '#/itens/' + IntToStr(FIndex) + '/' + ACampo, ADetalhe);
end;

function ItemCollectorSimples.TemErros: Boolean;
begin
  Result := Length(FErros) > 0;
end;

{ DadosAliquotasItem }

class function DadosAliquotasItem.Create(
  const AAtividade: AtividadeItemSimples;
  ACbsExigida, AIbsExigida: Boolean): DadosAliquotasItem;
begin
  Result.FAtividade := AAtividade;
  Result.FCbsExigida := ACbsExigida;
  Result.FIbsExigida := AIbsExigida;
end;

{ AliquotasItemSimples }

class function AliquotasItemSimples.Create(const APIBSSN,
  APCBSSN: DecimalCalculoNullable;
  const AResolucao: ResolucaoAliquotaItemDomain): AliquotasItemSimples;
begin
  Result.FPIBSSN := APIBSSN;
  Result.FPCBSSN := APCBSSN;
  Result.FResolucao := AResolucao;
end;

{ ItemProcessadoSimples }

class function ItemProcessadoSimples.Create(const AObjeto: ObjetoSimplesDomain;
  const AResolucao: ResolucaoAliquotaItemDomain): ItemProcessadoSimples;
begin
  Result.FObjeto := AObjeto;
  Result.FResolucao := AResolucao;
end;

{ ProcessadorItemSimples }

constructor ProcessadorItemSimples.Create(
  const AParametros: ParametroCalculoSimplesService;
  const AClassificacao: IClassificacaoTributariaSimplesRepository);
begin
  inherited Create;
  FParametros := AParametros;
  FClassificacao := AClassificacao;
end;

class function ProcessadorItemSimples.NormalizarCAtivSN(
  const ACAtivSN: StringNullable): StringNullable;
var
  Codigo: string;
begin
  if ACAtivSN.IsNullOrWhiteSpace then
  begin
    Result := StringNullable.NullInstance;
    Exit;
  end;
  Codigo := Trim(ACAtivSN.Value);
  if (Length(Codigo) = 1) and (Codigo[1] >= '0') and (Codigo[1] <= '9') then
    Codigo := '0' + Codigo;
  Result := StringNullable.Create(Codigo);
end;

function ProcessadorItemSimples.ClassificacaoNaoImplementada(
  const ACClassTrib: StringNullable; AData: TDateTime;
  const AColetor: ItemCollectorSimples): Boolean;
var
  Codigo: string;
begin
  Result := False;
  if ACClassTrib.IsNullOrWhiteSpace then
    Exit;
  Codigo := Trim(ACClassTrib.Value);
  if FClassificacao.ContarTratamentosNaoImplementados(Codigo, AData) = 0 then
    Exit;
  AColetor.MarcarNaoImplementado(cvsVsn027, 'cClassTrib', Format(
    'A classificação tributária ''%s'' ainda não possui tratamento ' +
    'implementado no cálculo do Simples Nacional na data ''%s''. Essa ' +
    'funcionalidade está prevista no roadmap e será disponibilizada em ' +
    'versão futura.', [Codigo, FormatDateTime('yyyy-mm-dd', AData)]));
  Result := True;
end;

function ProcessadorItemSimples.ValidarValor(const AValor: CurrencyNullable;
  const AColetor: ItemCollectorSimples; const ACampo: string;
  ACodigoAusente, ACodigoInvalido: CodigoValidacaoSimples): DecimalCalculoNullable;
var
  Valor: DecimalCalculo;
begin
  Result := DecimalCalculoNullable.Nulo;
  if AValor.IsNull then
  begin
    AColetor.AdicionarErro(ACodigoAusente, ACampo,
      'O campo é obrigatório e não foi informado.');
    Exit;
  end;
  Valor := DecimalDeCurrency(AValor.Value);
  if not FormatoMonetarioValido(Valor) then
  begin
    AColetor.AdicionarErro(ACodigoInvalido, ACampo, Format(
      'O valor não é um número decimal válido, recebido: ''%s''. Informe %s.',
      [TextoDecimal(Valor), DESCRICAO_FORMATO_VALOR]));
    Exit;
  end;
  if Valor.Negativo then
  begin
    AColetor.AdicionarErro(ACodigoInvalido, ACampo, Format(
      'O valor não pode ser negativo, recebido: ''%s''.',
      [TextoDecimal(Valor)]));
    Exit;
  end;

  Result := DecimalCalculoNullable.Create(Valor);
end;

function ProcessadorItemSimples.ResolverTipoReceitaBruta(
  const ACClassTrib: StringNullable; const AContexto: ContextoItemSimples;
  const AColetor: ItemCollectorSimples;
  out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
var
  Codigo: string;
  Vigentes: ClassificacaoTributariaSimplesArray;
  Classificacao: ClassificacaoTributariaSimples;
begin
  Result := False;
  ATipoReceita := TipoReceitaBrutaSimples.Create(0, vrsCrt, False, '', False,
    DecimalCalculo.Zero, False, False, False, False, 0,
    DateNullable.NullInstance);
  if ACClassTrib.IsNullOrWhiteSpace then
  begin
    AColetor.AdicionarErro(cvsVsn020, 'cClassTrib',
      'O código de classificação tributária (cClassTrib) é obrigatório e ' +
      'não foi informado.');
    Exit;
  end;
  Codigo := Trim(ACClassTrib.Value);
  Vigentes := FClassificacao.BuscarVigentes(Codigo, AContexto.Data);
  if Length(Vigentes) = 0 then
  begin
    AColetor.AdicionarErro(cvsVsn021, 'cClassTrib', Format(
      'O cClassTrib ''%s'' não existe ou não está vigente na data ''%s'': ' +
      'o tpRBSN não pôde ser determinado.',
      [Codigo, FormatDateTime('yyyy-mm-dd', AContexto.Data)]));
    Exit;
  end;
  Classificacao := Vigentes[0];
  if FClassificacao.ContarVinculosComTpDoc(Classificacao.Id, AContexto.TpDoc,
    AContexto.Data) = 0 then
  begin
    AColetor.AdicionarErro(cvsVsn022, 'cClassTrib', Format(
      'O cClassTrib ''%s'' não é admissível para o tipo de documento ' +
      'fiscal %d.', [Codigo, AContexto.TpDoc]));
    Exit;
  end;
  if not FParametros.TipoReceitaBruta(Classificacao.TpRBSN,
    AContexto.Vocabulario, AContexto.Data, ATipoReceita) then
  begin
    AColetor.AdicionarErro(cvsVsn026, 'cClassTrib', Format(
      'Não há parametrização de efeito vigente para o tipo de receita ' +
      'bruta tpRBSN=%d na data ''%s''.',
      [Classificacao.TpRBSN, FormatDateTime('yyyy-mm-dd', AContexto.Data)]));
    Exit;
  end;
  Result := True;
end;

function ProcessadorItemSimples.ValidarCAtivSN(const ACAtivSN: StringNullable;
  const ATipoReceita: TipoReceitaBrutaSimples; ATipoReceitaEncontrada: Boolean;
  const AContexto: ContextoItemSimples;
  const AColetor: ItemCollectorSimples): AtividadeItemSimples;
var
  Codigo: StringNullable;
  Atividades: AtividadeSimplesNacionalArray;
  Atividade: AtividadeSimplesNacional;
  Admissivel: Boolean;
begin
  Codigo := NormalizarCAtivSN(ACAtivSN);
  if Codigo.IsNull then
  begin
    Result := AtividadeItemSimples.Ausente;
    Exit;
  end;
  Atividades := FParametros.Atividades(Codigo.Value, AContexto.Data);
  if Length(Atividades) = 0 then
  begin
    Result := AtividadeItemSimples.Create(Codigo, AtividadeVazia, False, False);
    Exit;
  end;
  Atividade := Atividades[0];
  Admissivel := FParametros.AtividadeAdmitida(Atividade.Id, AContexto.TpDoc,
    AContexto.Data);
  if Admissivel and Atividade.NaoTributavel and ATipoReceitaEncontrada and
    ATipoReceita.VedadoNaoTributavel then
    AColetor.AdicionarErro(cvsVsn023, 'cAtivSN', Format(
      'O código de atividade ''%s'' (Operações não Tributáveis) é ' +
      'incompatível com cClassTrib de tpRBSN=%d.',
      [Codigo.Value, ATipoReceita.Codigo]));
  Result := AtividadeItemSimples.Create(Codigo, Atividade, True, Admissivel);
end;

function ProcessadorItemSimples.MotivoNaoCalculo(
  const AAtividade: AtividadeItemSimples;
  const AContexto: ContextoItemSimples): MotivoEstadoSimplesDomain;
var
  Documento: string;
begin
  if AAtividade.CAtivSN.IsNull then
    Result := MotivoEstadoSimplesDomain.Create(mncCAtivSNAusente,
      DescreverMotivoNaoCalculo(mncCAtivSNAusente, []))
  else if not AAtividade.TemAtividade then
    Result := MotivoEstadoSimplesDomain.Create(mncCAtivSNDesconhecido,
      DescreverMotivoNaoCalculo(mncCAtivSNDesconhecido,
        [AAtividade.CAtivSN.Value]))
  else if not AAtividade.Admissivel then
  begin
    if AContexto.SiglaDfe.HasValue then
      Documento := AContexto.SiglaDfe.Value
    else
      Documento := 'informado';
    Result := MotivoEstadoSimplesDomain.Create(
      mncCAtivSNInadmissivelNoDocumento,
      DescreverMotivoNaoCalculo(mncCAtivSNInadmissivelNoDocumento,
        [AAtividade.CAtivSN.Value, Documento, IntToStr(AContexto.TpDoc)]));
  end
  else
    Result := MotivoEstadoSimplesDomain.NullInstance;
end;

function ProcessadorItemSimples.ProcessarItem(
  const AItem: ItemSimplesUnificadoInput; AIndex: Integer;
  const AContexto: ContextoItemSimples;
  const AResolvedor: IResolvedorAliquotasItem): ItemProcessadoSimples;
var
  Coletor: ItemCollectorSimples;
  NObj: Integer;
  BaseCalculo, ValorIs: DecimalCalculoNullable;
  TipoReceita: TipoReceitaBrutaSimples;
  TipoReceitaEncontrada: Boolean;
  Atividade: AtividadeItemSimples;
  AliquotaItem: AliquotasItemSimples;
  CalculaTributos, AliquotaExigida, IbsExigida: Boolean;
  Motivo: MotivoEstadoSimplesDomain;
  Resolucao: ResolucaoAliquotaItemDomain;
  Insumo: InsumoCalculoSimples;
  Resultado: ResultadoCalculoSimples;
begin
  Coletor := ItemCollectorSimples.Create(AIndex);
  try
    if AItem.Numero.IsNull then
    begin
      NObj := AIndex + 1;
      Coletor.AdicionarErro(cvsVsn010, 'numero',
        'O número do item é obrigatório.');
    end
    else
      NObj := AItem.Numero.Value;

    // Java: prioridade maxima - cClassTrib sem tratamento implementado
    if ClassificacaoNaoImplementada(AItem.CClassTrib, AContexto.Data,
      Coletor) then
    begin
      Resolucao := ResolucaoAliquotaItemDomain.NullInstance;
      if AResolvedor <> nil then
        Resolucao := AResolvedor.NaoAvaliado;
      Result := ItemProcessadoSimples.Create(
        ObjetoSimplesDomain.Create(NObj, Coletor.Estado,
          MotivoEstadoSimplesDomain.NullInstance,
          TributosSimplesDomain.NullInstance, Coletor.Erros), Resolucao);
      Exit;
    end;

    BaseCalculo := ValidarValor(AItem.BaseCalculo, Coletor, 'baseCalculo',
      cvsVsn001, cvsVsn002);
    if AContexto.AdmiteImpostoSeletivo then
      ValorIs := ValidarValor(AItem.ValorImpostoSeletivo, Coletor,
        'valorImpostoSeletivo', cvsVsn003, cvsVsn003)
    else
      raise ESimplesNacionalForaDoRecorte.Create(
        'Documento sem Imposto Seletivo está fora do recorte do cálculo ' +
        'do Simples Nacional.');

    TipoReceitaEncontrada := ResolverTipoReceitaBruta(AItem.CClassTrib,
      AContexto, Coletor, TipoReceita);

    CalculaTributos := AContexto.Regime.CalculaTributos;
    Atividade := AtividadeItemSimples.Ausente;
    AliquotaItem := AliquotasItemSimples.Create(DecimalCalculoNullable.Nulo,
      DecimalCalculoNullable.Nulo, ResolucaoAliquotaItemDomain.NullInstance);
    if CalculaTributos then
    begin
      Atividade := ValidarCAtivSN(AItem.CAtivSN, TipoReceita,
        TipoReceitaEncontrada, AContexto, Coletor);
      AliquotaExigida := Atividade.Valida and TipoReceitaEncontrada and
        TipoReceita.ExigeAliquota;
      IbsExigida := AliquotaExigida and AContexto.Regime.GeraIbs.Value;
      AliquotaItem := AResolvedor.Resolver(DadosAliquotasItem.Create(
        Atividade, AliquotaExigida, IbsExigida), Coletor);
    end;

    if Coletor.TemErros then
    begin
      Result := ItemProcessadoSimples.Create(
        ObjetoSimplesDomain.Create(NObj, Coletor.Estado,
          MotivoEstadoSimplesDomain.NullInstance,
          TributosSimplesDomain.NullInstance, Coletor.Erros),
        AliquotaItem.Resolucao);
      Exit;
    end;

    if CalculaTributos then
      Motivo := MotivoNaoCalculo(Atividade, AContexto)
    else
      Motivo := MotivoEstadoSimplesDomain.NullInstance;

    Insumo := InsumoCalculoSimples.Create(AContexto.Regime, TipoReceita,
      Motivo, BaseCalculo, ValorIs, AliquotaItem.PIBSSN,
      AliquotaItem.PCBSSN, AContexto.TpEnteGov,
      AContexto.FatorTransicaoCompraGov, AContexto.CasasAliquotaCalculo);
    Resultado := SimplesNacionalCalculoService.CalcularItem(Insumo);
    Result := ItemProcessadoSimples.Create(
      ObjetoSimplesDomain.Create(NObj, Resultado.Estado, Resultado.Motivo,
        Resultado.TribCalc, nil), AliquotaItem.Resolucao);
  finally
    Coletor.Free;
  end;
end;

end.
