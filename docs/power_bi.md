# Guia: conectar o Power BI à camada gold

O Power BI lê a camada gold a partir de arquivos **Parquet** (um por tabela), gerados pelo script `database/exportar_gold.py`. Não é preciso instalar driver nenhum.

## 1. Instalar o Power BI Desktop

O Power BI Desktop é gratuito e só existe para Windows. A forma mais simples de instalar é pela **Microsoft Store**: procure por "Power BI Desktop" e clique em Instalar. Pela Store, ele se atualiza sozinho.

## 2. Gerar os arquivos

Na pasta do projeto, rode a cadeia completa (ou só o último comando, se o banco já estiver atualizado):

```powershell
.\.venv\Scripts\python.exe database\rodar_sql.py silver
.\.venv\Scripts\python.exe database\rodar_sql.py gold
.\.venv\Scripts\python.exe database\exportar_gold.py
```

Os arquivos ficam em `data\powerbi\` (12 arquivos `.parquet`).

## 3. Carregar as tabelas

Para não repetir o caminho da pasta 12 vezes, primeiro crie um **parâmetro** com ele.

**3.1. Criar o parâmetro `PastaDados`**
1. Página Inicial → **Transformar dados** (abre o Power Query).
2. **Gerenciar Parâmetros** → **Novo Parâmetro**.
3. Nome: `PastaDados`. Tipo: **Texto**. Valor atual: o caminho completo da pasta, **terminando com `\`**. Exemplo: `C:\Users\<seu usuário>\beyond-court\data\powerbi\`
4. OK.

**3.2. Criar uma consulta por tabela**
Para cada uma das 12 tabelas abaixo:
1. No Power Query: **Nova Fonte** → **Consulta Nula**.
2. **Editor Avançado** → apague o conteúdo e cole (trocando `dim_ano` pelo nome da tabela):
   ```
   let
       Fonte = Parquet.Document(File.Contents(PastaDados & "dim_ano.parquet"))
   in
       Fonte
   ```
3. **Concluído**, e renomeie a consulta com o nome da tabela (painel da direita → Nome).

Tabelas: `dim_ano`, `dim_genero`, `dim_esporte`, `dim_divisao`, `dim_faculdade`, `dim_municipio`, `fato_esporte_faculdade`, `fato_ncaa_times`, `fato_ncaa_internacionais`, `fato_brasileiros`, `fato_bolsas_faculdade`, `fato_escolas`.

4. Clique com o botão direito no parâmetro `PastaDados` e **desmarque "Habilitar carga"** (ele não é uma tabela).
5. **Fechar e Aplicar**.

> Dica: o Power BI pode criar relações sozinho ao carregar. Antes de carregar, vá em Arquivo → Opções → Arquivo Atual → Carregamento de Dados e **desmarque "Detectar automaticamente novas relações"**. Assim você cria só as relações certas, da lista abaixo.

## 4. Criar as relações

**Jeito rápido (recomendado): visão TMDL.** O arquivo [powerbi/relacoes.tmdl](../powerbi/relacoes.tmdl) cria as 21 relações de uma vez:
1. No Power BI, clique no último ícone da barra da esquerda (**Exibição TMDL**).
2. Apague o texto de exemplo, cole o conteúdo de `relacoes.tmdl` e clique em **Aplicar**.
3. Se aparecer o aviso "Uma ou mais relações foram modificadas e precisam ser atualizadas", clique em **Atualizar agora**.
4. No painel Dados → aba **Modelo**, deve aparecer **Relações (21)**.

**Jeito manual: Exibição de Modelo.** Todas as relações são **Muitos para um (\*:1)**, com **direção de filtro única** (da dimensão para o fato). Arraste a coluna do fato até a coluna da dimensão.

| # | Fato / tabela (lado "muitos") | Coluna | Dimensão (lado "um") |
|---|---|---|---|
| 1 | `fato_esporte_faculdade` | `unitid` | `dim_faculdade` |
| 2 | `fato_esporte_faculdade` | `esporte` | `dim_esporte` |
| 3 | `fato_esporte_faculdade` | `genero` | `dim_genero` |
| 4 | `fato_esporte_faculdade` | `ano` | `dim_ano` |
| 5 | `fato_bolsas_faculdade` | `unitid` | `dim_faculdade` |
| 6 | `fato_bolsas_faculdade` | `genero` | `dim_genero` |
| 7 | `fato_bolsas_faculdade` | `ano` | `dim_ano` |
| 8 | `dim_faculdade` | `divisao` | `dim_divisao` |
| 9 | `fato_ncaa_times` | `ano` | `dim_ano` |
| 10 | `fato_ncaa_times` | `divisao` | `dim_divisao` |
| 11 | `fato_ncaa_times` | `esporte` | `dim_esporte` |
| 12 | `fato_ncaa_times` | `genero` | `dim_genero` |
| 13 | `fato_ncaa_internacionais` | `ano` | `dim_ano` |
| 14 | `fato_ncaa_internacionais` | `divisao` | `dim_divisao` |
| 15 | `fato_ncaa_internacionais` | `esporte` | `dim_esporte` |
| 16 | `fato_ncaa_internacionais` | `genero` | `dim_genero` |
| 17 | `fato_brasileiros` | `ano` | `dim_ano` |
| 18 | `fato_brasileiros` | `divisao` | `dim_divisao` |
| 19 | `fato_brasileiros` | `esporte` | `dim_esporte` |
| 20 | `fato_brasileiros` | `genero` | `dim_genero` |
| 21 | `fato_escolas` | `municipio_id` | `dim_municipio` |

A relação 8 liga uma dimensão a outra: é ela que faz o filtro de divisão chegar a `fato_esporte_faculdade` e `fato_bolsas_faculdade` (divisão → faculdade → fato).

## 5. Ajustes de ordenação

Para os gráficos aparecerem na ordem certa (e não em ordem alfabética), cole [powerbi/ordenacao.tmdl](../powerbi/ordenacao.tmdl) na visão TMDL e clique em **Aplicar**. Ou, à mão, selecione a coluna e use **Ferramentas de coluna → Classificar por coluna**:

| Coluna | Classificar por |
|---|---|
| `dim_divisao[divisao]` | `dim_divisao[ordem]` |
| `dim_esporte[grupo]` | `dim_esporte[grupo_ordem]` |
| `dim_genero[genero]` | `dim_genero[ordem]` |
| `dim_ano[ano_letivo_curto]` | `dim_ano[ano]` |

Também vale **ocultar** as colunas de ligação nos fatos (botão direito → Ocultar na exibição de relatório), para usar sempre as colunas das dimensões nos filtros.

## 6. Medidas (DAX)

São **17 medidas**, cada uma guardada na tabela de fatos que ela usa. O jeito rápido é pela visão TMDL, com o arquivo [powerbi/medidas.tmdl](../powerbi/medidas.tmdl), que já traz a formatação (milhar, porcentagem e US$):
1. Exibição TMDL → aba **+** (novo script) → cole o conteúdo de `medidas.tmdl` → **Aplicar**.
2. O editor mostra 6 avisos "Cannot find name '[...]'" nas medidas que usam outras medidas. **Pode ignorar**: elas são criadas pelo próprio script, e o Power BI aplica normalmente.
3. No painel Dados → aba **Modelo**, deve aparecer **Medidas (17)**.

Três cuidados que apareceram na prática:
- Uma medida **não pode ter o mesmo nome de uma coluna** da tabela, e o Power BI não diferencia maiúsculas de minúsculas. Por isso a medida se chama `Total de times`: a tabela `fato_esporte_faculdade` já tem a coluna `times`.
- Os nomes de medida estão **sem acento** (`Bolsa media`, `Bolsa atletica`), como no arquivo TMDL.
- Regra do projeto: **médias e porcentagens são sempre soma ÷ soma** (`DIVIDE`), nunca média de médias.

As fórmulas, para referência (para criar à mão, use **Nova medida** em cada tabela de fatos):

```dax
-- Pergunta 1: vagas (vagas = atletas no elenco)
Total de times = SUM ( fato_esporte_faculdade[times] )
Vagas = SUM ( fato_esporte_faculdade[atletas] )
Faculdades com time =
    CALCULATE ( DISTINCTCOUNT ( fato_esporte_faculdade[unitid] ), fato_esporte_faculdade[times] = 1 )
