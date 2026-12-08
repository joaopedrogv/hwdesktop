unit ResolverTributosRtcItemUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  ResolverTributosRtcItemInputUnit,
  ResolverTributosRtcItemResultUnit,
  ResolverRegimeDocumentoUseCaseUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit,
  CalcularBCIbsCbsUseCaseUnit,
  CalculaTributoUseCaseUnit,
  ObterLinhaAliquotasSimplesUseCaseUnit,
  SimplesNacionalNaoAssistidoServiceUnit,
  AtividadeSimplesServiceUnit;

type
  {$IFDEF INTF_ON}
  IResolverTributosRtcItemUseCase = interface
    ['{B4E6D0A2-6C31-4F87-9D52-3A8E1C5F7B20}']
    function Executar(
      const AInput: ResolverTributosRtcItemInput): ResolverTributosRtcItemResult;
  end;
  {$ENDIF}

  {$IFDEF INTF_ON}
  ResolverTributosRtcItemUseCase = class(BaseUseCase,
    IResolverTributosRtcItemUseCase)
  {$ELSE}
  ResolverTributosRtcItemUseCase = class(BaseUseCase)
  {$ENDIF}
  private
    FResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
    FResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase;
    FObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
    FCalcularBC: ICalcularBCIbsCbsUseCase;
    FCalculaTributo: ICalculaTributoUseCase;
    FObterLinhaAliquotas: IObterLinhaAliquotasSimplesUseCase;
    FSimplesNacional: ISimplesNacionalNaoAssistidoService;
    FAtividadeSimples: IAtividadeSimplesService;
  public
    constructor Create(
      AResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
      AResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase;
      AObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
      ACalcularBC: ICalcularBCIbsCbsUseCase;
      ACalculaTributo: ICalculaTributoUseCase;
      AObterLinhaAliquotas: IObterLinhaAliquotasSimplesUseCase;
      ASimplesNacional: ISimplesNacionalNaoAssistidoService;
      AAtividadeSimples: IAtividadeSimplesService);
    destructor Destroy; override;
    function Executar(
      const AInput: ResolverTributosRtcItemInput): ResolverTributosRtcItemResult;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  StringNullableUnit,
  IntegerNullableUnit,
  CurrencyNullableUnit,
  BooleanNullableUnit,
  DateAndTimeNullableUnit,
  ValidacaoOutputUnit,
  ValidacaoItemOutputUnit,
  CalcularBaseCalculoModelUnit,
  CompraGovernamentalInputUnit,
  ItemCalculoInputUnit,
  CalcularTributoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  ROCDomainUnit,
  TributosDFeSerivceUnit,
  TributosDFeServiceTypes,
  TributoDFeContextEtdUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TributoDFeOrigemEnumUnit,
  TipoRegraTributoDFeEnumUnit,
  RegraFiscalIbsCbsEtdUnit,
  ResolverRegraFiscalIbsCbsTypesUnit,
  SituacaoSimplesDocumentoTypesUnit,
  LinhaAliquotasSimplesModelUnit,
  TributacaoSimplesMapperUnit,
  ExcecaoHomologacaoSimplesUnit,
  AtividadeSimplesDomainUnit,
  CatalogoAtividadeSimplesInvalidoUnit,
  OperacaoFiscalCondicaoEtdUnit,
  OperacaoSimplesNaoAssistidaInputUnit,
  ObservabilidadeSimplesDomainUnit,
  ObjetoSimplesDomainUnit,
  TributosSimplesDomainUnit,
  EstadoItemSimplesEnumUnit,
  MotivoEstadoSimplesDomainUnit,
  ErroDetalheUnit,
  CodigoValidacaoSimplesUnit,
  DateTimeServiceUnit,
  DFeTypesUnit,
  RegimeSimplesTypesUnit,
  TipoEnteGovernamentalEnumUnit,
  AliquotasSimplesTypesUnit;

function DescricaoErroMotor(const AErro: ErroDetalhe): string;
begin
  if AErro.Detalhe <> '' then
    Result := Format('[RTC-SN] %s: %s',
      [CODIGO_VALIDACAO_SIMPLES[AErro.Codigo], AErro.Detalhe])
  else
    Result := Format('[RTC-SN] %s: %s',
      [CODIGO_VALIDACAO_SIMPLES[AErro.Codigo], AErro.Titulo]);
