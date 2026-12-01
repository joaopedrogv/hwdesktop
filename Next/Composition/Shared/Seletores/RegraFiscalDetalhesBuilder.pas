unit RegraFiscalDetalhesBuilder;

interface

uses
  RegraFiscalSelecaoOption, ClassificacaoTributariaSelecaoOption,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit, ObterClassificacaoTributariaIbsCbsUseCaseUnit,
  ObterClassificacaoTributariaIsUseCaseUnit, ObterRegraFiscalIsPorIdUseCaseUnit,
  ObterTratamentoClassificacaoUseCaseUnit, ObterPercentualDeReducaoUseCaseUnit,
  ListarClassificacoesTributariasUseCaseUnit;

// Texto dos detalhes exibidos pelos seletores; vazio quando o registro nao existe na data consultada.
function CriarConsultaDetalhesClassificacao(AObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  AObterTratamento: ObterTratamentoClassificacaoUseCase;
  AObterPercentual: ObterPercentualDeReducaoUseCase;
  AListar: ListarClassificacoesTributariasUseCase): TConsultarDetalhesClassificacao;

// Detalhes do catalogo de IS: CST, cClassTrib, descricao e vigencia, sem percentuais ou tratamento tributario.
function CriarConsultaDetalhesClassificacaoIs(AObter: ObterClassificacaoTributariaIsUseCase):
  TConsultarDetalhesClassificacao;

// Reaproveita os detalhes da classificacao com o inicio de vigencia da propria regra.
function CriarConsultaDetalhesRegraFiscal(AObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
  AObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  AObterTratamento: ObterTratamentoClassificacaoUseCase;
  AObterPercentual: ObterPercentualDeReducaoUseCase): TConsultarDetalhesRegraFiscal;

// Detalhes da Regra Fiscal de IS: descricao, vigencias e o bloco da classificacao IS, sem percentuais de diferimento.
function CriarConsultaDetalhesRegraFiscalIs(AObterRegraFiscal: ObterRegraFiscalIsPorIdUseCase;
  AObterClassificacao: ObterClassificacaoTributariaIsUseCase): TConsultarDetalhesRegraFiscal;

implementation

uses
  System.Classes, System.Contnrs, System.SysUtils, RegraFiscalIbsCbsEtdUnit, RegraFiscalIsEtdUnit,
  ClassificacaoTributariaEtdUnit,
  TratamentoClassificacaoEtdUnit, PercentualReducaoEtdUnit, TipoTributoEnumUnit,
  DateAndTimeNullableUnit, CurrencyNullableUnit, DateTimeServiceUnit;

function SimNao(AValor: Boolean): string;
begin
  if AValor then
    Result := 'Sim'
  else
    Result := 'Não';
end;

function TextoPercentual(const AValor: CurrencyNullable): string;
begin
  if AValor.IsNull then
    Result := ''
  else
    Result := Format('%0.4n', [AValor.Value]);
end;

function ValorReducao(const APercentual: PercentualReducaoEtd): Currency;
begin
  if APercentual.IsNull then
    Result := 0
  else
    Result := APercentual.Valor;
end;

function MontarPercentuaisReducao(AObterPercentual: ObterPercentualDeReducaoUseCase;
  const ACClassTrib: string; AData: TDate): string;
begin
  Result := '--- PERCENTUAIS DE REDUÇÃO ---' + sLineBreak + sLineBreak +
    Format('CBS: %n', [ValorReducao(AObterPercentual.Executar(ACClassTrib, tbtCBS, AData))]) + sLineBreak +
    Format('IBS Estadual: %n', [ValorReducao(AObterPercentual.Executar(ACClassTrib, tbtIBSUF, AData))]) +
    sLineBreak +
    Format('IBS Municipal: %n', [ValorReducao(AObterPercentual.Executar(ACClassTrib, tbtIBSMun, AData))]) +
    sLineBreak;
end;

