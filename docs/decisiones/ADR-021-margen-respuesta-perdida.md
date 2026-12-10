# ADR-021 · Margen de 10 segundos para una renovación cuya respuesta se pierde

- **Estado:** aceptada el 10/12/2026. Completa el ADR-007, que sigue vigente.
- **Origen:** defecto D-10 (`docs/pruebas/registro-de-defectos.md`)

## Contexto

El ADR-007 rota el refresh token en cada renovación y, si llega uno ya
revocado, lo trata como robado y cierra todas las sesiones del usuario. Pero
la respuesta de una renovación se puede perder: si el usuario recarga la
página justo entonces, el servidor ya ha rotado y el navegador se queda con
el token viejo. Al mandarlo, la aplicación le echa como si fuese un ladrón
(D-10).

## Decisión

- Cada refresh token apunta **qué token lo sustituyó y cuándo**
  (`reemplazado_por`, `reemplazado_en`, migración V8). Solo la rotación lo
  rellena; el logout y el cierre de todas las sesiones no.
- Si llega un token rotado **hace menos de 10 segundos** y el que lo
  sustituyó **no se ha usado ni revocado**, se entiende que la respuesta se
  perdió: se revoca ese token perdido, se emite otro y la sesión sigue.
- En cualquier otro caso (pasado el margen, el token nuevo ya usado, tras un
  logout o un cambio de contraseña) sigue siendo un robo: 401 y se cierran
  todas las sesiones, como en el ADR-007.

## Alternativas descartadas

- **Solo arreglar la prueba** (esperar antes de recargar): la prueba dejaría
  de fallar, pero una persona que recargase en ese momento seguiría perdiendo
  la sesión.
- **No rotar el refresh token:** más sencillo, pero un token robado valdría
  7 días sin que nadie lo notase.
- **Un margen más largo (1 minuto o más):** cubriría redes muy lentas, pero
  daría más tiempo a quien hubiera copiado un token. La respuesta perdida
  llega en uno o dos segundos.

## Consecuencias

- Recargar o cerrar la pestaña en mitad de una renovación ya no cierra la
  sesión.
- Quien copiase un refresh token y lo usase en los 10 segundos siguientes a
  una rotación, antes que el navegador legítimo, conseguiría una sesión. Es
  muy difícil (la cookie es `HttpOnly`, `Secure` y `SameSite=Strict`) y, en
  cuanto el usuario legítimo vuelve a renovar fuera del margen, se detecta y
  se cierran todas.
