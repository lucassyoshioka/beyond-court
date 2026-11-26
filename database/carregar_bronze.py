"""
Carrega os arquivos baixados (pasta data/bronze) para dentro do banco DuckDB.

O banco é um único arquivo: data/beyond_court.duckdb
Dentro dele, cada camada é um "schema" (uma gaveta de tabelas):
  bronze -> cópia fiel dos arquivos, tudo como texto
  silver -> (próximas etapas) dados limpos
  gold   -> (próximas etapas) modelo estrela para o Power BI

Fontes carregadas: College Scorecard, EADA, NCAA, NCAA por país (Wayback), INEP e IBGE.
"""

import csv
import json
import tempfile
from itertools import chain
from pathlib import Path

import duckdb

import planilhas_ncaa

PASTA_DO_PROJETO = Path(__file__).resolve().parent.parent
PASTA_DADOS = PASTA_DO_PROJETO / "data"
ARQUIVO_DO_BANCO = PASTA_DADOS / "beyond_court.duckdb"


def versao_mais_recente(pasta_fonte):
    """Cada download fica numa pasta com a data (ex.: 2026-11-02). Pega a maior."""
    versoes = sorted(p for p in pasta_fonte.iterdir() if p.is_dir())
    if not versoes:
        raise RuntimeError(f"Nenhum download encontrado em {pasta_fonte}")
    return versoes[-1]


def carregar_college_scorecard(banco):
    pasta = versao_mais_recente(PASTA_DADOS / "bronze" / "college_scorecard")
    csv = pasta / "Most-Recent-Cohorts-Institution.csv"
    print(f"Carregando {csv.name} (versão {pasta.name})...")

    # all_varchar = true  -> tudo entra como texto, sem adivinhar tipos
    # _versao e _carregado_em -> colunas extras para saber de onde veio o dado
    banco.execute(
        """
        CREATE OR REPLACE TABLE bronze.college_scorecard AS
        SELECT
            *,
            ? AS _versao,
            current_timestamp AS _carregado_em
        FROM read_csv(?, all_varchar = true, header = true)
        """,
        [pasta.name, str(csv)],
    )

    linhas = banco.execute("SELECT count(*) FROM bronze.college_scorecard").fetchone()[0]
    print(f"  bronze.college_scorecard: {linhas:,} linhas")


def carregar_eada(banco):
    pasta = versao_mais_recente(PASTA_DADOS / "bronze" / "eada")
    print(f"Carregando EADA (ano letivo {pasta.name})...")

    # A EADA vem em Excel. A extensão "excel" do DuckDB sabe ler .xlsx.
    banco.execute("INSTALL excel")
    banco.execute("LOAD excel")

    # schools.xlsx   -> uma linha por esporte por faculdade
    # instLevel.xlsx -> uma linha por faculdade (bolsa atlética, recrutamento)
    tabelas = {
        "eada_esportes": "schools.xlsx",
        "eada_instituicoes": "instLevel.xlsx",
    }
    for tabela, arquivo in tabelas.items():
        banco.execute(
            f"""
            CREATE OR REPLACE TABLE bronze.{tabela} AS
            SELECT
                *,
                ? AS _versao,
                current_timestamp AS _carregado_em
            FROM read_xlsx(?, all_varchar = true, header = true)
            """,
            [pasta.name, str(pasta / arquivo)],
        )
        linhas = banco.execute(f"SELECT count(*) FROM bronze.{tabela}").fetchone()[0]
        print(f"  bronze.{tabela}: {linhas:,} linhas")


def gravar_tabela(banco, tabela, colunas, linhas, versao):
    """
    Grava linhas que vieram do Python numa tabela da bronze.
    Escreve um CSV temporário e manda o DuckDB ler (bem mais rápido que inserir uma a uma).
    """
    with tempfile.TemporaryDirectory() as pasta_tmp:
        caminho = Path(pasta_tmp) / "dados.csv"
        with open(caminho, "w", newline="", encoding="utf-8") as f:
            escritor = csv.writer(f)
            escritor.writerow(colunas)
            escritor.writerows(linhas)
        banco.execute(
            f"""
            CREATE OR REPLACE TABLE bronze.{tabela} AS
            SELECT *, ? AS _versao, current_timestamp AS _carregado_em
            FROM read_csv(?, all_varchar = true, header = true)
            """,
            [versao, str(caminho)],
        )
    total = banco.execute(f"SELECT count(*) FROM bronze.{tabela}").fetchone()[0]
    print(f"  bronze.{tabela}: {total:,} linhas")


