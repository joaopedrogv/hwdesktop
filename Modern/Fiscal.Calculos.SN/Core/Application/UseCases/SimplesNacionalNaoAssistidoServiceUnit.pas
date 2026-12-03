unit SimplesNacionalNaoAssistidoServiceUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/service/SimplesNacionalNaoAssistidoService.java

interface

uses
  OperacaoSimplesNaoAssistidaInputUnit,
  ObservabilidadeSimplesDomainUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  IClassificacaoTributariaSimplesRepositoryUnit;

type
  ISimplesNacionalNaoAssistidoService = interface
    ['{D3B7F1A9-4C62-4E08-9F51-8A2B6C7D3E94}']
    function ProcessarOperacao(
      const AEntrada: OperacaoSimplesNaoAssistidaInput): ObservabilidadeSimplesDomain;
  end;

  SimplesNacionalNaoAssistidoService = class(TInterfacedObject,
    ISimplesNacionalNaoAssistidoService)
  private
    FParametrizacao: IParametrizacaoSimplesNacionalRepository;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
  public
    constructor Create(
      const AParametrizacao: IParametrizacaoSimplesNacionalRepository;
      const AClassificacao: IClassificacaoTributariaSimplesRepository);
    function ProcessarOperacao(
      const AEntrada: OperacaoSimplesNaoAssistidaInput): ObservabilidadeSimplesDomain;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  BooleanNullableUnit,
  StringNullableUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit,
  CodigoValidacaoSimplesUnit,
  ErroDetalheUnit,
  ParAliquotasSimplesUnit,
  AliquotasAnexoSimplesUnit,
  LinhaAliquotasSimplesUnit,
  ResolucaoAliquotaItemDomainUnit,
  ResolucaoAliquotasNaoAssistidoDomainUnit,
  AliquotasEfetivasInputUnit,
  ProcessadorItemSimplesUnit,
  CalculoSimplesUnificadoServiceUnit;

type
  // Java: SimplesNacionalNaoAssistidoService.FonteRequisicao
  TFonteRequisicaoSimples = class(TInterfacedObject,
    IFonteRequisicaoSimples)
  private
    FAliquotas: AliquotasEfetivasInput;
    procedure AdicionarErro(var AErros: ErroDetalheArray;
      ACodigo: CodigoValidacaoSimples; const APonteiro, ADetalhe: string);
    function ConverterAliquota(const AAliquota: DecimalCalculoNullable;
      const ACaminho, ACampo: string; ACodigoInvalido: CodigoValidacaoSimples;
      var AErros: ErroDetalheArray): DecimalCalculoNullable;
    function CriarAnexoParUnico(const AInput: AnexoParUnicoInput;
      const ACaminho: string;
      var AErros: ErroDetalheArray): AliquotasAnexoSimples;
    function CriarAnexoComIss(const AInput: AnexoComIssInput;
      const ACaminho: string;
      var AErros: ErroDetalheArray): AliquotasAnexoSimples;
  public
    constructor Create(const AAliquotas: AliquotasEfetivasInput);
    function Obter(AData: TDateTime; var AErros: ErroDetalheArray;
      out ALinha: LinhaAliquotasSimples): Boolean;
    function MontarResolucao(const ALinha: LinhaAliquotasSimples;
      const AItens: ResolucaoAliquotaItemDomainArray;
      const AAvisos: TArrayString): ResolucaoAliquotasNaoAssistidoDomain;
  end;

constructor TFonteRequisicaoSimples.Create(
  const AAliquotas: AliquotasEfetivasInput);
begin
  inherited Create;
  FAliquotas := AAliquotas;
end;

procedure TFonteRequisicaoSimples.AdicionarErro(
  var AErros: ErroDetalheArray; ACodigo: CodigoValidacaoSimples;
  const APonteiro, ADetalhe: string);
var
  Posicao: Integer;
