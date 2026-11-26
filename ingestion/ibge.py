"""
Ingestão de dados do IBGE por município para a camada bronze, via API.

A API do IBGE (servicodados.ibge.gov.br) devolve os dados em JSON.
Guardamos a resposta exatamente como veio.

Dois conjuntos:

  ibge_renda (Censo 2022, tabela 10295)
    - rendimento domiciliar per capita MÉDIO (variável 13431)
    - rendimento domiciliar per capita MEDIANO (variável 13534)
    - número de moradores considerados (variável 13604)
    Pedimos só a categoria "Total" de sexo, cor/raça e idade.

  ibge_populacao (Estimativas de população, tabela 6579, variável 9324)
    O script pega o ano mais recente disponível.

Resultado: data/bronze/ibge_renda/2022/  e  data/bronze/ibge_populacao/<ano>/
"""

import json

from comum import PASTA_BRONZE, baixar_texto, ja_baixado, salvar_metadados

API = "https://servicodados.ibge.gov.br/api/v3/agregados"

RENDA = {
    "tabela": 10295,
    "periodo": "2022",
    "variaveis": "13431|13534|13604",
    # Categoria "Total" de: sexo (2) | cor ou raça (86) | grupo de idade (58)
    "classificacao": "2[6794]|86[95251]|58[95253]",
}

POPULACAO = {"tabela": 6579, "variaveis": "9324"}


def baixar_json(nome_conjunto, versao, nome_arquivo, url, fonte):
    pasta = PASTA_BRONZE / nome_conjunto / versao
    print(f"\n== {nome_conjunto} ({versao})")
    if ja_baixado(pasta):
        print("  Já foi baixado antes. Nada a fazer.")
        return
    pasta.mkdir(parents=True, exist_ok=True)

    print("  Consultando a API do IBGE (todos os municípios)...")
    texto = baixar_texto(url)
    dados = json.loads(texto)  # confere que a resposta é um JSON válido
    municipios = len(dados[0]["resultados"][0]["series"])
    print(f"  {municipios:,} municípios recebidos")

    (pasta / nome_arquivo).write_text(texto, encoding="utf-8")
    salvar_metadados(pasta, fonte=fonte, url=url, versao=versao, arquivos=[nome_arquivo])
    print(f"  Salvo em: {pasta}")


def main():
    # Renda (Censo 2022)
    r = RENDA
    url = (
        f"{API}/{r['tabela']}/periodos/{r['periodo']}/variaveis/{r['variaveis']}"
        f"?localidades=N6[all]&classificacao={r['classificacao']}"
    )
    baixar_json(
        "ibge_renda", r["periodo"], "renda_per_capita.json", url,
        "IBGE - Censo 2022, tabela 10295 (rendimento domiciliar per capita)",
    )

    # População (ano mais recente da estimativa)
    p = POPULACAO
    periodos = json.loads(baixar_texto(f"{API}/{p['tabela']}/periodos"))
    ano = max(periodos, key=lambda x: int(x["id"]))["id"]
    url = f"{API}/{p['tabela']}/periodos/{ano}/variaveis/{p['variaveis']}?localidades=N6[all]"
    baixar_json(
        "ibge_populacao", ano, "populacao_estimada.json", url,
        "IBGE - Estimativas de População, tabela 6579",
    )

    print("\nPronto!")


if __name__ == "__main__":
    main()
