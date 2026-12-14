package com.mycompany.moodvintage;
import java.sql.*;
import java.util.*;
public class ClienteDAO {
    public record Cliente(long id, String nombre) {
        public String toString() { return id + " - " + nombre; }
    }
    public List<Cliente> listar() throws SQLException {
        List<Cliente> datos = new ArrayList<>();
        var m = new MantenimientoDAO().listar("PKG_CLIENTE.PR_LISTAR");
        for (int f=0; f<m.getRowCount(); f++) datos.add(new Cliente((Long)m.getValueAt(f,0),(String)m.getValueAt(f,1)));
        return datos;
    }
    public long registrar(String nombre,String correo) throws SQLException {
        try(Connection c=ConexionOracle.conectar()) {
            c.setAutoCommit(false);
            try(CallableStatement s=c.prepareCall("{call MOOD_OWNER.PR_CLIENTE(?,?,?)}")) {
                s.setString(1,nombre); s.setString(2,correo); s.registerOutParameter(3,Types.NUMERIC); s.execute(); long id=s.getLong(3); c.commit(); return id;
            } catch(SQLException e) { c.rollback(); throw e; }
        }
    }
}
