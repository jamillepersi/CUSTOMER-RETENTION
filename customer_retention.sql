-- --------------------------------------------------
-- CUSTOMER RETENTION & SALES ANALYTICS  
-- --------------------------------------------------

-- Tema: comportamento, retenção e desempenho de clientes em um e-commerce.

-- Iniciando a base para analise

CREATE DATABASE customer_retention; -- cria a base

USE customer_retention; -- seleciona

CREATE TABLE vendas (
    invoice VARCHAR(20),
    stock_code VARCHAR(20),
    description VARCHAR(255),
    quantity INT,
    invoice_date DATETIME,
    price DECIMAL(10,2),
    customer_id INT,
    country VARCHAR(100)
);  -- criar tabela

LOAD DATA LOCAL INFILE 'C:/Users/Jamille/Downloads/online_retail_2009_2010.csv'
INTO TABLE vendas
CHARACTER SET latin1
FIELDS TERMINATED BY ';'
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
( @invoice, @stock_code, @description, @quantity, @invoice_date, @price, @customer_id, @country )
SET
    invoice = @invoice,
    stock_code = @stock_code,
    description = NULLIF(@description, ''),
    quantity = @quantity,
    invoice_date = STR_TO_DATE(@invoice_date, '%d/%m/%Y %H:%i'),
    price = REPLACE(@price, ',', '.'),
    customer_id = NULLIF(@customer_id, ''),
    country = @country; -- importa a base 1
    
    LOAD DATA LOCAL INFILE 'C:/Users/Jamille/Downloads/online_retail_2010_2011.csv'
INTO TABLE vendas
CHARACTER SET latin1
FIELDS TERMINATED BY ';'
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
( @invoice, @stock_code, @description, @quantity, @invoice_date, @price, @customer_id, @country )
SET
    invoice = @invoice,
    stock_code = @stock_code,
    description = NULLIF(@description, ''),
    quantity = @quantity,
    invoice_date = STR_TO_DATE(@invoice_date, '%d/%m/%Y %H:%i'),
    price = REPLACE(@price, ',', '.'),
    customer_id = NULLIF(@customer_id, ''),
    country = @country; -- importa a base 2
    
    CREATE TABLE vendas_limpa AS SELECT * FROM vendas; -- criando uma tabela nova para tratamento, para não modificar ou perder dados da original
    
    -- --------------------------------------------------------
    -- CONHECENDO A BASE E CORRIGINDO ERROS
     -- --------------------------------------------------------

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT invoice) AS total_pedidos,
    COUNT(DISTINCT customer_id) AS total_clientes,
    COUNT(DISTINCT country) AS total_paises,
    MIN(invoice_date) AS primeira_venda,
    MAX(invoice_date) AS ultima_venda
FROM vendas_limpa; -- resumo geral - levantamento de dados

SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)
        AS clientes_nulos,

    SUM(CASE WHEN description IS NULL THEN 1 ELSE 0 END)
        AS descricoes_nulas,

    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END)
        AS quantidades_invalidas,

    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END)
        AS precos_invalidos,

    SUM(CASE WHEN invoice LIKE 'C%' THEN 1 ELSE 0 END)
        AS linhas_canceladas

FROM vendas_limpa; -- auditoria de qualidade: mapeamento de valores nulos, inválidos e cancelamentos

SELECT
    stock_code,
    description,
    COUNT(*) AS total_registros,
    SUM(quantity) AS quantidade_total
FROM vendas_limpa
WHERE quantity < 0
AND invoice NOT LIKE 'C%'
GROUP BY stock_code, description
ORDER BY total_registros DESC; -- aqui descobrimos quais produtos (ou códigos internos) estão causando aquelas quantidades negativas sem cancelamento, agrupando e ranqueando os maiores responsáveis.

SELECT
    COUNT(*) AS total_original,

    SUM(
        CASE
            WHEN customer_id IS NOT NULL
             AND quantity > 0
             AND price > 0
             AND invoice NOT LIKE 'C%'
            THEN 1
            ELSE 0
        END
    ) AS registros_validos

