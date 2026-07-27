USE rachas_db;
GO
WITH fechas AS (
    SELECT DISTINCT DATETRUNC(MONTH, corte_mes) AS mes FROM dbo.historia_saldos
),
clientes AS (
    SELECT DISTINCT h.identificacion, COALESCE(r.fecha_retiro, '9999-12-31') AS fecha_retiro
    FROM dbo.historia_saldos h
    LEFT JOIN dbo.clientes_retiros r ON h.identificacion = r.identificacion
),
primer_mes AS (
    SELECT identificacion, MIN(DATETRUNC(MONTH, corte_mes)) AS mes
    FROM dbo.historia_saldos GROUP BY identificacion
)
SELECT c.identificacion, f.mes AS corte_mes, COALESCE(h.saldo, 0) AS saldo, 
       dbo.clasificar_nivel(COALESCE(h.saldo, 0)) AS nivel
FROM clientes c
CROSS JOIN fechas f
INNER JOIN primer_mes pm ON c.identificacion = pm.identificacion AND f.mes >= pm.mes
LEFT JOIN dbo.historia_saldos h ON c.identificacion = h.identificacion AND DATETRUNC(MONTH, h.corte_mes) = f.mes
WHERE f.mes <= COALESCE(c.fecha_retiro, '9999-12-31')
ORDER BY c.identificacion, f.mes;
GO