function ClassificacaoDaLista(ALista: ClassificacoesTributariasEtd;
  const ACodigo: string): ClassificacaoTributariaEtd;
var
  I: Integer;
begin
  Result := nil;
  if ALista = nil then
    Exit;

  for I := 0 to ALista.Count - 1 do
    if ClassificacaoTributariaEtd(ALista.Items[I]).Codigo = ACodigo then
      Exit(ClassificacaoTributariaEtd(ALista.Items[I]));
end;

function MontarDetalhesClassificacao(AObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  AObterTratamento: ObterTratamentoClassificacaoUseCase;
  AObterPercentual: ObterPercentualDeReducaoUseCase;
  AListar: ListarClassificacoesTributariasUseCase;
  const ACodigo: string; AData: TDate): string;
var
  Classificacao: ClassificacaoTributariaEtd;
  Tratamento: TratamentoClassificacaoEtd;
  Lista: ClassificacoesTributariasEtd;
  DaLista: Boolean;
  FimVigencia: string;
  FimTratamento: string;
  SituacaoTributaria: string;
begin
  Result := '';
  Classificacao := nil;
  Tratamento := nil;
  Lista := nil;
  DaLista := False;
  try
    Classificacao := AObterClassificacao.Executar(ACodigo, AData);
    // O seletor lista a classificacao sem filtrar vigencia: o vinculo escolhido mantem os detalhes fora da data.
    if (Classificacao = nil) and Assigned(AListar) then
    begin
      Lista := AListar.Executar(ACodigo, tbtCBS);
      Classificacao := ClassificacaoDaLista(Lista, ACodigo);
      DaLista := Classificacao <> nil;
    end;
    if Classificacao = nil then
      Exit;

    FimVigencia := '';
    if not Classificacao.FimVigencia.IsNull then
      FimVigencia := DateService.ParseLocal(Classificacao.FimVigencia.Value);

    SituacaoTributaria := Classificacao.SituacaoTributaria.Codigo;

    Result :=
      '--- CLASSIFICAÇÃO TRIBUTÁRIA ---' + sLineBreak + sLineBreak +
      'cClassTrib: ' + Classificacao.Codigo + sLineBreak +
      'Descrição: ' + Classificacao.Descricao + sLineBreak +
      'CST: ' + SituacaoTributaria + sLineBreak +
      'Início Vigência: ' + DateService.ParseLocal(Classificacao.InicioVigencia) + sLineBreak +
      'Fim Vigência: ' + FimVigencia + sLineBreak +
      'Tipo de Alíquota: ' + Classificacao.TipoAliquota + sLineBreak +
      'Nomenclatura: ' + Classificacao.Nomenclatura + sLineBreak +
      'Apropriação de crédito pelo adquirente - IBS: [' +
      Classificacao.InApropriacaoCreditosAdquirentesIBS.ToText + ']' + sLineBreak +
      'Apropriação de crédito pelo adquirente - CBS: [' +
      Classificacao.InApropriacaoCreditosAdquirentesCBS.ToText + ']' + sLineBreak +
      'Crédito Presumido Fornecedor: [' + Classificacao.InCreditoPresumidoFornecedor.ToText + ']' + sLineBreak +
      'Crédito Presumido Adquirente: [' + Classificacao.InCreditoPresumidoAdquirente.ToText + ']' + sLineBreak +
      'Crédito da Operação Antecedente: [' + Classificacao.CreditoOperacaoAntecedente.ToText + ']' +
      sLineBreak + sLineBreak;

    Tratamento := AObterTratamento.Executar(ACodigo, tbtCBS, AData);
    if (Tratamento <> nil) and (not Tratamento.TratamentoTributario.IsNull) then
    begin
      FimTratamento := '';
      if not Tratamento.TratamentoTributario.FimVigencia.IsNull then
        FimTratamento := DateService.ParseLocal(Tratamento.TratamentoTributario.FimVigencia.Value);

      Result := Result +
        '--- TRATAMENTO TRIBUTÁRIO ---' + sLineBreak + sLineBreak +
        'Descrição: ' + Tratamento.TratamentoTributario.Descricao + sLineBreak +
        'Início Vigência: ' + DateService.ParseLocal(Tratamento.TratamentoTributario.InicioVigencia) +
        sLineBreak +
        'Fim Vigência: ' + FimTratamento + sLineBreak +
        'Exige Tributação Regular: [' + SimNao(Tratamento.TratamentoTributario.InExigeGrupoDesoneracao) +
        ']' + sLineBreak +
        'Operação compatível com Suspensão: [' +
        SimNao(not Tratamento.TratamentoTributario.InIncompativelComSuspensao) + ']' + sLineBreak +
        'Possui Percentual Redução: [' +
        SimNao(Tratamento.TratamentoTributario.InPossuiPercentualReducao) + ']' + sLineBreak + sLineBreak;
    end;

    Result := Result + MontarPercentuaisReducao(AObterPercentual, ACodigo, AData);
  finally
    Tratamento.Free;
    Lista.Free;
    if not DaLista then
      Classificacao.Free;
  end;
