"""
Ingestão da EADA (Equity in Athletics Data Analysis) para a camada bronze.

A EADA tem, para cada faculdade dos EUA (NCAA, NAIA, NJCAA...), quantos atletas
existem em cada esporte, separados por masculino e feminino.

O que este script faz:
  1. Pergunta à API do site qual é o ano mais recente disponível.
  2. Baixa o arquivo "Data for academic year" desse ano (.zip).
     É o arquivo com uma linha por esporte por faculdade.
  3. Descompacta (dentro tem planilhas Excel, arquivos SAS/SPSS e manuais em Word).
  4. Salva os metadados.

Resultado: data/bronze/eada/<ano letivo>/   (ex.: 2024-2025)
"""

import json
import re
from urllib.parse import quote

from comum import (
    PASTA_BRONZE,
    baixar_arquivo,
    baixar_texto,
    descompactar,
    ja_baixado,
    salvar_metadados,
)

# A página de download usa estes dois endereços "escondidos" (uma API):
LISTA_DE_ARQUIVOS = "https://ope.ed.gov/athletics/api/dataFiles/fileList"
DOWNLOAD = "https://ope.ed.gov/athletics/api/dataFiles/file?fileName="

# Nome do arquivo por esporte. Ex.: "EADA_2024-2025.zip"
# (os anos antigos usam espaço em vez de "_", por isso o [ _])
PADRAO_DO_ARQUIVO = re.compile(r"^EADA[ _](\d{4}-\d{4})\.zip$")


def encontrar_ano_mais_recente():
    """Devolve (nome do arquivo, ano letivo) da versão mais recente."""
    lista = json.loads(baixar_texto(LISTA_DE_ARQUIVOS))
    candidatos = [
        item for item in lista if PADRAO_DO_ARQUIVO.match(item["FileName"])
    ]
    if not candidatos:
        raise RuntimeError("Nenhum arquivo da EADA encontrado. O site pode ter mudado.")

    mais_recente = max(candidatos, key=lambda item: item["Year"])
    nome = mais_recente["FileName"]
    ano_letivo = PADRAO_DO_ARQUIVO.match(nome).group(1)
    return nome, ano_letivo


def main():
    print("1/4 Procurando o ano mais recente...")
    nome, ano_letivo = encontrar_ano_mais_recente()
    url = DOWNLOAD + quote(nome)
    print(f"  Encontrado: {nome}  (ano letivo {ano_letivo})")

    pasta_versao = PASTA_BRONZE / "eada" / ano_letivo
    caminho_zip = pasta_versao / nome

    if ja_baixado(pasta_versao):
        print("  Esse ano já foi baixado antes. Nada a fazer.")
        return

    pasta_versao.mkdir(parents=True, exist_ok=True)

    print("2/4 Baixando o arquivo .zip...")
    baixar_arquivo(url, caminho_zip)

    print("3/4 Descompactando...")
    arquivos = descompactar(caminho_zip, pasta_versao)

    print("4/4 Salvando metadados...")
    salvar_metadados(
        pasta_versao,
        fonte="EADA - Equity in Athletics Data Analysis (por esporte)",
        url=url,
        versao=ano_letivo,
        arquivos=arquivos,
    )

    print(f"\nPronto! Dados salvos em: {pasta_versao}")


if __name__ == "__main__":
    main()
