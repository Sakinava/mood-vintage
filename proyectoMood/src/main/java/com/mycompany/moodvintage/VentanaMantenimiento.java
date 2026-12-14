package com.mycompany.moodvintage;
import javax.swing.*;
import javax.swing.table.*;
import java.awt.*;
import java.util.*;
import java.util.List;
public class VentanaMantenimiento extends JPanel {
    // opciones: vacio es texto libre, PKG_ trae la lista de ese paquete y lo demas son valores fijos
    private record Campo(String nombre,String opciones) {}
    private record Tabla(String titulo,String paquete,List<Campo> nuevo,List<Campo> editar,String aviso) { public String toString(){return titulo;} }
    private static final List<Campo> CATEGORIA=List.of(new Campo("Nombre",""),new Campo("Descripcion",""));
    private static final List<Campo> CLIENTE=List.of(new Campo("Nombre",""),new Campo("Apellido",""),new Campo("Telefono",""),new Campo("Correo",""),new Campo("Instagram",""),new Campo("Direccion",""));
    private static final Campo DE_CLIENTE=new Campo("Cliente","PKG_CLIENTE"), DE_PEDIDO=new Campo("Pedido","PKG_PEDIDO"), DE_PRENDA=new Campo("Prenda","PKG_PRENDA"), PAGO=new Campo("Pago","SINPE,Efectivo,Tarjeta");
    private static final Tabla[] TABLAS={
        new Tabla("Categorias","PKG_CATEGORIA",CATEGORIA,CATEGORIA,"¿Eliminar la categoria?"),
        new Tabla("Clientes","PKG_CLIENTE",CLIENTE,CLIENTE,"¿Eliminar el cliente?"),
        new Tabla("Pedidos","PKG_PEDIDO",List.of(DE_CLIENTE),List.of(DE_CLIENTE),"¿Eliminar el pedido y sus prendas?"),
        new Tabla("Detalle de pedidos","PKG_DETALLE",List.of(DE_PEDIDO,DE_PRENDA),List.of(DE_PRENDA),"¿Quitar la prenda del pedido?"),
        new Tabla("Ventas","PKG_VENTA",List.of(DE_PEDIDO,PAGO),List.of(PAGO),"Una venta no se borra: se anula y las prendas vuelven a estar disponibles. ¿Anular la venta?")
    };
    private final MantenimientoDAO dao=new MantenimientoDAO();
    private final JComboBox<Tabla> tablas=new JComboBox<>(TABLAS);
    private final JTable datos=new JTable();
    public VentanaMantenimiento(Runnable actualizar){
        setLayout(new BorderLayout(8,8));datos.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        JPanel arriba=new JPanel(new FlowLayout(FlowLayout.LEFT));arriba.add(new JLabel("Tabla"));arriba.add(tablas);add(arriba,BorderLayout.NORTH);add(new JScrollPane(datos));
        JButton nuevo=new JButton("Nuevo"), editar=new JButton("Editar"), eliminar=new JButton("Eliminar"), recargar=new JButton("Actualizar");
        JPanel botones=new JPanel();for(JButton b:new JButton[]{nuevo,editar,eliminar,recargar})botones.add(b);add(botones,BorderLayout.SOUTH);
        tablas.addActionListener(e->actualizar());recargar.addActionListener(e->actualizar());
        nuevo.addActionListener(e->{Tabla t=tabla();try{
            List<Object> v=formulario("Nuevo: "+t,t.nuevo(),-1);if(v==null)return;
            long id=dao.registrar(t.paquete(),v.toArray());JOptionPane.showMessageDialog(this,"Registrado con ID "+id);actualizar.run();
        }catch(Exception ex){error(ex);}});
        editar.addActionListener(e->{Tabla t=tabla();int f=fila();if(f<0)return;try{
            List<Object> v=formulario("Editar "+datos.getValueAt(f,0)+": "+t,t.editar(),f);if(v==null)return;
            v.add(0,datos.getValueAt(f,0));dao.actualizar(t.paquete(),v.toArray());actualizar.run();
        }catch(Exception ex){error(ex);}});
        eliminar.addActionListener(e->{Tabla t=tabla();int f=fila();if(f<0)return;
            if(JOptionPane.showConfirmDialog(this,t.aviso(),t+": "+datos.getValueAt(f,0),JOptionPane.YES_NO_OPTION)!=JOptionPane.YES_OPTION)return;
            try{dao.eliminar(t.paquete(),(Long)datos.getValueAt(f,0));actualizar.run();}catch(Exception ex){error(ex);}
        });
    }
    private Tabla tabla(){return (Tabla)tablas.getSelectedItem();}
    private int fila(){int f=datos.getSelectedRow();if(f<0)JOptionPane.showMessageDialog(this,"Seleccione un registro");return f;}
    public void actualizar(){try{datos.setModel(dao.listar(tabla().paquete()+".PR_LISTAR"));}catch(Exception e){error(e);}}
    // Devuelve null si se cancela. En edicion (fila>=0) carga los valores actuales.
    private List<Object> formulario(String titulo,List<Campo> campos,int fila) throws Exception {
        JPanel p=new JPanel(new GridLayout(0,2,8,8));List<JComponent> entradas=new ArrayList<>();
        for(Campo c:campos){
            Object actual=fila<0?null:datos.getValueAt(fila,datos.getColumnModel().getColumnIndex(c.nombre()));JComponent entrada;
            if(c.opciones().isEmpty())entrada=new JTextField(actual==null?"":actual.toString(),20);
            else{
                JComboBox<String> lista=new JComboBox<>(c.opciones().startsWith("PKG_")?opciones(c.opciones()):c.opciones().split(","));
                if(actual!=null){if(((DefaultComboBoxModel<String>)lista.getModel()).getIndexOf(actual)<0)lista.addItem(actual.toString());lista.setSelectedItem(actual);}
                entrada=lista;
            }
            p.add(new JLabel(c.nombre()));p.add(entrada);entradas.add(entrada);
        }
        if(JOptionPane.showConfirmDialog(this,p,titulo,JOptionPane.OK_CANCEL_OPTION,JOptionPane.PLAIN_MESSAGE)!=JOptionPane.OK_OPTION)return null;
        List<Object> valores=new ArrayList<>();
        for(int i=0;i<campos.size();i++)valores.add(valor(campos.get(i),entradas.get(i)));
        return valores;
    }
    private static Object valor(Campo c,JComponent entrada){
        if(entrada instanceof JTextField t)return t.getText().trim();
        Object v=((JComboBox<?>)entrada).getSelectedItem();
        if(v==null)throw new IllegalArgumentException("No hay opciones para "+c.nombre());
        return c.opciones().startsWith("PKG_")?Long.valueOf(v.toString().split(" - ")[0]):v;
    }
    // "ID - texto" de cada registro que todavia se puede usar
    private String[] opciones(String paquete) throws Exception {
        TableModel m=dao.listar(paquete+".PR_LISTAR");int estado=((AbstractTableModel)m).findColumn("Estado");List<String> r=new ArrayList<>();
        for(int f=0;f<m.getRowCount();f++)if(estado<0||Set.of("Pendiente","DISPONIBLE").contains(m.getValueAt(f,estado))){
            String texto=String.valueOf(m.getValueAt(f,1));r.add(m.getValueAt(f,0)+" - "+(paquete.equals("PKG_PEDIDO")?texto.split(" - ",2)[1]:texto));
        }
        return r.toArray(new String[0]);
    }
    private void error(Exception e){
        String m=e.getMessage()==null?e.toString():e.getMessage().split("\n")[0];
        JOptionPane.showMessageDialog(this,m.replaceFirst("^ORA-\\d+: ",""));
    }
}
