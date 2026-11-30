unit RemoverRegraFiscalIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IDataBaseConnectionUnit,
  IRegrasFiscaisIsRepositoryUnit,
  RegraFiscalIsEtdUnit;

type
  RemoverRegraFiscalIsUseCase = class(BaseUseCase)
  private
    FRegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
  public
    constructor Create(AConnection: IDataBaseConnection;
      ARegrasFiscaisIsRepo: IRegrasFiscaisIsRepository);

    procedure Executar(const Id: string);
  end;

implementation

uses
  SysUtils, EValidacaoNegocioUnit, StatusRegistroEnumUnit, ITransactionUnit;

{ RemoverRegraFiscalIsUseCase }

constructor RemoverRegraFiscalIsUseCase.Create(AConnection: IDataBaseConnection;
  ARegrasFiscaisIsRepo: IRegrasFiscaisIsRepository);
begin
  inherited Create(AConnection);
  FRegrasFiscaisIsRepo := ARegrasFiscaisIsRepo;
end;

procedure RemoverRegraFiscalIsUseCase.Executar(const Id: string);
var
  itemDb, removido: RegraFiscalIsEtd;
  transacao: ITransaction;
begin
  itemDb := nil;
  removido := nil;

  // A transacao cobre a leitura previa e a remocao logica gravada pelo Put.
  transacao := FConnection.BeginTransaction();
  try
    try
      itemDb := FRegrasFiscaisIsRepo.GetById(Id);

      if itemDb = nil then
        raise EValidacaoNegocio.Create('Registro não encontrado');

      if itemDb.Ativo = saLixeira then
        raise EValidacaoNegocio.Create('Registro já se encontra na Lixeira');

      itemDb.Ativo := saLixeira;

      removido := FRegrasFiscaisIsRepo.Put(itemDb);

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
