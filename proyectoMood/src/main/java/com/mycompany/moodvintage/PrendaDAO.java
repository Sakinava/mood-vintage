package com.mycompany.moodvintage;
import java.sql.*;
import java.util.*;
import java.math.BigDecimal;
public class PrendaDAO {
    private static final String PAQUETE="PKG_PRENDA";
    private final MantenimientoDAO dao=new MantenimientoDAO();
    public record Prenda(long id,String nombre,String talla,BigDecimal precio,String estado) {
        public String toString(){return id+" - "+nombre+(talla==null?"":" | "+talla)+" | CRC "+precio;}
    }
    public List<Prenda> listar(boolean disponibles) throws SQLException {
        List<Prenda> datos=new ArrayList<>();
        var m=dao.listar(PAQUETE+".PR_LISTAR");
        for(int f=0;f<m.getRowCount();f++) {
            Prenda p=new Prenda((Long)m.getValueAt(f,0),(String)m.getValueAt(f,1),(String)m.getValueAt(f,2),(BigDecimal)m.getValueAt(f,3),(String)m.getValueAt(f,4));
            if(!disponibles||p.estado().equals("DISPONIBLE")) datos.add(p);
        }
        return datos;
    }
    public record Categoria(long id,String nombre) {
        public String toString(){return nombre;}
    }
    public List<Categoria> categorias() throws SQLException {
        List<Categoria> datos=new ArrayList<>();
        var m=dao.listar("PKG_CATEGORIA.PR_LISTAR");
        for(int f=0;f<m.getRowCount();f++) datos.add(new Categoria((Long)m.getValueAt(f,0),(String)m.getValueAt(f,1)));
        return datos;
    }
    public long registrar(long categoria,String nombre,String talla,BigDecimal precio) throws SQLException { return dao.registrar(PAQUETE,categoria,nombre,talla,precio); }
    public void actualizar(long id,String nombre,String talla,BigDecimal precio) throws SQLException { dao.actualizar(PAQUETE,id,nombre,talla,precio); }
    public void eliminar(long id) throws SQLException { dao.eliminar(PAQUETE,id); }
}
