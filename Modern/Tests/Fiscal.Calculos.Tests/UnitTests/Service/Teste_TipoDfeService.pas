unit Teste_TipoDfeService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  TipoDfeEtdUnit,
  TipoDfeServiceUnit,
  ITipoDfeRepositoryUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  EValidacaoRTCUnit;

const
  MSG_REG_028 =
    'Tipo de documento fiscal (tpDoc) de código 99 não encontrado ou fora de vigência na data 2026-01-15';
  MSG_REG_038 =
    'Tipo de documento fiscal (tpDoc) de código 77 (NFS) não possui tratamento implementado na calculadora';

type
  TFakeTipoDfeRepository = class(ITipoDfeRepository)
  private
    FResultado: TipoDfeEtd;
  public
    Chamadas: Integer;
    constructor Create(const AResultado: TipoDfeEtd);
    function BuscarPorTipo(Tipo: Integer; Data: TDate): TipoDfeEtd; override;
    function BuscarPorId(Id: Integer): TipoDfeEtd; override;
  end;

  [TestFixture]
  TTeste_TipoDfeService = class
  public
    [Test]
    procedure teste_BuscarPorTipo_Nulo_DevolveNullInstance;
    [Test]
    procedure teste_BuscarPorTipo_NaoEncontrado_LancaReg028ComData;
    [Test]
    procedure teste_BuscarPorTipo_NaoTratado_LancaReg038ComSigla;
    [Test]
    procedure teste_BuscarPorTipo_Tratado_DevolveEntidade;
  end;

implementation

function CriarTipoDfe(const ATipo: Integer; const ASigla: string;
  APossuiTratamento: Boolean): TipoDfeEtd;
begin
  Result := TipoDfeEtd.CreateEtd(
    1,
    IntegerNullable.Create(ATipo),
    ASigla,
    'Descricao do tipo',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(),
    False,
    APossuiTratamento
  );
end;

{ TFakeTipoDfeRepository }

constructor TFakeTipoDfeRepository.Create(const AResultado: TipoDfeEtd);
begin
  inherited Create(nil);
  FResultado := AResultado;
end;

function TFakeTipoDfeRepository.BuscarPorTipo(Tipo: Integer; Data: TDate): TipoDfeEtd;
begin
  Inc(Chamadas);
  Result := FResultado;
end;

function TFakeTipoDfeRepository.BuscarPorId(Id: Integer): TipoDfeEtd;
begin
  Inc(Chamadas);
  Result := FResultado;
end;

{ TTeste_TipoDfeService }

procedure TTeste_TipoDfeService.teste_BuscarPorTipo_Nulo_DevolveNullInstance;
var
  repositorio: TFakeTipoDfeRepository;
  servico: ITipoDfeService;
  resultado: TipoDfeEtd;
begin
  repositorio := TFakeTipoDfeRepository.Create(CriarTipoDfe(55, 'NFE', True));
  servico := TipoDfeService.Create(repositorio);
  try
    resultado := servico.BuscarPorTipo(IntegerNullable.NullInstance(), EncodeDate(2026, 1, 15));

    Assert.IsTrue(resultado.IsNull(), 'tpDoc nulo deve devolver NullInstance');
    Assert.AreEqual(0, repositorio.Chamadas, 'tpDoc nulo nao deve consultar o repositorio');
  finally
    servico := nil;
    repositorio.Free();
  end;
end;

procedure TTeste_TipoDfeService.teste_BuscarPorTipo_NaoEncontrado_LancaReg028ComData;
var
  repositorio: TFakeTipoDfeRepository;
  servico: ITipoDfeService;
  codigo, mensagem: string;
begin
  repositorio := TFakeTipoDfeRepository.Create(TipoDfeEtd.NullInstance());
  servico := TipoDfeService.Create(repositorio);
  try
    try
      servico.BuscarPorTipo(IntegerNullable.Create(99), EncodeDate(2026, 1, 15));
      Assert.Fail('tipo nao encontrado deveria lancar EValidacaoRTC');
    except
      on E: EValidacaoRTC do
        begin
          codigo := E.Codigo;
          mensagem := E.Message;
        end;
    end;

    Assert.AreEqual('REG-028', codigo);
    Assert.AreEqual(MSG_REG_028, mensagem);
  finally
    servico := nil;
    repositorio.Free();
  end;
end;

procedure TTeste_TipoDfeService.teste_BuscarPorTipo_NaoTratado_LancaReg038ComSigla;
var
  repositorio: TFakeTipoDfeRepository;
  servico: ITipoDfeService;
  codigo, mensagem: string;
begin
  repositorio := TFakeTipoDfeRepository.Create(CriarTipoDfe(77, 'NFS', False));
  servico := TipoDfeService.Create(repositorio);
  try
    try
      servico.BuscarPorTipo(IntegerNullable.Create(77), EncodeDate(2026, 1, 15));
      Assert.Fail('tipo nao tratado deveria lancar EValidacaoRTC');
    except
      on E: EValidacaoRTC do
        begin
          codigo := E.Codigo;
          mensagem := E.Message;
        end;
    end;

    Assert.AreEqual('REG-038', codigo);
    Assert.AreEqual(MSG_REG_038, mensagem);
  finally
    servico := nil;
    repositorio.Free();
  end;
end;

procedure TTeste_TipoDfeService.teste_BuscarPorTipo_Tratado_DevolveEntidade;
var
  repositorio: TFakeTipoDfeRepository;
  servico: ITipoDfeService;
  resultado: TipoDfeEtd;
begin
  repositorio := TFakeTipoDfeRepository.Create(CriarTipoDfe(55, 'NFE', True));
  servico := TipoDfeService.Create(repositorio);
  try
    resultado := servico.BuscarPorTipo(IntegerNullable.Create(55), EncodeDate(2026, 1, 15));

    Assert.IsFalse(resultado.IsNull(), 'tipo tratado deve ser devolvido');
    Assert.AreEqual(55, resultado.Tipo.Value);
    Assert.AreEqual('NFE', resultado.Sigla);
    Assert.AreEqual(1, repositorio.Chamadas);
  finally
    servico := nil;
    repositorio.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_TipoDfeService);

end.