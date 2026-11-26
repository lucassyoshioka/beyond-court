# Pesquisa de mercado (26/11/2026)

Duas perguntas de apoio ao projeto:

1. Existem dados de atletas **brasileiros** por esporte nos EUA?
2. A hipótese "o mercado de intercâmbio esportivo é dominado pelo futebol, com pouco investimento em outros esportes" se confirma?

---

## 1. Atletas brasileiros por esporte (NCAA D1 + D2)

A NCAA retirou do site a planilha de atletas por país. Duas versões antigas estão preservadas no Wayback Machine (Internet Archive):

| Versão | Anos cobertos | Endereço arquivado |
|---|---|---|
| 2022 | 2015–2020 | `web.archive.org/web/20220920231417/https://ncaaorg.s3.amazonaws.com/research/demographics/data/RES_DIandDII-SACountryofOriginData.xlsx` |
| 2023 | 2017–2022 | `web.archive.org/web/20231129181219/https://ncaaorg.s3.amazonaws.com/research/demographics/data/2023RES_DIandDII-SACountryofOriginData.xlsx` |

A NCAA corrigiu dados entre as versões (ex.: brasileiros na D1 em 2020 = 249 numa, 268 na outra). Regra: usar a versão 2023 para 2017–2022 e a 2022 só para 2015–2016.

**Brasileiros na NCAA D1 + D2, por esporte (masculino + feminino), versão 2023:**

| Esporte | 2017 | 2018 | 2019 | 2020 | 2021 | 2022 |
|---|---|---|---|---|---|---|
| Futebol (Soccer) | 224 | 233 | 240 | 237 | 202 | 225 |
| Tênis | 201 | 201 | 181 | 181 | 170 | 156 |
| Natação | 89 | 84 | 84 | 85 | 85 | 86 |
| Vôlei | 65 | 69 | 63 | 60 | 58 | 68 |
| Basquete | 25 | 21 | 27 | 28 | 22 | 25 |
| Vôlei de praia | 3 | 5 | 6 | 7 | 6 | 8 |

Primeira leitura (números brutos, ainda sem a camada silver):

- Somando tênis, vôlei, basquete e vôlei de praia, os **esportes de quadra tinham 257 brasileiros em 2022, mais que o futebol (225)**. Ressalva: atletas de mais de um esporte contam uma vez em cada esporte (ex.: quem joga vôlei e vôlei de praia), então 257 pode estar levemente inflado.
- O tênis é o grande esporte de quadra dos brasileiros, mas está **caindo** (201 → 156).
- Vôlei e basquete estão estáveis e pequenos. Ao mesmo tempo, o número total de internacionais nesses esportes cresceu muito (ver `bronze.ncaa_demografia`): o espaço para estrangeiros aumentou, mas os brasileiros não acompanharam.

---

## 2. Empresas de intercâmbio esportivo no Brasil

Não existe ranking oficial nem dado de faturamento. Os números abaixo foram **declarados pelas próprias empresas** nos seus sites e não foram verificados.

| Empresa | Esportes | Foco principal | O que declaram |
|---|---|---|---|
| AC Sports | Não lista; imagem e equipe ligadas ao futebol | Futebol (implícito) | "Mais de 700 atletas embarcados" |
| BR2 Sports | Futebol, vôlei, tênis, natação, basquete e outros ("mais de 20 modalidades") | Futebol (7 de 9 casos de sucesso) | "200+" atletas, "$15M+" em bolsas, desde 2020 |
| FD Sports | Só futebol | Futebol | "200+" atletas colocados |
| EI Brazil | Futebol como "carro-chefe" (reportagem de 2018) | Futebol | Mais de 500 brasileiros embarcados (em 2018) |
| 2SV | Futebol (showcases com universidades) | Futebol | Recrutadora oficial da NAIA no Brasil |
| New Sports Network | Basquete e vôlei | Quadra | "1.000+" atletas atendidos (camp pago, sem bolsa garantida) |
| MM Volleyball | Só vôlei | Quadra | "320+" e "233+" atletas com bolsa (números divergentes no próprio site), desde 2019 |
| EE6M | Não especifica | — | Curso e comunidade pagos, não é agência de colocação |

### Conclusão sobre a hipótese

**Confirmada em parte.**

- ✅ **O futebol domina.** As agências maiores e mais antigas são de futebol ou têm o futebol como carro-chefe. As multiesportivas mostram principalmente casos de futebol.
- ⚠️ **Mas o nicho de quadra não está vazio.** Existem agências focadas em vôlei (MM Volleyball) e em basquete e vôlei (New Sports Network). Elas são menores e especializadas.
- ❓ **Tênis aparece pouco nas agências**, apesar de ser o esporte de quadra com mais brasileiros na NCAA. Isso pode indicar um caminho próprio (academias e federações de tênis) ou um espaço pouco explorado. Vale investigar.

A frase mais segura para o portfólio é: *"O mercado brasileiro de intercâmbio esportivo é concentrado no futebol. Nos esportes de quadra há poucas empresas, e elas são menores e especializadas."* Evitar dizer que não existe nenhuma empresa.

---

## Fontes

- NCAA, International Student-Athlete Participation (página antiga): https://www.ncaa.org/sports/2018/3/21/international-student-athlete-participation.aspx
- Wayback Machine, cópia arquivada da página (jun/2025): https://web.archive.org/web/20250610052708/https://www.ncaa.org/sports/2018/3/21/international-student-athlete-participation.aspx
- Sites das empresas (acessados em 26/11/2026): https://www.ac-sports.com/ · https://www.br2sports.com/ · https://fdsportsusa.com/ · https://www.newsports.com.br/ · https://mmvolei.com.br/ · https://www.embarque6m.com/
- Máquina do Esporte, 2SV e NAIA: https://maquinadoesporte.com.br/noticia/2sv-fecha-com-ong-dos-eua-que-recruta-para-esporte-universitario
- IstoÉ, EI Brazil e taxas das agências: https://istoe.com.br/jovens-atletas-do-brasil-aproveitam-habilidades-para-conseguir-bolsa-e-morar-fora/
- Lance, brasileiras no futebol universitário: https://www.lance.com.br/futebol-internacional/da-escola-a-universidade-brasileiras-ganham-espaco-no-futebol-dos-eua.html
- Terra, bolsas esportivas: https://www.terra.com.br/noticias/educacao/bolsas-esportivas-levam-brasileiros-para-estudar-nos-eua,09891a4045cea310VgnCLD200000bbcceb0aRCRD.html
