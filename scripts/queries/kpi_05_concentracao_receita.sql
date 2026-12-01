WITH receita_produto AS (
    SELECT
        dp.ProductName AS Produto,
        dp.CategoryName AS Categoria,
        SUM(fv.LineTotal) AS Receita
    FROM FactVendas fv
    INNER JOIN DimProduto dp ON fv.ProdutoKey = dp.ProdutoKey
    GROUP BY dp.ProductName, dp.CategoryName
),
acumulado AS (
    SELECT
        Produto,
        Categoria,
        Receita,
        SUM(Receita) OVER (ORDER BY Receita DESC, Produto) AS ReceitaAcumulada,
        SUM(Receita) OVER () AS ReceitaTotal,
        ROW_NUMBER() OVER (ORDER BY Receita DESC, Produto) AS Posicao
    FROM receita_produto
)
SELECT
    Posicao,
    Produto,
    Categoria,
    ROUND(Receita, 2) AS Receita,
    ROUND(Receita / NULLIF(ReceitaTotal, 0) * 100, 2) AS ParticipacaoPercentual,
    ROUND(ReceitaAcumulada / NULLIF(ReceitaTotal, 0) * 100, 2) AS ParticipacaoAcumulada,
    CASE
        WHEN ReceitaAcumulada / NULLIF(ReceitaTotal, 0) <= 0.80 THEN 'Classe A'
        ELSE 'Cauda longa'
    END AS ClassePareto
FROM acumulado
ORDER BY Posicao;
