package com.mycompany.moodvintage;


import java.sql.*;
import java.util.Properties;

public class ConexionOracle {

    private static final String WALLET =
            "C:/Oracle/Wallet_FIDEADMNLA";

    private static final String ALIAS =
            "fideadmnl_tp";

    private static final String USUARIO =
            "MOOD_USER";

    private static String password;

    public static void configurar(String clave) {
        password = clave;
    }

    public static Connection conectar() throws SQLException {

        Properties p = new Properties();

        p.setProperty("user", USUARIO);
        p.setProperty("password", password);
        p.setProperty("oracle.net.tns_admin", WALLET);
        p.setProperty("oracle.net.CONNECT_TIMEOUT", "15000");
        p.setProperty("oracle.jdbc.ReadTimeout", "60000");
        p.setProperty("oracle.net.keepAlive", "true");

        DriverManager.setLoginTimeout(60);

        System.out.println("Conectando a Oracle: " + ALIAS);

        Connection conn = DriverManager.getConnection(
            "jdbc:oracle:thin:@" + ALIAS
            + "?TNS_ADMIN=" + WALLET, p
        );

        System.out.println("Conexion exitosa con Oracle");

        return conn;
    }
}