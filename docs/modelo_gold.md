# Modelo da camada gold (modelo estrela)

A gold é organizada para o **Power BI**: tabelas de **fatos** (números para somar ou contar) ligadas a tabelas de **dimensões** (formas de filtrar e agrupar). Várias "estrelas" compartilham as mesmas dimensões, então um filtro (ex.: esporte = Vôlei) vale para todos os gráficos ao mesmo tempo.

## Diagrama

```mermaid
erDiagram
    dim_ano        ||--o{ fato_ncaa_times             : ano
    dim_ano        ||--o{ fato_ncaa_internacionais    : ano
    dim_ano        ||--o{ fato_brasileiros            : ano

    dim_esporte    ||--o{ fato_esporte_faculdade      : esporte
    dim_esporte    ||--o{ fato_ncaa_times             : esporte
    dim_esporte    ||--o{ fato_ncaa_internacionais    : esporte
    dim_esporte    ||--o{ fato_brasileiros            : esporte

    dim_genero     ||--o{ fato_esporte_faculdade      : genero
    dim_genero     ||--o{ fato_ncaa_times             : genero
    dim_genero     ||--o{ fato_ncaa_internacionais    : genero
    dim_genero     ||--o{ fato_brasileiros            : genero
    dim_genero     ||--o{ fato_bolsas_faculdade       : genero

    dim_divisao    ||--o{ dim_faculdade               : divisao
    dim_divisao    ||--o{ fato_ncaa_times             : divisao
    dim_divisao    ||--o{ fato_ncaa_internacionais    : divisao
    dim_divisao    ||--o{ fato_brasileiros            : divisao

    dim_faculdade  ||--o{ fato_esporte_faculdade      : unitid
    dim_faculdade  ||--o{ fato_bolsas_faculdade       : unitid

    dim_municipio  ||--o{ fato_escolas                : municipio_id
```

## Qual tabela responde a qual pergunta

| Pergunta de negócio | Fatos | Dimensões |
|---|---|---|
| 1. Quantos times/vagas existem por divisão, quadra vs. futebol? | `fato_esporte_faculdade` (retrato atual, todas as associações) e `fato_ncaa_times` (histórico NCAA desde 2000-01) | esporte, gênero, divisão, faculdade, ano |
| 2. Em quais esportes internacionais e brasileiros crescem? | `fato_ncaa_internacionais` (2011-12 a 2024-25) e `fato_brasileiros` (2014-15 a 2021-22) | esporte, gênero, divisão, ano |
| 3. Quanto custa cada faculdade e quanto a bolsa cobre? | `fato_bolsas_faculdade` + custos em `dim_faculdade` | faculdade, divisão, gênero |
| 4. Onde estão as escolas com o perfil certo? | `fato_escolas` | município |

## Dimensões

| Tabela | Uma linha por | Chave | Origem |
|---|---|---|---|
| `dim_ano` | ano letivo (2000-01 a 2025-26) | `ano` | gerada |
| `dim_genero` | gênero de time | `genero` | gerada |
| `dim_esporte` | esporte | `esporte` | `silver.esportes` |
| `dim_divisao` | divisão esportiva | `divisao` | EADA + NCAA |
| `dim_faculdade` | faculdade com programa esportivo | `unitid` | `silver.eada_instituicoes` + `silver.faculdades` |
| `dim_municipio` | município brasileiro | `municipio_id` | `silver.municipios` |

## Fatos (próxima etapa)

| Tabela | Uma linha por (granularidade) | Números |
|---|---|---|
| `fato_esporte_faculdade` | faculdade × esporte × gênero (ano letivo 2024-25) | tem time (1/0), atletas |
| `fato_ncaa_times` | ano × divisão × esporte × gênero | times, atletas, times criados, times encerrados |
| `fato_ncaa_internacionais` | ano × divisão × esporte × gênero do time | atletas, atletas internacionais |
| `fato_brasileiros` | ano × divisão × esporte × gênero | atletas brasileiros |
| `fato_bolsas_faculdade` | faculdade × gênero | bolsa atlética (US$), atletas |
| `fato_escolas` | escola | matrículas, tem quadra, perfil-alvo |

## Decisões do modelo

- **Chaves naturais.** As ligações usam os próprios códigos e nomes (`unitid`, `municipio_id`, `esporte`, `divisao`, `ano`), sem criar números artificiais ("surrogate keys"). Os dados são atualizados por substituição completa, então não há histórico de mudanças para controlar, e as chaves naturais deixam o modelo mais fácil de ler.
- **Escopo = divisões com bolsa atlética.** `dim_divisao.em_escopo` marca NCAA D1, NCAA D2, NAIA D1, NAIA D2, NJCAA D1 e NJCAA D2. As outras divisões continuam na gold, para comparação, mas os gráficos principais filtram `em_escopo = true`.
- **Grupo de esporte.** `dim_esporte.grupo` tem três valores, **Quadra**, **Futebol** e **Outros**, para a comparação central do projeto.
- **Datas como ano letivo.** Todas as fontes americanas usam ano letivo; `dim_ano.ano` é o ano de término (2025 = 2024-25).