Times NCAA = SUM ( fato_ncaa_times[times] )
Atletas NCAA = SUM ( fato_ncaa_times[atletas] )
Saldo de times NCAA = SUM ( fato_ncaa_times[saldo_times] )

-- Pergunta 2: internacionais e brasileiros
Internacionais = SUM ( fato_ncaa_internacionais[atletas_internacionais] )
% Internacionais = DIVIDE ( [Internacionais], SUM ( fato_ncaa_internacionais[atletas] ) )
Brasileiros = SUM ( fato_brasileiros[atletas_brasileiros] )
% Brasileiros entre estrangeiros =
    DIVIDE ( [Brasileiros], SUM ( fato_brasileiros[atletas_estrangeiros] ) )

-- Pergunta 3: custo e bolsa
-- A bolsa de times mistos não tem atletas correspondentes, por isso fica de fora da média
Bolsa atletica (US$) = SUM ( fato_bolsas_faculdade[bolsa_atletica_usd] )
Bolsa media por atleta (US$) =
    DIVIDE (
        CALCULATE ( [Bolsa atletica (US$)], dim_genero[genero] <> "Misto" ),
        SUM ( fato_bolsas_faculdade[atletas] )
    )
Custo mediano internacional (US$) = MEDIAN ( dim_faculdade[custo_anual_internacional_usd] )
% do custo coberto pela bolsa =
    DIVIDE ( [Bolsa media por atleta (US$)], [Custo mediano internacional (US$)] )

