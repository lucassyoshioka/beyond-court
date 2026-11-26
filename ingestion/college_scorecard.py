"""
Ingestão do College Scorecard (nível instituição) para a camada bronze.

O que este script faz, em 4 passos:
  1. Abre a página de dados do College Scorecard e procura o link do arquivo
     "Most-Recent-Cohorts-Institution" mais recente.
  2. Baixa esse arquivo .zip.
  3. Descompacta o .zip (dentro dele está um CSV).
  4. Salva um arquivo de metadados contando de onde veio o dado e quando foi baixado.

Resultado: data/bronze/college_scorecard/<data_da_versao>/

Usa só bibliotecas que já vêm com o Python, então não precisa instalar nada.
"""

import re
from datetime import datetime
from pathlib import Path

from comum import (
    PASTA_BRONZE,
    baixar_arquivo,
    baixar_texto,
    descompactar,
    ja_baixado,
    salvar_metadados,
)

# Página oficial onde ficam os links de download
PAGINA_DE_DADOS = "https://collegescorecard.ed.gov/data/"

# Padrão do nome do arquivo. A data muda a cada versão, por exemplo:
# Most-Recent-Cohorts-Institution_11022026.zip  (11022026 = 02/11/2026)
PADRAO_DO_LINK = re.compile(
    r"https://[^\"'\s]+/Most-Recent-Cohorts-Institution_(\d{8})\.zip"
)


def encontrar_link_mais_recente():
    """Procura na página o link do arquivo e devolve (url, data da versão)."""
    html = baixar_texto(PAGINA_DE_DADOS)

    # Monta um dicionário {data da versão: link}.
    # "11022026" está no formato mês-dia-ano, então convertemos para data.
    links = {}
    for achado in PADRAO_DO_LINK.finditer(html):
        data = datetime.strptime(achado.group(1), "%m%d%Y").date()
        links[data] = achado.group(0)

    if not links:
        raise RuntimeError(
            "Não achei o link do arquivo na página. O site pode ter mudado."
        )

    data_mais_recente = max(links)
    return links[data_mais_recente], data_mais_recente


def main():
    print("1/4 Procurando a versão mais recente...")
    url, data_versao = encontrar_link_mais_recente()
    print(f"  Versão encontrada: {data_versao}  ({url})")

    pasta_versao = PASTA_BRONZE / "college_scorecard" / data_versao.isoformat()
    caminho_zip = pasta_versao / Path(url).name

    if ja_baixado(pasta_versao):
        print("  Essa versão já foi baixada antes. Nada a fazer.")
        return

    pasta_versao.mkdir(parents=True, exist_ok=True)

    print("2/4 Baixando o arquivo .zip...")
    baixar_arquivo(url, caminho_zip)

    print("3/4 Descompactando...")
    arquivos = descompactar(caminho_zip, pasta_versao)

    print("4/4 Salvando metadados...")
    salvar_metadados(
        pasta_versao,
        fonte="College Scorecard - Most Recent Institution-Level Data",
        url=url,
        versao=data_versao.isoformat(),
        arquivos=arquivos,
    )

    print(f"\nPronto! Dados salvos em: {pasta_versao}")


if __name__ == "__main__":
    main()
