package com.mycompany.moodvintage;
import java.math.BigDecimal;
import java.sql.*;
import javax.swing.table.DefaultTableModel;
// Los paquetes del esquema tienen los mismos procedimientos: PR_LISTAR, PR_REGISTRAR, PR_ACTUALIZAR y PR_ELIMINAR.
public class MantenimientoDAO {
    public DefaultTableModel listar(String procedimiento,Object... parametros) throws SQLException {
        try(Connection c=ConexionOracle.conectar(); CallableStatement s=preparar(c,procedimiento,parametros,1)) {
            int cursor=parametros.length+1;
            s.registerOutParameter(cursor,Types.REF_CURSOR); s.execute();
            try(ResultSet r=s.getObject(cursor,ResultSet.class)) {
                ResultSetMetaData d=r.getMetaData(); int n=d.getColumnCount();
                DefaultTableModel m=new DefaultTableModel(){public boolean isCellEditable(int f,int k){return false;}};
                for(int i=1;i<=n;i++) m.addColumn(d.getColumnLabel(i));
                // Los calculos (SUM, AVG) llegan con precision 0 y pueden traer decimales
                while(r.next()) {
                    Object[] fila=new Object[n];
                    for(int i=1;i<=n;i++) { Object v=r.getObject(i); fila[i-1]=v instanceof BigDecimal b&&d.getPrecision(i)>0&&d.getScale(i)==0?b.longValueExact():v; }
                    m.addRow(fila);
                }
                return m;
            }
        }
    }
    public long registrar(String paquete,Object... valores) throws SQLException {
        try(Connection c=ConexionOracle.conectar()) {
            c.setAutoCommit(false);
            try(CallableStatement s=preparar(c,paquete+".PR_REGISTRAR",valores,1)) {
                s.registerOutParameter(valores.length+1,Types.NUMERIC); s.execute(); long id=s.getLong(valores.length+1); c.commit(); return id;
            } catch(SQLException e) { c.rollback(); throw e; }
        }
    }
    // El primer valor es el ID
    public void actualizar(String paquete,Object... valores) throws SQLException { ejecutar(paquete+".PR_ACTUALIZAR",valores); }
    public void eliminar(String paquete,long id) throws SQLException { ejecutar(paquete+".PR_ELIMINAR",id); }
    private void ejecutar(String procedimiento,Object... valores) throws SQLException {
        try(Connection c=ConexionOracle.conectar()) {
            c.setAutoCommit(false);
            try(CallableStatement s=preparar(c,procedimiento,valores,0)) { s.execute(); c.commit(); }
            catch(SQLException e) { c.rollback(); throw e; }
        }
    }
    private static CallableStatement preparar(Connection c,String procedimiento,Object[] valores,int salidas) throws SQLException {
        String signos=String.join(",",java.util.Collections.nCopies(valores.length+salidas,"?"));
        CallableStatement s=c.prepareCall("{call MOOD_OWNER."+procedimiento+"("+signos+")}");
        for(int i=0;i<valores.length;i++) s.setObject(i+1,valores[i]);
        return s;
    }
}