def carregar_ncaa(banco):
    pasta = versao_mais_recente(PASTA_DADOS / "bronze" / "ncaa_participacao")
    print(f"Carregando NCAA participação (versão {pasta.name})...")
    gravar_tabela(
        banco,
        "ncaa_times_participantes",
        ["ano_letivo", "categoria", "esporte", "genero", "metrica", "divisao", "valor"],
        planilhas_ncaa.times_e_participantes(
            pasta / "RES_SportsSponsorshipParticipationRatesReport.xlsx"
        ),
        pasta.name,
    )
    gravar_tabela(
        banco,
        "ncaa_times_criados_encerrados",
        ["divisao", "ano_letivo", "categoria", "esporte", "genero", "movimento", "valor"],
        planilhas_ncaa.times_criados_encerrados(pasta / "RES_AddedDroppedReport.xlsx"),
        pasta.name,
    )

    pasta = versao_mais_recente(PASTA_DADOS / "bronze" / "ncaa_demografia")
    print(f"Carregando NCAA demografia (versão {pasta.name})...")
    gravar_tabela(
        banco,
        "ncaa_demografia",
        ["divisao", "esporte", "grupo", "funcao", "raca_etnia", "ano", "genero", "valor"],
        planilhas_ncaa.demografia(pasta / "RES_DemographicsSpreadsheetSport.xlsx"),
        pasta.name,
    )


def carregar_ncaa_pais(banco):
    # As duas versões (2022 e 2023) entram juntas; a coluna versao_planilha diz de qual veio.
    # Qual versão usar em cada ano é decidido na silver.
    pastas = sorted(
        p for p in (PASTA_DADOS / "bronze" / "ncaa_pais").iterdir()
        if (p / "_metadados.json").exists()
    )
    print(f"Carregando NCAA por país (versões {', '.join(p.name for p in pastas)})...")
    arquivo = "DIandDII-SACountryofOriginData.xlsx"

    gravar_tabela(
        banco,
        "ncaa_pais_esporte",
        ["versao_planilha", "divisao", "ano", "esporte", "pais", "valor"],
        chain.from_iterable(
            planilhas_ncaa.pais_por_esporte(p / arquivo, p.name) for p in pastas
        ),
        "wayback",
    )
    gravar_tabela(
        banco,
        "ncaa_pais_totais",
        ["versao_planilha", "divisao", "pais", "ano", "valor"],
        chain.from_iterable(
            planilhas_ncaa.pais_totais(p / arquivo, p.name) for p in pastas
        ),
        "wayback",
    )


def carregar_inep(banco):
    pasta = versao_mais_recente(PASTA_DADOS / "bronze" / "inep_censo_escolar")
    print(f"Carregando INEP Censo Escolar {pasta.name}...")

    # Os CSVs do INEP usam ";" como separador e a codificação latin-1
    # (se lidos como UTF-8, "São Paulo" viraria "S�o Paulo").
    tabelas = {
        "inep_escolas": "Tabela_Escola_*.csv",
        "inep_matriculas": "Tabela_Matricula_*.csv",
    }
    for tabela, padrao in tabelas.items():
        csv_ = next(pasta.rglob(padrao))
        banco.execute(
            f"""
            CREATE OR REPLACE TABLE bronze.{tabela} AS
            SELECT *, ? AS _versao, current_timestamp AS _carregado_em
            FROM read_csv(?, delim = ';', encoding = 'latin-1',
                          all_varchar = true, header = true)
            """,
            [pasta.name, str(csv_)],
        )
        linhas = banco.execute(f"SELECT count(*) FROM bronze.{tabela}").fetchone()[0]
        print(f"  bronze.{tabela}: {linhas:,} linhas")


def linhas_api_ibge(caminho_json):
    """
    Achata a resposta da API do IBGE (variável -> resultados -> séries -> município)
    em uma linha por variável, município e período. Os valores continuam como texto
    (o IBGE usa "-" ou "..." quando não há dado).
    """
    dados = json.loads(caminho_json.read_text(encoding="utf-8"))
    for variavel in dados:
        for resultado in variavel["resultados"]:
            for serie in resultado["series"]:
                local = serie["localidade"]
                for periodo, valor in serie["serie"].items():
                    yield (
                        variavel["id"], variavel["variavel"], variavel["unidade"],
                        local["id"], local["nome"], periodo, valor,
                    )


def carregar_ibge(banco):
    colunas = ["variavel_id", "variavel", "unidade", "municipio_id", "municipio", "periodo", "valor"]
    conjuntos = {
        "ibge_renda": "renda_per_capita.json",
        "ibge_populacao": "populacao_estimada.json",
    }
    for tabela, arquivo in conjuntos.items():
        pasta = versao_mais_recente(PASTA_DADOS / "bronze" / tabela)
        print(f"Carregando {tabela} (versão {pasta.name})...")
        gravar_tabela(banco, tabela, colunas, linhas_api_ibge(pasta / arquivo), pasta.name)


def main():
    # connect() abre o arquivo do banco; se ele não existir, é criado
    with duckdb.connect(str(ARQUIVO_DO_BANCO)) as banco:
        for camada in ("bronze", "silver", "gold"):
            banco.execute(f"CREATE SCHEMA IF NOT EXISTS {camada}")
        carregar_college_scorecard(banco)
        carregar_eada(banco)
        carregar_ncaa(banco)
        carregar_ncaa_pais(banco)
        carregar_inep(banco)
        carregar_ibge(banco)

    print(f"\nPronto! Banco salvo em: {ARQUIVO_DO_BANCO}")


if __name__ == "__main__":
    main()
