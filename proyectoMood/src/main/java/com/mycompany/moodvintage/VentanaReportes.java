package com.mycompany.moodvintage;
import javax.swing.*;
import java.awt.*;
import java.awt.event.*;
public class VentanaReportes extends JPanel {
    private record Reporte(String titulo,String procedimiento) { public String toString(){return titulo;} }
    private static final Reporte[] REPORTES={
        new Reporte("Resumen de la tienda","PKG_REP_VENTAS.PR_RESUMEN"),
        new Reporte("Ventas por dia","PKG_REP_VENTAS.PR_POR_DIA"),
        new Reporte("Ventas por metodo de pago","PKG_REP_VENTAS.PR_POR_PAGO"),
        new Reporte("Ventas por categoria","PKG_REP_VENTAS.PR_POR_CATEGORIA"),
        new Reporte("Ventas anuladas","PKG_REP_VENTAS.PR_ANULADAS"),
        new Reporte("Inventario por categoria","PKG_REP_INVENTARIO.PR_POR_CATEGORIA"),
        new Reporte("Prendas vendidas","PKG_REP_INVENTARIO.PR_VENDIDAS"),
        new Reporte("Compras por cliente","PKG_REP_CLIENTES.PR_COMPRAS"),
        new Reporte("Pedidos pendientes","PKG_REP_CLIENTES.PR_PENDIENTES")
    };
    private final JComboBox<Reporte> reportes=new JComboBox<>(REPORTES);
    private final JTable datos=new JTable();
    public VentanaReportes(){
        setLayout(new BorderLayout(8,8));
        JPanel arriba=new JPanel(new FlowLayout(FlowLayout.LEFT));arriba.add(new JLabel("Reporte"));arriba.add(reportes);
        JButton recargar=new JButton("Actualizar");arriba.add(recargar);add(arriba,BorderLayout.NORTH);add(new JScrollPane(datos));
        reportes.addActionListener(e->actualizar());recargar.addActionListener(e->actualizar());
        // Consulta la base cada vez que se abre la pestana
        addComponentListener(new ComponentAdapter(){public void componentShown(ComponentEvent e){actualizar();}});
    }
    private void actualizar(){
        try{datos.setModel(new MantenimientoDAO().listar(((Reporte)reportes.getSelectedItem()).procedimiento()));}
        catch(Exception e){JOptionPane.showMessageDialog(this,e.getMessage()==null?e.toString():e.getMessage().split("\n")[0].replaceFirst("^ORA-\\d+: ",""));}
    }
}
