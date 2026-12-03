-- Aceites del Valle (empresa ficticia) · datos del ERP para el challenge
-- Compatible con SQLite, PostgreSQL y SQL Server.

CREATE TABLE erp_partidas_lotes (
    lote          VARCHAR(10)   NOT NULL,  -- identificador del lote de extracción
    recibido_en   VARCHAR(19)   NOT NULL,  -- cuándo llegó el lote (AAAA-MM-DD HH:MM:SS)
    documento     VARCHAR(10)   NOT NULL,
    posicion      INTEGER       NOT NULL,
    sociedad      VARCHAR(4)    NOT NULL,
    ejercicio     INTEGER       NOT NULL,
    periodo       INTEGER       NOT NULL,
    cuenta        VARCHAR(10)   NOT NULL,
    importe       DECIMAL(15,2) NOT NULL,  -- debe positivo, haber negativo
    cambio        CHAR(1)       NOT NULL   -- N = nuevo, U = modificado, D = borrado
);

INSERT INTO erp_partidas_lotes VALUES
('L001','2026-01-05 03:00:00','1001',1,'AV01',2026,1,'400100', 500.00,'N'),
('L001','2026-01-05 03:00:00','1001',2,'AV01',2026,1,'110000',-500.00,'N'),
('L001','2026-01-05 03:00:00','1002',1,'AV01',2026,1,'510000', 300.00,'N'),
('L001','2026-01-05 03:00:00','1002',2,'AV01',2026,1,'210000',-200.00,'N'),
('L001','2026-01-05 03:00:00','1002',3,'AV01',2026,1,'210000',-100.00,'N'),
('L001','2026-01-05 03:00:00','1003',1,'AV01',2026,1,'520000', 150.00,'N'),
('L001','2026-01-05 03:00:00','1003',2,'AV01',2026,1,'110000',-150.00,'N'),
('L002','2026-01-06 03:00:00','1002',2,'AV01',2026,1,'210000',-250.00,'U'),
('L002','2026-01-06 03:00:00','1002',3,'AV01',2026,1,'210000', -50.00,'U'),
('L002','2026-01-06 03:00:00','1004',1,'AV01',2026,1,'400100', 800.00,'N'),
('L002','2026-01-06 03:00:00','1004',2,'AV01',2026,1,'110000',-800.00,'N'),
('L002','2026-01-06 03:00:00','1005',1,'AV01',2026,2,'510000', 400.00,'N'),
('L002','2026-01-06 03:00:00','1005',2,'AV01',2026,2,'210000',-400.00,'N'),
('L002','2026-01-06 09:15:00','1002',2,'AV01',2026,1,'210000',-250.00,'U'),
('L002','2026-01-06 09:15:00','1002',3,'AV01',2026,1,'210000', -50.00,'U'),
('L002','2026-01-06 09:15:00','1004',1,'AV01',2026,1,'400100', 800.00,'N'),
('L002','2026-01-06 09:15:00','1004',2,'AV01',2026,1,'110000',-800.00,'N'),
('L002','2026-01-06 09:15:00','1005',1,'AV01',2026,2,'510000', 400.00,'N'),
('L002','2026-01-06 09:15:00','1005',2,'AV01',2026,2,'210000',-400.00,'N'),
('L003','2026-01-07 03:00:00','1003',1,'AV01',2026,1,'520000', 150.00,'D'),
('L003','2026-01-07 03:00:00','1003',2,'AV01',2026,1,'110000',-150.00,'D'),
('L003','2026-01-07 03:00:00','1006',1,'AV01',2026,2,'400100',1000.00,'N'),
('L003','2026-01-07 03:00:00','1006',2,'AV01',2026,2,'110000',-990.00,'N');


-- Totales de control que reporta el ERP por periodo, solo documentos vigentes.
CREATE TABLE erp_totales_control (
    sociedad        VARCHAR(4)    NOT NULL,
    ejercicio       INTEGER       NOT NULL,
    periodo         INTEGER       NOT NULL,
    total_debe      DECIMAL(15,2) NOT NULL,
    total_haber     DECIMAL(15,2) NOT NULL,  -- en positivo
    num_documentos  INTEGER       NOT NULL
);

INSERT INTO erp_totales_control VALUES
('AV01',2026,1,1600.00,1600.00,3),
('AV01',2026,2,1400.00,1400.00,2);


SELECT DISTINCT documento, posicion
FROM erp_partidas_lotes
ORDER BY 1, 2;

SELECT
    documento,
    posicion,
    COUNT(documento) AS total_docs
FROM erp_partidas_lotes
GROUP BY documento, posicion
ORDER BY 1, 2;

SELECT
    documento,
    posicion,
    COUNT(*) AS total
FROM erp_partidas_lotes
GROUP BY documento, posicion
ORDER BY 1, 2;

SELECT
    documento,
    posicion,
    SUM(COUNT(*)) OVER() AS sum_total
FROM erp_partidas_lotes
GROUP BY documento, posicion
ORDER BY 1, 2;

SELECT
    documento,
    posicion,
    COUNT(*) AS dupes
FROM erp_partidas_lotes
GROUP BY documento, posicion
HAVING COUNT(*) > 1
ORDER BY dupes;

SELECT
    documento,
    posicion,
    SUM(COUNT(*)) OVER() AS dupes
FROM erp_partidas_lotes
GROUP BY documento, posicion
HAVING COUNT(*) > 1
ORDER BY 1, 2;

SELECT
    documento,
    posicion,
    SUM(COUNT(*)) OVER() AS dupes
FROM erp_partidas_lotes
GROUP BY documento, posicion
HAVING COUNT(*) = 1
ORDER BY 1, 2;

SELECT * FROM erp_partidas_lotes;

SELECT
    *
FROM erp_partidas_lotes
ORDER BY documento, posicion;

SELECT
    *
FROM erp_partidas_lotes
WHERE lote = 'L001'
ORDER BY recibido_en, documento, posicion;

SELECT
    *
FROM erp_partidas_lotes
WHERE lote = 'L002'
ORDER BY recibido_en, documento, posicion;

SELECT
    *
FROM erp_partidas_lotes
WHERE lote = 'L003'
ORDER BY recibido_en, documento, posicion;

WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER(PARTITION BY documento, posicion ORDER BY recibido_en DESC) AS rn
    FROM erp_partidas_lotes
)
SELECT * FROM ranked WHERE rn = 1;

CREATE VIEW erp_partidas_lotes_vw AS
WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER(PARTITION BY documento, posicion ORDER BY recibido_en DESC) AS rn
    FROM erp_partidas_lotes
)
SELECT
    *,
    CASE WHEN cambio = 'D' THEN 1 ELSE 0 END AS deleted
FROM ranked WHERE rn = 1;

-----------------------------------------------------------------------------------------------
SELECT
    sociedad, ejercicio, periodo,
    SUM(CASE WHEN importe > 0 THEN importe ELSE 0 END) AS total_debe,
    SUM(CASE WHEN importe < 0 THEN importe ELSE 0 END) AS total_haber,
    COUNT(DISTINCT documento) AS num_documentos
FROM erp_partidas_lotes_vw
WHERE deleted = 0
GROUP BY 1, 2, 3;

SELECT
    documento, posicion, COUNT(*) AS filas,
    STRING_AGG(lote || ':' || cambio || ':' || importe, ' -> ' ORDER BY lote, recibido_en) AS history
FROM erp_partidas_lotes
GROUP BY documento, posicion
HAVING COUNT(*) > 1;
