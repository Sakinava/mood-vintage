package com.mycompany.moodvintage;
import javax.swing.*;
import java.awt.*;
public class VentanaRegistroClientes extends JPanel {
    private final JTable tabla=new JTable();
    public VentanaRegistroClientes(Runnable actualizar){
        setLayout(new BorderLayout(10,10));
        String[] etiquetas={"Nombre *","Apellido","Telefono (8 digitos)","Correo","Usuario de Instagram","Direccion"};
        JTextField[] campos=new JTextField[etiquetas.length];
        JPanel formulario=new JPanel(new GridLayout(etiquetas.length,2,8,8));
        for(int i=0;i<etiquetas.length;i++){campos[i]=new JTextField(25);formulario.add(new JLabel(etiquetas[i]));formulario.add(campos[i]);}
        JButton registrar=new JButton("Registrar cliente"), recargar=new JButton("Actualizar lista");
        JPanel botones=new JPanel(new FlowLayout(FlowLayout.LEFT));botones.add(registrar);botones.add(recargar);
        JPanel arriba=new JPanel(new BorderLayout(8,8));arriba.add(formulario,BorderLayout.CENTER);arriba.add(botones,BorderLayout.SOUTH);
        JPanel lista=new JPanel(new BorderLayout());lista.add(new JLabel("Clientes registrados"),BorderLayout.NORTH);lista.add(new JScrollPane(tabla));
        add(arriba,BorderLayout.NORTH);add(lista,BorderLayout.CENTER);
        recargar.addActionListener(e->cargar());
        registrar.addActionListener(e->{try{
            String[] v=new String[campos.length];for(int i=0;i<campos.length;i++)v[i]=campos[i].getText().trim();
            long id=new ClienteRegistroDAO().registrar(v[0],v[1],v[2],v[3],v[4],v[5]);
            JOptionPane.showMessageDialog(this,"Cliente registrado con ID "+id);
            for(JTextField c:campos)c.setText("");cargar();actualizar.run();
        }catch(Exception ex){JOptionPane.showMessageDialog(this,mensaje(ex),"Dato rechazado por la base de datos",JOptionPane.WARNING_MESSAGE);}});
        cargar();
    }
    private void cargar(){try{tabla.setModel(new ClienteRegistroDAO().tabla());}catch(Exception e){JOptionPane.showMessageDialog(this,mensaje(e));}}
    private static String mensaje(Exception e){
        String m=e.getMessage()==null?e.toString():e.getMessage().split("\n")[0];
        return m.replaceFirst("^ORA-\\d+: ","");
    }
}