FROM vendas_limpa;  -- vamos simular e medir o impacto da limpeza antes de apagar qualquer dado, comparando o tamanho atual da tabela com a quantidade exata de linhas que vão sobrar após aplicar todas as regras de qualidade.

-- Desativa temporariamente a proteção
SET SQL_SAFE_UPDATES = 0;

DELETE FROM vendas_limpa
WHERE customer_id IS NULL
   OR quantity <= 0
   OR price <= 0
   OR invoice LIKE 'C%'
   OR invoice IS NULL; --  limpeza definitiva da tabela

-- Reativa a proteção
SET SQL_SAFE_UPDATES = 1;

SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT customer_id) AS total_clientes,
    COUNT(DISTINCT invoice) AS total_pedidos,
    MIN(invoice_date) AS primeira_compra,
    MAX(invoice_date) AS ultima_compra
FROM vendas_limpa; -- resumo final pós-limpeza (validação dos novos números reais) da tabela

select
SUM(quantity * price) AS faturamento_total,
COUNT(DISTINCT invoice) AS quantidade_pedidos,
SUM(quantity * price) / COUNT(DISTINCT invoice) AS ticket_medio
FROM vendas_limpa;

-- ---------------------------------------------
-- ANÁLISE 1 - Valor dos clientes
-- ---------------------------------------------
/* Pergunta:
Quais clientes geram maior receita?
*/
SELECT 
    customer_id,
    SUM(quantity * price) AS valor_gasto
FROM vendas_limpa
GROUP BY customer_id
ORDER BY valor_gasto DESC;

-- -----------------------------------------
-- ANÁLISE 2 — Frequência
-- -----------------------------------------
/* Pergunta:
Quais clientes realizam mais pedidos?
*/

SELECT 
    customer_id,
    COUNT(DISTINCT invoice) AS quantidade_pedido
FROM vendas_limpa
GROUP BY customer_id
ORDER BY quantidade_pedido DESC;

-- ---------------------------------------
-- ANÁLISE 3 — Ticket médio por cliente
-- ---------------------------------------
/* Pergunta:
Quem compra poucas vezes, mas possui pedidos de alto valor?
*/
SELECT
    customer_id,
    SUM(quantity * price) AS valor_total,
    COUNT(DISTINCT invoice) AS quantidade_pedidos,
    SUM(quantity * price) / COUNT(DISTINCT invoice) AS ticket_medio
FROM vendas_limpa
GROUP BY customer_id
ORDER BY ticket_medio DESC;

-- ------------------------------------------
-- ANÁLISE 4 — Primeira e última compra
-- ------------------------------------------
/* Pergunta:
Quando cada cliente começou e quando realizou sua última compra?
*/

SELECT
    customer_id,
    MIN(invoice_date) AS primeira_compra,
    MAX(invoice_date) AS ultima_compra
FROM vendas_limpa
GROUP BY customer_id
ORDER BY primeira_compra;

-- ------------------------------------
-- ANÁLISE 5 — Recência
-- ------------------------------------
/*Pergunta:
Há quanto tempo cada cliente não compra?
*/

SELECT
    customer_id,
    MAX(invoice_date) AS ultima_compra,
    DATEDIFF('2011-12-09', MAX(invoice_date)) AS dias_sem_comprar,
    CASE
WHEN DATEDIFF('2011-12-09', MAX(invoice_date)) <= 30 THEN 'Ativo'
WHEN DATEDIFF('2011-12-09', MAX(invoice_date)) <= 90 THEN 'Em atenção'
ELSE 'Inativo'
    END AS classificacao
FROM vendas_limpa
GROUP BY customer_id
ORDER BY dias_sem_comprar DESC;

-- --------------------------------------
-- ANÁLISE 6 — Clientes recorrentes
-- --------------------------------------
/* Pergunta:
Quais clientes realizaram compras em mais de um período?
*/
SELECT
    customer_id,
    COUNT(DISTINCT DATE_FORMAT(invoice_date, '%Y-%m')) AS meses_com_compra
