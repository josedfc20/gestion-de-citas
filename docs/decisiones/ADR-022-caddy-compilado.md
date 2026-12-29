# ADR-022 · Caddy compilado con librerías arregladas

- **Estado:** aceptada el 29/12/2026. Completa el ADR-018, que sigue vigente.
- **Origen:** análisis semanal de seguridad del 28/12/2026 (Trivy)

## Contexto

La web va dentro de la imagen oficial de Caddy (ADR-018). Caddy 2.11.9, la
última versión, está compilado con librerías que tienen avisos de seguridad
ya arreglados: `golang.org/x/net` y `klauspost/compress` (con excepciones en
`.trivyignore.yaml` desde noviembre) y, desde el 28/12/2026, la librería
estándar de Go (`net/http`), que Caddy usa en cada petición. Renovar las
excepciones otra vez ya no era aceptable.

## Decisión

- `frontend/Dockerfile` tiene una etapa `caddy`, que compila **la misma
  versión de Caddy** con xcaddy y Go 1.27.5. Con `--replace` cambia
  `golang.org/x/net` por la 0.64.0 y `klauspost/compress` por la 1.20.2.
  Compila para la arquitectura de destino desde la de quien construye, sin
  emular ARM.
- La imagen final sigue siendo la oficial `caddy:2.11.9-alpine`, con ese
  programa copiado encima de `/usr/bin/caddy`.
- `.trivyignore.yaml` se queda sin excepciones.

## Alternativas descartadas

- **Renovar las excepciones otra vez:** el aviso nuevo afecta a la parte
  HTTP, que sí usamos, y una excepción se renueva como mucho una vez.
- **Esperar a un Caddy nuevo:** la CI de todos los PR seguiría en rojo y el
  servidor seguiría con los avisos.
- **Cambiar a Nginx:** habría que rehacer el HTTPS automático, las
  cabeceras y las pruebas del 7b.

## Consecuencias

- La imagen de la web tarda un par de minutos más en construirse.
- Mantenimiento: cuando salga un Caddy nuevo hay que cambiar la versión en
  el Dockerfile y quitar los `--replace` que sobren, o borrar la etapa
  entera si la imagen oficial ya está limpia (guía de dependencias, 4b).
