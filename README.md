# Beyond Court

Projeto de portfólio de dados sobre uma empresa **fictícia** de intercâmbio esportivo: atletas brasileiros indo para universidades nos EUA com bolsa, com foco em **esportes de quadra** (vôlei, basquete, tênis etc.).

O objetivo **não** é provar que o negócio dá lucro. A pergunta é outra: **existe mercado?**

## Perguntas de negócio

1. Nos esportes de quadra, quantas vagas e times existem nos EUA por divisão, comparado com o futebol?
2. Em quais esportes o número de atletas internacionais e brasileiros está crescendo?
3. Quanto custa cada tipo de faculdade e quanto a bolsa precisa cobrir?
4. Em quais cidades brasileiras estão as escolas com o perfil certo (particular, com quadra, renda alta) para divulgação?

## Fontes de dados (públicas e gratuitas)

| Fonte | O que traz | Status |
|---|---|---|
| College Scorecard | Custos, localização e tamanho das faculdades | ✅ ingestão pronta |
| EADA | Atletas por esporte por faculdade (NCAA, NAIA, NJCAA) | ✅ ingestão pronta (ano letivo 2024-25) |
| NCAA | Times e atletas por esporte e divisão (desde 2001); atletas internacionais por esporte (desde 2012) | ✅ ingestão pronta |
| NCAA por país (Wayback Machine) | Atletas por país e esporte, D1 e D2, 2015–2022 (planilha retirada do site da NCAA) | ✅ ingestão pronta |
| Censo Escolar / INEP | Escolas brasileiras, rede, se tem quadra, matrículas no ensino médio | ✅ ingestão pronta (Censo 2025) |
| IBGE | Renda domiciliar per capita (Censo 2022) e população estimada (2026) por município | ✅ ingestão pronta |

## Arquitetura

```
Fontes públicas ──► Python (ingestão) ──► bronze ──► silver ──► gold (modelo estrela) ──► Power BI
                                          (bruto)   (limpo)    (pronto para análise)
```

- **Ingestão:** scripts Python em `ingestion/` baixam os arquivos.
- **Banco:** DuckDB, organizado em camadas medalhão. As transformações são feitas em SQL (`sql/`).
- **Dashboard:** Power BI, lendo a camada gold.
- **Automação (futuro):** GitHub Actions.

## Estrutura de pastas

```
beyond-court/
├── data/            # dados (não vão para o GitHub, são grandes demais)
│   ├── bronze/      # arquivos brutos, exatamente como foram baixados
│   ├── silver/      # dados limpos e padronizados
│   └── gold/        # tabelas finais para análise
├── ingestion/       # scripts Python que baixam os dados
├── database/        # scripts que carregam os dados no banco DuckDB
├── sql/             # transformações SQL (silver e gold)
└── docs/            # diagramas e dicionário de dados
```

## Como rodar

1. Criar o ambiente virtual e instalar as bibliotecas (só na primeira vez):

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

2. Baixar os dados (camada bronze em arquivos):

```powershell
.\.venv\Scripts\python.exe ingestion\college_scorecard.py
.\.venv\Scripts\python.exe ingestion\eada.py
.\.venv\Scripts\python.exe ingestion\ncaa.py
.\.venv\Scripts\python.exe ingestion\ncaa_pais.py
.\.venv\Scripts\python.exe ingestion\inep_censo_escolar.py
.\.venv\Scripts\python.exe ingestion\ibge.py
```

3. Carregar os dados no banco DuckDB (`data/beyond_court.duckdb`):

```powershell
.\.venv\Scripts\python.exe database\carregar_bronze.py
```

4. (Opcional) Explorar o banco numa interface visual no navegador, em modo somente leitura (`Ctrl+C` fecha):

```powershell
.\.venv\Scripts\python.exe database\abrir_banco.py
```

## Banco de dados

O banco é um único arquivo DuckDB (`data/beyond_court.duckdb`). Cada camada é um schema:

| Schema | Conteúdo | Tabelas |
|---|---|---|
| `bronze` | Cópia fiel dos arquivos, todas as colunas como texto, mais `_versao` e `_carregado_em` | `college_scorecard`, `eada_esportes` (uma linha por esporte por faculdade), `eada_instituicoes` (uma linha por faculdade), `ncaa_times_participantes`, `ncaa_times_criados_encerrados`, `ncaa_demografia`, `ncaa_pais_esporte`, `ncaa_pais_totais`, `inep_escolas` (uma linha por escola), `inep_matriculas` (uma linha por escola em atividade, com totais por etapa), `ibge_renda`, `ibge_populacao` (uma linha por município e variável) |
| `silver` | Dados limpos e tipados | (em breve) |
| `gold` | Modelo estrela para o Power BI | (em breve) |

## Decisões

