package com.mycompany.moodvintage;
import javax.swing.*;
import java.awt.*;
public class VentanaPrincipal extends JFrame {
    private final VentanaInventario inventario=new VentanaInventario(this::actualizar);
    private final VentanaVentas ventas=new VentanaVentas(this::actualizar);
    private final VentanaHistorialVentas historial=new VentanaHistorialVentas(this::actualizar);
    private final VentanaMantenimiento mantenimiento=new VentanaMantenimiento(this::actualizar);
    public VentanaPrincipal(){super("Mood Vintage | Sistema transaccional");setDefaultCloseOperation(EXIT_ON_CLOSE);setSize(950,650);setLocationRelativeTo(null);JPanel base=new JPanel(new BorderLayout(12,12));base.setBorder(BorderFactory.createEmptyBorder(15,15,15,15));JLabel titulo=new JLabel("MOOD VINTAGE");titulo.setFont(new Font("SansSerif",Font.BOLD,28));base.add(titulo,BorderLayout.NORTH);JTabbedPane tabs=new JTabbedPane();tabs.addTab("Ventas",ventas);tabs.addTab("Clientes",new VentanaClientes(this::actualizar));tabs.addTab("Registro de clientes",new VentanaRegistroClientes(this::actualizar));tabs.addTab("Inventario",inventario);tabs.addTab("Historial de ventas",historial);tabs.addTab("Mantenimiento",mantenimiento);tabs.addTab("Reportes",new VentanaReportes());base.add(tabs);setContentPane(base);actualizar();}
    private void actualizar(){ventas.actualizar();inventario.actualizar();historial.actualizar();mantenimiento.actualizar();}
}