begin
  Posicao := Length(AErros);
  SetLength(AErros, Posicao + 1);
  AErros[Posicao] := ErroDetalhe.Create(ACodigo,
    TITULO_VALIDACAO_SIMPLES[ACodigo], APonteiro, ADetalhe);
end;

function TFonteRequisicaoSimples.ConverterAliquota(
  const AAliquota: DecimalCalculoNullable; const ACaminho, ACampo: string;
  ACodigoInvalido: CodigoValidacaoSimples;
  var AErros: ErroDetalheArray): DecimalCalculoNullable;
var
  Valor, Magnitude: DecimalCalculo;
  Ponteiro: string;
begin
  Result := AAliquota;
  if not AAliquota.HasValue then
    Exit;
  Valor := AAliquota.Value;
  Ponteiro := '#/aliquotasEfetivas/' + ACaminho + '/' + ACampo;
  Magnitude := Valor.Absoluto;
  if (Valor.Escala > 34) or
    (not Magnitude.MenorQue(DecimalCalculo.DeTexto('1000'))) then
  begin
    AdicionarErro(AErros, ACodigoInvalido, Ponteiro, Format(
      'O valor não é um número decimal válido, recebido: ''%s''. Informe %s.',
      [Valor.ParaTexto(Valor.Escala),
       DESCRICAO_FORMATO_ALIQUOTA]));
    Result := DecimalCalculoNullable.Nulo;
    Exit;
  end;
  if Valor.Negativo then
  begin
    AdicionarErro(AErros, ACodigoInvalido, Ponteiro, Format(
      'O valor não pode ser negativo, recebido: ''%s''.',
      [Valor.ParaTexto(Valor.Escala)]));
    Result := DecimalCalculoNullable.Nulo;
    Exit;
  end;
end;

function TFonteRequisicaoSimples.CriarAnexoParUnico(
  const AInput: AnexoParUnicoInput; const ACaminho: string;
  var AErros: ErroDetalheArray): AliquotasAnexoSimples;
var
  PCbs, PIbs: DecimalCalculoNullable;
begin
  if AInput.IsNull then
  begin
    Result := AliquotasAnexoSimples.NullInstance;
    Exit;
  end;
  PCbs := ConverterAliquota(AInput.PCBSSN, ACaminho, 'pCBSSN', cvsVsn005,
    AErros);
  PIbs := ConverterAliquota(AInput.PIBSSN, ACaminho, 'pIBSSN', cvsVsn007,
    AErros);
  Result := AliquotasAnexoSimples.Create(
    ParAliquotasSimples.Create(PCbs, PIbs),
    ParAliquotasSimples.Create(DecimalCalculoNullable.Nulo,
      DecimalCalculoNullable.Nulo), False);
end;

function TFonteRequisicaoSimples.CriarAnexoComIss(
  const AInput: AnexoComIssInput; const ACaminho: string;
  var AErros: ErroDetalheArray): AliquotasAnexoSimples;
var
  PCbs, PIbs, SemCbs, SemIbs: DecimalCalculoNullable;
  Par, Sem: ParAliquotasSimples;
  SemInformado: Boolean;
begin
  if AInput.IsNull then
  begin
    Result := AliquotasAnexoSimples.NullInstance;
    Exit;
  end;
  PCbs := ConverterAliquota(AInput.PCBSSN, ACaminho, 'pCBSSN', cvsVsn005,
    AErros);
  PIbs := ConverterAliquota(AInput.PIBSSN, ACaminho, 'pIBSSN', cvsVsn007,
    AErros);
  Par := ParAliquotasSimples.Create(PCbs, PIbs);
  SemInformado := (not AInput.SemRedistribuicaoISS.IsNull) and
    (AInput.SemRedistribuicaoISS.PCBSSN.HasValue or
     AInput.SemRedistribuicaoISS.PIBSSN.HasValue);
  if SemInformado then
  begin
    SemCbs := ConverterAliquota(AInput.SemRedistribuicaoISS.PCBSSN,
      ACaminho + '/semRedistribuicaoISS', 'pCBSSN', cvsVsn005, AErros);
    SemIbs := ConverterAliquota(AInput.SemRedistribuicaoISS.PIBSSN,
      ACaminho + '/semRedistribuicaoISS', 'pIBSSN', cvsVsn007, AErros);
    Sem := ParAliquotasSimples.Create(SemCbs, SemIbs);
  end
  else
    Sem := ParAliquotasSimples.Create(DecimalCalculoNullable.Nulo,
      DecimalCalculoNullable.Nulo);
  Result := AliquotasAnexoSimples.Create(Par, Sem, SemInformado);
