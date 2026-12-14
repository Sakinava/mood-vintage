package com.mycompany.moodvintage;
import javax.swing.*;
import java.awt.*;
public class VentanaHistorialVentas extends JPanel {
    private final JTable ventas=new JTable(), detalle=new JTable();
    public VentanaHistorialVentas(Runnable actualizar){
        setLayout(new BorderLayout(10,10));
        ventas.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        JPanel arriba=new JPanel(new BorderLayout());arriba.add(new JLabel("Ventas (seleccione una para ver el detalle)"),BorderLayout.NORTH);arriba.add(new JScrollPane(ventas));
        JPanel abajo=new JPanel(new BorderLayout());abajo.add(new JLabel("Prendas de la venta"),BorderLayout.NORTH);abajo.add(new JScrollPane(detalle));
        JSplitPane split=new JSplitPane(JSplitPane.VERTICAL_SPLIT,arriba,abajo);split.setResizeWeight(.6);add(split);
        JButton anular=new JButton("Anular venta"), recargar=new JButton("Actualizar");
        JPanel botones=new JPanel();botones.add(anular);botones.add(recargar);add(botones,BorderLayout.SOUTH);
        recargar.addActionListener(e->actualizar());
        ventas.getSelectionModel().addListSelectionListener(e->{
            int f=ventas.getSelectedRow();if(e.getValueIsAdjusting()||f<0)return;
            try{detalle.setModel(new HistorialVentasDAO().detalle((Long)ventas.getValueAt(f,1)));}catch(Exception ex){error(ex);}
        });
        anular.addActionListener(e->{
            int f=ventas.getSelectedRow();if(f<0){JOptionPane.showMessageDialog(this,"Seleccione una venta");return;}
            long venta=(Long)ventas.getValueAt(f,0);
            if(JOptionPane.showConfirmDialog(this,"¿Anular la venta "+venta+"? Las prendas vuelven a estar disponibles.","Anular venta",JOptionPane.YES_NO_OPTION)!=JOptionPane.YES_OPTION)return;
            try{new HistorialVentasDAO().anular(venta);JOptionPane.showMessageDialog(this,"Venta "+venta+" anulada");actualizar.run();}catch(Exception ex){error(ex);}
        });
    }
    public void actualizar(){try{ventas.setModel(new HistorialVentasDAO().ventas());detalle.setModel(new javax.swing.table.DefaultTableModel());}catch(Exception e){error(e);}}
    private void error(Exception e){
        String m=e.getMessage()==null?e.toString():e.getMessage().split("\n")[0];
        JOptionPane.showMessageDialog(this,m.replaceFirst("^ORA-\\d+: ",""));
    }
}
