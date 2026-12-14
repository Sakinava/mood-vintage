-- Se corre completo con MOOD_OWNER despues del script 22. No deja datos.
SET SERVEROUTPUT ON;

DECLARE
    v_categoria NUMBER;
    v_cliente NUMBER;
    v_prenda1 NUMBER;
    v_prenda2 NUMBER;
    v_pedido NUMBER;
    v_detalle NUMBER;
    v_detalle2 NUMBER;
    v_venta NUMBER;
    v_texto VARCHAR2(500);
    v_total NUMBER;
    v_cant NUMBER;
BEGIN
    -- CATEGORIA
    PKG_CATEGORIA.PR_REGISTRAR('Categoria de prueba', NULL, v_categoria);
    PKG_CATEGORIA.PR_ACTUALIZAR(v_categoria, 'Categoria editada', 'Texto');
    SELECT NOMBRE INTO v_texto FROM CATEGORIA WHERE ID_CATEGORIA = v_categoria;
    IF v_texto = 'Categoria editada' THEN
        DBMS_OUTPUT.PUT_LINE('M01 Registrar y editar categoria: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M01 Registrar y editar categoria: INCORRECTO -> ' || v_texto);
    END IF;

    PKG_PRENDA.PR_REGISTRAR(v_categoria, 'Prenda prueba A', 'M', 5000, v_prenda1);
    PKG_PRENDA.PR_REGISTRAR(v_categoria, 'Prenda prueba B', 'L', 7000, v_prenda2);
    BEGIN
        PKG_CATEGORIA.PR_ELIMINAR(v_categoria);
        DBMS_OUTPUT.PUT_LINE('M02 Eliminar categoria con prendas: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20062 THEN
                DBMS_OUTPUT.PUT_LINE('M02 Eliminar categoria con prendas: CORRECTO -> ORA-20062');
            ELSE
                DBMS_OUTPUT.PUT_LINE('M02 Eliminar categoria con prendas: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    -- CLIENTE
    PKG_CLIENTE.PR_REGISTRAR('Cliente prueba', NULL, '88880000', 'crud.prueba@example.com', NULL, NULL, v_cliente);
    PKG_CLIENTE.PR_ACTUALIZAR(v_cliente, 'Cliente editado', 'Mora', '88881111', 'crud.prueba@example.com', NULL, 'Heredia');
    SELECT NOMBRE || ' ' || TELEFONO INTO v_texto FROM CLIENTE WHERE ID_CLIENTE = v_cliente;
    IF v_texto = 'Cliente editado 88881111' THEN
        DBMS_OUTPUT.PUT_LINE('M03 Registrar y editar cliente: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M03 Registrar y editar cliente: INCORRECTO -> ' || v_texto);
    END IF;

    BEGIN
        PKG_CLIENTE.PR_ACTUALIZAR(v_cliente, 'Cliente editado', NULL, NULL, 'correo', NULL, NULL);
        DBMS_OUTPUT.PUT_LINE('M04 Editar cliente con correo sin formato: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20011 THEN
                DBMS_OUTPUT.PUT_LINE('M04 Editar cliente con correo sin formato: CORRECTO -> ORA-20011');
            ELSE
                DBMS_OUTPUT.PUT_LINE('M04 Editar cliente con correo sin formato: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    -- PEDIDO Y DETALLE
    PKG_PEDIDO.PR_REGISTRAR(v_cliente, v_pedido);
    PKG_DETALLE.PR_REGISTRAR(v_pedido, v_prenda1, v_detalle);
    PKG_DETALLE.PR_REGISTRAR(v_pedido, v_prenda2, v_detalle2);
    SELECT TOTAL INTO v_total FROM PEDIDO WHERE ID_PEDIDO = v_pedido;
    IF v_total = 12000 THEN
        DBMS_OUTPUT.PUT_LINE('M05 Agregar dos prendas actualiza el total: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M05 Agregar dos prendas actualiza el total: INCORRECTO -> ' || v_total);
    END IF;

    BEGIN
        PKG_DETALLE.PR_ACTUALIZAR(v_detalle2, v_prenda1);
        DBMS_OUTPUT.PUT_LINE('M06 Repetir una prenda en el pedido: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20068 THEN
                DBMS_OUTPUT.PUT_LINE('M06 Repetir una prenda en el pedido: CORRECTO -> ORA-20068');
            ELSE
                DBMS_OUTPUT.PUT_LINE('M06 Repetir una prenda en el pedido: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    PKG_DETALLE.PR_ELIMINAR(v_detalle2);
    PKG_DETALLE.PR_ACTUALIZAR(v_detalle, v_prenda2);
    SELECT TOTAL INTO v_total FROM PEDIDO WHERE ID_PEDIDO = v_pedido;
    IF v_total = 7000 THEN
        DBMS_OUTPUT.PUT_LINE('M07 Quitar y cambiar prenda actualiza el total: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M07 Quitar y cambiar prenda actualiza el total: INCORRECTO -> ' || v_total);
    END IF;

    BEGIN
        PKG_CLIENTE.PR_ELIMINAR(v_cliente);
        DBMS_OUTPUT.PUT_LINE('M08 Eliminar cliente con pedidos: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20064 THEN
                DBMS_OUTPUT.PUT_LINE('M08 Eliminar cliente con pedidos: CORRECTO -> ORA-20064');
            ELSE
                DBMS_OUTPUT.PUT_LINE('M08 Eliminar cliente con pedidos: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    -- VENTA
    PKG_VENTA.PR_REGISTRAR(v_pedido, 'SINPE', v_venta);
    PKG_VENTA.PR_ACTUALIZAR(v_venta, 'Tarjeta');
    SELECT V.METODO_PAGO || ' ' || P.ESTADO INTO v_texto
    FROM VENTA V INNER JOIN PEDIDO P ON P.ID_PEDIDO = V.ID_PEDIDO WHERE V.ID_VENTA = v_venta;
    IF v_texto = 'Tarjeta Completado' THEN
        DBMS_OUTPUT.PUT_LINE('M09 Registrar venta y editar el pago: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M09 Registrar venta y editar el pago: INCORRECTO -> ' || v_texto);
    END IF;

    BEGIN
        PKG_PEDIDO.PR_ELIMINAR(v_pedido);
        DBMS_OUTPUT.PUT_LINE('M10 Eliminar pedido vendido: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20065 THEN
                DBMS_OUTPUT.PUT_LINE('M10 Eliminar pedido vendido: CORRECTO -> ORA-20065');
            ELSE
                DBMS_OUTPUT.PUT_LINE('M10 Eliminar pedido vendido: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    BEGIN
        PKG_DETALLE.PR_ELIMINAR(v_detalle);
        DBMS_OUTPUT.PUT_LINE('M11 Quitar prenda de un pedido vendido: INCORRECTO -> la base lo acepto');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20031 THEN
                DBMS_OUTPUT.PUT_LINE('M11 Quitar prenda de un pedido vendido: CORRECTO -> ORA-20031');
            ELSE
                DBMS_OUTPUT.PUT_LINE('M11 Quitar prenda de un pedido vendido: INCORRECTO -> ' || SQLERRM);
            END IF;
    END;

    PKG_VENTA.PR_ELIMINAR(v_venta);
    SELECT P.ESTADO || ' ' || R.ESTADO_DISPONIBILIDAD INTO v_texto
    FROM PEDIDO P INNER JOIN DETALLE_PEDIDO D ON D.ID_PEDIDO = P.ID_PEDIDO
    INNER JOIN PRENDA R ON R.ID_PRENDA = D.ID_PRENDA WHERE P.ID_PEDIDO = v_pedido;
    IF v_texto = 'Cancelado DISPONIBLE' THEN
        DBMS_OUTPUT.PUT_LINE('M12 Eliminar venta la anula y libera la prenda: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M12 Eliminar venta la anula y libera la prenda: INCORRECTO -> ' || v_texto);
    END IF;

    -- ELIMINAR
    PKG_PEDIDO.PR_REGISTRAR(v_cliente, v_pedido);
    PKG_DETALLE.PR_REGISTRAR(v_pedido, v_prenda1, v_detalle);
    PKG_PEDIDO.PR_ELIMINAR(v_pedido);
    SELECT COUNT(*) INTO v_cant FROM DETALLE_PEDIDO WHERE ID_PEDIDO = v_pedido;
    IF v_cant = 0 THEN
        DBMS_OUTPUT.PUT_LINE('M13 Eliminar pedido pendiente con su detalle: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M13 Eliminar pedido pendiente con su detalle: INCORRECTO -> ' || v_cant);
    END IF;

    PKG_CLIENTE.PR_REGISTRAR('Cliente sin pedidos', NULL, NULL, NULL, NULL, NULL, v_cliente);
    PKG_CLIENTE.PR_ELIMINAR(v_cliente);
    PKG_CATEGORIA.PR_REGISTRAR('Categoria vacia', NULL, v_categoria);
    PKG_CATEGORIA.PR_ELIMINAR(v_categoria);
    SELECT COUNT(*) INTO v_cant FROM CLIENTE WHERE ID_CLIENTE = v_cliente;
    IF v_cant = 0 THEN
        DBMS_OUTPUT.PUT_LINE('M14 Eliminar cliente sin pedidos y categoria vacia: CORRECTO');
    ELSE
        DBMS_OUTPUT.PUT_LINE('M14 Eliminar cliente sin pedidos y categoria vacia: INCORRECTO -> ' || v_cant);
    END IF;
END;
/

ROLLBACK;
