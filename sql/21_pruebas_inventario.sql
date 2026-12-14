-- Se corre completo con MOOD_OWNER despues del script 20. No deja datos.
SET SERVEROUTPUT ON;

DECLARE
    v_id NUMBER;
    v_pedido NUMBER;
    v_venta NUMBER;
    v_precio NUMBER;
    v_cant NUMBER;
BEGIN
    PKG_PRENDA.PR_REGISTRAR(1, 'Prenda de prueba', 'M', 5000, v_id);
    PKG_PRENDA.PR_ACTUALIZAR(v_id, 'Prenda de prueba', 'L', 6000);
    SELECT PRECIO INTO v_precio FROM PRENDA WHERE ID_PRENDA = v_id;
    IF v_precio = 6000 THEN
        DBMS_OUTPUT.PUT_LINE('V01 Registrar y editar una prenda: CORRECTO -> ' || v_precio);
    ELSE
        DBMS_OUTPUT.PUT_LINE('V01 Registrar y editar una prenda: INCORRECTO -> ' || v_precio);
    END IF;

    PKG_PRENDA.PR_ELIMINAR(v_id);
    SELECT COUNT(*) INTO v_cant FROM PRENDA WHERE ID_PRENDA = v_id;
    IF v_cant = 0 THEN
        DBMS_OUTPUT.PUT_LINE('V02 Eliminar una prenda sin pedidos: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('V02 Eliminar una prenda sin pedidos: INCORRECTO');
    END IF;

    BEGIN
        PKG_PRENDA.PR_REGISTRAR(1, 'Prenda de prueba', 'M', 0, v_id);
        DBMS_OUTPUT.PUT_LINE('V03 Precio en cero: INCORRECTO -> la base acepto el dato');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20051 THEN
                DBMS_OUTPUT.PUT_LINE('V03 Precio en cero: CORRECTO -> ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('V03 Precio en cero: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    PKG_PRENDA.PR_REGISTRAR(1, 'Prenda vendida', 'M', 5000, v_id);
    PR_COMPRA(1, '[' || v_id || ']', 'SINPE', v_pedido, v_venta);
    BEGIN
        PKG_PRENDA.PR_ACTUALIZAR(v_id, 'Prenda vendida', 'M', 1);
        DBMS_OUTPUT.PUT_LINE('V04 Cambiar el precio de una prenda vendida: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20052 THEN
                DBMS_OUTPUT.PUT_LINE('V04 Cambiar el precio de una prenda vendida: CORRECTO -> ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('V04 Cambiar el precio de una prenda vendida: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    BEGIN
        PKG_PRENDA.PR_ELIMINAR(v_id);
        DBMS_OUTPUT.PUT_LINE('V05 Eliminar una prenda con pedidos: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20053 THEN
                DBMS_OUTPUT.PUT_LINE('V05 Eliminar una prenda con pedidos: CORRECTO -> ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('V05 Eliminar una prenda con pedidos: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;
END;
/

ROLLBACK;
