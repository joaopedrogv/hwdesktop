unit IOperacoesFiscaisIsRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  TipoComunsUnit,
  OperacaoFiscalIsEtdUnit;

type
  IOperacoesFiscaisIsRepository = class(BaseRepository)
  public
    function Post(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd; virtual; abstract;
    function Put(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd; virtual; abstract;
    function GetById(const Id: string): OperacaoFiscalIsEtd; virtual; abstract;
    function GetByOpInternaGrupoFiscal(
      const OpInternaId, GrupoFiscalId: string;
      EmpresaId: Integer;
      Data: TDate
    ): OperacaoFiscalIsEtdList; virtual; abstract;
  end;

implementation

end.
