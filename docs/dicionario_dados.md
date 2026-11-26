# Dicionário de dados

Descrição das tabelas das camadas **silver** e **gold**.
A camada bronze é uma cópia fiel das fontes (tudo como texto); a documentação das colunas originais fica nos dicionários de cada fonte.

---

## Camada silver

### `silver.faculdades`
Uma linha por faculdade dos EUA. Fonte: College Scorecard. SQL: [sql/silver/01_faculdades.sql](../sql/silver/01_faculdades.sql)

| Coluna | Tipo | Descrição | Coluna original |
|---|---|---|---|
| `unitid` | INTEGER | ID da faculdade no IPEDS. **Chave**: liga com a EADA. | `UNITID` |
| `nome` | VARCHAR | Nome da faculdade | `INSTNM` |
| `cidade` | VARCHAR | Cidade | `CITY` |
| `uf` | VARCHAR | Estado (sigla). Inclui territórios (PR, GU, FM, MH...) | `STABBR` |
| `cep` | VARCHAR | CEP (ZIP code) | `ZIP` |
| `site` | VARCHAR | Site da faculdade | `INSTURL` |
| `tipo_controle` | VARCHAR | Pública / Privada sem fins lucrativos / Privada com fins lucrativos | `CONTROL` |
| `duracao_cursos` | VARCHAR | 4 anos ou mais / 2 anos / Menos de 2 anos | `ICLEVEL` |
| `em_operacao` | BOOLEAN | Faculdade em funcionamento | `CURROPER` |
| `campus_principal` | BOOLEAN | É o campus principal (e não uma filial) | `MAIN` |
| `alunos_graduacao` | INTEGER | Alunos de graduação matriculados | `UGDS` |
| `taxa_admissao` | DOUBLE | Proporção de candidatos aceitos (0 a 1) | `ADM_RATE` |
| `custo_anual_total_usd` | INTEGER | Custo anual total (anuidade de **residente** + moradia + livros + outros), em US$ | `COSTT4_A` |
| `anuidade_residente_usd` | INTEGER | Anuidade + taxas para quem mora no estado, em US$ | `TUITIONFEE_IN` |
| `anuidade_nao_residente_usd` | INTEGER | Anuidade + taxas para quem vem de fora do estado (inclui estrangeiros), em US$ | `TUITIONFEE_OUT` |
| `moradia_alimentacao_usd` | INTEGER | Moradia e alimentação no campus, em US$ | `ROOMBOARD_ON` |
| `custo_anual_internacional_usd` | INTEGER | **Calculada.** Custo anual para um estudante internacional: `custo_anual_total - anuidade_residente + anuidade_nao_residente` | — |
| `latitude`, `longitude` | DOUBLE | Coordenadas | `LATITUDE`, `LONGITUDE` |
| `versao_fonte` | VARCHAR | Versão do arquivo de origem (data de publicação) | `_versao` |

Valores `NA` da fonte viram vazio (NULL).

