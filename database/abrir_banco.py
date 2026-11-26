"""
Abre a interface visual do DuckDB no navegador para explorar o banco.

- Na primeira vez, baixa a extensão "ui" do site oficial do DuckDB.
- O banco é aberto em modo SOMENTE LEITURA: dá para consultar, mas não alterar.
- A interface fica em http://localhost:4213
- Para fechar, aperte Ctrl+C neste terminal.

Atenção: enquanto a interface estiver aberta, os scripts que gravam no banco
(como carregar_bronze.py) não conseguem rodar. Feche a interface antes.
"""

import time
from pathlib import Path

import duckdb

ARQUIVO_DO_BANCO = Path(__file__).resolve().parent.parent / "data" / "beyond_court.duckdb"


def main():
    # A interface precisa de um banco onde possa gravar as anotações dela,
    # então ela roda num banco temporário (em memória) e o nosso banco é
    # "anexado" a ele como somente leitura, com o nome beyond_court.
    banco = duckdb.connect()
    banco.execute(f"ATTACH '{ARQUIVO_DO_BANCO.as_posix()}' AS beyond_court (READ_ONLY)")
    banco.execute("USE beyond_court")

    banco.execute("INSTALL ui")      # baixa a extensão (só na primeira vez)
    banco.execute("LOAD ui")         # ativa a extensão
    banco.execute("CALL start_ui()")  # abre o navegador

    print("Interface aberta em http://localhost:4213")
    print("Aperte Ctrl+C para fechar.")
    try:
        while True:          # mantém o programa vivo enquanto você usa
            time.sleep(1)
    except KeyboardInterrupt:
        print("\nFechando...")
    finally:
        banco.close()


if __name__ == "__main__":
    main()
