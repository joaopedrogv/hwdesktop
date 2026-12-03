unit AliquotasEfetivasSimplesMetadataUnit;

interface

uses
  EntityMetadataUnit;

type
  TAliquotasEfetivasSimplesMetadata = class
  public
    class function GetMetadata: EntityMetadata; static;
  end;

implementation

{ TAliquotasEfetivasSimplesMetadata }

class function TAliquotasEfetivasSimplesMetadata.GetMetadata: EntityMetadata;
begin
  Result := EntityMetadata.Create('Alíquotas efetivas do Simples Nacional', 'ALIQ_EFETIVAS_SIMPLES');

  // Atributos vinculados

  Result.RegisterField('Id', 'ID', 'ID');
  Result.RegisterField('CodEmpresa', 'COD_EMPRESA', 'Empresa');
  Result.RegisterField('Periodo', 'PERIODO', 'Período');
  Result.RegisterField('FatorR', 'FATOR_R', 'Fator R');
  Result.RegisterField('AnexoI.PCBS', 'ANEXO_I_PCBS', 'Anexo I - CBS (%)');
  Result.RegisterField('AnexoI.PIBS', 'ANEXO_I_PIBS', 'Anexo I - IBS (%)');
  Result.RegisterField('AnexoII.PCBS', 'ANEXO_II_PCBS', 'Anexo II - CBS (%)');
  Result.RegisterField('AnexoII.PIBS', 'ANEXO_II_PIBS', 'Anexo II - IBS (%)');
  Result.RegisterField('AnexoIII.PCBS', 'ANEXO_III_PCBS', 'Anexo III - CBS (%)');
  Result.RegisterField('AnexoIII.PIBS', 'ANEXO_III_PIBS', 'Anexo III - IBS (%)');
  Result.RegisterField('AnexoIIISemRedistribuicao.PCBS', 'ANEXO_III_SR_PCBS',
    'Anexo III sem redistribuição do ISS - CBS (%)');
  Result.RegisterField('AnexoIIISemRedistribuicao.PIBS', 'ANEXO_III_SR_PIBS',
    'Anexo III sem redistribuição do ISS - IBS (%)');
  Result.RegisterField('AnexoIV.PCBS', 'ANEXO_IV_PCBS', 'Anexo IV - CBS (%)');
  Result.RegisterField('AnexoIV.PIBS', 'ANEXO_IV_PIBS', 'Anexo IV - IBS (%)');
  Result.RegisterField('AnexoIVSemRedistribuicao.PCBS', 'ANEXO_IV_SR_PCBS',
    'Anexo IV sem redistribuição do ISS - CBS (%)');
  Result.RegisterField('AnexoIVSemRedistribuicao.PIBS', 'ANEXO_IV_SR_PIBS',
    'Anexo IV sem redistribuição do ISS - IBS (%)');
  Result.RegisterField('AnexoV.PCBS', 'ANEXO_V_PCBS', 'Anexo V - CBS (%)');
  Result.RegisterField('AnexoV.PIBS', 'ANEXO_V_PIBS', 'Anexo V - IBS (%)');
  Result.RegisterField('AnexoVSemRedistribuicao.PCBS', 'ANEXO_V_SR_PCBS',
    'Anexo V sem redistribuição do ISS - CBS (%)');
  Result.RegisterField('AnexoVSemRedistribuicao.PIBS', 'ANEXO_V_SR_PIBS',
    'Anexo V sem redistribuição do ISS - IBS (%)');
  Result.RegisterField('DataCadastro', 'DATA_CADASTRO', 'Data de cadastro');
  Result.RegisterField('DataAlteracao', 'DATA_ALTERACAO', 'Data de alteração');

  // Atributos sem vinculo com a tabela

  // Campos da tabela sem vinculo com a classe
end;

end.
