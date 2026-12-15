# Beyond Court

Projeto de portfólio de dados sobre uma empresa **fictícia** de intercâmbio esportivo: atletas brasileiros indo para universidades nos EUA com bolsa, com foco em **esportes de quadra** (vôlei, basquete, tênis etc.).

O objetivo **não** é provar que o negócio dá lucro. A pergunta é outra: **existe mercado?**

## Principais achados

**Sim, existe mercado, e o melhor ponto de partida é o vôlei feminino.**

- **Há mais vagas na quadra que no futebol.** Em todas as divisões que oferecem bolsa atlética, os esportes de quadra têm mais atletas no elenco que o futebol, e a NCAA D1 e D2 tem cerca de 3 vezes mais times de quadra.
- **O vôlei é o mercado validado.** O Brasil tem de 8% a 10% dos atletas estrangeiros no vôlei e no vôlei de praia, mais que no futebol masculino (6%). O vôlei feminino junta mercado grande (quase 20 mil vagas) e técnicos que já recrutam no Brasil.
- **O basquete é a dúvida.** É um mercado grande, mas o Brasil tem só ~1% dos estrangeiros. Pode ser oportunidade ou barreira, e só uma pesquisa qualitativa responde.
- **A bolsa raramente paga tudo.** Só na NCAA D1 a bolsa média cobre ~40% do custo anual de um estudante internacional. Nas outras divisões de 4 anos, cobre 15% a 20%. Os community colleges (NJCAA) são a porta de entrada mais barata.
- **A divulgação começa em SP.** São 7.654 escolas-alvo no Brasil (particulares, com quadra e ensino médio). O estado de São Paulo concentra 28% delas, a maioria em municípios entre os 20% mais ricos do país.

**Recomendação:** lançar com vôlei feminino, mirando a NCAA D1 (com a NJCAA como alternativa mais barata), e divulgar primeiro nas escolas-alvo da capital paulista e de cidades de alta densidade, como Santos, Jundiaí e Cotia.

