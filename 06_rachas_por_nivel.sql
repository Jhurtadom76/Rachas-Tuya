USE rachas_db;
GO
DECLARE @fecha_base DATE = '2024-12-31';

WITH clasificadas AS (
    SELECT identificacion, corte_mes, dbo.clasificar_nivel(saldo) AS nivel
    FROM dbo.historia_saldos
    WHERE corte_mes <= @fecha_base
),
secuencia AS (
    SELECT identificacion, corte_mes, nivel, ROW_NUMBER() OVER (PARTITION BY identificacion, nivel ORDER BY corte_mes) AS seq
    FROM clasificadas
),
rachas AS (
    SELECT identificacion, nivel, DATEADD(MONTH, -(seq - 1), corte_mes) AS grupo, COUNT(*) AS duracion
    FROM secuencia
    GROUP BY identificacion, nivel, DATEADD(MONTH, -(seq - 1), corte_mes)
)
SELECT nivel, COUNT(DISTINCT identificacion) AS clientes, ROUND(AVG(CAST(duracion AS FLOAT)), 2) AS duracion_promedio,
       MIN(duracion) AS duracion_minima, MAX(duracion) AS duracion_maxima
FROM rachas
GROUP BY nivel
ORDER BY nivel;
GO
