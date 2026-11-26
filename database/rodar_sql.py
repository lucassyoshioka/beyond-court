"""
Roda os arquivos SQL de uma camada (silver ou gold) no banco DuckDB.

Uso:
    .\\.venv\\Scripts\\python.exe database\\rodar_sql.py silver

Regra dos arquivos:
  - ficam em sql/<camada>/ e têm nome "NN_tabela.sql" (ex.: 01_faculdades.sql);
  - rodam em ordem pelo número NN (assim uma tabela pode usar outra criada antes);
  - cada arquivo cria a tabela <camada>.<tabela> (ex.: silver.faculdades).

Cada arquivo roda dentro de uma "transação": se der erro no meio,
nada daquele arquivo é gravado e o banco continua como estava.
"""

import sys
from pathlib import Path

import duckdb

PASTA_DO_PROJETO = Path(__file__).resolve().parent.parent
ARQUIVO_DO_BANCO = PASTA_DO_PROJETO / "data" / "beyond_court.duckdb"


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ("silver", "gold"):
        print("Uso: python database\\rodar_sql.py silver   (ou gold)")
        sys.exit(1)
    camada = sys.argv[1]
    arquivos = sorted((PASTA_DO_PROJETO / "sql" / camada).glob("[0-9][0-9]_*.sql"))
    if not arquivos:
        print(f"Nenhum arquivo SQL em sql/{camada}/")
        return

    with duckdb.connect(str(ARQUIVO_DO_BANCO)) as banco:
        banco.execute(f"CREATE SCHEMA IF NOT EXISTS {camada}")
        for arquivo in arquivos:
            tabela = arquivo.stem.split("_", 1)[1]  # "01_faculdades" -> "faculdades"
            print(f"{arquivo.name} -> {camada}.{tabela}")
            banco.execute("BEGIN TRANSACTION")
            try:
                banco.execute(arquivo.read_text(encoding="utf-8"))
                banco.execute("COMMIT")
            except Exception:
                banco.execute("ROLLBACK")
                print(f"  ERRO em {arquivo.name}. Nada deste arquivo foi gravado.")
                raise
            linhas = banco.execute(f"SELECT count(*) FROM {camada}.{tabela}").fetchone()[0]
            print(f"  {linhas:,} linhas")

    print("\nPronto!")


if __name__ == "__main__":
    main()
