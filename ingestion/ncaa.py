"""
Ingestão das planilhas de pesquisa da NCAA para a camada bronze.

Baixa dois conjuntos de dados:

  ncaa_participacao
    - Sports Sponsorship and Participation: número de times e de atletas
      por esporte, gênero e divisão, desde 2001.
    - Added/Dropped: times criados e encerrados por esporte e ano.

  ncaa_demografia
    - Demographics by Sport: atletas por esporte, divisão, gênero e
      raça/etnia, desde 2012. Tem a categoria "International".

As planilhas não têm data no nome, então a pasta de cada versão recebe a
data em que o arquivo foi modificado no servidor da NCAA.

Resultado: data/bronze/ncaa_participacao/<data>/ e data/bronze/ncaa_demografia/<data>/
"""

from pathlib import Path

from comum import (
    PASTA_BRONZE,
    baixar_arquivo,
    data_de_modificacao,
    ja_baixado,
    salvar_metadados,
)

BASE = "https://ncaaorg.s3.amazonaws.com/research"

CONJUNTOS = {
    "ncaa_participacao": {
        "fonte": "NCAA Sports Sponsorship and Participation Research",
        "urls": [
            f"{BASE}/sportpart/RES_SportsSponsorshipParticipationRatesReport.xlsx",
            f"{BASE}/sportpart/RES_AddedDroppedReport.xlsx",
        ],
    },
    "ncaa_demografia": {
        "fonte": "NCAA Demographics Database - by Sport",
        "urls": [
            f"{BASE}/demographics/data/RES_DemographicsSpreadsheetSport.xlsx",
        ],
    },
}


def baixar_conjunto(nome, conjunto):
    print(f"\n== {nome}")
    # A versão é a data de modificação do arquivo mais recente do conjunto
    versao = max(data_de_modificacao(url) for url in conjunto["urls"])
    pasta = PASTA_BRONZE / nome / versao.isoformat()
    print(f"  Versão no servidor: {versao}")

    if ja_baixado(pasta):
        print("  Essa versão já foi baixada antes. Nada a fazer.")
        return

    pasta.mkdir(parents=True, exist_ok=True)
    arquivos = []
    for url in conjunto["urls"]:
        arquivo = Path(url).name
        print(f"  Baixando {arquivo}...")
        baixar_arquivo(url, pasta / arquivo)
        arquivos.append(arquivo)

    salvar_metadados(
        pasta,
        fonte=conjunto["fonte"],
        url=conjunto["urls"],
        versao=versao.isoformat(),
        arquivos=arquivos,
    )
    print(f"  Salvo em: {pasta}")


def main():
    for nome, conjunto in CONJUNTOS.items():
        baixar_conjunto(nome, conjunto)
    print("\nPronto!")


if __name__ == "__main__":
    main()
