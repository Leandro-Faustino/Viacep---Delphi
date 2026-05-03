program ViaCEPExplorer.Tests;

{$APPTYPE CONSOLE}

uses
  DUnitX.Loggers.Console,
  DUnitX.TestFramework,
  DUnitX.TestRunner,
  ViaCEP.Tests.Validators in 'tests\ViaCEP.Tests.Validators.pas',
  ViaCEP.Tests.JsonMapper in 'tests\ViaCEP.Tests.JsonMapper.pas',
  ViaCEP.Tests.ConsultaCEP in 'tests\ViaCEP.Tests.ConsultaCEP.pas',
  ViaCEP.Tests.Repository in 'tests\ViaCEP.Tests.Repository.pas',
  ViaCEV.Tests.ExportacaoCSV in 'tests\ViaCEV.Tests.ExportacaoCSV.pas';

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
