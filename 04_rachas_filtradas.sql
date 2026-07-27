USE rachas_db;
GO
DECLARE @fecha_base DATE = '2024-12-31';
DECLARE @n_meses_minimo INT = 3;

WITH clasificadas AS (
    SELECT h.identificacion, h.corte_mes, dbo.clasificar_nivel(h.saldo) AS nivel, r.fecha_retiro
    FROM dbo.historia_saldos h
    LEFT JOIN dbo.clientes_retiros r ON h.identificacion = r.identificacion
    WHERE h.corte_mes <= @fecha_base AND (r.fecha_retiro IS NULL OR h.corte_mes <= r.fecha_retiro)
),
secuencia AS (
    SELECT identificacion, corte_mes, nivel, ROW_NUMBER() OVER (PARTITION BY identificacion, nivel ORDER BY corte_mes) AS seq
    FROM clasificadas
),
rachas AS (
    SELECT identificacion, nivel, corte_mes, DATEADD(MONTH, -(seq - 1), corte_mes) AS grupo
    FROM secuencia
),
agrupadas AS (
    SELECT identificacion, nivel, MAX(corte_mes) AS fecha_fin, COUNT(*) AS num_meses,
           ROW_NUMBER() OVER (PARTITION BY identificacion ORDER BY COUNT(*) DESC, MAX(corte_mes) DESC) AS rn
    FROM rachas
    GROUP BY identificacion, nivel, grupo
    HAVING COUNT(*) >= @n_meses_minimo
)
SELECT identificacion, num_meses AS racha, fecha_fin, nivel
FROM agrupadas
WHERE rn = 1
ORDER BY identificacion;
GO
