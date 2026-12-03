unit ExcluirRegimeSimplesUseCaseUnit;

interface

uses
  TipoComunsUnit,
  IDataBaseConnectionUnit,
  ISessionContextUnit,
  IDataAtualProviderUnit,
  IRegimesSimplesRepositoryUnit,
  DateAndTimeNullableUnit,
  RegimeSimplesTypesUnit;

type
  IExcluirRegimeSimplesUseCase = interface
    ['{A5AC73B4-18B0-4086-98B3-5AAC00496AF2}']
    procedure Executar(const AId: string; AInicioVigencia: TDate;
      const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples);
  end;

  ExcluirRegimeSimplesUseCase = class(TInterfacedObject, IExcluirRegimeSimplesUseCase)
  private
    FConnection: IDataBaseConnection;
    FSession: ISessionContext;
    FRegimesRepo: IRegimesSimplesRepository;
    FDataAtual: IDataAtualProvider;
  public
    constructor Create(AConnection: IDataBaseConnection; ASession: ISessionContext;
      ARegimesRepo: IRegimesSimplesRepository; ADataAtual: IDataAtualProvider);

    procedure Executar(const AId: string; AInicioVigencia: TDate;
      const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples);
  end;

implementation

uses
  SysUtils,
  ITransactionUnit,
  EValidacaoNegocioUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesServiceUnit;

function MesmoFimVigencia(const AAtual, AAutorizado: DateNullable): Boolean;
begin
  if AAtual.HasValue <> AAutorizado.HasValue then
    Result := False
  else if not AAtual.HasValue then
    Result := True
  else
    Result := Trunc(AAtual.Value) = Trunc(AAutorizado.Value);
end;

{ ExcluirRegimeSimplesUseCase }

constructor ExcluirRegimeSimplesUseCase.Create(AConnection: IDataBaseConnection;
  ASession: ISessionContext; ARegimesRepo: IRegimesSimplesRepository; ADataAtual: IDataAtualProvider);
begin
  FConnection := AConnection;
  FSession := ASession;
  FRegimesRepo := ARegimesRepo;
  FDataAtual := ADataAtual;
end;

procedure ExcluirRegimeSimplesUseCase.Executar(const AId: string; AInicioVigencia: TDate;
  const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples);
var
  empresaId: Integer;
  empresaTexto: string;
  hoje: TDate;
  vigencia: RegimeSimplesEtd;
  vigencias: RegimeSimplesEtdList;
  existente: RegimeSimplesEtd;
  predecessor: RegimeSimplesEtd;
  temPosterior: Boolean;
  indice: Integer;
  transacao: ITransaction;
begin
  empresaId := FSession.EmpresaId;
  empresaTexto := RegimeSimplesService.TextoEmpresa(empresaId, FSession.EmpresaNome);
  vigencia := nil;

  // A transação cobre a releitura e a checagem de estado anteriores à exclusão.
  transacao := FConnection.BeginTransaction();
  try
    try
      vigencia := FRegimesRepo.ObterPorId(AId, empresaId);

      if vigencia = nil then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência de regime não foi encontrada.');

      // A confirmação e a autorização usam estes dados; a gravação só prossegue se a releitura coincidir.
      if (Trunc(vigencia.InicioVigencia) <> Trunc(AInicioVigencia)) or (vigencia.Regime <> ARegime) or
         not MesmoFimVigencia(vigencia.FimVigencia, AFimVigencia) then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência foi alterada desde a conferência. ' +
          'Consulte o cadastro novamente.');

      // A data acompanha o predicado aplicado pelo próprio DELETE.
      hoje := FDataAtual.Hoje();

      if not RegimeSimplesService.PodeExcluir(vigencia, hoje) then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência ' +
          RegimeSimplesService.DescreverPeriodo(vigencia.InicioVigencia, vigencia.FimVigencia) +
          ' já foi iniciada e não pode ser excluída.');

      if not FRegimesRepo.Excluir(AId, empresaId, hoje, AInicioVigencia, AFimVigencia, ARegime) then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência de regime foi alterada ' +
          'por outra estação ou já foi iniciada e não pode ser excluída. Consulte o cadastro novamente.');

      vigencias := FRegimesRepo.ListarPorEmpresaParaGravacao(empresaId);
      try
        predecessor := nil;
        temPosterior := False;

        for indice := 0 to vigencias.Count - 1 do
        begin
          existente := RegimeSimplesEtd(vigencias[indice]);

          if Trunc(existente.InicioVigencia) > Trunc(vigencia.InicioVigencia) then
            temPosterior := True;

          if existente.FimVigencia.HasValue and
             (Trunc(existente.FimVigencia.Value) = Trunc(vigencia.InicioVigencia) - 1) then
            predecessor := existente;
        end;

        if (predecessor <> nil) and not temPosterior then
          if not FRegimesRepo.LimparFim(predecessor.Id, empresaId) then
            raise EValidacaoNegocio.Create('Empresa ' + empresaTexto +
              ': a vigência anterior foi alterada por outra estação enquanto a exclusão era preparada. ' +
              'Consulte o cadastro novamente.');
      finally
        vigencias.Free();
      end;

      transacao.Commit();
    except
      transacao.Rollback();
      raise;
    end;
  finally
    vigencia.Free();
    transacao.FreeTransaction();
  end;
end;

end.
