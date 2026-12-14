package com.mycompany.moodvintage;
import javax.swing.*;
import java.sql.Connection;
public class Main {
    public static void main(String[] args){SwingUtilities.invokeLater(()->{
        JPasswordField campo=new JPasswordField();
        if(JOptionPane.showConfirmDialog(null,campo,"Contraseña de MOOD_USER",JOptionPane.OK_CANCEL_OPTION)!=JOptionPane.OK_OPTION)return;
        ConexionOracle.configurar(new String(campo.getPassword()));
        try(Connection c=ConexionOracle.conectar()) { new VentanaPrincipal().setVisible(true); ServidorWeb.iniciar(); java.awt.Desktop.getDesktop().browse(java.net.URI.create(ServidorWeb.DIRECCION)); }
        catch(Exception e){JOptionPane.showMessageDialog(null,e.getMessage(),"No se pudo iniciar",JOptionPane.ERROR_MESSAGE);}
    });}
}
