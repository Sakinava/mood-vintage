package com.mycompany.moodvintage;
import java.sql.*;
import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;
public class VentaDAO {
    public record Venta(long pedido,long venta,BigDecimal total) {}
    public Venta comprar(long cliente,List<PrendaDAO.Prenda> prendas,String pago) throws SQLException {
        if(prendas.isEmpty()) throw new SQLException("Seleccione prendas");
        String json=prendas.stream().map(p->Long.toString(p.id())).collect(Collectors.joining(",","[","]"));
        try(Connection c=ConexionOracle.conectar()) {
            c.setAutoCommit(false);
            try(CallableStatement s=c.prepareCall("{call MOOD_OWNER.PR_COMPRA(?,?,?,?,?)}")) {
                s.setLong(1,cliente); s.setClob(2,new java.io.StringReader(json)); s.setString(3,pago); s.registerOutParameter(4,Types.NUMERIC); s.registerOutParameter(5,Types.NUMERIC); s.execute();
                long pedido=s.getLong(4), venta=s.getLong(5);
                try(CallableStatement f=c.prepareCall("{? = call MOOD_OWNER.FN_TOTAL_PEDIDO(?)}")) {
                    f.registerOutParameter(1,Types.NUMERIC); f.setLong(2,pedido); f.execute(); BigDecimal total=f.getBigDecimal(1); c.commit(); return new Venta(pedido,venta,total);
                }
            } catch(SQLException e){c.rollback();throw e;}
        }
    }
}
