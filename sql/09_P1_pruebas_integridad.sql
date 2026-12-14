SET SERVEROUTPUT ON;

INSERT INTO CATEGORIA VALUES (900001, 'Prueba', 'Prueba de integridad');
INSERT INTO CLIENTE (ID_CLIENTE, NOMBRE, CORREO) VALUES (900001, 'Cliente Prueba', 'prueba.integridad@mood.com');
INSERT INTO PEDIDO VALUES (900001, 900001, SYSDATE, 'Pendiente', 0);
INSERT INTO PEDIDO VALUES (900002, 900001, SYSDATE, 'Pendiente', 0);
INSERT INTO VENTA VALUES (900001, 900001, SYSDATE, 'SINPE', 0);

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO CLIENTE (ID_CLIENTE, NOMBRE) VALUES (900001, 'Repetido');
    DBMS_OUTPUT.PUT_LINE('I01 Cliente con ID repetido: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -1 THEN
            DBMS_OUTPUT.PUT_LINE('I01 Cliente con ID repetido: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I01 Cliente con ID repetido: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO PRENDA (ID_PRENDA, ID_CATEGORIA, NOMBRE, PRECIO, ESTADO_DISPONIBILIDAD) VALUES (NULL, 900001, 'Sin id', 1000, 'DISPONIBLE');
    DBMS_OUTPUT.PUT_LINE('I02 Prenda con ID nulo: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -1400 THEN
            DBMS_OUTPUT.PUT_LINE('I02 Prenda con ID nulo: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I02 Prenda con ID nulo: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO PEDIDO VALUES (900003, 999999, SYSDATE, 'Pendiente', 0);
    DBMS_OUTPUT.PUT_LINE('I03 Pedido con cliente inexistente: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('I03 Pedido con cliente inexistente: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I03 Pedido con cliente inexistente: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO DETALLE_PEDIDO VALUES (900001, 900001, 999999, 1000);
    DBMS_OUTPUT.PUT_LINE('I04 Detalle con prenda inexistente: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2291 THEN
            DBMS_OUTPUT.PUT_LINE('I04 Detalle con prenda inexistente: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I04 Detalle con prenda inexistente: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    DELETE FROM CLIENTE WHERE ID_CLIENTE = 900001;
    DBMS_OUTPUT.PUT_LINE('I05 Borrar cliente con pedidos: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2292 THEN
            DBMS_OUTPUT.PUT_LINE('I05 Borrar cliente con pedidos: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I05 Borrar cliente con pedidos: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO PRENDA (ID_PRENDA, ID_CATEGORIA, NOMBRE, PRECIO, ESTADO_DISPONIBILIDAD) VALUES (900001, 900001, 'Precio negativo', -1, 'DISPONIBLE');
    DBMS_OUTPUT.PUT_LINE('I06 Prenda con precio negativo: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('I06 Prenda con precio negativo: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I06 Prenda con precio negativo: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO PRENDA (ID_PRENDA, ID_CATEGORIA, NOMBRE, PRECIO, ESTADO_DISPONIBILIDAD) VALUES (900002, 900001, 'Estado invalido', 1000, 'REGALADA');
    DBMS_OUTPUT.PUT_LINE('I07 Prenda con estado REGALADA: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('I07 Prenda con estado REGALADA: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I07 Prenda con estado REGALADA: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO PEDIDO VALUES (900004, 900001, SYSDATE, 'Perdido', 0);
    DBMS_OUTPUT.PUT_LINE('I08 Pedido con estado Perdido: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('I08 Pedido con estado Perdido: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I08 Pedido con estado Perdido: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO VENTA VALUES (900002, 900002, SYSDATE, 'Bitcoin', 0);
    DBMS_OUTPUT.PUT_LINE('I09 Venta con metodo Bitcoin: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('I09 Venta con metodo Bitcoin: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I09 Venta con metodo Bitcoin: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO VENTA VALUES (900003, 900001, SYSDATE, 'SINPE', 0);
    DBMS_OUTPUT.PUT_LINE('I10 Segunda venta del mismo pedido: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -1 THEN
            DBMS_OUTPUT.PUT_LINE('I10 Segunda venta del mismo pedido: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I10 Segunda venta del mismo pedido: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
    v_id NUMBER;
BEGIN
    PR_CLIENTE('   ', 'blanco@mood.com', v_id);
    DBMS_OUTPUT.PUT_LINE('I11 Cliente con nombre en blanco: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -20010 THEN
            DBMS_OUTPUT.PUT_LINE('I11 Cliente con nombre en blanco: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I11 Cliente con nombre en blanco: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
    v_id NUMBER;
BEGIN
    PR_CLIENTE('Ana', 'ana.gmail.com', v_id);
    DBMS_OUTPUT.PUT_LINE('I12 Cliente con correo sin formato: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -20011 THEN
            DBMS_OUTPUT.PUT_LINE('I12 Cliente con correo sin formato: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I12 Cliente con correo sin formato: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
    v_id NUMBER;
BEGIN
    PR_CLIENTE('Otro', 'PRUEBA.Integridad@mood.com', v_id);
    DBMS_OUTPUT.PUT_LINE('I13 Cliente con correo repetido: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -20012 THEN
            DBMS_OUTPUT.PUT_LINE('I13 Cliente con correo repetido: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I13 Cliente con correo repetido: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

DECLARE
    err_codigo NUMBER;
    err_mensaje VARCHAR2(400);
BEGIN
    INSERT INTO CLIENTE (ID_CLIENTE, NOMBRE, TELEFONO) VALUES (900002, 'Telefono malo', '8888abcd');
    DBMS_OUTPUT.PUT_LINE('I14 Cliente con telefono invalido: INCORRECTO -> la base acepto el dato');
EXCEPTION
    WHEN OTHERS THEN
        err_codigo := SQLCODE;
        err_mensaje := SUBSTR(SQLERRM, 1, 200);
        IF err_codigo = -2290 THEN
            DBMS_OUTPUT.PUT_LINE('I14 Cliente con telefono invalido: CORRECTO -> ' || err_mensaje);
        ELSE
            DBMS_OUTPUT.PUT_LINE('I14 Cliente con telefono invalido: INCORRECTO -> ' || err_mensaje);
        END IF;
END;
/

ROLLBACK;