FROM vendas_limpa
GROUP BY customer_id
HAVING COUNT(DISTINCT DATE_FORMAT(invoice_date, '%Y-%m')) > 1
ORDER BY meses_com_compra DESC;

-- --------------------------------------
-- ANÁLISE 7 — Receita mensal
-- --------------------------------------
/* Pergunta:
Como a receita evoluiu ao longo dos meses?
*/

SELECT
    DATE_FORMAT(invoice_date, '%Y-%m') AS mes,
    SUM(quantity * price) AS faturamento_mensal
FROM vendas_limpa
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY mes ASC;

-- ---------------------------------------
-- ANÁLISE 8 — Crescimento mensal
-- ---------------------------------------
/* Pergunta:
A receita aumentou ou diminuiu em relação ao mês anterior?
*/

WITH faturamento_mensal AS (
    SELECT
        DATE_FORMAT(invoice_date, '%Y-%m') AS mes,
        SUM(quantity * price) AS faturamento
    FROM vendas_limpa
    GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
),
comparacao_mensal AS (
    SELECT
        mes,
        faturamento,
        LAG(faturamento, 1) OVER (ORDER BY mes) AS faturamento_anterior
    FROM faturamento_mensal
)
SELECT
    mes,
    faturamento,
    faturamento_anterior,
    faturamento - faturamento_anterior AS diferenca_faturamento,
    ROUND(
        (faturamento - faturamento_anterior)
        / NULLIF(faturamento_anterior, 0) * 100,
        2
    ) AS variacao_percentual
FROM comparacao_mensal
ORDER BY mes;

-- ---------------------------------
-- ANÁLISE 9 — Ranking mensal
-- ---------------------------------
/* Pergunta:
Quais clientes foram os maiores geradores de receita em cada mês?
*/

SELECT
    customer_id,
    DATE_FORMAT(invoice_date, '%Y-%m') AS mes,
    SUM(quantity * price) AS faturamento,
    RANK() OVER (
        PARTITION BY DATE_FORMAT(invoice_date, '%Y-%m')
        ORDER BY SUM(quantity * price) DESC
    ) AS ranking_mensal
FROM vendas_limpa
GROUP BY mes, customer_id
ORDER BY mes, ranking_mensal;

-- ------------------------------------------
-- ANÁLISE 10 — Segmentação RFM simplificada
-- ------------------------------------------
/*
Vamos criar três dimensões:
- Recência → quanto tempo desde a última compra;
- Frequência → quantidade de pedidos;
- Monetário → quanto o cliente gastou.
Depois:
Pergunta:
Quais perfis de clientes existem na base?
*/

WITH rfm AS (
    SELECT
        customer_id,
-- RECENCIA: dias desde a última compra
        DATEDIFF( '2011-12-09', MAX(invoice_date)) AS recencia,
-- FREQUENCIA: quantidade de pedidos
        COUNT(DISTINCT invoice) AS frequencia,
-- MONETARIO: valor total gasto
        SUM(quantity * price) AS valor_monetario
	FROM vendas_limpa
    GROUP BY customer_id
),
segmentacao AS (
    SELECT
        customer_id,
        recencia,
        frequencia,
        valor_monetario,
	CASE WHEN recencia <= 30
                 AND frequencia >= 10
                 AND valor_monetario >= 5000
                THEN 'Cliente valioso'

            WHEN recencia <= 30
                 AND frequencia >= 5
                THEN 'Cliente frequente'

            WHEN recencia > 90
                THEN 'Inativo'

            ELSE 'Em atencao'

        END AS classificacao

    FROM rfm
)

SELECT
    customer_id,
    recencia,
    frequencia,
    ROUND(valor_monetario, 2) AS valor_monetario,
    classificacao
FROM segmentacao
ORDER BY valor_monetario DESC;

-- ---------------------------------------
-- ANÁLISE 11 — Clientes acima da média
-- ---------------------------------------
/* Pergunta:
Quais clientes possuem receita acima da média dos clientes?
*/

