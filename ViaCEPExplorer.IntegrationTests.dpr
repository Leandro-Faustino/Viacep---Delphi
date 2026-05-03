program ViaCEPExplorer.IntegrationTests;

{$APPTYPE CONSOLE}

uses
  DUnitX.Loggers.Console,
  DUnitX.TestFramework,
  DUnitX.TestRunner,
  FireDAC.Phys.FB,
  FireDAC.Phys.FBDef,
  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait,
  ViaCEP.Tests.Infra.FirebirdFixture in 'tests\ViaCEP.Tests.Infra.FirebirdFixture.pas',
  ViaCEP.Tests.Integration.Repository in 'tests\ViaCEP.Tests.Integration.Repository.pas';

var
  LRunner: ITestRunner;
  LResults: IRunResults;
begin
  TDUnitX.CheckCommandLine;
  LRunner := TDUnitX.CreateRunner;
  LRunner.UseRTTI := True;
  LRunner.AddLogger(TDUnitXConsoleLogger.Create(True));
  LResults := LRunner.Execute;
  if not LResults.AllPassed then
    System.ExitCode := 1;
end.
