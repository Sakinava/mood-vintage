package com.mycompany.moodvintage;
import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.math.BigDecimal;
public class VentanaInventario extends JPanel {
    private final JTable tabla=new JTable();
    public VentanaInventario(Runnable actualizar){
        setLayout(new BorderLayout());tabla.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);add(new JScrollPane(tabla));
        JButton nueva=new JButton("Nueva prenda"), editar=new JButton("Editar"), eliminar=new JButton("Eliminar"), recargar=new JButton("Actualizar inventario");
        JPanel botones=new JPanel();botones.add(nueva);botones.add(editar);botones.add(eliminar);botones.add(recargar);add(botones,BorderLayout.SOUTH);
        recargar.addActionListener(e->actualizar());
        nueva.addActionListener(e->{try{
            JComboBox<PrendaDAO.Categoria> categoria=new JComboBox<>(new PrendaDAO().categorias().toArray(new PrendaDAO.Categoria[0]));
            JTextField nombre=new JTextField(20), talla=new JTextField(), precio=new JTextField();
            if(!formulario("Nueva prenda",nombre,talla,precio,categoria))return;
            long id=new PrendaDAO().registrar(((PrendaDAO.Categoria)categoria.getSelectedItem()).id(),nombre.getText().trim(),talla.getText().trim(),precio(precio));
            JOptionPane.showMessageDialog(this,"Prenda registrada con ID "+id);actualizar.run();
        }catch(Exception ex){error(ex);}});
        editar.addActionListener(e->{
            int f=tabla.getSelectedRow();if(f<0){JOptionPane.showMessageDialog(this,"Seleccione una prenda");return;}
            JTextField nombre=new JTextField(texto(f,1),20), talla=new JTextField(texto(f,2)), precio=new JTextField(texto(f,3));
            if(!formulario("Editar prenda "+texto(f,0),nombre,talla,precio,null))return;
            try{new PrendaDAO().actualizar((Long)tabla.getValueAt(f,0),nombre.getText().trim(),talla.getText().trim(),precio(precio));actualizar.run();}catch(Exception ex){error(ex);}
        });
        eliminar.addActionListener(e->{
            int f=tabla.getSelectedRow();if(f<0){JOptionPane.showMessageDialog(this,"Seleccione una prenda");return;}
            if(JOptionPane.showConfirmDialog(this,"¿Eliminar "+texto(f,1)+"?","Eliminar prenda",JOptionPane.YES_NO_OPTION)!=JOptionPane.YES_OPTION)return;
            try{new PrendaDAO().eliminar((Long)tabla.getValueAt(f,0));actualizar.run();}catch(Exception ex){error(ex);}
        });
    }
    private boolean formulario(String titulo,JTextField nombre,JTextField talla,JTextField precio,JComboBox<PrendaDAO.Categoria> categoria){
        JPanel p=new JPanel(new GridLayout(0,2,8,8));
        p.add(new JLabel("Nombre *"));p.add(nombre);p.add(new JLabel("Talla"));p.add(talla);p.add(new JLabel("Precio *"));p.add(precio);
        if(categoria!=null){p.add(new JLabel("Categoria"));p.add(categoria);}
        return JOptionPane.showConfirmDialog(this,p,titulo,JOptionPane.OK_CANCEL_OPTION,JOptionPane.PLAIN_MESSAGE)==JOptionPane.OK_OPTION;
    }
    private static BigDecimal precio(JTextField campo){
        try{return new BigDecimal(campo.getText().trim());}catch(NumberFormatException e){throw new IllegalArgumentException("El precio debe ser un numero, por ejemplo 15000");}
    }
    private String texto(int fila,int columna){Object v=tabla.getValueAt(fila,columna);return v==null?"":v.toString();}
    public void actualizar(){try{
        DefaultTableModel m=new DefaultTableModel(new String[]{"ID","Prenda","Talla","Precio","Estado"},0){public boolean isCellEditable(int r,int c){return false;}};
        for(var p:new PrendaDAO().listar(false))m.addRow(new Object[]{p.id(),p.nombre(),p.talla(),p.precio(),p.estado()});tabla.setModel(m);
    }catch(Exception e){JOptionPane.showMessageDialog(this,e.getMessage());}}
    private void error(Exception e){
        String m=e.getMessage()==null?e.toString():e.getMessage().split("\n")[0];
        JOptionPane.showMessageDialog(this,m.replaceFirst("^ORA-\\d+: ",""));
    }
}
