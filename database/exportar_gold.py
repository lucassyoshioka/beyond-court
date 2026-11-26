"""
Exporta as tabelas da camada gold para arquivos Parquet, que o Power BI lê
sem precisar instalar nenhum driver.

Uso:
    .\\.venv\\Scripts\\python.exe database\\exportar_gold.py

Resultado: data/powerbi/<tabela>.parquet  (ex.: data/powerbi/dim_esporte.parquet)

Parquet é um formato de arquivo de dados compacto e rápido, que guarda
o tipo de cada coluna (número, texto, sim/não), então o Power BI não
precisa adivinhar nada.
"""

from pathlib import Path

import duckdb

PASTA_DO_PROJETO = Path(__file__).resolve().parent.parent
ARQUIVO_DO_BANCO = PASTA_DO_PROJETO / "data" / "beyond_court.duckdb"
PASTA_SAIDA = PASTA_DO_PROJETO / "data" / "powerbi"


def main():
    PASTA_SAIDA.mkdir(parents=True, exist_ok=True)

    with duckdb.connect(str(ARQUIVO_DO_BANCO), read_only=True) as banco:
        tabelas = [
            linha[0]
            for linha in banco.execute(
                "SELECT table_name FROM information_schema.tables "
                "WHERE table_schema = 'gold' ORDER BY table_name"
            ).fetchall()
        ]
        if not tabelas:
            print("A camada gold está vazia. Rode antes: database\\rodar_sql.py gold")
            return

        for tabela in tabelas:
            destino = PASTA_SAIDA / f"{tabela}.parquet"
            banco.execute(
                f"COPY gold.{tabela} TO '{destino.as_posix()}' (FORMAT parquet)"
            )
            linhas = banco.execute(f"SELECT count(*) FROM gold.{tabela}").fetchall()[0][0]
            print(f"  {destino.name:34} {linhas:>8,} linhas")

    print(f"\nPronto! Arquivos em: {PASTA_SAIDA}")


if __name__ == "__main__":
    main()
