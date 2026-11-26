"""
Lê as planilhas da NCAA e devolve os dados em formato "longo" (um valor por linha).

As planilhas da NCAA são relatórios feitos para pessoas lerem:
  - células mescladas: o ano aparece só na primeira linha de cada bloco;
  - tabelas cruzadas: divisões, anos e gêneros ficam nas colunas.

Aqui fazemos só o mínimo para caber numa tabela de banco:
  1. preencher para baixo as células mescladas;
  2. transformar colunas em linhas ("despivotar").
Os valores continuam como texto e células vazias são ignoradas.
A limpeza de verdade fica para a camada silver.
"""

import re

import openpyxl


def _texto(valor):
    """Converte o valor da célula em texto ('' se vazia)."""
    if valor is None:
        return ""
    if isinstance(valor, float) and valor.is_integer():
        valor = int(valor)
    return str(valor).strip()


def _linhas(caminho, aba):
    wb = openpyxl.load_workbook(caminho, read_only=True, data_only=True)
    linhas = [[_texto(v) for v in r] for r in wb[aba].iter_rows(values_only=True)]
    wb.close()
    return linhas


def times_e_participantes(caminho):
    """
    Planilha "Sports Sponsorship and Participation".
    Colunas de saída: ano_letivo, categoria, esporte, genero, metrica, divisao, valor
    """
    abas = {
        "3. Men's Sports -Teams": ("Men", "times"),
        "4. Women's Sports -Teams": ("Women", "times"),
        "5. Coed Sports -Teams": ("Coed", "times"),
        "7. Men's Sports -Participants": ("Men", "participantes"),
        "8. Women's Sports -Participants": ("Women", "participantes"),
        "9. Coed Sports -Participants": ("Coed", "participantes"),
    }
    divisoes = ["Division I", "Division II", "Division III", "All Divisions"]

    for aba, (genero, metrica) in abas.items():
        ano = categoria = ""
        # Cabeçalho na linha 3 (índice 2); dados a partir do índice 3
        for r in _linhas(caminho, aba)[3:]:
            r = r + [""] * 7
            if r[0]:
                if not r[0].isdigit():
                    continue  # nota de rodapé, não é dado
                ano = r[0]
            if r[1]:
                categoria = r[1]
            esporte = r[2]
            if not esporte:
                continue
            for divisao, valor in zip(divisoes, r[3:7]):
                if valor:
                    yield (ano, categoria, esporte, genero, metrica, divisao, valor)


def times_criados_encerrados(caminho):
    """
    Planilha "Added/Dropped".
    Colunas de saída: divisao, ano_letivo, categoria, esporte, genero, movimento, valor
    """
    abas = {
        "2. Division I Sports": "Division I",
        "3. Division II Sports": "Division II",
        "4. Division III Sports": "Division III",
    }
    for aba, divisao in abas.items():
        linhas = _linhas(caminho, aba)
        # Linha 3 (índice 2): grupos de gênero; linha 4 (índice 3): Added/Dropped/Net Gain
        grupos, movimentos = linhas[2], linhas[3]
        colunas = []
        grupo = ""
        for i in range(3, len(movimentos)):
            if i < len(grupos) and grupos[i]:
                grupo = grupos[i]
            if movimentos[i]:
                colunas.append((i, grupo, movimentos[i]))

        ano = categoria = ""
        for r in linhas[4:]:
            if r[0]:
                if not r[0].isdigit():
                    continue
                ano = r[0]
            if r[1]:
                categoria = r[1]
            esporte = r[2] if len(r) > 2 else ""
            if not esporte:
                continue
            for i, grupo_, movimento in colunas:
                if i < len(r) and r[i]:
                    yield (divisao, ano, categoria, esporte, grupo_, movimento, r[i])


def pais_por_esporte(caminho, versao):
    """
    Planilha "Country of Origin" (cópia do Wayback), abas "Sport (DI, 2022)" etc.
    Já vem em formato longo: Sport | Country | N. O ano e a divisão estão no nome da aba.
    Colunas de saída: versao_planilha, divisao, ano, esporte, pais, valor
    """
    wb = openpyxl.load_workbook(caminho, read_only=True)
    abas = wb.sheetnames
    wb.close()
    for aba in abas:
        m = re.search(r"Sport \((DI|DII), (\d{4})\)", aba)
        if not m:
            continue
        divisao = {"DI": "Division I", "DII": "Division II"}[m.group(1)]
        ano = m.group(2)
        for r in _linhas(caminho, aba)[1:]:  # pula o cabeçalho
            r = r + [""] * 3
            esporte, pais, valor = r[0], r[1], r[2]
            if esporte and pais and valor:
                yield (versao, divisao, ano, esporte, pais, valor)


def pais_totais(caminho, versao):
    """
    Planilha "Country of Origin", abas "Country Totals (...)": país nas linhas, anos nas colunas.
    Colunas de saída: versao_planilha, divisao, pais, ano, valor
    """
    abas = {
        "Country Totals (Overall)": "Division I + II",
        "Country Totals (Division I)": "Division I",
        "Country Totals (Division II)": "Division II",
    }
    for aba, divisao in abas.items():
        linhas = [r for r in _linhas(caminho, aba) if any(r)]
        cabecalho = linhas[0]
        # Só as colunas cujo cabeçalho é um ano (ignora colunas como "Column1")
        colunas = [(i, c) for i, c in enumerate(cabecalho) if c.isdigit()]
        for r in linhas[1:]:
            pais = r[0]
            if not pais:
                continue
            for i, ano in colunas:
                if i < len(r) and r[i]:
                    yield (versao, divisao, pais, ano, r[i])


def demografia(caminho):
    """
    Planilha "Demographics by Sport".
    Colunas de saída: divisao, esporte, grupo, funcao, raca_etnia, ano, genero, valor
    """
    abas = {
        "3. Division I": "Division I",
        "4. Division II": "Division II",
        "5. Division III": "Division III",
    }
    for aba, divisao in abas.items():
        linhas = _linhas(caminho, aba)
        anos, generos = linhas[0], linhas[1]

        # Descobre qual coluna é qual ano/gênero (o ano é mesclado em 2 colunas)
        colunas = []
        ano = ""
        for i in range(4, len(generos)):
            if i < len(anos) and anos[i]:
                ano = anos[i]
            if generos[i]:
                colunas.append((i, ano, generos[i]))

        esporte = grupo = funcao = ""
        for r in linhas[2:]:
            r = r + [""] * 4
            if r[0]:
                esporte = r[0]
            if r[1]:
                grupo = r[1]
            if r[2]:
                funcao = r[2]
            raca = r[3]
            if not raca:
                continue
            for i, ano_, genero in colunas:
                if i < len(r) and r[i]:
                    yield (divisao, esporte, grupo, funcao, raca, ano_, genero, r[i])