WITH gastos_clientes AS (
    SELECT
        customer_id,
        SUM(quantity * price) AS valor_gasto
    FROM vendas_limpa
    GROUP BY customer_id
)
SELECT *
FROM gastos_clientes
WHERE valor_gasto > (
    SELECT AVG(valor_gasto)
    FROM gastos_clientes
);

-- --------------------------------------------------------
-- ANÁLISE 12 — Primeira compra x comportamento posterior
-- ---------------------------------------------------------
/* Pergunta:
Clientes que fizeram uma segunda compra possuem comportamento diferente dos demais?
*/
WITH compras_por_pedido AS (
    SELECT
        customer_id,
        invoice,
        MIN(invoice_date) AS invoice_date,
        SUM(quantity * price) AS valor_compra
    FROM vendas_limpa
    GROUP BY customer_id, invoice
),

compras_numeradas AS (
    SELECT
        customer_id,
        invoice,
        invoice_date,
        valor_compra,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY invoice_date, invoice
        ) AS numero_compra
    FROM compras_por_pedido
),

comparacao AS (
    SELECT
        customer_id,

        SUM(
            CASE
                WHEN numero_compra = 1 THEN valor_compra
                ELSE 0
            END
        ) AS valor_primeira_compra,

        AVG(
            CASE
                WHEN numero_compra > 1 THEN valor_compra
            END
        ) AS ticket_medio_compras_seguintes,

        COUNT(
            CASE
                WHEN numero_compra > 1 THEN 1
            END
        ) AS quantidade_compras_seguintes

    FROM compras_numeradas
    GROUP BY customer_id
)

SELECT
    customer_id,
    ROUND(valor_primeira_compra, 2) AS valor_primeira_compra,
    ROUND(ticket_medio_compras_seguintes, 2) AS ticket_medio_compras_seguintes,
    quantidade_compras_seguintes,
    ROUND(
        ticket_medio_compras_seguintes - valor_primeira_compra,
        2
    ) AS diferenca_ticket
FROM comparacao
ORDER BY diferenca_ticket DESC;

-- ----------------------------------------------
-- ANÁLISE 13 — Visão executiva
-- ----------------------------------------------
/*
 pergunta: qual é a situação da nossa base de clientes e como está o desempenho das vendas?
*/

WITH indicadores_clientes AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice) AS quantidade_pedidos,
        SUM(quantity * price) AS valor_gasto,
        MAX(invoice_date) AS ultima_compra,
        COUNT(DISTINCT DATE_FORMAT(invoice_date, '%Y-%m')) AS meses_com_compra
    FROM vendas_limpa
    GROUP BY customer_id
),

resumo_clientes AS (
    SELECT
        COUNT(*) AS total_clientes,
        SUM(quantidade_pedidos) AS total_pedidos,
        SUM(valor_gasto) AS faturamento_total,
        AVG(quantidade_pedidos) AS frequencia_media,

        SUM(
            CASE
                WHEN meses_com_compra > 1 THEN 1
                ELSE 0
            END
        ) AS clientes_recorrentes,

        SUM(
            CASE
                WHEN DATEDIFF('2011-12-09', ultima_compra) > 90 THEN 1
                ELSE 0
            END
        ) AS clientes_inativos

    FROM indicadores_clientes
)

SELECT
    total_clientes,
    total_pedidos,
    ROUND(faturamento_total, 2) AS faturamento_total,
    ROUND(faturamento_total / total_pedidos, 2) AS ticket_medio,
    ROUND(frequencia_media, 2) AS frequencia_media,
    clientes_recorrentes,
    clientes_inativos
FROM resumo_clientes;

-- faturamento mensal
SELECT
    DATE_FORMAT(invoice_date, '%Y-%m') AS mes,
    SUM(quantity * price) AS faturamento
FROM vendas_limpa
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY mes;

-- Distribuição dos clientes por segmento
WITH indicadores_clientes AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice) AS quantidade_pedidos,
        SUM(quantity * price) AS valor_gasto,
        MAX(invoice_date) AS ultima_compra
    FROM vendas_limpa
    GROUP BY customer_id
),