end;

function TFonteRequisicaoSimples.Obter(AData: TDateTime;
  var AErros: ErroDetalheArray;
  out ALinha: LinhaAliquotasSimples): Boolean;
var
  AnexoI, AnexoII, AnexoIII, AnexoIV, AnexoV: AliquotasAnexoSimples;
  Impedimento: Boolean;
begin
  if FAliquotas.IsNull then
  begin
    AdicionarErro(AErros, cvsVsn039, '#/aliquotasEfetivas',
      'A linha de alíquotas efetivas do contribuinte (aliquotasEfetivas) é ' +
      'obrigatória no cálculo não assistido quando o regime calcula tributos.');
    ALinha := LinhaAliquotasSimples.NullInstance;
    Result := False;
    Exit;
  end;

  AnexoI := CriarAnexoParUnico(FAliquotas.AnexoI, 'anexoI', AErros);
  AnexoII := CriarAnexoParUnico(FAliquotas.AnexoII, 'anexoII', AErros);
  AnexoIII := CriarAnexoComIss(FAliquotas.AnexoIII, 'anexoIII', AErros);
  AnexoIV := CriarAnexoComIss(FAliquotas.AnexoIV, 'anexoIV', AErros);
  AnexoV := CriarAnexoComIss(FAliquotas.AnexoV, 'anexoV', AErros);
  if FAliquotas.ImpedimentoSublimite.IsNull then
    Impedimento := False
  else
    Impedimento := FAliquotas.ImpedimentoSublimite.Value;
  ALinha := LinhaAliquotasSimples.Create(FAliquotas.FatorR, Impedimento,
    AnexoI, AnexoII, AnexoIII, AnexoIV, AnexoV);
  Result := Length(AErros) = 0;
end;

function TFonteRequisicaoSimples.MontarResolucao(
  const ALinha: LinhaAliquotasSimples;
  const AItens: ResolucaoAliquotaItemDomainArray;
  const AAvisos: TArrayString): ResolucaoAliquotasNaoAssistidoDomain;
begin
  Result := ResolucaoAliquotasNaoAssistidoDomain.Create(ALinha.FatorR,
    ALinha.ImpedimentoSublimite, AItens, AAvisos);
end;

{ SimplesNacionalNaoAssistidoService }

constructor SimplesNacionalNaoAssistidoService.Create(
  const AParametrizacao: IParametrizacaoSimplesNacionalRepository;
  const AClassificacao: IClassificacaoTributariaSimplesRepository);
begin
  inherited Create;
  FParametrizacao := AParametrizacao;
  FClassificacao := AClassificacao;
end;

function SimplesNacionalNaoAssistidoService.ProcessarOperacao(
  const AEntrada: OperacaoSimplesNaoAssistidaInput): ObservabilidadeSimplesDomain;
var
  Nucleo: CalculoSimplesUnificadoService;
  Fonte: IFonteRequisicaoSimples;
begin
  Nucleo := CalculoSimplesUnificadoService.Create(FParametrizacao,
    FClassificacao);
  try
    Fonte := TFonteRequisicaoSimples.Create(AEntrada.AliquotasEfetivas);
    Result := Nucleo.Processar(AEntrada, Fonte);
  finally
    Fonte := nil;
    Nucleo.Free;
  end;
end;

end.
