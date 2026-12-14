package com.mycompany.moodvintage;
import javax.swing.*;
import java.awt.*;
import java.math.BigDecimal;
public class VentanaVentas extends JPanel {
    private final JComboBox<ClienteDAO.Cliente> clientes=new JComboBox<>();
    private final JList<PrendaDAO.Prenda> prendas=new JList<>();
    private final JComboBox<String> pago=new JComboBox<>(new String[]{"SINPE","Efectivo","Tarjeta"});
    private final JLabel total=new JLabel("Total: CRC 0");
    private final JTable historial=new JTable();
    public VentanaVentas(Runnable actualizar){
        setLayout(new BorderLayout(8,8));JPanel arriba=new JPanel(new FlowLayout(FlowLayout.LEFT));arriba.add(new JLabel("Cliente"));arriba.add(clientes);arriba.add(new JLabel("Pago"));arriba.add(pago);add(arriba,BorderLayout.NORTH);
        prendas.setSelectionMode(ListSelectionModel.MULTIPLE_INTERVAL_SELECTION);prendas.addListSelectionListener(e->{BigDecimal t=prendas.getSelectedValuesList().stream().map(PrendaDAO.Prenda::precio).reduce(BigDecimal.ZERO,BigDecimal::add);total.setText("Total estimado: CRC "+t);});
        JPanel catalogo=new JPanel(new BorderLayout());catalogo.add(new JLabel("Seleccione prendas (Ctrl + clic para varias)"),BorderLayout.NORTH);catalogo.add(new JScrollPane(prendas));
        JPanel h=new JPanel(new BorderLayout());h.add(new JLabel("Historial de ventas"),BorderLayout.NORTH);h.add(new JScrollPane(historial));JSplitPane split=new JSplitPane(JSplitPane.VERTICAL_SPLIT,catalogo,h);split.setResizeWeight(.5);add(split);
        JPanel abajo=new JPanel();JButton comprar=new JButton("Registrar venta"), recargar=new JButton("Actualizar");abajo.add(total);abajo.add(comprar);abajo.add(recargar);add(abajo,BorderLayout.SOUTH);recargar.addActionListener(e->actualizar());
        comprar.addActionListener(e->{try{
            var c=(ClienteDAO.Cliente)clientes.getSelectedItem();if(c==null)throw new IllegalArgumentException("Seleccione un cliente");
            var v=new VentaDAO().comprar(c.id(),prendas.getSelectedValuesList(),(String)pago.getSelectedItem());JOptionPane.showMessageDialog(this,"Venta "+v.venta()+" | Pedido "+v.pedido()+" | Total CRC "+v.total());actualizar.run();
        }catch(Exception ex){JOptionPane.showMessageDialog(this,ex.getMessage());}});
    }
    public void actualizar(){try{clientes.removeAllItems();for(var c:new ClienteDAO().listar())clientes.addItem(c);DefaultListModel<PrendaDAO.Prenda> m=new DefaultListModel<>();for(var p:new PrendaDAO().listar(true))m.addElement(p);prendas.setModel(m);historial.setModel(new HistorialVentasDAO().ventas());}catch(Exception e){JOptionPane.showMessageDialog(this,e.getMessage());}}
}
