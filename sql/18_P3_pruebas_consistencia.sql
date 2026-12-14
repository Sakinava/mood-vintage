-- Se corre completo con MOOD_OWNER, antes y despues del script 19.
SET SERVEROUTPUT ON;

INSERT INTO CATEGORIA VALUES (920001, 'Prueba', 'Prueba de consistencia');
INSERT INTO CLIENTE (ID_CLIENTE, NOMBRE) VALUES (920001, 'Cliente Prueba');
INSERT INTO PRENDA (ID_PRENDA, ID_CATEGORIA, NOMBRE, PRECIO, ESTADO_DISPONIBILIDAD) VALUES (920001, 920001, 'Prenda uno', 5000, 'DISPONIBLE');
INSERT INTO PRENDA (ID_PRENDA, ID_CATEGORIA, NOMBRE, PRECIO, ESTADO_DISPONIBILIDAD) VALUES (920002, 920001, 'Prenda dos', 7000, 'DISPONIBLE');
INSERT INTO PRENDA (ID_PRENDA, ID_CATEGORIA, NOMBRE, PRECIO, ESTADO_DISPONIBILIDAD) VALUES (920003, 920001, 'Prenda tres', 9000, 'DISPONIBLE');

-- C01 a C07: se compran dos prendas y se revisa como quedo todo
DECLARE
    v_pedido NUMBER;
    v_venta NUMBER;
    v_total NUMBER;
    v_monto NUMBER;
    v_estado VARCHAR2(30);
    v_cant NUMBER;
BEGIN
    PR_COMPRA(920001, '[920001,920002]', 'SINPE', v_pedido, v_venta);
    SELECT TOTAL, ESTADO INTO v_total, v_estado FROM PEDIDO WHERE ID_PEDIDO = v_pedido;
    SELECT MONTO_TOTAL INTO v_monto FROM VENTA WHERE ID_VENTA = v_venta;

    IF v_total = v_monto THEN
        DBMS_OUTPUT.PUT_LINE('C01 Total del pedido igual al monto de la venta: CORRECTO -> ' || v_total || ' y ' || v_monto);
    ELSE
        DBMS_OUTPUT.PUT_LINE('C01 Total del pedido igual al monto de la venta: INCORRECTO -> ' || v_total || ' y ' || v_monto);
    END IF;

    IF FN_TOTAL_PEDIDO(v_pedido) = v_monto THEN
        DBMS_OUTPUT.PUT_LINE('C02 FN_TOTAL_PEDIDO da el mismo total: CORRECTO -> ' || FN_TOTAL_PEDIDO(v_pedido));
    ELSE
        DBMS_OUTPUT.PUT_LINE('C02 FN_TOTAL_PEDIDO da el mismo total: INCORRECTO -> ' || FN_TOTAL_PEDIDO(v_pedido));
    END IF;

    IF v_estado = 'Completado' THEN
        DBMS_OUTPUT.PUT_LINE('C03 Pedido queda Completado: CORRECTO -> ' || v_estado);
    ELSE
        DBMS_OUTPUT.PUT_LINE('C03 Pedido queda Completado: INCORRECTO -> ' || v_estado);
    END IF;

    SELECT COUNT(*) INTO v_cant FROM PRENDA
    WHERE ID_PRENDA IN (920001, 920002) AND ESTADO_DISPONIBILIDAD = 'VENDIDA';
    IF v_cant = 2 THEN
        DBMS_OUTPUT.PUT_LINE('C04 Prendas compradas quedan VENDIDA: CORRECTO -> ' || v_cant || ' de 2');
    ELSE
        DBMS_OUTPUT.PUT_LINE('C04 Prendas compradas quedan VENDIDA: INCORRECTO -> ' || v_cant || ' de 2');
    END IF;

    SELECT COUNT(*) INTO v_cant FROM BITACORA
    WHERE TABLA_AFECTADA = 'VENTA' AND OPERACION = 'INSERT' AND ID_REGISTRO = v_venta;
    IF v_cant = 1 THEN
        DBMS_OUTPUT.PUT_LINE('C05 Bitacora registra la venta: CORRECTO -> ' || v_cant || ' de 1');
    ELSE
        DBMS_OUTPUT.PUT_LINE('C05 Bitacora registra la venta: INCORRECTO -> ' || v_cant || ' de 1');
    END IF;

    SELECT COUNT(*) INTO v_cant FROM BITACORA
    WHERE TABLA_AFECTADA = 'PEDIDO' AND OPERACION = 'UPDATE' AND ID_REGISTRO = v_pedido;
    IF v_cant = 1 THEN
        DBMS_OUTPUT.PUT_LINE('C06 Bitacora registra el cambio del pedido: CORRECTO -> ' || v_cant || ' de 1');
    ELSE
        DBMS_OUTPUT.PUT_LINE('C06 Bitacora registra el cambio del pedido: INCORRECTO -> ' || v_cant || ' de 1');
    END IF;

    SELECT COUNT(*) INTO v_cant FROM BITACORA
    WHERE TABLA_AFECTADA = 'PRENDA' AND OPERACION = 'UPDATE' AND ID_REGISTRO IN (920001, 920002);
    IF v_cant = 2 THEN
        DBMS_OUTPUT.PUT_LINE('C07 Bitacora registra el cambio de las prendas: CORRECTO -> ' || v_cant || ' de 2');
    ELSE
        DBMS_OUTPUT.PUT_LINE('C07 Bitacora registra el cambio de las prendas: INCORRECTO -> ' || v_cant || ' de 2');
    END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    UPDATE VENTA SET MONTO_TOTAL = 1
    WHERE ID_PEDIDO IN (SELECT ID_PEDIDO FROM PEDIDO WHERE ID_CLIENTE = 920001);
    DBMS_OUTPUT.PUT_LINE('C08 Monto distinto al detalle: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -20030 THEN
            DBMS_OUTPUT.PUT_LINE('C08 Monto distinto al detalle: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('C08 Monto distinto al detalle: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
    v_pedido NUMBER;
BEGIN
    SELECT ID_PEDIDO INTO v_pedido FROM PEDIDO WHERE ID_CLIENTE = 920001;
    INSERT INTO DETALLE_PEDIDO VALUES (920001, v_pedido, 920003, 9000);
    DBMS_OUTPUT.PUT_LINE('C09 Agregar prenda a un pedido cerrado: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -20031 THEN
            DBMS_OUTPUT.PUT_LINE('C09 Agregar prenda a un pedido cerrado: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('C09 Agregar prenda a un pedido cerrado: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

ROLLBACK;

-- Revision de los datos reales: las dos consultas deben salir vacias
SELECT P.ID_PEDIDO, P.TOTAL, V.MONTO_TOTAL, FN_TOTAL_PEDIDO(P.ID_PEDIDO) CALCULADO
FROM PEDIDO P INNER JOIN VENTA V ON V.ID_PEDIDO = P.ID_PEDIDO
WHERE P.TOTAL <> V.MONTO_TOTAL OR V.MONTO_TOTAL <> FN_TOTAL_PEDIDO(P.ID_PEDIDO);

SELECT R.ID_PRENDA, R.ESTADO_DISPONIBILIDAD, P.ID_PEDIDO
FROM PRENDA R INNER JOIN DETALLE_PEDIDO D ON D.ID_PRENDA = R.ID_PRENDA
INNER JOIN PEDIDO P ON P.ID_PEDIDO = D.ID_PEDIDO
WHERE P.ESTADO = 'Completado' AND R.ESTADO_DISPONIBILIDAD <> 'VENDIDA';
