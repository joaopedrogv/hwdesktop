unit Test_EscolhaParAliquotasService;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  DateAndTimeNullableUnit,
  BooleanNullableUnit,
  StringNullableUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit,
  AtividadeSimplesNacionalUnit,
  ParAliquotasSimplesUnit,
  AliquotasAnexoSimplesUnit,
  LinhaAliquotasSimplesUnit,
  TipoAliquotaSimplesEnumUnit,
  RegraAliquotaSimplesEnumUnit,
  MotivoResolucaoAliquotaUnit,
  SimplesNacionalForaDoRecorteUnit,
  EscolhaParAliquotasServiceUnit;

type
  [TestFixture]
  TTestEscolhaParAliquotasService = class
  private
    FEscolha: EscolhaParAliquotasService;
    procedure AssertEscolha(const AEscolha: EscolhaParAliquotas;
      const AAnexo: string; ATipo: TipoAliquotaSimplesEnum;
      ARegra: RegraAliquotaSimplesEnum;
      const ACbs, AIbs, ACaminho: string);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveRetornarRegraDocumentoQuandoAtividadeNaoAdmissivel;
    [Test]
    procedure DeveRetornarSemAliquotaQuandoAtividadeNaoTributada;
    [Test]
    procedure DeveEscolherParUnicoDosAnexosIeII;
    [Test]
    procedure DeveInformarAnexoSemAliquotaQuandoParAusenteNaLinha;
    [Test]
    procedure DeveRecusarAnexosComIssEFatorRForaDoRecorte;
    [Test]
    procedure DeveRecusarAtividadeApenasComAnexoComFatorR;
  end;

implementation

function Aliquota(const ATexto: string): DecimalCalculoNullable;
begin
  if ATexto = '' then
    Result := DecimalCalculoNullable.Nulo
  else
    Result := DecimalCalculoNullable.Create(DecimalCalculo.DeTexto(ATexto));
end;

function Par(const ACbs, AIbs: string): ParAliquotasSimples;
begin
  Result := ParAliquotasSimples.Create(Aliquota(ACbs), Aliquota(AIbs));
end;

function AnexoPresente(const ACbs, AIbs: string): AliquotasAnexoSimples;
begin
  Result := AliquotasAnexoSimples.Create(Par(ACbs, AIbs),
    ParAliquotasSimples.Create(DecimalCalculoNullable.Nulo,
      DecimalCalculoNullable.Nulo), False);
end;

function Atividade(const ACodigo, AAnexos: string;
  ADependeFatorR: Boolean): AtividadeSimplesNacional;
var
  AnexoComFatorR: StringNullable;
begin
  if ADependeFatorR then
    AnexoComFatorR := StringNullable.Create('III')
  else
    AnexoComFatorR := StringNullable.NullInstance;
  Result := AtividadeSimplesNacional.Create(1, StringNullable.Create(ACodigo),
    'descrição', StringNullable.CreateOrNull(AAnexos), AnexoComFatorR, False,
    EncodeDate(2027, 1, 1), DateNullable.NullInstance);
end;

function Linha(const AAnexoI, AAnexoII: AliquotasAnexoSimples):
  LinhaAliquotasSimples;
begin
  Result := LinhaAliquotasSimples.Create(BooleanNullable.Create(True), False,
    AAnexoI, AAnexoII, AliquotasAnexoSimples.NullInstance,
    AliquotasAnexoSimples.NullInstance, AliquotasAnexoSimples.NullInstance);
end;

procedure TTestEscolhaParAliquotasService.Setup;
begin
  FEscolha := EscolhaParAliquotasService.Create;
end;

procedure TTestEscolhaParAliquotasService.TearDown;
begin
  FreeAndNil(FEscolha);
end;

procedure TTestEscolhaParAliquotasService.AssertEscolha(
  const AEscolha: EscolhaParAliquotas; const AAnexo: string;
  ATipo: TipoAliquotaSimplesEnum; ARegra: RegraAliquotaSimplesEnum;
  const ACbs, AIbs, ACaminho: string);