end;

procedure AdicionarErrosMotor(const AErros: ErroDetalheArray;
  var AValidacoes: ValidacaoOutput);
var
  I: Integer;
begin
  for I := Low(AErros) to High(AErros) do
    AValidacoes.Add(DescricaoErroMotor(AErros[I]));
end;

function AvaliarMotorSimples(const AObservabilidade: ObservabilidadeSimplesDomain;
  var AValidacoes: ValidacaoOutput): Boolean;
var
  Item: ObjetoSimplesDomain;
begin
  Result := False;

  if AObservabilidade.Rejeitada then
  begin
    AdicionarErrosMotor(AObservabilidade.Erros, AValidacoes);
    Exit;
  end;

  if Length(AObservabilidade.Objetos) <> 1 then
  begin
    AValidacoes.Add('[RTC-SN] O motor do Simples Nacional não retornou um item.');
    Exit;
  end;

  Item := AObservabilidade.Objetos[0];
  case Item.Estado of
    eisCalculado:
      Result := True;

    eisInconsistenciaEntrada, eisNaoImplementado:
      begin
        AdicionarErrosMotor(Item.Erros, AValidacoes);
        if Length(Item.Erros) = 0 then
          if Item.Motivo.IsNull then
            AValidacoes.Add('[RTC-SN] O item não foi calculado pelo Simples Nacional.')
          else
            AValidacoes.Add('[RTC-SN] ' + Item.Motivo.Descricao);
      end;

    eisNaoCalculado:
      begin
        if Item.Motivo.IsNull then
          AValidacoes.Add('[RTC-SN] O item não foi calculado pelo Simples Nacional.')
        else
          AValidacoes.Add('[RTC-SN] ' + Item.Motivo.Descricao);
      end;
  end;

  if Result and Item.TribCalc.IsNull then
  begin
    AValidacoes.Add('[RTC-SN] O motor do Simples Nacional não retornou os tributos do item.');
    Result := False;
  end;
end;

function TpEnteGovSimples(
  const ADocumento: ResolverTributosRtcDocumentoInput): IntegerNullable;
begin
  // Na NF-e o ente vem do cliente; a NFC-e mantem a entrada sem ente. O motor
  // regular segue com a compraGov do documento para preservar o CRT 3.
  if (not ADocumento.CompraGov.IsNull) and
    (ADocumento.CompraGov.TpEnteGov <> tegUnassigned) then
    Result := IntegerNullable.Create(Ord(ADocumento.CompraGov.TpEnteGov))
  else if (ADocumento.Modelo = 55) and
    (ADocumento.TipoOrgaoPublico <> tgvNenhum) then
    Result := IntegerNullable.Create(Ord(ADocumento.TipoOrgaoPublico))
  else
    Result := IntegerNullable.NullInstance;
end;

function TpRegimeMotorSimples(
  ASituacao: SituacaoSimplesDocumento): IntegerNullable;
begin
  if ASituacao in [ssdPendenteCrt1, ssdPendenteCrt2] then
    Result := IntegerNullable.Create(2)
  else
    Result := IntegerNullable.NullInstance;
end;

function ApuracaoMotorSimples(
  ASituacao: SituacaoSimplesDocumento): RegimeApuracaoSimples;
begin
  case ASituacao of
    ssdSnPleno, ssdPendenteCrt1:
      Result := rasIbsCbsNoDAS;
    ssdSnSublimite, ssdPendenteCrt2:
      Result := rasCbsNoDASIbsRegular;
  else
    Result := rasNaoDefinido;
  end;
end;

{ ResolverTributosRtcItemUseCase }

constructor ResolverTributosRtcItemUseCase.Create(
  AResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
  AResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase;
  AObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
  ACalcularBC: ICalcularBCIbsCbsUseCase;
  ACalculaTributo: ICalculaTributoUseCase;
  AObterLinhaAliquotas: IObterLinhaAliquotasSimplesUseCase;
  ASimplesNacional: ISimplesNacionalNaoAssistidoService;
  AAtividadeSimples: IAtividadeSimplesService);
