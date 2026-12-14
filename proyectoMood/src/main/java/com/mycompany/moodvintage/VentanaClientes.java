package com.mycompany.moodvintage;
import javax.swing.*;
import java.awt.*;
public class VentanaClientes extends JPanel {
    public VentanaClientes(Runnable actualizar){
        setLayout(new BorderLayout(10,10));
        JTextField nombre=new JTextField(25), correo=new JTextField(25);
        JPanel campos=new JPanel(new GridLayout(2,2,8,8)); campos.add(new JLabel("Nombre"));campos.add(nombre);campos.add(new JLabel("Correo"));campos.add(correo);
        JButton registrar=new JButton("Registrar cliente");add(campos,BorderLayout.NORTH);add(registrar,BorderLayout.SOUTH);
        registrar.addActionListener(e->{try{
            String n=nombre.getText().trim(),m=correo.getText().trim(); if(n.isEmpty()||n.length()>100||m.length()>150)throw new IllegalArgumentException("Nombre o correo inválido");
            long id=new ClienteDAO().registrar(n,m);JOptionPane.showMessageDialog(this,"Cliente registrado: "+id);nombre.setText("");correo.setText("");actualizar.run();
        }catch(Exception ex){JOptionPane.showMessageDialog(this,ex.getMessage());}});
    }
}
