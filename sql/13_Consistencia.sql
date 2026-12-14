-- =========================================================
-- PRUEBA 1: COMPARAR TOTAL DEL PEDIDO CON TOTAL DE VENTA
-- =========================================================

SELECT
    P.ID_PEDIDO,
    P.TOTAL AS TOTAL_PEDIDO,
    V.MONTO_TOTAL AS TOTAL_VENTA,
    CASE
        WHEN P.TOTAL = V.MONTO_TOTAL THEN 'CORRECTO'
        ELSE 'DIFERENCIA'
    END AS RESULTADO
FROM MOOD_OWNER.PEDIDO P
INNER JOIN MOOD_OWNER.VENTA V
    ON V.ID_PEDIDO = P.ID_PEDIDO
ORDER BY P.ID_PEDIDO;


-- =========================================================
-- PRUEBA 2: VALIDAR LA FUNCION FN_TOTAL_PEDIDO
-- =========================================================

SELECT
    P.ID_PEDIDO,
    P.TOTAL AS TOTAL_PEDIDO,
    MOOD_OWNER.FN_TOTAL_PEDIDO(P.ID_PEDIDO) AS TOTAL_FUNCION,
    CASE
        WHEN P.TOTAL = MOOD_OWNER.FN_TOTAL_PEDIDO(P.ID_PEDIDO)
        THEN 'CORRECTO'
        ELSE 'DIFERENCIA'
    END AS RESULTADO
FROM MOOD_OWNER.PEDIDO P
ORDER BY P.ID_PEDIDO;


-- =========================================================
-- PRUEBA 3: VERIFICAR ESTADO DE LAS PRENDAS
-- =========================================================

SELECT
    P.ID_PEDIDO,
    P.ESTADO AS ESTADO_PEDIDO,
    D.ID_PRENDA,
    PR.NOMBRE AS PRENDA,
    PR.ESTADO_DISPONIBILIDAD,
    CASE
        WHEN P.ESTADO = 'Completado'
             AND PR.ESTADO_DISPONIBILIDAD = 'VENDIDA'
        THEN 'CORRECTO'
        WHEN P.ESTADO = 'Cancelado'
             AND PR.ESTADO_DISPONIBILIDAD = 'DISPONIBLE'
        THEN 'CORRECTO'
        WHEN P.ESTADO = 'Cancelado'
        THEN 'CORRECTO (VENDIDA DE NUEVO)'
        ELSE 'REVISAR'
    END AS RESULTADO
FROM MOOD_OWNER.PEDIDO P
INNER JOIN MOOD_OWNER.DETALLE_PEDIDO D
    ON D.ID_PEDIDO = P.ID_PEDIDO
INNER JOIN MOOD_OWNER.PRENDA PR
    ON PR.ID_PRENDA = D.ID_PRENDA
INNER JOIN MOOD_OWNER.VENTA V
    ON V.ID_PEDIDO = P.ID_PEDIDO
ORDER BY P.ID_PEDIDO, D.ID_PRENDA;


-- =========================================================
-- PRUEBA 4: VERIFICAR REGISTROS EN BITACORA
-- =========================================================

SELECT
    B.ID_BITACORA,
    B.TABLA_AFECTADA,
    B.OPERACION,
    B.ID_REGISTRO,
    B.USUARIO_BD,
    B.FECHA_EVENTO,
    B.DESCRIPCION
FROM MOOD_OWNER.BITACORA B
ORDER BY B.FECHA_EVENTO DESC;