begin
  FResolverRegimeDocumento := AResolverRegimeDocumento;
  FResolverRegraFiscal := AResolverRegraFiscal;
  FObterRegraFiscal := AObterRegraFiscal;
  FCalcularBC := ACalcularBC;
  FCalculaTributo := ACalculaTributo;
  FObterLinhaAliquotas := AObterLinhaAliquotas;
  FSimplesNacional := ASimplesNacional;
  FAtividadeSimples := AAtividadeSimples;
end;

destructor ResolverTributosRtcItemUseCase.Destroy;
begin
  {$IFNDEF INTF_ON}
  FResolverRegimeDocumento.Free;
  FResolverRegraFiscal.Free;
  FObterRegraFiscal.Free;
  {$ENDIF}
  FResolverRegimeDocumento := nil;
  FResolverRegraFiscal := nil;
  FObterRegraFiscal := nil;
  FCalculaTributo.Free;
  FCalcularBC := nil;
  FObterLinhaAliquotas := nil;
  FSimplesNacional := nil;
  FAtividadeSimples := nil;
  inherited;
end;

function ResolverTributosRtcItemUseCase.Executar(
  const AInput: ResolverTributosRtcItemInput): ResolverTributosRtcItemResult;
var
  RegimeDoc: ResultadoRegimeDocumento;
  ResultadoRegra: ResolverRegraFiscalIbsCbsResult;
  Regra, RegraTribRegular: RegraFiscalIbsCbsEtd;
  RegraDoResultado: Boolean;
  CAtivSN: StringNullable;
  CodigoAtividade: string;
  Contexto: TributoDFeContextEtd;
  Roc: ROCDomain;
  CalcInput: ItemCalculoInput;
  ItensInput: ItensCalculoInput;
  ImpSelInput: ImpostoSeletivoInput;
  TribRegInput: TributacaoRegularInput;
  BaseCalculo: Currency;
  DataReferenciaSN: TDate;
  RegimeSimplesAplicavel, EmissaoPropria: Boolean;
  Linha: LinhaAliquotasSimplesModel;
  Operacao: OperacaoSimplesNaoAssistidaInput;
  ItensSimples: ItemSimplesUnificadoInputArray;
  ItemSimples: ItemSimplesUnificadoInput;
  Observabilidade: ObservabilidadeSimplesDomain;
  Atividade: AtividadeSimplesDomain;
  EncontrouAtividade: Boolean;
  Validacoes: ValidacaoOutput;
  GrupoIbsCbs: TributoDFeGrupoIbsCbsEtd;
  ExecutaMotorSimples: Boolean;
  OperacaoDescricao: string;
  OperacaoInicioVigencia: TDate;
