program ViaCEPExplorer;

{$STRONGLINKTYPES ON}

uses
  Vcl.Forms,
  FireDAC.Phys.FB,
  FireDAC.Phys.FBDef,
  FireDAC.Stan.Async,
  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait,
  Spring.Container,
  ViaCEP.Composition.Registration in 'src\composition\ViaCEP.Composition.Registration.pas',
  ViaCEP.Domain.Attributes in 'src\domain\ViaCEP.Domain.Attributes.pas',
  ViaCEP.Domain.Entities in 'src\domain\ViaCEP.Domain.Entities.pas',
  ViaCEP.Domain.Interfaces in 'src\domain\ViaCEP.Domain.Interfaces.pas',
  ViaCEP.Domain.Validators in 'src\domain\ViaCEP.Domain.Validators.pas',
  ViaCEP.App.ConsultaCEP in 'src\application\ViaCEP.App.ConsultaCEP.pas',
  ViaCEP.App.ExportacaoCSV in 'src\application\ViaCEP.App.ExportacaoCSV.pas',
  ViaCEP.Infra.HttpGateway in 'src\infrastructure\ViaCEP.Infra.HttpGateway.pas',
  ViaCEP.Infra.BrasilApiGateway in 'src\infrastructure\ViaCEP.Infra.BrasilApiGateway.pas',
  ViaCEP.Infra.FallbackGateway in 'src\infrastructure\ViaCEP.Infra.FallbackGateway.pas',
  ViaCEP.Infra.Repository in 'src\infrastructure\ViaCEP.Infra.Repository.pas',
  ViaCEP.Infra.JsonMapper in 'src\infrastructure\ViaCEP.Infra.JsonMapper.pas',
  ViaCEP.View.Main in 'src\presentation\ViaCEP.View.Main.pas',
  ViaCEP.View.Historico in 'src\presentation\ViaCEP.View.Historico.pas';

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  RegisterAll(GlobalContainer);
  GlobalContainer.Build;
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.