var
  Valor: DecimalCalculo;
begin
  if AAnexo = '' then
    Assert.IsTrue(AEscolha.Anexo.IsNull)
  else
    Assert.AreEqual(AAnexo, AEscolha.Anexo.Value);
  Assert.AreEqual(Ord(ATipo), Ord(AEscolha.TipoAliquota));
  Assert.AreEqual(Ord(ARegra), Ord(AEscolha.Regra));
  if ACbs = '' then
    Assert.IsFalse(AEscolha.Par.PCBSSN.HasValue)
  else
  begin
    Assert.IsTrue(AEscolha.Par.PCBSSN.HasValue);
    Valor := AEscolha.Par.PCBSSN.Value;
    Assert.AreEqual(0, Valor.Comparar(DecimalCalculo.DeTexto(ACbs)));
  end;
  if AIbs = '' then
    Assert.IsFalse(AEscolha.Par.PIBSSN.HasValue)
  else
  begin
    Assert.IsTrue(AEscolha.Par.PIBSSN.HasValue);
    Valor := AEscolha.Par.PIBSSN.Value;
    Assert.AreEqual(0, Valor.Comparar(DecimalCalculo.DeTexto(AIbs)));
  end;
  if ACaminho = '' then
    Assert.IsTrue(AEscolha.CaminhoPar.IsNull)
  else
    Assert.AreEqual(ACaminho, AEscolha.CaminhoPar.Value);
end;

procedure TTestEscolhaParAliquotasService.
  DeveRetornarRegraDocumentoQuandoAtividadeNaoAdmissivel;
var
  Escolha: EscolhaParAliquotas;
begin
  Escolha := FEscolha.Escolher(Atividade('07', 'III', False), False, 55,
    LinhaAliquotasSimples.NullInstance);

  AssertEscolha(Escolha, '', talUnassigned, rgaDocumento, '', '', '');
  Assert.AreEqual(Ord(mraAtividadeInadmissivelNoDocumento),
    Ord(Escolha.Motivo));
end;

procedure TTestEscolhaParAliquotasService.
  DeveRetornarSemAliquotaQuandoAtividadeNaoTributada;
var
  Escolha: EscolhaParAliquotas;
begin
  Escolha := FEscolha.Escolher(Atividade('90', '', False), True, 55,
    LinhaAliquotasSimples.NullInstance);

  AssertEscolha(Escolha, '', talSemAliquota, rgaAtividadeNaoTributada, '0',
    '0', '');
  Assert.AreEqual(Ord(mraAtividadeSemAnexo), Ord(Escolha.Motivo));
end;

procedure TTestEscolhaParAliquotasService.DeveEscolherParUnicoDosAnexosIeII;
var
  Escolha: EscolhaParAliquotas;
  LinhaAliquotas: LinhaAliquotasSimples;
begin
  LinhaAliquotas := Linha(AnexoPresente('1.1612', '0.0129'),
    AnexoPresente('1.1184', '0.0121'));

  Escolha := FEscolha.Escolher(Atividade('01', 'I', False), True, 55,
    LinhaAliquotas);
  AssertEscolha(Escolha, 'I', talParUnico, rgaAnexoSemIss, '1.1612', '0.0129',
    'anexoI');
  Assert.AreEqual(Ord(mraResolvida), Ord(Escolha.Motivo));

  Escolha := FEscolha.Escolher(Atividade('03', 'II', False), True, 55,
    LinhaAliquotas);
  AssertEscolha(Escolha, 'II', talParUnico, rgaAnexoSemIss, '1.1184',
    '0.0121', 'anexoII');
  Assert.AreEqual(Ord(mraResolvida), Ord(Escolha.Motivo));
end;

procedure TTestEscolhaParAliquotasService.
  DeveInformarAnexoSemAliquotaQuandoParAusenteNaLinha;
