package com.gestiondecitas.shared.demo;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;

import com.gestiondecitas.shared.error.SinPermisoException;

/** Paso 7f: solo con el perfil {@code demo} y solo las cuentas {@code @demo.invalid}. */
class CuentasDemoTest {

    @Test
    void conElPerfilDemoBloqueaLasCuentasDeLaDemo() {
        CuentasDemo cuentas = new CuentasDemo(entorno("prod", "demo"));

        assertThatThrownBy(() -> cuentas.comprobarQueSePuedeModificar("cliente@demo.invalid",
                CuentasDemo.NO_CAMBIAR_PASSWORD))
                .isInstanceOf(SinPermisoException.class)
                .hasMessage(CuentasDemo.NO_CAMBIAR_PASSWORD);
    }

    @Test
    void conElPerfilDemoLasDemasCuentasSiguenIgual() {
        CuentasDemo cuentas = new CuentasDemo(entorno("prod", "demo"));

        assertThatCode(() -> cuentas.comprobarQueSePuedeModificar("visitante@ejemplo.com",
                CuentasDemo.NO_CAMBIAR_PERFIL)).doesNotThrowAnyException();
        assertThatCode(() -> cuentas.comprobarQueSePuedeModificar("alguien@demo.invalid.com",
                CuentasDemo.NO_CAMBIAR_PERFIL)).doesNotThrowAnyException();
    }

    @Test
    void sinElPerfilDemoNoBloqueaNada() {
        CuentasDemo cuentas = new CuentasDemo(entorno("prod"));

        assertThatCode(() -> cuentas.comprobarQueSePuedeModificar("cliente@demo.invalid",
                CuentasDemo.NO_BORRAR_CUENTA)).doesNotThrowAnyException();
    }

    private static MockEnvironment entorno(String... perfiles) {
        MockEnvironment entorno = new MockEnvironment();
        entorno.setActiveProfiles(perfiles);
        return entorno;
    }
}