end;

function MontarDetalhesRegra(ARegra: RegraFiscalIbsCbsEtd;
  AObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  AObterTratamento: ObterTratamentoClassificacaoUseCase;
  AObterPercentual: ObterPercentualDeReducaoUseCase): string;
var
  FimVigencia: string;
  TributacaoRegular: string;
  DetalhesClassificacao: string;
begin
  FimVigencia := '';
  if not ARegra.FimVigencia.IsNull then
    FimVigencia := DateService.ParseLocal(ARegra.FimVigencia.Value);

  TributacaoRegular := '';
  if not ARegra.CClassTribRegular.IsNull then
    TributacaoRegular := ARegra.CClassTribRegular.Value
  else if not ARegra.RegraFiscalTribRegularId.IsNull then
    TributacaoRegular := ARegra.RegraFiscalTribRegularId.Value;

  Result :=
    '--- REGRA FISCAL ---' + sLineBreak + sLineBreak +
    'Descrição: ' + ARegra.Descricao + sLineBreak +
    'Início Vigência: ' + DateService.ParseLocal(ARegra.InicioVigencia) + sLineBreak +
    'Fim Vigência: ' + FimVigencia + sLineBreak +
    'Perc. Diferimento CBS: [' + TextoPercentual(ARegra.PDifCbs) + ']' + sLineBreak +
    'Perc. Diferimento IBS UF: [' + TextoPercentual(ARegra.PDifIbsUF) + ']' + sLineBreak +
    'Perc. Diferimento IBS Município: [' + TextoPercentual(ARegra.PDifIbsMun) + ']' + sLineBreak +
    'Trib. Regular: ' + TributacaoRegular + sLineBreak + sLineBreak;

  DetalhesClassificacao := MontarDetalhesClassificacao(AObterClassificacao, AObterTratamento,
    AObterPercentual, nil, ARegra.CClassTrib, ARegra.InicioVigencia);
  Result := Result + DetalhesClassificacao;
  if DetalhesClassificacao = '' then
    Result := Result + MontarPercentuaisReducao(AObterPercentual, ARegra.CClassTrib, ARegra.InicioVigencia);
end;

function CriarConsultaDetalhesClassificacao(AObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  AObterTratamento: ObterTratamentoClassificacaoUseCase;
  AObterPercentual: ObterPercentualDeReducaoUseCase;
  AListar: ListarClassificacoesTributariasUseCase): TConsultarDetalhesClassificacao;
begin
  Result :=
    function(const ACodigo: string; ADataReferencia: TDate): string
    begin
      Result := MontarDetalhesClassificacao(AObterClassificacao, AObterTratamento,
        AObterPercentual, AListar, ACodigo, ADataReferencia);
    end;
end;