segmentacao_rfm AS (
    SELECT
        CASE
            WHEN DATEDIFF('2011-12-09', ultima_compra) <= 30
                 AND quantidade_pedidos >= 10
                 AND valor_gasto >= 5000
                THEN 'Cliente valioso'

            WHEN DATEDIFF('2011-12-09', ultima_compra) <= 30
                 AND quantidade_pedidos >= 5
                THEN 'Cliente frequente'

            WHEN DATEDIFF('2011-12-09', ultima_compra) > 90
                THEN 'Inativo'

            ELSE 'Em atencao'
        END AS classificacao,

        COUNT(*) AS quantidade_clientes

    FROM indicadores_clientes
    GROUP BY classificacao
)

SELECT
    classificacao,
    quantidade_clientes
FROM segmentacao_rfm
ORDER BY quantidade_clientes DESC;


-- ---------------------------------------------------
-- CONCLUSAO DO PROJETO
-- CUSTOMER RETENTION & SALES ANALYTICS
-- ---------------------------------------------------

/*
OBJETIVO:
Analisar o comportamento dos clientes e o desempenho das vendas
de um e-commerce, identificando padrões de consumo, frequência,
recorrência e oportunidades de melhoria na retenção.

ETAPAS REALIZADAS:

1. IMPORTACAO E EXPLORACAO:
   - Importação de duas bases de vendas.
   - Análise da estrutura e do período dos dados.
   - Identificação de valores nulos, registros inválidos e cancelamentos.

2. TRATAMENTO DOS DADOS:
   - Criação de uma tabela separada para preservar os dados originais.
   - Remoção de registros sem identificação de cliente.
   - Exclusão de quantidades e preços inválidos.
   - Exclusão de pedidos cancelados.

3. ANALISE DE CLIENTES:
   - Identificação dos clientes com maior valor gasto.
   - Análise da frequência de compras e do ticket médio.
   - Identificação da primeira e da última compra.
   - Cálculo da recência e identificação de clientes recorrentes.
   - Comparação entre a primeira compra e as compras posteriores.

4. ANALISE DE VENDAS:
   - Cálculo do faturamento mensal.
   - Comparação da receita entre períodos.
   - Análise do crescimento mensal.
   - Ranking dos clientes por faturamento em cada mês.

5. SEGMENTACAO E VISAO EXECUTIVA:
   - Aplicação de uma segmentação RFM simplificada.
   - Identificação de clientes acima da média de gastos.
   - Consolidação dos principais indicadores do negócio.

PRINCIPAIS RESULTADOS:

- Base tratada com 805.531 registros.
- 5.878 clientes identificados.
- 36.969 pedidos analisados.
- Faturamento total de R$ 17.743.429,16.
- Ticket médio geral de R$ 479,95.
- Média de 6,29 pedidos por cliente.
- 4.100 clientes realizaram compras em mais de um mês.
- 2.989 clientes estavam há mais de 90 dias sem comprar,
  considerando 09/12/2011 como data de referência.

CONCLUSAO:

A análise permitiu transformar registros transacionais em
indicadores de desempenho e comportamento dos clientes.

Os resultados mostram a importância de observar não apenas
o faturamento, mas também a frequência de compra, o valor
gerado por cliente e o tempo desde a última compra.

A identificação de clientes recorrentes e de clientes
inativos permite direcionar investigações e possíveis
estratégias de relacionamento, retenção e reativação.

O projeto demonstra como o SQL pode ser utilizado para
organizar, tratar e analisar grandes volumes de dados,
apoiando a compreensão do negócio e a tomada de decisões.

OBSERVACAO:
A classificação de clientes recorrentes e inativos utiliza
critérios diferentes. Um cliente pode ter comprado em vários
meses e, posteriormente, ter ficado inativo.

A segmentação RFM utiliza critérios definidos para este
projeto e não representa uma classificação universal.

-----------------------------------------------------
FIM DO PROJETO
------------------------------------------------------
*/