begin
  Result := ResolverTributosRtcItemResult.Create(rtrSemRtc,
    ValidacaoOutput.Create, nil, ssdSemRtc);

  if AInput.Documento.TipoEmissaoDocumento in [terComplemento, terAjuste,
    terNfceComplementar] then
    Exit;

  EmissaoPropria := AInput.Documento.TipoEmissaoOcorrencia.IsConhecido and
    (AInput.Documento.TipoEmissaoOcorrencia.Valor = tecPropria);
  // Emissao propria segue o fluxo normal dos motores tambem na entrada; o
  // tipo de regra fiscal do item (DFE_TRIB_IBSCBS.TIPO_REGRA_FISCAL) e que
  // determina se o calculo executa.
  RegimeSimplesAplicavel := EmissaoPropria;

  RegimeDoc := FResolverRegimeDocumento.Executar(
    AInput.Documento.EmpresaId, AInput.Documento.Crt,
    AInput.Documento.DataDocumento, AInput.Documento.Ambiente,
    RegimeSimplesAplicavel, AInput.Documento.TpRegimeIbsCbs, False);

  if not RegimeDoc.Validacoes.IsValid then
  begin
    Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
      RegimeDoc.Validacoes, nil, RegimeDoc.Situacao);
    Exit;
  end;

  if not RegimeDoc.LevaRtc then
  begin
    Result := ResolverTributosRtcItemResult.Create(rtrSemRtc,
      ValidacaoOutput.Create, nil, RegimeDoc.Situacao);
    Exit;
  end;

  if (not RegimeSimplesAplicavel) and
    (Trim(AInput.OperacaoInternaId) = '') then
  begin
    Result := ResolverTributosRtcItemResult.Create(rtrSemRtc,
      ValidacaoOutput.Create, nil, RegimeDoc.Situacao);
    Exit;
  end;

  if AInput.Item.TipoRegra = tctNenhuma then
  begin
    Result := ResolverTributosRtcItemResult.Create(rtrTributos,
      ValidacaoOutput.Create, AInput.Item.TributoPreservado.Clone,
      RegimeDoc.Situacao);
    Exit;
  end;

  Validacoes := ValidacaoOutput.Create;
  ResultadoRegra := nil;
  Regra := nil;
  RegraDoResultado := False;
  Contexto := nil;
  Roc := nil;
  Linha := nil;
  OperacaoDescricao := '';
  OperacaoInicioVigencia := 0;

  try
    // 1: Encontrando a regra fiscal
    if AInput.Item.TipoRegra = tctAutomatica then
    begin
      ResultadoRegra := FResolverRegraFiscal.Executar(
        ResolverRegraFiscalIbsCbsInput.Create(
          AInput.OperacaoInternaId, AInput.Item.GrupoFiscalId,
          AInput.Documento.EmpresaId, AInput.Documento.DataDocumento,
          AInput.Documento.TipoEmissaoOcorrencia,
          AInput.Documento.NaturezaEmissao,
          AInput.Documento.TipoOrgaoPublico));

      // Status do resultado automatico: somente rrDeterminado fornece regra.
      // Os demais status apresentam a causa especifica e nao inventam regra/codigo.
      if ResultadoRegra = nil then
      begin
        Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if ResultadoRegra.Status <> rrDeterminado then
      begin
        Validacoes.Add(ResultadoRegra.Mensagem);
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      Regra := ResultadoRegra.RegraFiscal;
      RegraDoResultado := True;
      CAtivSN := ResultadoRegra.CAtivSN;
      OperacaoDescricao := ResultadoRegra.OperacaoFiscalDescricao;
      OperacaoInicioVigencia := ResultadoRegra.OperacaoFiscalInicioVigencia;
    end
    else if AInput.Item.TipoRegra = tctManual then
    begin
      if AInput.Item.RegraFiscalId.IsNullOrWhiteSpace then
      begin
        Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      Regra := FObterRegraFiscal.Executar(AInput.Item.RegraFiscalId.Value);
      if Regra = nil then
      begin
        Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      CAtivSN := AInput.Item.CAtivSN;
      if CAtivSN.IsNullOrWhiteSpace then
      begin
        ResultadoRegra := FResolverRegraFiscal.Executar(
          ResolverRegraFiscalIbsCbsInput.Create(
            AInput.OperacaoInternaId, AInput.Item.GrupoFiscalId,
            AInput.Documento.EmpresaId, AInput.Documento.DataDocumento,
            AInput.Documento.TipoEmissaoOcorrencia,
            AInput.Documento.NaturezaEmissao,
            AInput.Documento.TipoOrgaoPublico));
        if (ResultadoRegra <> nil) and
          (ResultadoRegra.Status = rrDeterminado) then
        begin
          CAtivSN := ResultadoRegra.CAtivSN;
          OperacaoDescricao := ResultadoRegra.OperacaoFiscalDescricao;
          OperacaoInicioVigencia := ResultadoRegra.OperacaoFiscalInicioVigencia;
        end;
        FreeAndNil(ResultadoRegra);
      end;
    end
    else
    begin
      Validacoes.Add('Tipo de regra fiscal do IBS e CBS inválido.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    if Regra = nil then
    begin
      Validacoes.Add('Regra fiscal do IBS e CBS não encontrada.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    // 2: Criando inputs e Calculando Base de calculo ImpostoSeletivo, CBS e IBS
    // Falta implentar como configura o Imposto Seletivo, é pra 2027 ainda
    ImpSelInput := ImpostoSeletivoInput.NullInstance();
    // {ImpostoInformado} 0: é necessario verificar se esse valor Digitado ou é calculado ou ret

    RegraTribRegular := nil;
    if not Regra.RegraFiscalTribRegularId.IsNull then
      RegraTribRegular := FObterRegraFiscal.Executar(
        Regra.RegraFiscalTribRegularId.Value);

    if RegraTribRegular = nil then
      TribRegInput := TributacaoRegularInput.NullInstance()
    else
    begin
      try
        TribRegInput := TributacaoRegularInput.Create(
          Copy(RegraTribRegular.CClassTrib, 1, 3),
          RegraTribRegular.CClassTrib);
      finally
        RegraTribRegular.Free;
      end;
    end;

    BaseCalculo := FCalcularBC.Executar(AInput.Item.BaseCalculo);

    CalcInput := ItemCalculoInput.Create(
      AInput.Item.Numero,
      AInput.Item.NcmOuNbs,
      Regra.CClassTrib,
      Copy(Regra.CClassTrib, 1, 3),
      ImpSelInput,
      TribRegInput,
      CurrencyNullable.Create(BaseCalculo),
      AInput.Item.Quantidade,
      AInput.Item.Unidade);
    SetLength(ItensInput, 1);
    ItensInput[0] := CalcInput;

    // 3: Chamada do calculo dos tributos
    Roc := FCalculaTributo.Executar(
      CalcularTributoInput.Create(
        AInput.Documento.DataDocumento,
        AInput.Documento.CMunFGIbs,
        AInput.Documento.UF,
        ItensInput,
        AInput.Documento.CompraGov));

    if (Roc = nil) or (not Roc.Validacoes.IsValid) then
    begin
      if Roc <> nil then
        Validacoes.Add(Roc.Validacoes);
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    if Length(Roc.Objetos) <> 1 then
    begin
      Validacoes.Add('O cálculo dos tributos não retornou um item.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    Contexto := TributosDFeSerivce.Create(
      TributoDFeContextInput.Create(
        AInput.Item.ContextoId,
        StringNullable.Create(Regra.Id),
        AInput.Item.TipoRegra,
        AInput.Item.IndDoacao,
        AInput.Documento.Origem),
      Roc.Objetos[0]);

    DataReferenciaSN := DataReferenciaParametrizacaoSN(
      AInput.Documento.DataDocumento, AInput.Documento.Ambiente);

    if RegimeDoc.ExigeAtividadeSimples then
    begin
      if CAtivSN.IsNullOrWhiteSpace then
      begin
        if OperacaoDescricao <> '' then
          Validacoes.Add(Format(
            'Atividade do Simples Nacional (cAtivSN) não informada na operação ' +
            'fiscal %s (vigência %s).',
            [OperacaoDescricao,
             DateService.ParseLocal(OperacaoInicioVigencia)]))
        else
          Validacoes.Add('Atividade do Simples Nacional (cAtivSN) não informada ' +
            'na operação fiscal que resolveu a regra fiscal do item.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      CodigoAtividade := Trim(CAtivSN.Value);
      EncontrouAtividade := False;
      try
        EncontrouAtividade := FAtividadeSimples.BuscarPorCodigo(
          CodigoAtividade, DataReferenciaSN,
          IntegerNullable.Create(AInput.Documento.Modelo),
          StringNullable.Create(Regra.CClassTrib), Atividade);
      except
        on E: ECatalogoAtividadeSimplesInvalido do
        begin
          Validacoes.Add(E.Message);
          Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
            Validacoes, nil, RegimeDoc.Situacao);
          Exit;
        end;
      end;

      if not EncontrouAtividade then
      begin
        Validacoes.Add(Format(
          'Atividade do Simples Nacional %s não está vigente em %s.',
          [CodigoAtividade, DateService.ParseLocal(DataReferenciaSN)]));
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if (not Atividade.AdmissivelNoDocumento.IsNull) and
        (not Atividade.AdmissivelNoDocumento.Value) then
      begin
        Validacoes.Add(Format(
          'Atividade do Simples Nacional %s não é admissível no documento %d.',
          [CodigoAtividade, AInput.Documento.Modelo]));
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if (not Atividade.CompativelComClassTrib.IsNull) and
        (not Atividade.CompativelComClassTrib.Value) then
      begin
        Validacoes.Add(Format(
          'Atividade do Simples Nacional %s não é compatível com a ' +
          'classificação tributária %s.',
          [CodigoAtividade, Regra.CClassTrib]));
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;

      if Contexto.IbsCbs <> nil then
        Contexto.IbsCbs.CAtivSN := StringNullable.Create(CodigoAtividade);
    end;

    ExecutaMotorSimples := RegimeDoc.UsaMotorSimples and
      (Contexto.IbsCbs <> nil) and (Contexto.IbsCbs.Cst <> '620');

    if RegimeDoc.UsaMotorSimples and (Contexto.IbsCbs = nil) then
    begin
      Validacoes.Add('O item não possui o grupo IBS/CBS para receber o gTribSN.');
      Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
        Validacoes, nil, RegimeDoc.Situacao);
      Exit;
    end;

    if ExecutaMotorSimples then
    begin
      Linha := FObterLinhaAliquotas.ExecutarComApuracao(
        AInput.Documento.EmpresaId, DataReferenciaSN,
        ApuracaoMotorSimples(RegimeDoc.Situacao));
      if Linha = nil then
      begin
        Validacoes.Add('Alíquotas efetivas do Simples Nacional não cadastradas ' +
          'para o período do documento.');
        Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
          Validacoes, nil, RegimeDoc.Situacao);
        Exit;
      end;
      try
        case Linha.Situacao of
          slaErro:
            begin
              Validacoes.Add(Linha.Mensagem);
              Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
                Validacoes, nil, RegimeDoc.Situacao);
              Exit;
            end;
          slaNaoSeAplica:
            begin
              Validacoes.Add(Linha.Mensagem);
              Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
                Validacoes, nil, RegimeDoc.Situacao);
              Exit;
            end;
          slaAusente:
            begin
              Validacoes.Add(Format(
                'Alíquotas efetivas do Simples Nacional não cadastradas para ' +
                'o período %s.', [PeriodoSimplesExibicao(Linha.Periodo)]));
              Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
                Validacoes, nil, RegimeDoc.Situacao);
              Exit;
            end;
        end;

        SetLength(ItensSimples, 1);
        ItemSimples := ItemSimplesUnificadoInput.Create(
          IntegerNullable.Create(AInput.Item.Numero),
          StringNullable.Create(CodigoAtividade),
          StringNullable.Create(Regra.CClassTrib),
          CurrencyNullable.Create(BaseCalculo),
          // A NF-e e a NFC-e admitem IS; o imposto seletivo está fora do
          // recorte do cálculo tributário desta demanda.
          CurrencyNullable.Create(0));
        ItensSimples[0] := ItemSimples;

        Operacao := OperacaoSimplesNaoAssistidaInput.Create(
          DateNullable.Create(DataReferenciaSN),
          IntegerNullable.Create(AInput.Documento.Modelo),
          IntegerNullable.Create(AInput.Documento.Crt),
          TpRegimeMotorSimples(RegimeDoc.Situacao),
          TpEnteGovSimples(AInput.Documento),
          TributacaoSimplesMapper.ParaAliquotasEfetivasInput(Linha,
            RegimeDoc.Situacao = ssdPendenteCrt2),
          ItensSimples);

        Observabilidade := FSimplesNacional.ProcessarOperacao(Operacao);
        if not AvaliarMotorSimples(Observabilidade, Validacoes) then
        begin
          Result := ResolverTributosRtcItemResult.Create(rtrValidacoes,
            Validacoes, nil, RegimeDoc.Situacao);
          Exit;
        end;

        if RegimeDoc.Situacao = ssdSnSublimite then
          TributacaoSimplesMapper.ZerarCbsRegular(Contexto.IbsCbs.GIbsCbs);

        if RegimeDoc.Situacao = ssdSnPleno then
        begin
          GrupoIbsCbs := Contexto.IbsCbs.GIbsCbs;
          Contexto.IbsCbs.GIbsCbs := nil;
          GrupoIbsCbs.Free;
        end;

        Contexto.IbsCbs.TribSN := TributacaoSimplesMapper.ParaTribSN(
          Observabilidade.Objetos[0].TribCalc,
          RegimeDoc.InformaIbsNoGrupoSimples);
      finally
        FreeAndNil(Linha);
      end;
    end;

    Result := ResolverTributosRtcItemResult.Create(rtrTributos, Validacoes,
      Contexto, RegimeDoc.Situacao);
    Contexto := nil;
  finally
    FreeAndNil(Contexto);
    FreeAndNil(Roc);
    if RegraDoResultado then
      FreeAndNil(ResultadoRegra)
    else
    begin
      FreeAndNil(Regra);
      FreeAndNil(ResultadoRegra);
    end;
  end;
end;

end.
