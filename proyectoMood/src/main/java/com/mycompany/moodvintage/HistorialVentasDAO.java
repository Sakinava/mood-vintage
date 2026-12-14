package com.mycompany.moodvintage;
import java.sql.SQLException;
import javax.swing.table.DefaultTableModel;
public class HistorialVentasDAO {
    private final MantenimientoDAO dao=new MantenimientoDAO();
    public DefaultTableModel ventas() throws SQLException { return dao.listar("PKG_VENTA.PR_LISTAR"); }
    public DefaultTableModel detalle(long pedido) throws SQLException { return dao.listar("PKG_DETALLE.PR_LISTAR_PEDIDO",pedido); }
    // Una venta no se borra: PKG_VENTA.PR_ELIMINAR la anula
    public void anular(long venta) throws SQLException { dao.eliminar("PKG_VENTA",venta); }
}
