@echo off
REM Instala as bibliotecas e executa o notebook de analise, salvando os resultados nele.
cd /d "%~dp0.."
echo Instalando bibliotecas e executando o notebook. Isso pode levar alguns minutos...
".venv\Scripts\python.exe" -m pip install -r requirements.txt > data\log_notebook.txt 2>&1
".venv\Scripts\python.exe" -m nbconvert --to notebook --execute --inplace notebooks\01_analise_exploratoria.ipynb >> data\log_notebook.txt 2>&1
if errorlevel 1 (echo ERRO ao executar o notebook. Avise o Claude.) else (echo Notebook executado com sucesso!)
".venv\Scripts\python.exe" -m pip freeze >> data\log_notebook.txt 2>&1
pause
