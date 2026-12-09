package com.gestiondecitas.shared.demo;

import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.stereotype.Component;

import com.gestiondecitas.shared.error.SinPermisoException;

/**
 * Protege las cuentas de la demo pública (paso 7f): con el perfil {@code demo},
 * las cuentas {@code @demo.invalid} no pueden cambiar la contraseña ni el perfil
 * ni borrarse, para que un visitante no deje fuera a los demás hasta el
 * restablecimiento de las 04:00. Sin el perfil {@code demo} no hace nada.
 */
@Component
public class CuentasDemo {

    /** Dominio de las cuentas que crea {@link DatosDemo}. */
    static final String DOMINIO = "@demo.invalid";

    public static final String NO_CAMBIAR_PASSWORD = "En la demo no se puede cambiar la contraseña.";
    public static final String NO_CAMBIAR_PERFIL = "En la demo no se puede cambiar el perfil.";
    public static final String NO_BORRAR_CUENTA = "En la demo no se puede borrar la cuenta.";

    private final boolean demoActiva;

    public CuentasDemo(Environment entorno) {
        this.demoActiva = entorno.acceptsProfiles(Profiles.of("demo"));
    }

    /** Lanza {@link SinPermisoException} (403) con {@code mensaje} si es una cuenta de la demo. */
    public void comprobarQueSePuedeModificar(String email, String mensaje) {
        if (demoActiva && email != null && email.endsWith(DOMINIO)) {
            throw new SinPermisoException(mensaje);
        }
    }
}
