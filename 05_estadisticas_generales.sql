USE rachas_db;
GO
SELECT 
    COUNT(DISTINCT identificacion) AS clientes,
    COUNT(*) AS registros,
    MIN(corte_mes) AS fecha_minima,
    MAX(corte_mes) AS fecha_maxima,
    ROUND(AVG(CAST(saldo AS FLOAT)), 2) AS saldo_promedio,
    MIN(saldo) AS saldo_minimo,
    MAX(saldo) AS saldo_maximo
FROM dbo.historia_saldos;
GO
