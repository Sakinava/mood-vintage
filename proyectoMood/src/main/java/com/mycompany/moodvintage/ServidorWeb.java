package com.mycompany.moodvintage;
import com.sun.net.httpserver.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.concurrent.Executors;
import javax.swing.table.DefaultTableModel;
// Publica la pagina (resources/web) en esta computadora y la conecta con Oracle usando los mismos DAO de la aplicacion.
public class ServidorWeb {
    public static final String DIRECCION="http://localhost:8090";
    public static void iniciar() throws IOException {
        HttpServer s=HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(),8090),0);
        s.createContext("/",ServidorWeb::archivo);
        s.createContext("/api",ServidorWeb::api);
        s.setExecutor(Executors.newCachedThreadPool());
        s.start();
    }
    private static void api(HttpExchange x) throws IOException {
        String json; int codigo=200;
        try {
            Map<String,String> d=new HashMap<>();
            leer(d,x.getRequestURI().getRawQuery());
            String accion=d.getOrDefault("accion","");
            if(x.getRequestMethod().equals("POST")) {
                // Otra pagina abierta en el navegador no puede registrar compras.
                if(!DIRECCION.equals(x.getRequestHeaders().getFirst("Origin"))) throw new IllegalArgumentException("Abra la pagina en "+DIRECCION);
                leer(d,new String(x.getRequestBody().readAllBytes(),StandardCharsets.UTF_8));
                json=texto(guardar(accion,d));
            } else json=consultar(accion,d);
            json="{\"ok\":true,\"datos\":"+json+"}";
        } catch(Exception e) {
            codigo=400;
            String m=e.getMessage()==null?e.toString():e.getMessage().split("\n")[0].replaceFirst("^ORA-\\d+: ","");
            json="{\"ok\":false,\"error\":"+texto(m)+"}";
        }
        enviar(x,codigo,"application/json; charset=utf-8",json.getBytes(StandardCharsets.UTF_8));
    }
    private static String consultar(String accion,Map<String,String> d) throws Exception {
        switch(accion) {
            case "prendas":
                DefaultTableModel m=new DefaultTableModel(0,5);
                for(var p:new PrendaDAO().listar(false)) m.addRow(new Object[]{p.id(),p.nombre(),p.talla(),p.precio(),p.estado()});
                return filas(m);
            case "clientes":
                DefaultTableModel c=new DefaultTableModel(0,2);
                for(var k:new ClienteDAO().listar()) c.addRow(new Object[]{k.id(),k.nombre()});
                return filas(c);
            case "ventas": return filas(new HistorialVentasDAO().ventas());
            case "detalle": return filas(new HistorialVentasDAO().detalle(numero(d,"pedido")));
            default: throw new IllegalArgumentException("Accion no valida");
        }
    }
    private static String guardar(String accion,Map<String,String> d) throws Exception {
        switch(accion) {
            case "registrar_cliente":
                return "Cliente registrado con ID "+new ClienteRegistroDAO().registrar(d.get("nombre"),d.get("apellido"),d.get("telefono"),d.get("correo"),d.get("instagram"),d.get("direccion"));
            case "comprar":
                List<PrendaDAO.Prenda> prendas=new ArrayList<>();
                for(String id:d.getOrDefault("prendas","").split(",")) if(!id.isBlank()) prendas.add(new PrendaDAO.Prenda(Long.parseLong(id),null,null,null,null));
                var v=new VentaDAO().comprar(numero(d,"cliente"),prendas,d.get("pago"));
                return "Venta "+v.venta()+" registrada. Total: ₡"+v.total().toPlainString();
            case "anular":
                new HistorialVentasDAO().anular(numero(d,"venta"));
                return "Venta "+d.get("venta")+" anulada. Las prendas vuelven a estar disponibles.";
            default: throw new IllegalArgumentException("Accion no valida");
        }
    }
    private static void archivo(HttpExchange x) throws IOException {
        String ruta=x.getRequestURI().getPath(); if(ruta.equals("/")) ruta="/index.html";
        try(InputStream in=ruta.contains("..")||ruta.endsWith("/")?null:ServidorWeb.class.getResourceAsStream("/web"+ruta)) {
            if(in==null) { enviar(x,404,"text/plain; charset=utf-8","No encontrado".getBytes(StandardCharsets.UTF_8)); return; }
            String tipo=ruta.endsWith(".css")?"text/css":ruta.endsWith(".js")?"text/javascript":ruta.endsWith(".jpg")?"image/jpeg":"text/html";
            enviar(x,200,tipo.startsWith("text")?tipo+"; charset=utf-8":tipo,in.readAllBytes());
        }
    }
    private static void enviar(HttpExchange x,int codigo,String tipo,byte[] datos) throws IOException {
        x.getResponseHeaders().set("Content-Type",tipo); x.getResponseHeaders().set("Cache-Control","no-store");
        x.sendResponseHeaders(codigo,datos.length);
        try(OutputStream o=x.getResponseBody()) { o.write(datos); }
    }
    private static void leer(Map<String,String> d,String s) {
        if(s==null||s.isEmpty()) return;
        for(String par:s.split("&")) { String[] p=par.split("=",2); d.put(URLDecoder.decode(p[0],StandardCharsets.UTF_8),p.length<2?"":URLDecoder.decode(p[1],StandardCharsets.UTF_8).trim()); }
    }
    private static long numero(Map<String,String> d,String campo) {
        String v=d.getOrDefault(campo,""); if(!v.matches("\\d{1,10}")) throw new IllegalArgumentException("Seleccione "+campo); return Long.parseLong(v);
    }
    private static String filas(DefaultTableModel m) {
        StringJoiner filas=new StringJoiner(",","[","]");
        for(int f=0;f<m.getRowCount();f++) {
            StringJoiner fila=new StringJoiner(",","[","]");
            for(int c=0;c<m.getColumnCount();c++) { Object v=m.getValueAt(f,c); fila.add(v instanceof Number?v.toString():texto(v)); }
            filas.add(fila.toString());
        }
        return filas.toString();
    }
    private static String texto(Object v) {
        return v==null?"null":"\""+v.toString().replace("\\","\\\\").replace("\"","\\\"").replaceAll("\\p{Cntrl}"," ")+"\"";
    }
}
