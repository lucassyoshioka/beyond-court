"""
Ingestão dos microdados do Censo Escolar (INEP) para a camada bronze.

O Censo Escolar tem uma linha por escola do Brasil: rede (pública/privada),
infraestrutura (ex.: quadra de esportes), município, número de matrículas...

O que este script faz:
  1. Lê a página de microdados do INEP e acha o ano mais recente.
  2. Baixa o .zip (é grande: ~500 MB).
  3. Extrai só as tabelas de escolas e de matrículas e a documentação.
  4. Salva os metadados.

Resultado: data/bronze/inep_censo_escolar/<ano>/
"""

import re

from comum import (
    PASTA_BRONZE,
    baixar_arquivo,
    baixar_texto,
    descompactar,
    ja_baixado,
    salvar_metadados,
)

PAGINA = "https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar"

# Ex.: microdados_censo_escolar_2024.zip  ou  microdados_censo_escolar_2025_.zip
# (o INEP às vezes coloca caracteres a mais no nome, por isso o [^"]*)
PADRAO_DO_LINK = re.compile(
    r'https://download\.inep\.gov\.br/dados_abertos/microdados_censo_escolar_(\d{4})[^"]*\.zip'
)


def encontrar_ano_mais_recente():
    html = baixar_texto(PAGINA)
    links = {int(m.group(1)): m.group(0) for m in PADRAO_DO_LINK.finditer(html)}
    if not links:
        raise RuntimeError("Não achei os links do Censo Escolar. O site pode ter mudado.")
    ano = max(links)
    return links[ano], ano


def eh_arquivo_util(nome):
    """
    Extrai só as tabelas de que precisamos e a documentação (dicionário, questionários, leia-me):
      - Tabela_Escola: uma linha por escola (rede, quadra, município...)
      - Tabela_Matricula: uma linha por escola com o total de matrículas por etapa
        (ex.: QT_MAT_MED = alunos no ensino médio). Desde 2025 fica separada da Tabela_Escola.
    As tabelas de turmas, docentes, gestores e cursos técnicos ficam só dentro do zip.
    """
    nome = nome.lower()
    if nome.endswith(".csv"):
        return "tabela_escola" in nome or "tabela_matricula" in nome
    return "anexo" in nome or "leia" in nome


def main():
    print("1/4 Procurando o ano mais recente...")
    url, ano = encontrar_ano_mais_recente()
    print(f"  Encontrado: Censo Escolar {ano}  ({url})")

    pasta = PASTA_BRONZE / "inep_censo_escolar" / str(ano)
    if ja_baixado(pasta):
        print("  Esse ano já foi baixado antes. Nada a fazer.")
        return
    pasta.mkdir(parents=True, exist_ok=True)

    caminho_zip = pasta / url.rsplit("/", 1)[-1]
    if caminho_zip.exists():
        # Download completo de uma execução anterior (downloads incompletos ficam como .parcial)
        print("2/4 O .zip já foi baixado inteiro antes. Reaproveitando.")
    else:
        print("2/4 Baixando o arquivo .zip (é grande, pode demorar)...")
        baixar_arquivo(url, caminho_zip)

    print("3/4 Extraindo as tabelas de escolas e matrículas e a documentação...")
    arquivos = descompactar(caminho_zip, pasta, filtro=eh_arquivo_util)

    print("4/4 Salvando metadados...")
    salvar_metadados(
        pasta,
        fonte="INEP - Microdados do Censo Escolar da Educação Básica",
        url=url,
        versao=str(ano),
        arquivos=arquivos,
    )
    print(f"\nPronto! Dados salvos em: {pasta}")


if __name__ == "__main__":
    main()
