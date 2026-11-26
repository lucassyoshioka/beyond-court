"""
Ingestão das planilhas de atletas da NCAA por país (D1 e D2) para a camada bronze.

A NCAA retirou essas planilhas do site. Usamos as cópias guardadas pelo
Wayback Machine (web.archive.org), o arquivo público da internet.

Como são cópias congeladas, elas nunca mudam: a lista de endereços é fixa.
O "id_" no endereço pede ao Wayback o arquivo original, sem modificações.

Versões:
  2022 -> anos 2015 a 2020
  2023 -> anos 2017 a 2022 (com correções da NCAA nos anos repetidos)

Resultado: data/bronze/ncaa_pais/<versão>/
"""

from comum import PASTA_BRONZE, baixar_arquivo, ja_baixado, salvar_metadados

WAYBACK = "https://web.archive.org/web"
S3 = "https://ncaaorg.s3.amazonaws.com/research/demographics/data"

VERSOES = {
    "2022": f"{WAYBACK}/20220920231417id_/{S3}/RES_DIandDII-SACountryofOriginData.xlsx",
    "2023": f"{WAYBACK}/20231129181219id_/{S3}/2023RES_DIandDII-SACountryofOriginData.xlsx",
}

NOME_DO_ARQUIVO = "DIandDII-SACountryofOriginData.xlsx"


def main():
    for versao, url in VERSOES.items():
        print(f"\n== Versão {versao}")
        pasta = PASTA_BRONZE / "ncaa_pais" / versao
        if ja_baixado(pasta):
            print("  Já foi baixada antes. Nada a fazer.")
            continue

        pasta.mkdir(parents=True, exist_ok=True)
        print("  Baixando do Wayback Machine...")
        baixar_arquivo(url, pasta / NOME_DO_ARQUIVO)
        salvar_metadados(
            pasta,
            fonte="NCAA - Country of Origin, Divisions I and II (cópia do Wayback Machine)",
            url=url,
            versao=versao,
            arquivos=[NOME_DO_ARQUIVO],
        )
        print(f"  Salvo em: {pasta}")
    print("\nPronto!")


if __name__ == "__main__":
    main()
