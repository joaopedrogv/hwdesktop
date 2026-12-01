unit RemoverOperacaoFiscalIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IDataBaseConnectionUnit,
  IOperacoesFiscaisIsRepositoryUnit,
  OperacaoFiscalIsEtdUnit;

type
  RemoverOperacaoFiscalIsUseCase = class(BaseUseCase)
  private
    FOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
  public
    constructor Create(AConnection: IDataBaseConnection;
      AOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository);

    procedure Executar(const Id: string);
  end;

implementation

uses
  SysUtils, EValidacaoNegocioUnit, StatusRegistroEnumUnit, ITransactionUnit;

{ RemoverOperacaoFiscalIsUseCase }

constructor RemoverOperacaoFiscalIsUseCase.Create(AConnection: IDataBaseConnection;
  AOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository);
begin
  inherited Create(AConnection);
  FOperacoesFiscaisIsRepo := AOperacoesFiscaisIsRepo;
end;

procedure RemoverOperacaoFiscalIsUseCase.Executar(const Id: string);
var
  itemDb, removido: OperacaoFiscalIsEtd;
  transacao: ITransaction;
begin
  itemDb := nil;
  removido := nil;

  // A transacao cobre a leitura previa e a remocao logica gravada pelo Put.
  transacao := FConnection.BeginTransaction();
  try
    try
      itemDb := FOperacoesFiscaisIsRepo.GetById(Id);

      if itemDb = nil then
        raise EValidacaoNegocio.Create('Registro não encontrado');

      if itemDb.Ativo = saLixeira then
        raise EValidacaoNegocio.Create('Registro já se encontra na Lixeira');

      itemDb.Ativo := saLixeira;

      removido := FOperacoesFiscaisIsRepo.Put(itemDb);

      transacao.Commit();
    except
      on E: Exception do
      begin
        transacao.Rollback();
        raise;
      end;
    end;
  finally
    if removido <> itemDb then
      removido.Free;
    itemDb.Free;
    transacao.FreeTransaction();
  end;
end;

end.
