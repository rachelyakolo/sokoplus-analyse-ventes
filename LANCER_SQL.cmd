@echo off
cd /d "%~dp0"
powershell -NoProfile -Command "$env:PGCLIENTENCODING='UTF8'; [Console]::OutputEncoding=[Text.Encoding]::UTF8; $env:PGPASSWORD=(New-Object Net.NetworkCredential('', (Read-Host 'Mot de passe' -AsSecureString))).Password; & 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -w -U postgres -h localhost -d sokoplus -X -P pager=off -v ON_ERROR_STOP=1 -f 02_sql/03_explorer_qualite.sql -f 02_sql/04_nettoyer_et_modeliser.sql -f 02_sql/05_controles_qualite.sql -f 02_sql/06_analyses_metier.sql -f 02_sql/07_vues_powerbi.sql 2>&1 | ForEach-Object { [string]$_ } | Out-File -Encoding utf8 resultats_sql.txt; exit $LASTEXITCODE"
if errorlevel 1 (echo ERREUR : reviens dans la conversation et ecris erreur) else (echo REUSSI : reviens dans la conversation et ecris reussi)
pause
