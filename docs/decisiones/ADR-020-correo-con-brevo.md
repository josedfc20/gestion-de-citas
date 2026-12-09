# ADR-020 · Correo real con Brevo por SMTP

- **Estado:** aceptada el 09/12/2026
- **Origen:** 7.0 ([plan de despliegue](../propuestas/7.0-plan-de-despliegue.md))
  y 7d ([correo real](../propuestas/7.4-7d-correo-real.md))

## Contexto

La aplicación manda un correo para recuperar la contraseña (CU-020). En
desarrollo va a Mailpit; en producción hace falta un proveedor que entregue
de verdad sin que el correo acabe en *spam*, gratuito y sin dominio propio
(la demo usa DuckDNS, ADR-019). El código ya envía por SMTP detrás de la
interfaz `EnvioCorreo` (paso 4.3), así que cambiar de proveedor es solo
configuración.

## Decisión

- **Brevo** por SMTP (`smtp-relay.brevo.com:587`), plan gratuito de 300
  correos al día, con un remitente verificado de Gmail creado para el
  proyecto. Usuario y clave SMTP solo en `.env.prod`.
- El perfil `prod` **exige STARTTLS** y pone tiempos máximos de conexión,
  lectura y escritura (`PerfilProduccionTest`), para que un SMTP lento no
  deje esperando a nadie.
- Las direcciones `.invalid` (las cuentas de la demo) **no se envían**: no
  existen nunca y solo gastarían envíos en rebotes (7f).

## Alternativas descartadas

- **Gmail directamente por SMTP:** necesita una contraseña de aplicación de
  una cuenta personal y Google limita y puede bloquear los envíos
  automáticos.
- **Resend, Mailgun o Amazon SES:** buenas APIs, pero piden verificar un
  dominio propio para enviar a cualquier dirección.
- **No enviar correos en la demo:** la recuperación de contraseña es un caso
  de uso del proyecto y debe poder verse funcionando.

## Consecuencias

- Remitente de Gmail sin dominio propio: Brevo avisa de que algunos correos
  pueden ir a *spam*. Con un dominio propio se arreglaría con SPF y DKIM.
- Cambiar de proveedor es cambiar las variables `MAIL_*` de `.env.prod`.
