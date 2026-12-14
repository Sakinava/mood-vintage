-- Se corre completo con MOOD_OWNER despues del script 24. No deja datos.
SET SERVEROUTPUT ON;

DECLARE
    v_cliente NUMBER;
    v_prenda1 NUMBER;
    v_prenda2 NUMBER;
    v_pedido NUMBER;
    v_detalle NUMBER;
    v_venta NUMBER;
    v_disponibles NUMBER;
    v_valor NUMBER;
    v_vendido NUMBER;
    v_anuladas NUMBER;
    v_cant NUMBER;
    v_total NUMBER;
    v_monto NUMBER;
    v_texto VARCHAR2(4000);
    v_datos SYS_REFCURSOR;
BEGIN
    v_disponibles := FN_PRENDAS_DISPONIBLES;
    v_valor := FN_VALOR_INVENTARIO;
    v_vendido := FN_TOTAL_VENDIDO;
    v_anuladas := FN_VENTAS_ANULADAS;

    PKG_CLIENTE.PR_REGISTRAR('Cliente', 'Reporte', NULL, NULL, NULL, NULL, v_cliente);
    PKG_PRENDA.PR_REGISTRAR(1, 'Prueba A', 'M', 5000, v_prenda1);
    PKG_PRENDA.PR_REGISTRAR(1, 'Prueba B', 'M', 7000, v_prenda2);
    IF FN_PRENDAS_DISPONIBLES = v_disponibles + 2 AND FN_VALOR_INVENTARIO = v_valor + 12000 THEN
        DBMS_OUTPUT.PUT_LINE('R01 Inventario suma las dos prendas nuevas: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R01 Inventario suma las dos prendas nuevas: INCORRECTO -> ' || FN_VALOR_INVENTARIO);
    END IF;

    PKG_PEDIDO.PR_REGISTRAR(v_cliente, v_pedido);
    PKG_DETALLE.PR_REGISTRAR(v_pedido, v_prenda2, v_detalle);
    PKG_DETALLE.PR_REGISTRAR(v_pedido, v_prenda1, v_detalle);
    SELECT CLIENTE || ': ' || PRENDAS INTO v_texto FROM VW_PEDIDOS_PENDIENTES WHERE ID_PEDIDO = v_pedido;
    IF v_texto = 'Cliente Reporte: Prueba A, Prueba B' THEN
        DBMS_OUTPUT.PUT_LINE('R02 Pedido pendiente muestra cliente y prendas: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R02 Pedido pendiente muestra cliente y prendas: INCORRECTO -> ' || v_texto);
    END IF;

    PKG_VENTA.PR_REGISTRAR(v_pedido, 'SINPE', v_venta);
    IF FN_TOTAL_VENDIDO = v_vendido + 12000 THEN
        DBMS_OUTPUT.PUT_LINE('R03 La venta suma al total vendido: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R03 La venta suma al total vendido: INCORRECTO -> ' || FN_TOTAL_VENDIDO);
    END IF;

    SELECT COMPRAS, GASTO INTO v_cant, v_total FROM VW_COMPRAS_CLIENTE WHERE ID_CLIENTE = v_cliente;
    IF v_cant = 1 AND v_total = 12000 THEN
        DBMS_OUTPUT.PUT_LINE('R04 Compras y gasto del cliente: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R04 Compras y gasto del cliente: INCORRECTO -> ' || v_cant || ' y ' || v_total);
    END IF;

    SELECT SUM(TOTAL) INTO v_total FROM VW_VENTAS_POR_DIA;
    IF v_total = FN_TOTAL_VENDIDO THEN
        DBMS_OUTPUT.PUT_LINE('R05 Ventas por dia suman el total vendido: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R05 Ventas por dia suman el total vendido: INCORRECTO -> ' || v_total);
    END IF;

    SELECT SUM(TOTAL) INTO v_total FROM VW_VENTAS_POR_PAGO;
    IF v_total = FN_TOTAL_VENDIDO THEN
        DBMS_OUTPUT.PUT_LINE('R06 Ventas por pago suman el total vendido: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R06 Ventas por pago suman el total vendido: INCORRECTO -> ' || v_total);
    END IF;

    SELECT SUM(TOTAL) INTO v_total FROM VW_VENTAS_POR_CATEGORIA;
    IF v_total = FN_TOTAL_VENDIDO THEN
        DBMS_OUTPUT.PUT_LINE('R07 Ventas por categoria suman el total vendido: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R07 Ventas por categoria suman el total vendido: INCORRECTO -> ' || v_total);
    END IF;

    SELECT COUNT(*) INTO v_cant FROM VW_PRENDAS_VENDIDAS WHERE ID_PRENDA IN (v_prenda1, v_prenda2);
    IF v_cant = 2 THEN
        DBMS_OUTPUT.PUT_LINE('R08 Las dos prendas salen como vendidas: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R08 Las dos prendas salen como vendidas: INCORRECTO -> ' || v_cant);
    END IF;

    -- Se lee el cursor que devuelve el paquete
    PKG_REP_VENTAS.PR_POR_PAGO(v_datos);
    v_total := 0;
    LOOP
        FETCH v_datos INTO v_texto, v_cant, v_monto;
        EXIT WHEN v_datos%NOTFOUND;
        v_total := v_total + v_monto;
    END LOOP;
    CLOSE v_datos;
    IF v_total = FN_TOTAL_VENDIDO THEN
        DBMS_OUTPUT.PUT_LINE('R09 El cursor del paquete devuelve las ventas por pago: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R09 El cursor del paquete devuelve las ventas por pago: INCORRECTO -> ' || v_total);
    END IF;

    PKG_VENTA.PR_ELIMINAR(v_venta);
    SELECT COUNT(*) INTO v_cant FROM VW_VENTAS_ANULADAS WHERE ID_VENTA = v_venta;
    IF FN_TOTAL_VENDIDO = v_vendido AND FN_VENTAS_ANULADAS = v_anuladas + 1 AND v_cant = 1 THEN
        DBMS_OUTPUT.PUT_LINE('R10 La venta anulada sale del total y va a anuladas: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R10 La venta anulada sale del total y va a anuladas: INCORRECTO -> ' || FN_TOTAL_VENDIDO);
    END IF;

END;
/

ROLLBACK;

-- Cantidad de objetos del proyecto
SELECT COUNT(*) AS PROCEDIMIENTOS FROM USER_PROCEDURES WHERE OBJECT_TYPE = 'PROCEDURE' OR PROCEDURE_NAME LIKE 'PR_%';
SELECT COUNT(*) AS VISTAS FROM USER_VIEWS;
SELECT COUNT(*) AS FUNCIONES FROM USER_OBJECTS WHERE OBJECT_TYPE = 'FUNCTION';
SELECT COUNT(*) AS PAQUETES FROM USER_OBJECTS WHERE OBJECT_TYPE = 'PACKAGE';
SELECT COUNT(*) AS TRIGGERS FROM USER_TRIGGERS;
SELECT COUNT(*) AS CURSORES_EXPLICITOS FROM USER_SOURCE WHERE TEXT LIKE '%CURSOR C_%IS%';
SELECT COUNT(*) AS CURSORES_DE_SISTEMA FROM USER_SOURCE WHERE TEXT LIKE '%OPEN P_DATOS FOR%';