### `silver.municipios`
Uma linha por município brasileiro. Fonte: IBGE. SQL: [sql/silver/02_municipios.sql](../sql/silver/02_municipios.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `municipio_id` | VARCHAR | Código IBGE de 7 dígitos. **Chave**: liga com o INEP. |
| `municipio` | VARCHAR | Nome do município (sem a UF) |
| `uf` | VARCHAR | Sigla do estado |
| `regiao` | VARCHAR | Região (pelo 1º dígito do código IBGE) |
| `populacao_estimada` | INTEGER | População residente estimada |
| `ano_populacao` | INTEGER | Ano da estimativa de população |
| `renda_media_per_capita` | DOUBLE | Rendimento domiciliar per capita médio mensal, R$ (Censo 2022) |
| `renda_mediana_per_capita` | DOUBLE | Rendimento domiciliar per capita **mediano** mensal, R$ (Censo 2022). Preferível à média. |
| `moradores_pesquisa_renda` | INTEGER | Moradores considerados no cálculo da renda |
| `ano_renda` | INTEGER | Ano da renda (2022) |

Municípios criados depois do Censo 2022 (ex.: Boa Esperança do Norte - MT) não têm renda.

### `silver.esportes`
Lista oficial de esportes do projeto, escrita à mão. SQL: [sql/silver/03_esportes.sql](../sql/silver/03_esportes.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `esporte` | VARCHAR | Nome do esporte em português. **Chave.** |
| `esporte_en` | VARCHAR | Nome em inglês |
| `esporte_quadra` | BOOLEAN | Esporte de quadra (foco do projeto): basquete, vôlei, vôlei de praia, tênis, squash, badminton, tênis de mesa |

Atenção: "Futebol americano" (Football) é diferente de "Futebol" (Soccer).

### `silver.esportes_nomes`
Tradução dos nomes de esporte de todas as fontes para o nome oficial. SQL: [sql/silver/04_esportes_nomes.sql](../sql/silver/04_esportes_nomes.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `nome_base` | VARCHAR | Nome na fonte, em minúsculas, sem prefixo de gênero ("Men's", "Women's") e sem "(co-ed)" |
| `esporte` | VARCHAR | Esporte oficial (liga com `silver.esportes`) |

Natação e saltos ornamentais são juntados em "Natação e saltos". Atletismo indoor, outdoor e cross country ficam separados porque têm quase os mesmos atletas: somá-los contaria a mesma pessoa várias vezes.

### `silver.eada_instituicoes`
Uma linha por faculdade com programa esportivo. Fonte: EADA (arquivo `instLevel`). SQL: [sql/silver/05_eada_instituicoes.sql](../sql/silver/05_eada_instituicoes.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `unitid` | INTEGER | ID IPEDS. **Chave**: liga com `silver.faculdades` e `silver.eada_esportes` |
| `nome`, `cidade`, `uf` | VARCHAR | Nome e localização |
| `ano_letivo` | VARCHAR | Ano letivo dos dados (ex.: 2024-2025) |
| `codigo_classificacao` | INTEGER | Código da classificação esportiva na EADA |
| `classificacao_original` | VARCHAR | Nome da classificação na EADA (ex.: NCAA Division I-FBS) |
| `associacao` | VARCHAR | NCAA, NAIA, NJCAA, NCCAA, CCCAA, NWAC, USCAA, Independente, Outra |
| `divisao` | VARCHAR | Divisão simplificada (ex.: NCAA D1, NAIA D2, NJCAA D3) |
| `oferece_bolsa_atletica` | BOOLEAN | A divisão permite bolsa atlética. **NULL = ainda não verificado** |
| `setor` | VARCHAR | Pública/privada e 2 ou 4 anos |
| `alunos_total`, `alunos_masculino`, `alunos_feminino` | INTEGER | Alunos da faculdade (todos, não só atletas) |
| `atletas_unicos_masculino`, `atletas_unicos_feminino` | INTEGER | Atletas sem contar duas vezes quem joga mais de um esporte |
| `bolsa_atletica_masculino_usd`, `_feminino_usd`, `_misto_usd`, `_total_usd` | BIGINT | Bolsa atlética paga no ano, US$. A fonte **não separa por esporte** |
| `recrutamento_total_usd` | BIGINT | Gasto com recrutamento de atletas no ano, US$ |

### `silver.eada_esportes`
Uma linha por esporte por faculdade. Fonte: EADA (arquivo `schools`). SQL: [sql/silver/06_eada_esportes.sql](../sql/silver/06_eada_esportes.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `unitid` | INTEGER | ID IPEDS (liga com `silver.eada_instituicoes` para ter a divisão) |
| `ano_letivo` | VARCHAR | Ano letivo dos dados |
| `esporte` | VARCHAR | Esporte oficial (liga com `silver.esportes`) |
| `esporte_original` | VARCHAR | Nome na EADA |
| `codigo_esporte_eada` | INTEGER | Código do esporte na EADA |
| `tem_time_masculino`, `tem_time_feminino`, `tem_time_misto` | BOOLEAN | Existe time daquele gênero |
| `atletas_masculino`, `atletas_feminino`, `atletas_total` | INTEGER | Atletas no esporte (inclui times mistos) |
| `receita_usd`, `despesa_usd` | BIGINT | Receita e despesa do esporte no ano, US$ |

Para contar atletas de uma faculdade, use `atletas_unicos_*` de `silver.eada_instituicoes`: a soma por esporte conta duas vezes quem joga mais de um esporte.

### Convenções das tabelas da NCAA
- `ano` (INTEGER) é o **ano de término** do ano letivo, como nas planilhas da NCAA: `2026` = 2025-26.
- `ano_letivo` (VARCHAR) é o mesmo ano no formato `2025-2026`, igual ao da EADA.
- `divisao` usa o mesmo formato da EADA: `NCAA D1`, `NCAA D2`, `NCAA D3` (e `NCAA D1 + D2` nas tabelas por país).
- `esporte` é o esporte oficial (liga com `silver.esportes`); `esporte_original` é o nome na fonte.
- Macros usadas (criadas em `04_esportes_nomes.sql`): `silver.nome_base_esporte`, `silver.genero_do_nome`, `silver.divisao_ncaa`, `silver.ano_letivo`.

### `silver.ncaa_times`
Times e atletas por ano, divisão, gênero e esporte (2000-01 a 2025-26). SQL: [sql/silver/07_ncaa_times.sql](../sql/silver/07_ncaa_times.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `ano`, `ano_letivo` | INTEGER, VARCHAR | Ano letivo |
| `divisao` | VARCHAR | NCAA D1, D2 ou D3 |
| `genero` | VARCHAR | Gênero do time: Masculino, Feminino, Misto |
| `esporte`, `esporte_original` | VARCHAR | Esporte oficial e nome na fonte |
| `categoria` | VARCHAR | Championship Sport, Emerging Sport ou NCAA Other Sport |
| `times` | INTEGER | Número de times |
| `atletas` | INTEGER | Número de atletas |
| `metodologia_nova` | BOOLEAN | 2025-26 em diante: a NCAA mudou a forma de contar. Cuidado ao comparar com anos anteriores |

Chave: `ano` + `divisao` + `genero` + `esporte_original`. A linha "All Divisions" da fonte não entra (é a soma das divisões; conferido: bate em 100% dos casos).

### `silver.ncaa_times_variacao`
Times criados e encerrados por ano, divisão, gênero e esporte (2001-02 a 2025-26). SQL: [sql/silver/08_ncaa_times_variacao.sql](../sql/silver/08_ncaa_times_variacao.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `ano`, `ano_letivo`, `divisao`, `genero`, `esporte`, `esporte_original`, `categoria` | — | Como em `silver.ncaa_times` |
| `times_criados` | INTEGER | Times criados no ano |
| `times_encerrados` | INTEGER | Times encerrados no ano |
| `saldo` | INTEGER | **Calculado**: criados − encerrados |
| `saldo_informado_fonte` | INTEGER | Saldo ("Net Gain") informado pela NCAA. Difere do calculado em 2 linhas de 2025-26 (erro da fonte) |

### `silver.ncaa_atletas_demografia`
Atletas por ano, divisão, esporte, gênero e raça/etnia (2011-12 a 2024-25). SQL: [sql/silver/09_ncaa_atletas_demografia.sql](../sql/silver/09_ncaa_atletas_demografia.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `ano`, `ano_letivo`, `divisao`, `esporte`, `esporte_original` | — | Como em `silver.ncaa_times` |
| `genero_time` | VARCHAR | Gênero do time (do nome do esporte) |
| `genero_atleta` | VARCHAR | Gênero do atleta. Pode diferir do time (ex.: mulheres no tiro esportivo masculino) |
| `raca_etnia` | VARCHAR | Categoria de raça/etnia da NCAA, traduzida |
| `internacional` | BOOLEAN | Atleta internacional: **não é cidadão dos EUA e está no país com visto** |
| `atletas` | INTEGER | Número de atletas |

Só atletas (técnicos não entram). Conferido: a soma de 2024-25 (556.687) bate com `silver.ncaa_times` (555.850), diferença de 0,15%.

### `silver.ncaa_pais_totais`
Total de atletas por país de origem (NCAA D1 e D2, 2014-15 a 2021-22). SQL: [sql/silver/10_ncaa_pais_totais.sql](../sql/silver/10_ncaa_pais_totais.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `ano`, `ano_letivo` | INTEGER, VARCHAR | Ano letivo |
| `divisao` | VARCHAR | NCAA D1, NCAA D2 ou NCAA D1 + D2 |
| `pais` | VARCHAR | País de origem, em inglês e maiúsculas, como na fonte (ex.: BRAZIL) |
| `brasil`, `eua` | BOOLEAN | Atalhos para filtrar Brasil e EUA |
| `atletas` | INTEGER | Número de atletas (sem contar duas vezes quem joga dois esportes) |
| `versao_planilha` | INTEGER | Versão da planilha usada: a mais recente que tem aquele ano |

País de origem = **endereço de origem** do atleta (critério diferente do "internacional" da demografia).

### `silver.ncaa_pais_esporte`
Atletas por país de origem e esporte (NCAA D1 e D2, 2014-15 a 2021-22). SQL: [sql/silver/11_ncaa_pais_esporte.sql](../sql/silver/11_ncaa_pais_esporte.sql)

| Coluna | Tipo | Descrição |
|---|---|---|
| `ano`, `ano_letivo`, `divisao` | — | Como em `silver.ncaa_pais_totais` (só D1 e D2 separadas) |
| `esporte`, `esporte_original` | VARCHAR | Esporte oficial e nome na fonte |
| `genero` | VARCHAR | Gênero do time |
| `pais`, `brasil`, `eua` | — | Como em `silver.ncaa_pais_totais` |
| `atletas` | INTEGER | Número de atletas no esporte |
| `versao_planilha` | INTEGER | Versão da planilha usada |

**Atenção:** quem joga dois esportes aparece nos dois. Para o total de um país, use `silver.ncaa_pais_totais`.

### `silver.escolas`
Uma linha por escola de educação básica do Brasil. Fonte: INEP, Censo Escolar 2025 (tabelas de escola e de matrícula). SQL: [sql/silver/12_escolas.sql](../sql/silver/12_escolas.sql)

| Coluna | Tipo | Descrição | Coluna original |
|---|---|---|---|
| `escola_id` | INTEGER | Código INEP da escola. **Chave.** | `CO_ENTIDADE` |
| `nome` | VARCHAR | Nome da escola | `NO_ENTIDADE` |
| `municipio_id` | VARCHAR | Código IBGE do município (liga com `silver.municipios`) | `CO_MUNICIPIO` |
| `municipio`, `uf` | VARCHAR | Município e estado | `NO_MUNICIPIO`, `SG_UF` |
| `distrito` | VARCHAR | Divisão dentro do município (ex.: Água Rasa, em São Paulo) | `NO_DISTRITO` |
| `cnpj` | VARCHAR | CNPJ (só escolas privadas) | `NU_CNPJ_ESCOLA_PRIVADA` |
| `rede` | VARCHAR | Federal, Estadual, Municipal, Privada | `TP_DEPENDENCIA` |
| `categoria_privada` | VARCHAR | Particular, Comunitária, Confessional, Filantrópica (só privadas em atividade) | `TP_CATEGORIA_ESCOLA_PRIVADA` |
| `localizacao` | VARCHAR | Urbana, Rural | `TP_LOCALIZACAO` |
| `situacao` | VARCHAR | Em atividade, Paralisada, Extinta | `TP_SITUACAO_FUNCIONAMENTO` |
| `em_atividade` | BOOLEAN | Atalho para situação = Em atividade | — |
| `tem_quadra` | BOOLEAN | Tem quadra de esportes (coberta ou descoberta). **NULL = sem informação** (escola não está em atividade) | `IN_QUADRA_ESPORTES` |
| `tem_quadra_coberta`, `tem_quadra_descoberta` | BOOLEAN | Tipo de quadra | `IN_QUADRA_ESPORTES_COBERTA`, `_DESCOBERTA` |
| `tem_piscina` | BOOLEAN | Tem piscina | `IN_PISCINA` |
| `tem_material_esportivo` | BOOLEAN | Tem material pedagógico esportivo | `IN_MATERIAL_PED_DESPORTIVA` |
| `matriculas_educacao_basica` | INTEGER | Matrículas na educação básica | `QT_MAT_BAS` |
| `matriculas_fundamental_anos_finais` | INTEGER | Matrículas do 6º ao 9º ano | `QT_MAT_FUND_AF` |
| `matriculas_ensino_medio` | INTEGER | Matrículas no ensino médio regular | `QT_MAT_MED` |
| `oferece_ensino_medio` | BOOLEAN | Tem pelo menos 1 matrícula no ensino médio | — |
| `ano_censo` | INTEGER | Ano do Censo Escolar | `NU_ANO_CENSO` |

Observações:
- Códigos conferidos no dicionário oficial do INEP (Anexo I dos microdados).
- `IN_COMUM_MEDIO_MEDIO` **não** indica oferta de ensino médio (trata de alunos com deficiência em classes comuns); por isso `oferece_ensino_medio` vem do número de matrículas.
- 1.774 escolas em atividade não têm linha na tabela de matrículas (matrículas = NULL), provavelmente por oferecerem só atividades complementares ou atendimento especializado.
- A versão 2025 dos microdados não traz endereço nem telefone.

---

## Camada gold

Modelo estrela para o Power BI. Desenho, diagrama e decisões em [modelo_gold.md](modelo_gold.md). SQL em [sql/gold/](../sql/gold/).

### Dimensões

| Tabela | Chave | Colunas principais |
|---|---|---|
| `dim_ano` | `ano` (ano de término do ano letivo) | `ano_letivo` ('2024-2025'), `ano_letivo_curto` ('24/25'), `metodologia_nova_ncaa` (2025-26 em diante) |
| `dim_genero` | `genero` | `genero_sigla`, `ordem` |
| `dim_esporte` | `esporte` | `esporte_en`, `esporte_quadra`, **`grupo`** (Quadra / Futebol / Outros), `grupo_ordem` |
| `dim_divisao` | `divisao` | `associacao`, `tipo_faculdade` (4 anos / community college), `oferece_bolsa_atletica`, **`em_escopo`**, `ordem` |
| `dim_faculdade` | `unitid` | `nome`, `cidade`, `uf`, `divisao`, `tipo_controle`, `alunos_total`, `custo_anual_internacional_usd`, **`faixa_custo`**, `latitude`, `longitude`, `tem_dados_scorecard` |
| `dim_municipio` | `municipio_id` | `municipio_uf`, `regiao`, `populacao_estimada`, `renda_mediana_per_capita`, **`porte`**, **`quintil_renda`** (1 a 5) |

### Fatos

| Tabela | Uma linha por | Ligações | Números | Pergunta |
|---|---|---|---|---|
| `fato_esporte_faculdade` | faculdade × esporte × gênero (2024-25) | `unitid`, `esporte`, `genero`, `ano` | `times` (1/0), `atletas` (= vagas) | 1 |
| `fato_ncaa_times` | ano × divisão × esporte × gênero (2000-01 a 2025-26) | `ano`, `divisao`, `esporte`, `genero` | `times`, `atletas`, `times_criados`, `times_encerrados`, `saldo_times` | 1 |
| `fato_ncaa_internacionais` | ano × divisão × esporte × gênero do time (2011-12 a 2024-25) | `ano`, `divisao`, `esporte`, `genero` | `atletas`, `atletas_internacionais` | 2 |
| `fato_brasileiros` | ano × divisão × esporte × gênero (D1 e D2, 2014-15 a 2021-22) | `ano`, `divisao`, `esporte`, `genero` | `atletas`, `atletas_estrangeiros`, `atletas_brasileiros` | 2 |
| `fato_bolsas_faculdade` | faculdade × gênero (2024-25) | `unitid`, `genero`, `ano` | `bolsa_atletica_usd`, `atletas` (únicos) | 3 |
| `fato_escolas` | escola em atividade (Censo 2025) | `municipio_id` | `escolas` (sempre 1), `matriculas_ensino_medio`, `matriculas_fundamental_anos_finais`, `matriculas_educacao_basica`; atributos `rede`, `tem_quadra`, `oferece_ensino_medio`, **`perfil_alvo`** | 4 |

Regras de uso:
- **Vagas = atletas no elenco.** As fontes não têm número de vagas abertas; o tamanho do elenco é a medida usada.
- **Médias são razões de somas.** Bolsa média por atleta = `soma(bolsa_atletica_usd) / soma(atletas)`; % de internacionais = `soma(atletas_internacionais) / soma(atletas)`. Nunca faça média de médias.
- **Bolsa média por atleta inclui atletas sem bolsa.** Ela mostra o investimento por atleta, não o valor da bolsa de um bolsista.
- **`fato_brasileiros` e `fato_ncaa_internacionais` usam critérios diferentes de "estrangeiro".** Para a participação do Brasil, use `atletas_brasileiros / atletas_estrangeiros` do mesmo fato.
- **`perfil_alvo`** = escola privada + com quadra + com ensino médio. O critério de renda é do município: combine com `dim_municipio.quintil_renda`.
- Conferido: nenhum valor de ligação sem par nas dimensões, nenhuma linha repetida na granularidade e totais iguais aos da silver.
