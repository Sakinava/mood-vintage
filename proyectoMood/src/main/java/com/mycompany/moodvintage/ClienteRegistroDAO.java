package com.mycompany.moodvintage;
import java.sql.*;
import javax.swing.table.DefaultTableModel;
public class ClienteRegistroDAO {
    public DefaultTableModel tabla() throws SQLException { return new MantenimientoDAO().listar("PKG_CLIENTE.PR_LISTAR"); }
    public long registrar(String nombre,String apellido,String telefono,String correo,String instagram,String direccion) throws SQLException {
        try(Connection c=ConexionOracle.conectar()) {
            c.setAutoCommit(false);
            try(CallableStatement s=c.prepareCall("{call MOOD_OWNER.PR_REGISTRAR_CLIENTE(?,?,?,?,?,?,?)}")) {
                s.setString(1,nombre); s.setString(2,apellido); s.setString(3,telefono);
                s.setString(4,correo); s.setString(5,instagram); s.setString(6,direccion); s.registerOutParameter(7,Types.NUMERIC);
                s.execute(); long id=s.getLong(7); c.commit(); return id;
            } catch(SQLException e) { c.rollback(); throw e; }
        }
    }
}
