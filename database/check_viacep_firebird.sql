CONNECT 'C:\Users\Leand\OneDrive\Documentos\Embarcadero\Studio\Projects\delphi\ViaCEPExplorer\database\viacep.fdb'
USER 'SYSDBA'
PASSWORD 'masterkey';

SHOW TABLES;
SHOW GENERATORS;
SHOW TRIGGERS;

SELECT COUNT(*) AS TOTAL FROM HISTORICO;

QUIT;