function CriarConsultaDetalhesRegraFiscal(AObterRegraFiscal: ObterRegraFiscalIbsCbsPorIdUseCase;
  AObterClassificacao: ObterClassificacaoTributariaIbsCbsUseCase;
  AObterTratamento: ObterTratamentoClassificacaoUseCase;
  AObterPercentual: ObterPercentualDeReducaoUseCase): TConsultarDetalhesRegraFiscal;
begin
  Result :=
    function(const AId: string): string
    var
      Regra: RegraFiscalIbsCbsEtd;
    begin
      Result := '';
      Regra := nil;
      try
        Regra := AObterRegraFiscal.Executar(AId);
        if Regra = nil then
          Exit;

        Result := MontarDetalhesRegra(Regra, AObterClassificacao, AObterTratamento, AObterPercentual);
      finally
        Regra.Free;
      end;
    end;
end;

function MontarDetalhesClassificacaoIs(AObter: ObterClassificacaoTributariaIsUseCase;
  const ACodigo: string; AData: TDate): string;
var
  Classificacao: ClassificacaoTributariaEtd;
  FimVigencia: string;
begin
  Result := '';
  Classificacao := nil;
  try
    Classificacao := AObter.Executar(ACodigo, AData);
    if Classificacao = nil then
      Exit;

    FimVigencia := '';
    if not Classificacao.FimVigencia.IsNull then
      FimVigencia := DateService.ParseLocal(Classificacao.FimVigencia.Value);

    Result :=
      '--- CLASSIFICAÇÃO TRIBUTÁRIA ---' + sLineBreak + sLineBreak +
      'cClassTrib: ' + Classificacao.Codigo + sLineBreak +
      'Descrição: ' + Classificacao.Descricao + sLineBreak +
      'CST: ' + Classificacao.SituacaoTributaria.Codigo + sLineBreak +
      'Início Vigência: ' + DateService.ParseLocal(Classificacao.InicioVigencia) + sLineBreak +
      'Fim Vigência: ' + FimVigencia + sLineBreak;
  finally
    Classificacao.Free;
  end;
end;

function CriarConsultaDetalhesClassificacaoIs(AObter: ObterClassificacaoTributariaIsUseCase):
  TConsultarDetalhesClassificacao;
begin
  Result :=
    function(const ACodigo: string; ADataReferencia: TDate): string
    begin
      Result := MontarDetalhesClassificacaoIs(AObter, ACodigo, ADataReferencia);
    end;
end;

function MontarDetalhesRegraIs(ARegra: RegraFiscalIsEtd;
  AObterClassificacao: ObterClassificacaoTributariaIsUseCase): string;
var
  FimVigencia: string;
begin
  FimVigencia := '';
  if not ARegra.FimVigencia.IsNull then
    FimVigencia := DateService.ParseLocal(ARegra.FimVigencia.Value);

  Result :=
    '--- REGRA FISCAL ---' + sLineBreak + sLineBreak +
    'Descrição: ' + ARegra.Descricao + sLineBreak +
    'Início Vigência: ' + DateService.ParseLocal(ARegra.InicioVigencia) + sLineBreak +
    'Fim Vigência: ' + FimVigencia + sLineBreak + sLineBreak;

  Result := Result + MontarDetalhesClassificacaoIs(AObterClassificacao, ARegra.CClassTrib, ARegra.InicioVigencia);
end;

function CriarConsultaDetalhesRegraFiscalIs(AObterRegraFiscal: ObterRegraFiscalIsPorIdUseCase;
  AObterClassificacao: ObterClassificacaoTributariaIsUseCase): TConsultarDetalhesRegraFiscal;
begin
  Result :=
    function(const AId: string): string
    var
      Regra: RegraFiscalIsEtd;
    begin
      Result := '';
      Regra := nil;
      try
        Regra := AObterRegraFiscal.Executar(AId);
        if Regra = nil then
          Exit;

        Result := MontarDetalhesRegraIs(Regra, AObterClassificacao);
      finally
        Regra.Free;
      end;
    end;
end;

end.
