USE rachas_db;
GO
WITH clasificadas AS (
    SELECT identificacion, corte_mes, dbo.clasificar_nivel(saldo) AS nivel
    FROM dbo.historia_saldos
),
secuencia AS (
    SELECT identificacion, corte_mes, nivel, ROW_NUMBER() OVER (PARTITION BY identificacion, nivel ORDER BY corte_mes) AS seq
    FROM clasificadas
),
rachas AS (
    SELECT identificacion, nivel, corte_mes, DATEADD(MONTH, -(seq - 1), corte_mes) AS grupo
    FROM secuencia
)
SELECT identificacion, nivel, MIN(corte_mes) AS fecha_inicio, MAX(corte_mes) AS fecha_fin, COUNT(*) AS num_meses
FROM rachas
GROUP BY identificacion, nivel, grupo
ORDER BY identificacion, nivel DESC, COUNT(*) DESC;
GO