-- Pergunta 4: escolas
Escolas-alvo = CALCULATE ( SUM ( fato_escolas[escolas] ), fato_escolas[perfil_alvo] = TRUE () )
Alunos do EM nas escolas-alvo =
    CALCULATE ( SUM ( fato_escolas[matriculas_ensino_medio] ), fato_escolas[perfil_alvo] = TRUE () )
Escolas-alvo por 100 mil hab. =
    DIVIDE ( [Escolas-alvo], SUM ( dim_municipio[populacao_estimada] ) ) * 100000
```

Formate as medidas de `%` como **Porcentagem** e as de US$ como **Moeda** (Ferramentas de medida → Formato).

### Conferência

Na **Visualização de consultas DAX** (4º ícone da barra da esquerda), esta consulta deve devolver os mesmos números calculados direto no banco (ex.: NCAA D1 = custo mediano US$ 50.948, bolsa média US$ 20.657, 41% coberto, 25.450 vagas em quadra e 17.378 no futebol):

```dax
EVALUATE
SUMMARIZECOLUMNS (
    dim_divisao[ordem], dim_divisao[divisao],
    TREATAS ( { TRUE () }, dim_divisao[em_escopo] ),
    "Custo mediano", [Custo mediano internacional (US$)],
    "Bolsa media", [Bolsa media por atleta (US$)],
    "% coberto", [% do custo coberto pela bolsa],
    "Vagas quadra", CALCULATE ( [Vagas], dim_esporte[grupo] = "Quadra" ),
    "Vagas futebol", CALCULATE ( [Vagas], dim_esporte[grupo] = "Futebol" )
)
ORDER BY dim_divisao[ordem]
```

Conferido em 26/11/2026: os 6 resultados bateram com o banco.

## 7. Filtro de escopo

Na maioria das páginas, adicione um filtro de página `dim_divisao[em_escopo] = Verdadeiro` (só divisões com bolsa atlética). Atenção: esse filtro não afeta `fato_escolas`, que não tem divisão.

## 8. Tema e títulos

- **Tema:** [powerbi/tema_beyond_court.json](../powerbi/tema_beyond_court.json), importado em **Design → Importar tema**. A 1ª cor (laranja, cor de quadra) fica com **Quadra** e a 2ª (azul-marinho) com **Futebol**, porque `grupo` está ordenado por `grupo_ordem`.
- **Títulos:** cada gráfico tem um título que diz o achado (Formatar visual → Geral → Título), e o subtítulo automático foi desligado.
- **Cabeçalhos da tabela de municípios:** renomeados só para o visual (duplo clique no campo em Colunas).

## 9. Páginas do relatório

O arquivo do relatório fica em `powerbi/beyond_court.pbix`. Páginas montadas:

| Página | Filtros da página | Visuais |
|---|---|---|
| 1. Vagas | `em_escopo` = True; `grupo` = Quadra ou Futebol | Barras: Vagas por divisão (legenda: grupo). Barras: Vagas por esporte (legenda: gênero), ordenado por Vagas. Linha: Times NCAA por ano letivo (legenda: grupo) |
| 2. Crescimento | `em_escopo` = True; `grupo` = Quadra ou Futebol | Linha: Internacionais por ano letivo (legenda: esporte). Linha: Brasileiros por ano letivo (legenda: esporte). Barras: % Brasileiros entre estrangeiros por esporte |
| 3. Custo e bolsa | `em_escopo` = True | Barras: Custo mediano internacional e Bolsa média por atleta, por divisão. Colunas: % do custo coberto pela bolsa por divisão. Tabela: Faculdades com time por faixa de custo |
| 4. Escolas | — | Tabela: município, renda mediana (agregação: Mediana), Escolas-alvo, Alunos do EM, ordenada por Escolas-alvo. Colunas: Escolas-alvo por quintil de renda (clicar numa coluna filtra a tabela) |

Prints em [docs/img/](img/).

Ideias originais de visuais, para referência:

| Página | Pergunta | Visuais sugeridos |
|---|---|---|
| Vagas | 1 | Barras empilhadas: `Vagas` por `dim_divisao[divisao]` e `dim_esporte[grupo]`; matriz esporte × gênero; linha de `Times NCAA` por ano |
| Crescimento | 2 | Linhas: `Internacionais` por `dim_ano[ano_letivo_curto]` e esporte; barras: `% Brasileiros entre estrangeiros` por esporte |
| Custo e bolsa | 3 | Barras: `Custo mediano internacional` e `Bolsa média por atleta` por divisão; mapa de `dim_faculdade` (latitude/longitude) |
| Escolas | 4 | Mapa de municípios; tabela de municípios com `Escolas-alvo`, `Alunos do EM nas escolas-alvo` e renda; segmentação por `dim_municipio[quintil_renda]` e `porte` |

## 10. Atualizar os dados

Quando os dados mudarem: rode os comandos do passo 2 e, no Power BI, clique em **Página Inicial → Atualizar**.