var
  Escolha: EscolhaParAliquotas;
  LinhaAliquotas: LinhaAliquotasSimples;
begin
  LinhaAliquotas := Linha(AliquotasAnexoSimples.NullInstance,
    AliquotasAnexoSimples.NullInstance);
  Escolha := FEscolha.Escolher(Atividade('01', 'I', False), True, 55,
    LinhaAliquotas);
  AssertEscolha(Escolha, 'I', talParUnico, rgaAnexoSemIss, '', '', 'anexoI');
  Assert.AreEqual(Ord(mraAnexoSemAliquota), Ord(Escolha.Motivo));

  LinhaAliquotas := Linha(AnexoPresente('1.1612', ''), AnexoPresente('', ''));
  Escolha := FEscolha.Escolher(Atividade('01', 'I', False), True, 55,
    LinhaAliquotas);
  AssertEscolha(Escolha, 'I', talParUnico, rgaAnexoSemIss, '1.1612', '',
    'anexoI');
  Assert.AreEqual(Ord(mraResolvida), Ord(Escolha.Motivo));
end;

procedure TTestEscolhaParAliquotasService.
  DeveRecusarAnexosComIssEFatorRForaDoRecorte;
var
  Recusou: Boolean;
  Mensagem: string;
begin
  Recusou := False;
  Mensagem := '';
  try
    FEscolha.Escolher(Atividade('05', 'III', False), True, 55,
      LinhaAliquotasSimples.NullInstance);
  except
    on E: ESimplesNacionalForaDoRecorte do
    begin
      Recusou := True;
      Mensagem := E.Message;
    end;
  end;
  Assert.IsTrue(Recusou, 'anexo III deve levantar ESimplesNacionalForaDoRecorte');
  Assert.AreEqual(
    'O anexo III da atividade 05 (tpDoc 55) está fora do recorte do ' +
    'cálculo do Simples Nacional.', Mensagem);

  Recusou := False;
  Mensagem := '';
  try
    FEscolha.Escolher(Atividade('09', 'V', True), True, 65,
      LinhaAliquotasSimples.NullInstance);
  except
    on E: ESimplesNacionalForaDoRecorte do
    begin
      Recusou := True;
      Mensagem := E.Message;
    end;
  end;
  Assert.IsTrue(Recusou, 'fator r deve levantar ESimplesNacionalForaDoRecorte');
  Assert.AreEqual(
    'A atividade 09 (anexo V) do tpDoc 65 depende do fator "r", que está ' +
    'fora do recorte do cálculo do Simples Nacional.', Mensagem);
end;

procedure TTestEscolhaParAliquotasService.
  DeveRecusarAtividadeApenasComAnexoComFatorR;
var
  AtividadeSemAnexo: AtividadeSimplesNacional;
  Recusou: Boolean;
  Mensagem: string;
begin
  AtividadeSemAnexo := AtividadeSimplesNacional.Create(1,
    StringNullable.Create('09'), 'descrição', StringNullable.NullInstance,
    StringNullable.Create('III'), False, EncodeDate(2027, 1, 1),
    DateNullable.NullInstance);

  Recusou := False;
  Mensagem := '';
  try
    FEscolha.Escolher(AtividadeSemAnexo, True, 55,
      LinhaAliquotasSimples.NullInstance);
  except
    on E: ESimplesNacionalForaDoRecorte do
    begin
      Recusou := True;
      Mensagem := E.Message;
    end;
  end;
  Assert.IsTrue(Recusou,
    'anexo com fator R sem anexo sem fator R deve levantar ' +
    'ESimplesNacionalForaDoRecorte');
  Assert.AreEqual(
    'A atividade 09 (anexo ) do tpDoc 55 depende do fator "r", que está ' +
    'fora do recorte do cálculo do Simples Nacional.', Mensagem);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestEscolhaParAliquotasService);

end.
