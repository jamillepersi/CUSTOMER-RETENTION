# Customer Retention & Sales Analytics

Projeto de análise de dados desenvolvido em **MySQL**, com foco no comportamento dos clientes, retenção e desempenho de vendas de um e-commerce.

## 🎯 Objetivo

Investigar os dados transacionais de um e-commerce para compreender o comportamento de compra dos clientes, identificar padrões de recorrência, analisar o faturamento e gerar indicadores que possam apoiar decisões de negócio.

## 🗂️ Base de dados

**Dataset:** Online Retail II — UCI Machine Learning Repository.

A base contém registros de vendas de um e-commerce, incluindo informações sobre pedidos, produtos, quantidades, preços, clientes, datas e países.

**Período analisado:** dezembro de 2009 a dezembro de 2011.

## 🧹 Tratamento dos dados

Antes das análises, foi realizada uma etapa de exploração e tratamento da base.

Principais procedimentos:

- Identificação de valores nulos.
- Verificação de quantidades e preços inválidos.
- Identificação de pedidos cancelados.
- Criação de uma tabela separada para preservar os dados originais.
- Remoção de registros sem identificação de cliente.
- Exclusão de registros com quantidade ou preço menor ou igual a zero.
- Exclusão de pedidos cancelados.

| Indicador | Resultado |
|---|---:|
| Registros originais | 1.067.371 |
| Registros removidos | 261.840 |
| Registros após tratamento | 805.531 |
| Aproveitamento da base | 75,47% |

O tratamento foi direcionado ao objetivo do projeto: analisar o comportamento de clientes identificados e suas compras válidas.

## 📊 Análises desenvolvidas

### 1. Análise de valor dos clientes
Identificação dos clientes que geram maior receita, utilizando agregações e ordenação dos resultados.

### 2. Frequência de compras
Identificação dos clientes que realizam mais pedidos, considerando pedidos distintos.

### 3. Ticket médio por cliente
Cálculo do valor médio gasto por pedido de cada cliente.

### 4. Primeira e última compra
Identificação do início e da última atividade de compra de cada cliente.

### 5. Análise de recência
Cálculo dos dias desde a última compra e classificação dos clientes em:
- Ativo;
- Em atenção;
- Inativo.

### 6. Clientes recorrentes
Identificação dos clientes que realizaram compras em mais de um mês.

### 7. Faturamento mensal
Análise da receita gerada ao longo do período.

### 8. Crescimento mensal
Comparação do faturamento com o mês anterior, incluindo variação percentual.

### 9. Ranking mensal de clientes
Classificação dos clientes com maior geração de receita em cada mês.

### 10. Segmentação RFM simplificada
Classificação dos clientes com base em três dimensões:

- **Recência (R):** tempo desde a última compra.
- **Frequência (F):** quantidade de pedidos realizados.
- **Monetário (M):** valor total gasto.

Segmentos definidos para o projeto:
- Cliente valioso;
- Cliente frequente;
- Em atenção;
- Inativo.

### 11. Clientes acima da média
Identificação dos clientes cujo valor total gasto está acima da média de gastos da base.

### 12. Primeira compra versus compras posteriores
Comparação entre o valor da primeira compra e o ticket médio das compras seguintes.

### 13. Visão executiva
Consolidação dos principais indicadores de clientes e vendas em consultas de resumo.

## 📈 Principais indicadores

| Indicador | Resultado |
|---|---:|
| Clientes analisados | 5.878 |
| Pedidos | 36.969 |
| Faturamento total | R$ 17.743.429,16 |
| Ticket médio geral | R$ 479,95 |
| Média de pedidos por cliente | 6,29 |
| Clientes recorrentes | 4.100 |
| Clientes inativos | 2.989 |

**Critérios de interpretação:**

- Cliente recorrente: realizou compras em mais de um mês.
- Cliente inativo: estava há mais de 90 dias sem comprar.
- Data de referência para recência: 09/12/2011.

As classificações de recorrência e inatividade não são excludentes. Um cliente pode ter comprado em vários meses e posteriormente se tornar inativo.

## 🛠️ Tecnologias e recursos utilizados

- MySQL
- MySQL Workbench
- SQL

**Principais recursos SQL aplicados:**

- SELECT, WHERE e ORDER BY
- GROUP BY e HAVING
- COUNT, SUM, AVG, MIN e MAX
- CASE WHEN
- DATE_FORMAT e DATEDIFF
- Subqueries
- CTEs (Common Table Expressions)
- ROW_NUMBER()
- RANK()
- LAG()
- Funções de agregação e funções de janela

## 💡 Aprendizados e resultados

O desenvolvimento deste projeto permitiu praticar o processo de análise de dados desde a exploração e preparação da base até a construção de indicadores.

Além da aplicação técnica do SQL, o projeto teve como foco desenvolver o raciocínio analítico por meio de perguntas de negócio, buscando compreender não apenas quanto a empresa vende, mas também como seus clientes se comportam ao longo do tempo.

A análise de recorrência, recência e valor gasto permite levantar oportunidades de investigação relacionadas à retenção, reativação de clientes e relacionamento.

## ⚠️ Limitações da análise

- O faturamento foi calculado a partir de quantidade × preço unitário, considerando os registros mantidos após o tratamento.
- O projeto não calcula lucro, pois não foi realizada uma análise de custos.
- Os critérios de segmentação RFM foram definidos para fins de estudo e podem ser ajustados conforme o contexto de negócio.
- A classificação de inatividade utiliza uma data histórica de referência, correspondente ao final do período disponível na base.

## 👩‍💻 Autoria

**Jamille Silva**

Projeto desenvolvido como parte dos estudos e da construção de portfólio na área de Análise de Dados.