- **NCAA D3 fica fora do escopo** porque essa divisão não oferece bolsa atlética.
- **EADA e College Scorecard são ligados pelo `UNITID`** (ID do IPEDS). Verificado: 2.033 de 2.037 faculdades da EADA (99,8%) existem no Scorecard. As 4 que faltam são 3 faculdades comunitárias da NJCAA e a Simon Fraser University (Canadá, ID fictício 800001).
- **Na EADA, "Football" é futebol americano.** O futebol que comparamos é "Soccer".
- **Planilhas da NCAA são "despivotadas" na bronze.** São relatórios com células mescladas e anos nas colunas. O script `database/planilhas_ncaa.py` só preenche as células mescladas e transforma colunas em linhas (um valor por linha). Células vazias são ignoradas. Nenhum valor é alterado: conferido contra as planilhas originais.
- **Dados por país vêm do Wayback Machine.** Duas versões da planilha (2022 e 2023) foram recuperadas e as duas ficam na bronze, identificadas pela coluna `versao_planilha`. A NCAA recalcula os anos antigos a cada versão, então na silver vale a regra: **para cada ano, usar a versão mais recente** (2023 para 2017–2022; 2022 só para 2015–2016).
- **Para contar atletas de um país, usar `ncaa_pais_totais`, nunca a soma de `ncaa_pais_esporte`.** Atletas de mais de um esporte aparecem uma vez em cada esporte. Exemplo: brasileiros na D1 em 2022 somam 287 por esporte, mas são 280 atletas.
- **Anos da NCAA são o fim do ano letivo**: "2022" = ano letivo 2021-22.
- **Download seguro do Wayback Machine.** O Python 3.13+ recusa o certificado do web.archive.org por uma checagem extra ("X509 strict"). Desligamos só essa checagem extra; a verificação normal de certificados continua ativa (`ingestion/comum.py`).
- **INEP: só duas tabelas são extraídas do zip.** O Censo 2025 traz seis tabelas; usamos a `Tabela_Escola` e a `Tabela_Matricula`. Desde 2025 as matrículas por etapa (ex.: `QT_MAT_MED`, alunos no ensino médio) ficam na `Tabela_Matricula`, e não mais na tabela de escolas. As duas se ligam por `CO_ENTIDADE` (verificado: 100%). O zip completo fica guardado na bronze.
- **INEP: CSVs em latin-1 com separador `;`.** Lidos como UTF-8, os acentos quebram ("S�o Paulo").
- **IBGE via API.** Renda: tabela 10295 do Censo 2022 (rendimento domiciliar per capita médio e mediano; só a categoria "Total" de sexo, cor e idade). População: tabela 6579 (estimativa mais recente). A resposta JSON da API é guardada como veio e achatada para uma linha por município e variável no banco.
- **Renda mediana em vez de média** (a definir na silver): a média é puxada para cima por poucas famílias muito ricas; a mediana representa melhor o morador típico.
- **INEP e IBGE se ligam pelo código de município de 7 dígitos** (verificado: 5.571 de 5.571).
- **Certificados de segurança.** O servidor de downloads do INEP não envia o certificado intermediário da cadeia. Ele está guardado em `ingestion/certificados/` (é público, emitido pela GlobalSign) e a raiz vem da lista da Mozilla (pacote `certifi`). A verificação continua completa: a cadeia precisa chegar a uma raiz confiável.
- **Downloads incompletos não passam por completos.** Todo download é gravado como `.parcial` e só ganha o nome final quando termina. Uma versão só conta como baixada quando o `_metadados.json` existe.
- **Bronze guarda tudo como texto.** A conversão de tipos (número, data) é feita na silver, de forma explícita.

## Limitações

- **Dados de atletas por país só até 2022.** A NCAA retirou do site a planilha de atletas por país (D1 e D2); os links antigos retornam 404 (verificado em 26/11/2026). Versões antigas, cobrindo 2015–2022, estão preservadas no Wayback Machine e foram incorporadas. A NCAA D3 não tem dados por país. Para 2023–2025, a NCAA publica só o total de atletas "International" por esporte, sem o país. Detalhes em [docs/pesquisa_mercado.md](docs/pesquisa_mercado.md).
- Para NAIA e NJCAA não existe dado de atletas internacionais. A EADA é usada para medir o tamanho do mercado, sem saber a nacionalidade.
- No College Scorecard, o custo das faculdades públicas (`COSTT4_A`) usa a anuidade para residentes do estado. Estudante internacional paga a anuidade de não residente (`TUITIONFEE_OUT`), que é mais cara.
- A renda por município é do Censo 2022 (o IBGE não mede renda municipal todo ano), enquanto a população é a estimativa de 2026. Boa Esperança do Norte (MT), criado depois do Censo, não tem dado de renda.
- Na EADA, a bolsa atlética vem somada por masculino e feminino, não por esporte.
