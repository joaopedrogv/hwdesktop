unit OperacaoFiscalIsMetadataUnit;

interface

uses
  EntityMetadataUnit;

type
  TOperacaoFiscalIsMetadata = class
  public
    class function GetMetadata: EntityMetadata; static;
  end;

implementation

{ TOperacaoFiscalIsMetadata }

class function TOperacaoFiscalIsMetadata.GetMetadata: EntityMetadata;
begin
  Result := EntityMetadata.Create('Operação Fiscal de Imposto Seletivo', 'OP_FISCAIS_IS');

  Result.RegisterField('Id', 'ID', 'ID');
  Result.RegisterField('OperacaoInternaId', 'OP_INTERNA_ID', 'Operação Interna');
  Result.RegisterField('RegraFiscalId', 'REGRA_FISCAL_ID', 'Regra Fiscal');
  Result.RegisterField('GrupoFiscalId', 'GRUPO_FISCAL_ID', 'Grupo Fiscal');
  Result.RegisterField('InicioVigencia', 'DATA_INI_VIGENCIA', 'Início da vigência');
  Result.RegisterField('FimVigencia', 'DATA_FIM_VIGENCIA', 'Fim da vigência');
  Result.RegisterField('DataCadastro', 'DATA_CADASTRO', 'Data de cadastro');
  Result.RegisterField('DataAlteracao', 'DATA_ALTERACAO', 'Data de alteração');
  Result.RegisterField('Ativo', 'ATIVO', 'Ativo');

  Result.RegisterAttributeOnly('EmpresasId', 'Empresas');
  Result.RegisterAttributeOnly('Condicoes', 'Condições de aplicabilidade');
end;

end.