Análise completa: [dashboard Power BI](#dashboard-power-bi) e [notebook de análise exploratória](notebooks/01_analise_exploratoria.ipynb).

## Perguntas de negócio

1. Nos esportes de quadra, quantas vagas e times existem nos EUA por divisão, comparado com o futebol?
2. Em quais esportes o número de atletas internacionais e brasileiros está crescendo?
3. Quanto custa cada tipo de faculdade e quanto a bolsa precisa cobrir?
4. Em quais cidades brasileiras estão as escolas com o perfil certo (particular, com quadra, renda alta) para divulgação?

## Dashboard (Power BI)

| 1. Vagas | 2. Crescimento |
|---|---|
| ![Vagas](docs/img/powerbi_1_vagas.jpg) | ![Crescimento](docs/img/powerbi_2_crescimento.jpg) |
| **3. Custo e bolsa** | **4. Escolas** |
| ![Custo e bolsa](docs/img/powerbi_3_custo_bolsa.jpg) | ![Escolas](docs/img/powerbi_4_escolas.jpg) |

Como reproduzir o relatório: [docs/power_bi.md](docs/power_bi.md).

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
- **Análise exploratória:** notebook em Python (pandas e matplotlib), lendo a mesma camada gold ([notebooks/](notebooks/)).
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
├── powerbi/         # relatório (.pbix) e scripts TMDL de relações e medidas
├── notebooks/       # análise exploratória em Python (pandas)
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

4. Criar a camada silver (roda os arquivos de `sql/silver/` em ordem):

```powershell
.\.venv\Scripts\python.exe database\rodar_sql.py silver
```

5. Criar a camada gold (modelo estrela para o Power BI):

```powershell
.\.venv\Scripts\python.exe database\rodar_sql.py gold
```

6. Exportar a gold para o Power BI (arquivos Parquet em `data/powerbi/`). O passo a passo do Power BI (carga, relações e medidas) está em [docs/power_bi.md](docs/power_bi.md):

```powershell
.\.venv\Scripts\python.exe database\exportar_gold.py
```

7. Executar o notebook de análise exploratória, salvando os resultados nele (ou abrir `notebooks/01_analise_exploratoria.ipynb` no VS Code ou no Jupyter):

```powershell
.\.venv\Scripts\python.exe -m nbconvert --to notebook --execute --inplace notebooks\01_analise_exploratoria.ipynb
```

No Windows, dar dois cliques em `notebooks\executar_notebook.bat` faz a mesma coisa.

8. (Opcional) Explorar o banco numa interface visual no navegador, em modo somente leitura (`Ctrl+C` fecha):

```powershell
.\.venv\Scripts\python.exe database\abrir_banco.py
```

## Banco de dados

O banco é um único arquivo DuckDB (`data/beyond_court.duckdb`). Cada camada é um schema:

| Schema | Conteúdo | Tabelas |
|---|---|---|
| `bronze` | Cópia fiel dos arquivos, todas as colunas como texto, mais `_versao` e `_carregado_em` | `college_scorecard`, `eada_esportes` (uma linha por esporte por faculdade), `eada_instituicoes` (uma linha por faculdade), `ncaa_times_participantes`, `ncaa_times_criados_encerrados`, `ncaa_demografia`, `ncaa_pais_esporte`, `ncaa_pais_totais`, `inep_escolas` (uma linha por escola), `inep_matriculas` (uma linha por escola em atividade, com totais por etapa), `ibge_renda`, `ibge_populacao` (uma linha por município e variável) |
| `silver` | Dados limpos e tipados, nomes em português, códigos traduzidos | `faculdades`, `municipios`, `esportes`, `esportes_nomes`, `eada_instituicoes`, `eada_esportes`, `ncaa_times`, `ncaa_times_variacao`, `ncaa_atletas_demografia`, `ncaa_pais_totais`, `ncaa_pais_esporte`, `escolas` |
| `gold` | Modelo estrela para o Power BI ([desenho e diagrama](docs/modelo_gold.md)) | Dimensões: `dim_ano`, `dim_genero`, `dim_esporte`, `dim_divisao`, `dim_faculdade`, `dim_municipio`. Fatos: `fato_esporte_faculdade`, `fato_ncaa_times`, `fato_ncaa_internacionais`, `fato_brasileiros`, `fato_bolsas_faculdade`, `fato_escolas` |

O que cada coluna das camadas silver e gold significa está no [dicionário de dados](docs/dicionario_dados.md).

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
- **Renda mediana em vez de média**: a média é puxada para cima por poucas famílias muito ricas; a mediana representa melhor o morador típico.
- **INEP e IBGE se ligam pelo código de município de 7 dígitos** (verificado: 5.571 de 5.571).
- **Certificados de segurança.** O servidor de downloads do INEP não envia o certificado intermediário da cadeia. Ele está guardado em `ingestion/certificados/` (é público, emitido pela GlobalSign) e a raiz vem da lista da Mozilla (pacote `certifi`). A verificação continua completa: a cadeia precisa chegar a uma raiz confiável.
- **Downloads incompletos não passam por completos.** Todo download é gravado como `.parcial` e só ganha o nome final quando termina. Uma versão só conta como baixada quando o `_metadados.json` existe.
- **Silver em SQL, um arquivo por tabela.** `sql/silver/NN_tabela.sql` cria `silver.tabela`; o executor `database/rodar_sql.py` roda os arquivos em ordem, cada um numa transação (se der erro, nada daquele arquivo é gravado).
- **Conversões que falham alto.** Na silver, texto vira número com `CAST(NULLIF(valor, 'NA') AS ...)`: o marcador de vazio vira NULL, e qualquer outro valor inesperado faz o pipeline parar com erro, em vez de virar NULL em silêncio (`TRY_CAST`).
- **Custo para estudante internacional.** O custo anual do College Scorecard usa a anuidade de residente do estado. Na silver, `custo_anual_internacional_usd` troca pela anuidade de não residente, que é o que um brasileiro paga. Nas públicas de 4 anos, a mediana sobe de US$ 23.971 para US$ 32.526.
- **Esportes padronizados.** Cada fonte escreve os esportes de um jeito ("Track, Indoor", "Men's Indoor Track", "Track and Field (Indoor)"). `silver.esportes` é a lista oficial, com a marcação `esporte_quadra`, e `silver.esportes_nomes` traduz os nomes de todas as fontes. Se aparecer um nome sem tradução, o pipeline para com erro.
- **Esportes de quadra:** basquete, vôlei, vôlei de praia, tênis, squash, badminton e tênis de mesa.
- **Bolsa atlética por divisão.** Sim: NCAA D1 e D2, NAIA, NJCAA D1 e D2. Não: NCAA D3, NJCAA D3, CCCAA. **Pendente de verificação** (deixado vazio, sem chute): NWAC, USCAA, NCCAA, Independentes e Outras, que somam 188 faculdades.
- **Problemas encontrados nas fontes da NCAA e como foram tratados:**
  - *Saldo de times*: em 2 linhas de 2025-26 (D2), o "Net Gain" da NCAA não bate com criados − encerrados. O saldo é recalculado e o da fonte fica em `saldo_informado_fonte`.
  - *Gênero*: na demografia, o gênero do atleta nem sempre é o do time (há mulheres em times masculinos, como no tiro esportivo, e homens em times femininos). As duas informações ficam em colunas separadas.
  - *Linhas repetidas*: a planilha por país de 2022 repete alguns países no mesmo ano (ex.: SAMOA, MONTENEGRO, "Rifle (co-ed)" dos EUA). As repetições são somadas.
- **Dois conceitos de "internacional".** Na demografia da NCAA, internacional = não cidadão, com visto. Nas planilhas por país, o critério é o endereço de origem. Os números não são diretamente comparáveis.
- **INEP: códigos conferidos no dicionário oficial**, não pelo nome da coluna. Exemplo: `IN_COMUM_MEDIO_MEDIO` parece "oferece ensino médio", mas trata de alunos com deficiência em classes comuns. A oferta de ensino médio vem do número de matrículas.
- **INEP: vazio não é "não".** Escolas paralisadas ou extintas não têm infraestrutura preenchida; `tem_quadra` fica NULL (sem informação), não `false`.
- **Gold em modelo estrela, com chaves naturais** (`unitid`, `municipio_id`, `esporte`, `divisao`, `ano`). Os dados são recarregados por inteiro a cada atualização, então não há histórico de mudanças a controlar e as chaves naturais deixam o modelo mais legível. Detalhes em [docs/modelo_gold.md](docs/modelo_gold.md).
- **Escopo = divisões com bolsa atlética** (NCAA D1 e D2, NAIA D1 e D2, NJCAA D1 e D2), marcado em `gold.dim_divisao.em_escopo`. As demais divisões ficam na gold para comparação.
- **Power BI lê arquivos Parquet**, e não o DuckDB direto. Assim não é preciso instalar driver ODBC; o Parquet guarda os tipos das colunas e é lido nativamente pelo Power BI. As somas da gold são convertidas para `INTEGER`, porque o tipo padrão do DuckDB para somas (`HUGEINT`, 128 bits) não existe no Power BI.
- **Vagas = atletas no elenco.** Nenhuma fonte informa vagas abertas por ano; o tamanho dos elencos é a medida de vagas usada na pergunta 1.
- **Natação e saltos juntos.** Algumas faculdades informam natação e saltos ornamentais em separado; na gold os atletas são somados e o time conta uma vez.
- **Participação dos brasileiros calculada dentro da mesma fonte** (`atletas_brasileiros / atletas_estrangeiros` da planilha por país), porque a NCAA usa critérios diferentes de "estrangeiro" em cada planilha.
- **Quintis de renda por pontos de corte.** Municípios com a mesma renda ficam sempre no mesmo quintil (o `ntile` separava empates de forma arbitrária). Os grupos não têm tamanho exatamente igual: centenas de municípios têm renda mediana per capita igual a R$ 1.212, o salário mínimo de 2022.
- **Bronze guarda tudo como texto.** A conversão de tipos (número, data) é feita na silver, de forma explícita.

## Limitações

- **Dados de atletas por país só até 2022.** A NCAA retirou do site a planilha de atletas por país (D1 e D2); os links antigos retornam 404 (verificado em 26/11/2026). Versões antigas, cobrindo 2015–2022, estão preservadas no Wayback Machine e foram incorporadas. A NCAA D3 não tem dados por país. Para 2023–2025, a NCAA publica só o total de atletas "International" por esporte, sem o país. Detalhes em [docs/pesquisa_mercado.md](docs/pesquisa_mercado.md).
- Para NAIA e NJCAA não existe dado de atletas internacionais. A EADA é usada para medir o tamanho do mercado, sem saber a nacionalidade.
- No College Scorecard, o custo das faculdades públicas (`COSTT4_A`) usa a anuidade para residentes do estado. Estudante internacional paga a anuidade de não residente (`TUITIONFEE_OUT`), que é mais cara.
- Os microdados do Censo Escolar 2025 não trazem endereço nem telefone das escolas: para divulgação há nome, município, distrito e CNPJ (privadas).
- A renda por município é do Censo 2022 (o IBGE não mede renda municipal todo ano), enquanto a população é a estimativa de 2026. Boa Esperança do Norte (MT), criado depois do Censo, não tem dado de renda.
- Na EADA, a bolsa atlética vem somada por masculino e feminino, não por esporte.
