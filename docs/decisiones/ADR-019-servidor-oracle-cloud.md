# ADR-019 · Servidor en Oracle Cloud (ARM) con DuckDNS

- **Estado:** aceptada el 09/12/2026
- **Origen:** 7.0 ([plan de despliegue](../propuestas/7.0-plan-de-despliegue.md),
  decisión 1) y 7e ([servidor y puesta en marcha](../propuestas/7.5-7e-servidor-y-puesta-en-marcha.md))

## Contexto

La demo tiene que estar en internet las 24 horas, con HTTPS y su propio
PostgreSQL, sin coste fijo y sin depender del PC de quien la mantiene. Las
imágenes ya están listas para Intel y ARM (ADR-018), así que basta con un
servidor Linux con Docker y un nombre de dominio que apunte a él.

## Decisión

- **Oracle Cloud Infrastructure**, región de Madrid: un servidor **ARM
  (VM.Standard.A1.Flex) de 1 CPU y 2 GB** con Ubuntu 24.04 y 2 GB de *swap*.
  Medida con `docker stats`, la aplicación en reposo usa unos 500 MB, y con
  2 GB la memoria queda por encima del 20 % que Oracle vigila para recuperar
  los servidores gratuitos parados.
- **Cuenta *Pay As You Go* con una alerta de presupuesto de 1 €.** La cuenta
  gratuita daba "Out of capacity" en Madrid. Con *Pay As You Go* los recursos
  *Always Free* siguen sin coste (Oracle retiene unos 93 € de forma temporal
  para verificar la tarjeta) y la alerta avisa si algo empieza a cobrar.
  Solo se crean recursos *Always Free*.
- **DuckDNS** da el nombre `gestiondecitas.duckdns.org`; `deploy/duckdns.sh`
  le avisa de la IP cada 5 minutos. Con ese nombre Caddy obtiene el
  certificado de Let's Encrypt.
- **Cortafuegos en dos capas**: la *security list* de Oracle y `iptables` en
  Ubuntu abren solo 22 (SSH con llave), 80 y 443.
- **Tareas automáticas** (`deploy/crontab`, hora de Madrid): copia de la base de
  datos a las 03:00 (7 días), restablecimiento de la demo a las 04:00 y
  DuckDNS cada 5 minutos. Actualizar es `deploy/actualizar.sh <versión>`.
- **Vigilancia**: el workflow `produccion-publica.yml` pasa las pruebas de
  producción contra la dirección pública cada lunes y a mano (7f).

## Alternativas descartadas

- **Render + Neon (plan B):** sin servidor que mantener, pero el plan
  gratuito de Render duerme la aplicación (el primer acceso tarda casi un
  minuto) y la base de datos gratuita tiene límites. Sigue siendo el plan B
  si Oracle recupera el servidor: las mismas imágenes sirven.
- **Un VPS de pago (Hetzner, unos 4 € al mes):** el más sencillo y estable,
  pero con coste fijo para un proyecto de portafolio.
- **Esperar a que hubiera capacidad gratuita:** podían pasar semanas.
- **Un dominio propio (.es, .com):** más profesional, pero cuesta cada año;
  DuckDNS es gratuito y se puede cambiar más adelante sin tocar el código
  (solo `DOMINIO` en `.env.prod`).

## Consecuencias

- Coste previsto: 0 €. La alerta de 1 € avisa por correo de cualquier cargo.
- Oracle puede recuperar un servidor gratuito si pasa 7 días casi parado; los
  datos de la demo se regeneran solos y el despliegue se repite con la guía
  (`docs/guias/desplegar.md` §5).
- El servidor es una sola máquina: si se cae, la demo no está disponible hasta
  que vuelva. Para una demo de portafolio es aceptable.
