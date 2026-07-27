USE master;
GO
DROP DATABASE IF EXISTS rachas_db;
GO
CREATE DATABASE rachas_db;
GO
USE rachas_db;
GO
CREATE TABLE dbo.historia_saldos (
    identificacion VARCHAR(50) NOT NULL,
    corte_mes DATE NOT NULL,
    saldo DECIMAL(15, 2) NOT NULL,
    PRIMARY KEY (identificacion, corte_mes)
);
CREATE INDEX idx_identificacion ON dbo.historia_saldos(identificacion);
CREATE INDEX idx_corte_mes ON dbo.historia_saldos(corte_mes);
GO
CREATE TABLE dbo.clientes_retiros (
    identificacion VARCHAR(50) PRIMARY KEY,
    fecha_retiro DATE NOT NULL
);
GO
CREATE FUNCTION dbo.clasificar_nivel(@saldo DECIMAL(15,2))
RETURNS VARCHAR(10)
AS BEGIN
    RETURN CASE
        WHEN @saldo < 300000 THEN 'N0'
        WHEN @saldo < 1000000 THEN 'N1'
        WHEN @saldo < 3000000 THEN 'N2'
        WHEN @saldo < 5000000 THEN 'N3'
        ELSE 'N4'
    END;
END;
GO
CREATE PROCEDURE dbo.sp_obtener_rachas
    @fecha_base DATE = NULL,
    @n_meses_minimo INT = 1
AS BEGIN
    SET NOCOUNT ON;
    IF @fecha_base IS NULL SET @fecha_base = CAST(GETDATE() AS DATE);
    WITH historia AS (
        SELECT h.identificacion, h.corte_mes, dbo.clasificar_nivel(h.saldo) AS nivel, r.fecha_retiro
        FROM dbo.historia_saldos h
        LEFT JOIN dbo.clientes_retiros r ON h.identificacion = r.identificacion
        WHERE h.corte_mes <= @fecha_base AND (r.fecha_retiro IS NULL OR h.corte_mes <= r.fecha_retiro)
    ),
    seq AS (
        SELECT identificacion, corte_mes, nivel, ROW_NUMBER() OVER (PARTITION BY identificacion, nivel ORDER BY corte_mes) as seq
        FROM historia
    ),
    rachas AS (
        SELECT identificacion, nivel, corte_mes, DATEADD(MONTH, -(seq - 1), corte_mes) as group_id
        FROM seq
    ),
    agrupadas AS (
        SELECT identificacion, nivel, MAX(corte_mes) as fecha_fin, COUNT(*) as num_meses,
               ROW_NUMBER() OVER (PARTITION BY identificacion ORDER BY COUNT(*) DESC, MAX(corte_mes) DESC) as rn
        FROM rachas
        GROUP BY identificacion, nivel, group_id
        HAVING COUNT(*) >= @n_meses_minimo
    )
    SELECT identificacion, num_meses as racha, fecha_fin, nivel
    FROM agrupadas
    WHERE rn = 1
    ORDER BY identificacion;
END;
GO
