# AGENTS.md — GestionDeCitas

> Reglas y especificaciones del proyecto para cualquier asistente de IA
> (Claude, Codex, Copilot...). Se mantiene corto y ordenado por temas.
> El detalle de cada fase está en `docs/Doc.docx`.

## 1. Proyecto

- **Nombre:** GestionDeCitas
- **Descripción:** sistema versátil de gestión y reserva de citas.
- **Primer caso de aplicación:** una peluquería moderna con varios profesionales
  y servicios.
- **Versatilidad:** usar términos genéricos en diseño y código (negocio,
  profesional, servicio, cita), nunca términos propios de la peluquería, para
  poder adaptarlo a talleres, consultas, etc.
- **Alcance de la primera versión:** un único establecimiento.

## 2. Reglas de trabajo

El usuario actúa como la empresa y como senior/tech lead. Cada requisito sigue
este ciclo:

1. La empresa plantea la funcionalidad que necesita.
2. El asistente propone cómo resolverla.
3. El usuario revisa la propuesta como lo haría un tech lead.
4. Juntos se detectan errores o mejoras.
5. El asistente implementa la solución.
6. El usuario revisa el código.
7. Se pasa al siguiente requisito.

Normas adicionales:

- No se escribe código sin una propuesta aprobada.
- Pedir permiso antes de editar código o configuración, hacer push o abrir PRs.
- Responder en español.
- Tras cada paso aprobado, actualizar `AGENTS.md` y `docs/Doc.docx`.

## 3. Metodología por fases

El proyecto avanza en orden **sin saltarse ninguna fase**. Cada respuesta de
trabajo anuncia la fase actual ("Estamos en la fase N") y se destaca cuando se
avanza a la siguiente.

| Fase | Nombre        | Trabajo a realizar                                       |
|------|---------------|----------------------------------------------------------|
| 1    | Análisis      | Definir el problema, los usuarios y los requisitos.      |
| 2    | Diseño        | Crear los diagramas UML y diseñar la base de datos.      |
| 3    | Arquitectura  | Elegir tecnologías, estructura y componentes.            |
| 4    | Desarrollo    | Implementar las funcionalidades por pequeñas tareas.     |
| 5    | Pruebas       | Comprobar que la aplicación funciona correctamente.      |
| 6    | Documentación | Registrar decisiones técnicas y preparar el README.      |
| 7    | Despliegue    | Preparar una versión que pueda utilizarse y demostrarse. |

**Fase actual: 7. Despliegue, cerrada con la `v1.0.0`** (aplicación publicada en https://gestiondecitas.duckdns.org). Las siete fases están terminadas; lo siguiente son las mejoras apuntadas para después de la v1 y la aplicación Android.

- [x] FASE 1: Análisis
- [x] FASE 2: Diseño
  - [x] 2.1 Lista de casos de uso (sección 10)
  - [x] 2.2 Diagramas de casos de uso (`docs/diagramas/CasosDeUso.drawio`)
  - [x] 2.3 Especificación de casos de uso (4 lotes, en Doc.docx)
  - [x] 2.4 Diagrama de clases (`docs/diagramas/Clases.drawio`)
  - [x] 2.5 Diagramas de secuencia, actividad y estados (`docs/diagramas/*.mmd`)
  - [x] 2.6 Diseño de la base de datos (`docs/propuestas/2.6-esquema-borrador.sql`)
- [x] FASE 3: Arquitectura
  - [x] 3.1 Tecnologías y stack
  - [x] 3.2 Arquitectura del backend (`docs/propuestas/3.2-arquitectura-backend.md`)
  - [x] 3.3 Diseño de la API REST (`docs/propuestas/3.3-api-rest.md`)
  - [x] 3.4 Seguridad y autenticación (`docs/propuestas/3.4-seguridad.md`)
  - [x] 3.5 Estructura del repositorio y entorno (`docs/propuestas/3.5-repositorio-y-entorno.md`)
- [x] FASE 4: Desarrollo (plan en `docs/propuestas/4.0-plan-de-bloques.md`)
  - [x] 4.0 Plan de bloques: backend primero (B1 a B6) y web después (B7 a B9)
  - [x] B1 · Esqueleto: Spring Boot, docker-compose, Flyway V1/V2, CI (`feature/esqueleto-backend`, `docs/propuestas/4.1-B1-esqueleto-backend.md`)
  - [x] B2 · Autenticación: registro, login, JWT + refresh con rotación, roles, /me, admin inicial (`feature/autenticacion`, `docs/propuestas/4.2-B2-autenticacion.md`)
  - [x] B3 · Cuenta y RGPD: recuperar contraseña por correo, exportar datos y eliminar cuenta con anonimización (`feature/recuperar-password-rgpd`, `docs/propuestas/4.3-B3-cuenta-rgpd.md`)
  - [x] B4 · Catálogo y empleados: servicios, empleados y sus servicios, configuración del negocio, `/servicios` y `/profesionales` (`feature/catalogo-empleados`, `docs/propuestas/4.4-B4-catalogo-empleados.md`)
  - [x] B5 · Horarios y disponibilidad: horario general, ajuste por empleado, días de cierre, `GET /disponibilidad` y datos de demo (`feature/horarios-disponibilidad`, `docs/propuestas/4.5-B5-horarios-disponibilidad.md`)
  - [x] B6 · Citas (`docs/propuestas/4.6-B6-citas.md`)
    - [x] B6a · Cliente: beneficiarios, reservar, mis citas, detalle, cancelar y pendientes de B3–B5 (`feature/citas`)
    - [x] B6b · Empleado y administrador: agenda, estados, gestión de reservas y búsqueda de clientes (`feature/citas-gestion`)
  - [x] B7 · Web: base y zona pública: Vite + React + TS, cliente de la API con renovación, sesión, rutas por rol, registro, login, servicios, profesionales, horarios libres y CI de la web (`feature/web-base`, `docs/propuestas/4.7-B7-web-base.md`)
  - [x] B8 · Web: cliente (`docs/propuestas/4.8-B8-web-cliente.md`)
    - [x] B8a · Reservar, mis citas, detalle, cancelar y menores a cargo (`feature/web-cliente`)
    - [x] B8b · Perfil, exportar datos, eliminar cuenta y recuperar contraseña (`feature/web-cliente-perfil`)
  - [x] B9 · Web: empleado y administrador (`docs/propuestas/4.9-B9-web-empleado-admin.md`)
    - [x] B9a · Empleado: agenda semanal, citas asignadas, cambio de estado y mis servicios (`feature/web-empleado`)
    - [x] B9b · Admin: reservas, historial y reservar por un cliente (`feature/web-admin-reservas`)
    - [x] B9c · Admin: servicios, empleados, horarios, cierres y negocio (`feature/web-admin-gestion`)
- [x] FASE 5: Pruebas (plan en `docs/propuestas/5.0-plan-de-pruebas.md`)
  - [x] 5.0 Plan de la fase: seis pasos, Playwright para las E2E y umbral de cobertura tras cubrir los huecos
  - [x] 5a · Plan de pruebas, matriz de trazabilidad y cobertura en la CI (`test/cobertura-trazabilidad`, `docs/pruebas/`)
  - [x] 5b · Huecos de la matriz, matrices de permisos (RNF-002), ArchUnit y umbral de cobertura (`test/huecos-permisos`, `docs/propuestas/5.2-5b-huecos-y-permisos.md`)
  - [x] 5c · Pruebas de punta a punta con Playwright: 7 flujos en Chromium y trabajo `e2e` en la CI (`test/e2e`, `docs/propuestas/5.3-5c-pruebas-e2e.md`)
  - [x] 5d · Móvil, accesibilidad, reserva simultánea y seguridad básica (`test/e2e-no-funcionales`, `docs/propuestas/5.4-5d-pruebas-no-funcionales.md`)
  - [x] 5e · Pruebas manuales y defectos: lista en `docs/pruebas/pruebas-manuales.md` (`test/pruebas-manuales`, `docs/propuestas/5.5-5e-pruebas-manuales.md`); defectos en `fix/...`, cada uno con su ficha en `docs/pruebas/registro-de-defectos.md`
    - [x] D-4 · Pruebas E2E que rellenaban el campo de la página anterior (`fix/e2e-intermitente`, `docs/propuestas/5.6-5e-fix-e2e-intermitente.md`)
    - [x] Lista pasada por el usuario (05/11): M-1 a M-9 en la tabla de `pruebas-manuales.md`; mejoras para después de la v1 apuntadas allí
    - [x] D-5, D-6, D-7 y M-1 · Defectos de la prueba manual (`fix/pruebas-manuales`)
    - [x] M-6 y M-9 · Repetidos por el usuario: no eran defectos (privacidad en el registro y teclado)
  - [x] 5f · Informe de pruebas y cierre de la fase (`docs/pruebas/informe-de-pruebas.md`, `docs/propuestas/5.7-5f-informe-y-cierre.md`)
- [x] FASE 6: Documentación (plan en `docs/propuestas/6.0-plan-de-documentacion.md`)
  - [x] 6.0 Plan de la fase: cuatro pasos (6a a 6d), ADR, API en OpenAPI y README en español e inglés
  - [x] 6a · Decisiones técnicas: ADR-001 a ADR-016 en `docs/decisiones/` (`docs/decisiones`)
  - [x] 6b · Documentación técnica al día: ER, clases, diagrama de contenedores, OpenAPI y avisos en las propuestas (`docs/tecnica-al-dia`, `docs/propuestas/6.2-6b-tecnica-al-dia.md`)
  - [x] 6c · README (español e inglés), licencia MIT, manual de usuario, índice de `docs/` y capturas (`docs/readme`, `docs/propuestas/6.3-6c-readme-y-manual.md`)
  - [x] D-8 · La captura en modo oscuro salía a mitad de una transición; las capturas se sacan con las animaciones desactivadas (PR #25)
  - [x] 6d · Cierre: `Doc.docx` (portada, índice de ADR y resultado de la fase), `AGENTS.md` y fase cerrada (`docs/cierre-fase-6`)
- [x] FASE 7: Despliegue (plan en `docs/propuestas/7.0-plan-de-despliegue.md`)
  - [x] 7.0 Plan de la fase: seis pasos (7a a 7f), todo con planes gratuitos (0 €)
  - [x] 7a · Imágenes Docker y Compose de producción, perfil `prod`, D-9 y ADR-018 (`docs/propuestas/7.1-7a-produccion-docker.md`)
  - [x] 7b · HTTPS y cabeceras de la web (CSP, HSTS) con las pruebas de `e2e/produccion/` (`docs/propuestas/7.2-7b-cabeceras-web.md`)
  - [x] 7c · Análisis de dependencias: Dependabot, `npm audit`, Trivy, análisis semanal y CodeQL (`docs/propuestas/7.3-7c-analisis-dependencias.md`)
  - [x] 7d · Correo real con Brevo: SMTP con STARTTLS obligatorio y tiempos máximos en el perfil `prod` (`docs/propuestas/7.4-7d-correo-real.md`)
  - [x] 7e · Servidor y puesta en marcha: scripts de `deploy/`, guía y despliegue real en Oracle con la `v1.0.0-rc.1` en https://gestiondecitas.duckdns.org (`docs/propuestas/7.5-7e-servidor-y-puesta-en-marcha.md`)
  - [x] 7f · Pruebas contra la web pública (workflow *Web pública*), cuentas de demo protegidas, ADR-019 y ADR-020, README con la demo, `Doc.docx` y `v1.0.0` (`docs/propuestas/7.6-7f-pruebas-en-produccion-y-cierre.md`)

## 4. Problema y objetivo

- **Problema:** muchos negocios que trabajan con citas las gestionan por
  teléfono, WhatsApp o en una libreta: reservas duplicadas, solapamientos,
  citas olvidadas y tiempo perdido atendiendo llamadas.
- **Objetivo del producto:** un sistema versátil donde los clientes reserven en
  línea según la disponibilidad real de cada profesional, y el personal y el
  administrador gestionen agendas, servicios y horarios desde un solo lugar.
- **Objetivo formativo:** aplicar análisis, UML, bases de datos, arquitectura,
  desarrollo y pruebas en un proyecto completo.

## 5. Tecnologías (aprobadas en el paso 3.1; Spring Boot 4.1 desde el 28/10 y 4.2 desde el 29/12)

| Área                  | Elección |
|-----------------------|----------|
| Backend               | Java 21 + Spring Boot 4.2 (Web MVC, Data JPA, Validation, Security), API REST |
| Base de datos         | PostgreSQL 16 + Flyway |
| Construcción          | Maven |
| Pruebas backend       | JUnit 5, Mockito, Testcontainers |
| Documentación API     | Swagger / OpenAPI |
| Frontend web          | React 19 + TypeScript 7 (Vite 8), React Router, TanStack Query 5, React Hook Form + Zod 4, CSS Modules (sin Tailwind ni librerías de componentes) |
| Herramientas (PC)     | Git, JDK 21 (Temurin), Node.js 24 LTS, Docker Desktop (WSL 2); guía en `docs/guias/instalacion-entorno.md` |
| Pruebas frontend      | Vitest, Testing Library, MSW (API simulada); lint con oxlint |
| Entorno local         | Docker Compose (PostgreSQL y Mailpit para ver los correos en http://localhost:8025) |
| Control de versiones  | Git + GitHub |
| Aplicación posterior  | Android con Kotlin y Jetpack Compose (Room opcional) |

## 5b. Reglas de arquitectura (paso 3.2)

- Monolito modular por funcionalidad: `auth`, `usuario`, `beneficiario`, `servicio`, `empleado`, `horario`, `disponibilidad`, `cita`, `negocio`, `shared`.
- Capas: Controller → Service → Repository. Un controller nunca accede a un repository.
- La API usa DTOs; nunca devolver entidades.
- Formato en DTOs (`@Valid`); reglas de negocio en servicios.
- Errores con Problem Details: 400, 401, 403, 404, 409 (hueco ocupado, dato duplicado), 422 (regla de negocio), 429 (demasiados intentos).
- Usar un `Clock` inyectado; nunca `now()` directo.
- Escrituras en métodos `@Transactional` del servicio.
- API: `/api/v1`, rutas por rol (`/auth`, `/me`, públicas, `/empleado`, `/admin`); recursos ajenos → 404; fin y precio los calcula el servidor.
- Seguridad: JWT 15 min (HS256, `JWT_SECRET`) + refresh token 7 días en cookie HttpOnly `SameSite=Strict` con ruta `/api/v1/auth` y rotación (en la BD solo su SHA-256; reutilizar uno revocado cierra todas las sesiones, salvo si se rotó hace menos de 10 s y el que lo sustituyó no se ha usado: respuesta perdida al recargar, D-10 y ADR-021); BCrypt coste 12; contraseñas de 10 a 64 caracteres y no comunes; roles por ruta y propiedad en servicios; con contraseña temporal (RN-005) solo `GET /me` y `PUT /me/password`; 5 intentos de login por minuto por IP y por correo (429); nunca registrar contraseñas ni tokens.
- Cuenta y RGPD (B3): recuperar contraseña con enlace de un solo uso de 30 min (en la BD su SHA-256; token detrás de `#` en el enlace), respuesta 202 idéntica exista o no el correo, correo en segundo plano tras el commit, 3 solicitudes por hora por correo y 10 por IP (429); restablecer cierra todas las sesiones y no inicia sesión. `GET /me/datos` exporta en JSON sin hashes. `DELETE /me` solo para clientes, con la contraseña en el cuerpo: anonimiza (nombre, correo `eliminado-{id}@anonimo.invalid`, teléfono, fecha de nacimiento), desactiva, marca `eliminado_en` y borra sus tokens. Una cuenta eliminada nunca se reactiva.
- Catálogo y empleados (B4): nombre de servicio único sin distinguir mayúsculas; duración múltiplo del intervalo (RN-011, 422); los servicios y empleados nunca se borran, se desactivan. El alta de empleado genera una contraseña temporal de 12 caracteres que solo se devuelve en esa respuesta (y en `POST /admin/empleados/{id}/password-temporal`). Desactivar un empleado con citas futuras confirmadas → 409 con `citasFuturas`; al desactivarlo se cierran sus sesiones. Quitarle un servicio con citas futuras se permite con un aviso. En público, el profesional solo muestra nombre e inicial del apellido ("Luis G."). El intervalo solo admite 5, 10, 15, 20, 30 o 60 y no cambia si algún servicio dejaría de ser múltiplo (422); la edad mínima va de 14 a 18.
- Horarios y disponibilidad (B5): tramos `HH:mm` en múltiplos de 5 minutos, como mucho 4 por día, sin solaparse ni tocarse (422). El ajuste de un empleado es por día de la semana (tabla `ajuste_horario`): un día ajustado usa sus tramos (sin tramos = no trabaja) y los demás, el horario general; el ajuste puede salirse del general. Los días de cierre son días completos, del negocio (sin empleado) o de un empleado; no se crean en el pasado (422) ni repetidos (409). Guardar un horario o un cierre nunca cancela citas: la respuesta trae `citasAfectadas`. La disponibilidad calcula "hoy" en la zona del negocio, alinea las horas al reloj según el intervalo, exige que el servicio quepa entero en el tramo, descarta las horas ya empezadas y las que se solapan con citas `CONFIRMADA` o `COMPLETADA`, y si no hay huecos sugiere `siguienteFechaConHuecos`. El cálculo está en `CalculoDisponibilidad`, sin Spring.
- Citas (B6): al reservar se vuelve a pedir la disponibilidad del B5 (RF-007): una hora que no está en la lista es 409 "Ese horario ya no está disponible", igual que cuando la restricción `no_solape_profesional` para una reserva simultánea (RNF-003). Fin y precio los copia el servidor. Una misma persona (el cliente para sí mismo o un beneficiario) no tiene dos citas que se solapen (422). Beneficiario = menor de `edadMinimaCuenta`, comprobado al crearlo y al reservar; si tiene citas no se borra, se anonimiza y se cancelan sus citas futuras. El cliente cancela si faltan `horasMinCancelacion` o más (422 si no); el empleado (sus citas) y el admin, siempre y con motivo (`PATCH /citas/{id}/estado`); Completada y No presentado, desde la hora de inicio. Cada cambio deja un `cambio_estado_cita`. `GET /citas/{id}`: el cliente ve las suyas, el empleado las asignadas (con nombre y teléfono del cliente) y el admin todas (con correo e historial); lo ajeno es 404. Las fechas salen en la zona del negocio y las listas van paginadas (`Pagina`, como mucho 100) y, sin `desde`, empiezan hoy. La agenda del empleado (`GET /empleado/agenda`) da por día sus tramos, si es día de cierre y sus citas no canceladas, como mucho 31 días. El admin reserva por un cliente (`POST /admin/citas`, mismas reglas) y lo busca con `GET /admin/clientes?buscar=` (3 letras o más, 20 resultados, con sus beneficiarios). Rangos de fechas al revés o demasiado largos → 400 (`PeticionNoValidaException`). Los paquetes `usuario` y `beneficiario` no dependen de `cita`: definen interfaces (`AportaDatosPersonales`, `CitasDeBeneficiario`) que implementa `cita`.
- Web (B7): carpeta `frontend/`, organizada en `api/` (cliente HTTP y consultas), `sesion/`, `paginas/`, `componentes/`, `marco/`, `estilos/` y `utilidades/`. El access token vive solo en memoria (`api/cliente.ts`), nunca en `localStorage`; al abrir la web se recupera la sesión con `POST /auth/refresh`. Con 401 se renueva y se repite la petición una vez; solo hay un refresh a la vez (promesa compartida en la pestaña y `navigator.locks` entre pestañas) porque reutilizar un refresh token cierra todas las sesiones. En desarrollo Vite reenvía `/api` al backend (misma dirección; `VITE_API_PROXY`). Errores Problem Details → `ApiError` con los errores de cada campo, que los formularios ponen debajo de su campo. Zod repite las reglas de formato del backend; las de negocio las decide el servidor. TanStack Query no reintenta los 4xx. Rutas protegidas con `<RutaProtegida roles>`; con `debeCambiarPassword` toda ruta lleva a `/cambiar-password`. Móvil primero (cortes en 640 y 1024 px), tema en variables CSS con modo oscuro, accesible (etiquetas, `aria-describedby`, foco). Horas en la zona del negocio (`GET /negocio`, público). Pruebas con MSW, sin backend.
- Web, zona del cliente (B8): las horas libres de `/horarios` son enlaces a `/reservar?servicio=&profesional=&fecha=&hora=` para el visitante (pasa por el login) y el cliente; para el empleado y el admin son etiquetas. `POST /citas` recibe la hora con el desfase de la zona del negocio, que la web calcula con `Intl` (`inicioConDesfase`, el del día de la cita, no el de hoy); las horas de las citas se leen tal cual del texto que manda el servidor, nunca en la zona del navegador. La web no repite RN-004: usa `puedeCancelar` y `cancelableHasta`. 409 al reservar → "Elegir otra hora". Las confirmaciones (cancelar, eliminar) van dentro de la página con `<Confirmacion>`, no en ventanas emergentes. Tras reservar o cancelar se invalidan `mis-citas` y `disponibilidad`. El cliente entra a `/mis-citas`; `/mi-area` queda para el empleado y el admin hasta el B9.
- Web, cuenta (B8b): `/perfil` para los tres roles (datos con `PUT /me`, enlace a `/cambiar-password`, que después vuelve al perfil, y "Descargar mis datos"); "Eliminar mi cuenta" solo para el cliente, con la contraseña. Los archivos que piden el token se descargan con `pedirArchivo` (Blob) y `guardarArchivo`, nunca con un enlace directo. Cuando el servidor ya ha cerrado la sesión (cuenta eliminada, contraseña restablecida) la web usa `cerrarSesionLocal()` sin llamar al logout; tras eliminar la cuenta se navega a `/` con `state.cerrarSesion` y el `Marco` borra la sesión al llegar, para que la página privada no lleve al login. `/recuperar-password` nunca dice si el correo existe; `/restablecer-password` lee el token del `#`, lo quita de la dirección y, con 422, ofrece pedir otro enlace.
- Web, zona del empleado (B9a): rutas `/empleado/agenda` (semana de lunes a domingo, `?desde=` normalizado al lunes; 7 columnas desde 1024 px), `/empleado/citas` (filtros de estado y fechas en la URL), `/empleado/citas/:id` y `/empleado/servicios`; el empleado entra a su agenda. Los tres detalles de cita comparten `<FichaCita>` (vista `cliente` o `gestion`, con el teléfono como enlace `tel:`). `<CambioEstado>` ofrece Completada y No presentado solo desde la hora de inicio (`yaHaEmpezado`, una ayuda: decide el servidor) y Cancelar con motivo obligatorio (Zod); tras cambiar se invalidan agenda, listas, reservas y disponibilidad (`invalidarTrasGestion`).
- Web, reservas del admin (B9b): el admin entra a `/admin/reservas` (filtros de estado, fechas, profesional y cliente en la URL; sin `desde`, de hoy en adelante) y `/mi-area` ya solo redirige a la página de inicio de cada rol. Reserva por un cliente desde `/horarios`, cuyas horas le llevan a `/admin/reservas/nueva?servicio=&profesional=&fecha=&hora=`; allí elige al cliente con `<BuscadorCliente>` (busca al pulsar, 3 letras o más) y para quién es (él o uno de sus menores; el admin no crea clientes ni menores). El detalle (`/admin/reservas/:id`) muestra el correo y el historial; cada cambio trae `realizadoPorNombre` ("Cliente", "Luis G." o "Administrador"), que calcula `AutoresDeCambios` en el backend con una consulta por cita y solo en el detalle del admin.
- Web, panel del admin (B9c): `/admin/servicios` (también los desactivados con `?inactivos=si`; alta y edición en `/admin/servicios/nuevo` y `/:id`; la duración se elige de una lista con los múltiplos del intervalo, RN-011, y el precio admite coma), `/admin/empleados` (alta con la contraseña temporal mostrada una sola vez y nunca guardada en la web; ficha con datos, servicios, cuenta y enlace al horario; solo se asignan servicios activos; el 409 al desactivar enlaza a sus citas confirmadas), `/admin/empleados/:id/horario` y `/admin/horarios` con `<EditorSemana>` (en el horario de un empleado cada día es "como el general" o propio; `erroresDeSemana` comprueba lo básico y los solapes los decide el servidor), días de cierre (próximos y, a petición, los de los últimos 90 días) y `/admin/negocio` (cambiar el intervalo o la zona pide confirmación; al guardar se actualiza la caché de `negocio`). Las citas que quedan fuera al guardar horarios o cierres se listan con `<CitasAfectadas>`; nunca se cancelan. Menú del admin: Reservas, Servicios, Empleados, Horarios y Negocio ("Nueva reserva" está en Reservas).
- Correo detrás de la interfaz `EnvioCorreo` (`shared/correo`); en las pruebas, buzón en memoria (`CorreosDePrueba`). En producción, Brevo gratuito por SMTP (7d): `smtp-relay.brevo.com:587`, remitente `gestiondecitas.app@gmail.com` verificado en Brevo (sin dominio propio; nunca iCloud ni Yahoo por su DMARC). El perfil `prod` exige STARTTLS y pone tiempos máximos de 5 s y 10 s (`PerfilProduccionTest`). **La clave SMTP solo va en `.env.prod`, nunca en Git ni en un chat.** Guía: `docs/guias/desplegar.md`, "Correo".
- Servidor (7e): Oracle Cloud, cuenta *Pay As You Go* (con la gratuita no había capacidad ARM en Madrid) con alerta de presupuesto de 1 €; **solo se crean recursos *Always Free*, así que cuesta 0 €**. ARM con 1 CPU y 2 GB (con más memoria la aplicación quedaría por debajo del 20 % y Oracle podría recuperarlo por inactivo), Ubuntu 24.04, repositorio en `/opt/gestion-de-citas` y nombre de DuckDNS. **El servidor nunca compila: descarga las imágenes de una etiqueta `v*`** (paquetes de `ghcr.io` públicos) con `deploy/actualizar.sh <versión>`, que antes hace una copia. Cron (hora de Madrid): copia a las 03:00 (`deploy/copia-seguridad.sh`, 7 días en `copias/`), demo restablecida a las 04:00 (`deploy/restablecer-demo.sh`, borra la base de datos y el backend la vuelve a crear; se niega sin el perfil `demo`) y DuckDNS cada 5 minutos; registro en `journalctl -t gestiondecitas`. **Un script nuevo de `deploy/` pasa `shellcheck` y, si toca la base de datos, se prueba en el trabajo "Producción" de la CI**. Las migraciones solo van hacia delante: volver a una versión anterior con otra migración pide restaurar la copia. Guía: `docs/guias/desplegar.md`, apartado 5. **Ninguna llave (`*.key`, `*.pem`) va al repositorio** (`.gitignore`). La guía se escribe para alguien que lo hace por primera vez desde Windows: cada comando con su carpeta, qué debe salir y cómo comprobar que se guardó.
- Demo pública (7f): con el perfil `demo`, las cuentas `@demo.invalid` no pueden cambiar la contraseña ni el perfil ni borrarse (403, `CuentasDemo`), y a las direcciones `.invalid` nunca se envía correo (`EnvioCorreoSmtp`). Su contraseña es pública (`Demo-Peluqueria-2026`, en el README); la del admin nunca. El workflow **Web pública** (`produccion-publica.yml`) pasa `e2e/produccion/` contra https://gestiondecitas.duckdns.org cada lunes y a mano; si cambia la dirección o la contraseña de la demo, cambia también allí y en los README. ADR-019 (servidor) y ADR-020 (correo).
- Configuración técnica y secretos en `application.yml` / variables de entorno, nunca en Git.
- El backend lee el `.env` de la raíz al arrancar; los valores del negocio están en la tabla `negocio`.
- Migraciones Flyway en `backend/src/main/resources/db/migration`: una migración aplicada nunca se modifica, los cambios van en una nueva (V3, V4...).
- Datos iniciales: V2 solo crea el negocio; el primer administrador se crea al arrancar desde `ADMIN_EMAIL` y `ADMIN_PASSWORD`; los datos de demostración van en el perfil `demo` (`DatosDemo`: solo si no hay servicios; cuentas con `DEMO_PASSWORD` y correos `@demo.invalid`).
- Pruebas de integración con `@IntegracionTest` (Testcontainers, PostgreSQL 16 real); los tests nunca usan la base de datos de Docker Compose.
- Pruebas (fase 5): plan en `docs/pruebas/plan-de-pruebas.md` y matriz de trazabilidad en `docs/pruebas/matriz-trazabilidad.md`, que se actualiza en cada PR que añade pruebas. Cobertura con JaCoCo (`./mvnw verify`, informe en `backend/target/site/jacoco`; sin el arranque, los DTO ni `shared/config`) y `@vitest/coverage-v8` (`npm run test:cobertura`, informe en `frontend/coverage`); la CI muestra el resumen y guarda los informes como artefactos. Una prueba intermitente es un defecto: se arregla, nunca se reintenta ni se desactiva. En la web, el servidor simulado (MSW) debe recordar los cambios que la página vuelve a pedir tras invalidar la caché. Mockito solo donde una prueba de integración no llegue (hoy, el envío de correo). Ramas `test/...` para el trabajo que solo añade pruebas. Todo defecto (de pruebas automáticas, manuales o de uso) tiene su ficha D-n en `docs/pruebas/registro-de-defectos.md`: se abre al encontrarlo y se completa al arreglarlo con la causa, la solución, el PR, la prueba que lo vigila y lo aprendido. Nunca se borra una ficha.
- Permisos y arquitectura (5b): **un endpoint nuevo se añade a la tabla de `PermisosTest`** (quién puede usarlo; la prueba falla si falta) y **una ruta nueva de la web, a la de `Permisos.test.tsx`**. `ArquitecturaTest` (ArchUnit) comprueba que los controllers no usan repositories ni devuelven entidades, que `usuario` y `beneficiario` no dependen de `cita`, que nadie llama a `now()` sin el `Clock` y que `CalculoDisponibilidad` no depende de Spring. Mínimo de cobertura que hace fallar la CI: backend 95 % de líneas y 85 % de ramas (`jacoco:check`), web 90 % de líneas y 80 % de ramas (`coverage.thresholds`).
- Pruebas de punta a punta (5c): carpeta `e2e/` con su propio `package.json` (`@playwright/test` fijado a una versión exacta), guía en `docs/guias/pruebas-e2e.md`. `playwright.config.ts` arranca siempre su backend (el `.jar`) y su web (`vite preview`, puerto 4173), nunca reutiliza los de desarrollo, y les pasa todas las variables (no se fía del `.env`): base de datos aparte `gestion_de_citas_e2e`, su propio administrador, nunca el perfil `demo` y `APP_SECURITY_INTENTOSLOGINPORMINUTO=1000`. PostgreSQL y Mailpit van aparte (Docker en el PC, servicios en la CI). Cada prueba crea sus datos por la API (`utilidades/api.ts`) con nombres únicos y usa la web solo para el flujo que prueba; nunca cambia el horario general ni crea cierres de todo el negocio, porque van en paralelo. Selectores por rol y texto visible, sin `data-testid`. Solo Chromium. Un flujo nuevo importante de la web lleva su prueba en `e2e/pruebas`. Las pruebas importan `test` y `expect` de `utilidades/prueba.ts` (adjunta las peticiones a la API si fallan) y, tras pulsar un enlace, esperan al título de la página nueva con `irA` o `pulsarEnlace` antes de tocar nada (D-4). `E2E_CPU_LENTA=<n>` frena Chromium para sacar prisas en el PC; el registro del backend queda en `e2e/registros/backend.log` y la CI lo guarda si falla.
- Móvil, accesibilidad y seguridad (5d): proyecto `movil` de Playwright (Chromium a 390 px) con los flujos del cliente; los pasos por el menú usan `irA`, `cerrarSesion` e `iniciarSesion` de `e2e/utilidades/web.ts`, que abren el menú plegado. Lo que se toca mide al menos 44 × 44 px (`min-height: 2.75rem`). axe (WCAG 2.1 A y AA) en todas las páginas, en modo claro y oscuro, sin fallos graves ni críticos: **una página nueva se añade a `accesibilidad.spec.ts`**, y el `aria-label` de un control debe contener su texto visible (WCAG 2.5.3). `seguridad.spec.ts` vigila la cookie del refresh, que el token no se guarde en el navegador, las cabeceras del backend y que ninguna respuesta de la API lleve hashes.

- Decisiones técnicas (6a): una ficha ADR por decisión en `docs/decisiones/` (contexto, decisión, alternativas descartadas y consecuencias), con índice en `docs/decisiones/README.md`. **Una decisión técnica nueva lleva su ADR en el mismo PR.** Un ADR nunca se borra ni se reescribe: si la decisión cambia, se escribe otro y el antiguo pasa a "sustituida por". El registro de decisiones (§13) sigue siendo el diario del proyecto.
- Documentación técnica al día (6b): `docs/api/openapi.json` es la especificación de la API y **`OpenApiActualizadoTest` falla si no coincide con la API real**; un PR que cambia un endpoint o un DTO la regenera con `./mvnw test -Dtest=OpenApiActualizadoTest -Dopenapi.actualizar=true` (ADR-017). Las descripciones de Swagger (`@Tag`, `@Operation`) van en español. Una migración nueva pone al día `docs/diagramas/ER-BaseDeDatos.mmd` (y su `.png`); el diagrama de clases vive en `Clases.drawio`. Las propuestas antiguas no se reescriben: llevan un aviso que manda a lo construido.
- README y manual (6c): `README.md` y `README.en.md` dicen lo mismo, así que **un cambio en uno va también en el otro**. Licencia MIT. `docs/README.md` es el índice de la documentación y `docs/guias/manual-de-usuario.md` el manual por perfil. Las capturas de `docs/capturas/` se regeneran con `cd e2e && npm run capturas` (perfil `demo` en la base de datos `gestion_de_citas_capturas`, fuera de la CI) cuando cambia una pantalla que sale en ellos; se sacan con las animaciones desactivadas (D-8).
- Producción (7a): `docker-compose.prod.yml` (Caddy, backend y PostgreSQL; **solo Caddy abre puertos**) con las variables de `.env.prod` (plantilla `.env.prod.example`; `.env.prod` nunca va a Git). Imágenes: `backend/Dockerfile` (JRE 21 de Temurin, usuario `app`) y `frontend/Dockerfile` (la web dentro de Caddy, configurada en `frontend/Caddyfile`); la CI las construye en cada PR y con una etiqueta `v*` las publica para Intel y ARM en `ghcr.io/josedfc20/gestion-de-citas-{backend,web}` (ADR-018). Perfil `prod` (`application-prod.yml`): sin Swagger e IP real desde `X-Forwarded-For` solo si llega de la red interna (D-9, `PerfilProduccionTest`). **Lo que dependa de quién hace la petición usa `getRemoteAddr()` y se prueba también con el perfil `prod`.** Guía: `docs/guias/desplegar.md`.
- Cabeceras de la web (7b): las pone Caddy (`frontend/Caddyfile`): HSTS de un año sin `preload`, CSP estricta (`'self'`, sin `unsafe-inline`), `nosniff`, `Referrer-Policy`, `Permissions-Policy`, `Cross-Origin-Opener-Policy` y sin `Server`; `/assets/*` con caché de un año e `index.html` sin caché. **La web no usa estilos ni scripts en línea (`style={{...}}`, `<script>`) ni carga nada de otra dirección**: `e2e/produccion/csp.spec.ts` recorre los cuatro perfiles y falla con una sola infracción; se arregla en la web, nunca relajando la CSP. Las pruebas de `e2e/produccion/` (`npm run produccion`, con `PROD_URL` y las cuentas en variables) prueban una aplicación ya desplegada; en la CI, el trabajo "Producción" en cada PR. Si cambia la CSP, cambia también `CSP` en `e2e/produccion/entorno.ts`.
- Dependencias (7c): Dependabot (`.github/dependabot.yml`) abre PR cada lunes (menores y parches agrupados por carpeta, mayores aparte); no propone versiones grandes de Java (`eclipse-temurin`) ni de PostgreSQL, que se cambian a mano con su ADR o su copia; **un PR de Dependabot se fusiona solo con la CI en verde**. La CI falla con `npm audit --audit-level=high` (web y `e2e/`) y con Trivy (versión fijada) sobre las dos imágenes, con avisos altos o críticos que tienen arreglo. **Una excepción va en `.trivyignore.yaml` con motivo y caducidad de 30 días, y se renueva como mucho una vez**, nunca quitando o bajando el análisis. Caddy se compila en `frontend/Dockerfile` (etapa `caddy`, xcaddy con `--replace` de las librerías con avisos) mientras la imagen oficial las lleve; con un Caddy nuevo se cambia la versión y se quitan los `--replace` que sobren (ADR-022). Los parches del sistema (`apt-get upgrade` y `apk upgrade` en los Dockerfile) se vuelven a aplicar cada día en la CI con `ARG PARCHES` (la fecha), para que la caché no guarde parches viejos. **Cuando los PR de Dependabot se bloquean entre ellos** (cada uno falla por los avisos que arregla otro), se juntan en un solo PR del hilo. `seguridad.yml` repite el análisis cada lunes. CodeQL analiza nuestro código. Guía: `docs/guias/dependencias.md`.

## 5c. Continuidad entre hilos

Cada hilo nuevo debe leer primero este archivo, `docs/Doc.docx` y la carpeta
`docs/propuestas/`. Plan: un hilo nuevo para la fase 4 y uno por bloque de
desarrollo.

## 5d. Repositorio y Git (paso 3.5)

- Repositorio: https://github.com/josedfc20/gestion-de-citas (monorepo: `backend/`, `frontend/`, `e2e/`, `docs/`).
- `main` siempre estable; cada tarea en una rama `feature/...`, `fix/...` o `test/...` (solo pruebas) que se integra con PR revisado por el usuario.
- Commits con Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`).
- Nunca subir secretos: `.env` está en `.gitignore`; solo se versiona `.env.example`.
- Documentación del proyecto en `docs/`.

## 6. Perfiles de usuario

- **Visitante:** persona sin cuenta; consulta servicios, precios, profesionales
  y horarios.
- **Cliente:** persona registrada de 14 años o más; reserva, consulta y cancela
  sus citas y las de menores a su cargo.
- **Empleado:** profesional dado de alta por el administrador (no se registra
  solo); consulta su agenda y servicios y actualiza el estado de sus citas.
- **Administrador:** dueño o encargado; gestiona servicios, empleados, horarios
  y reservas.
- Los menores de 14 años no son usuarios: figuran como beneficiarios de una cita.
- "Usuario" = cualquier perfil con cuenta (cliente, empleado o administrador).

## 7. Requisitos funcionales

- RF-001: Registrar una cuenta de cliente.
- RF-002: Iniciar y cerrar sesión.
- RF-003: El visitante o el cliente consulta los servicios y sus precios.
- RF-004: El visitante o el cliente consulta los profesionales disponibles.
- RF-005: El visitante o el cliente consulta los horarios disponibles para un servicio y profesional.
- RF-006: El cliente reserva una cita eligiendo servicio, profesional, fecha y hora.
- RF-007: El sistema comprueba la disponibilidad antes de confirmar una reserva.
- RF-008: El cliente consulta sus próximas citas.
- RF-009: El cliente cancela una cita según las reglas del negocio.
- RF-010: El empleado consulta su agenda.
- RF-011: El empleado actualiza el estado de sus citas, según sus permisos.
- RF-012: El administrador gestiona los servicios y sus precios.
- RF-013: El administrador gestiona los empleados, incluida la creación de sus cuentas y la asignación de servicios.
- RF-014: El administrador configura los horarios de atención.
- RF-015: El administrador consulta y gestiona las reservas.
- RF-016: El usuario modifica los datos de su perfil.
- RF-017: El cliente reserva citas para un menor de 14 años a su cargo.
- RF-018: El usuario recupera su contraseña.
- RF-019: El empleado consulta los servicios que tiene asignados.

## 8. Requisitos no funcionales

- RNF-001: Contraseñas con hash seguro con sal, nunca en texto plano ni cifradas de forma reversible.
- RNF-002: Control de permisos de clientes, empleados y administradores.
- RNF-003: No se confirman dos reservas incompatibles para un mismo profesional, incluso cuando dos clientes reserven al mismo tiempo.
- RNF-004: HTTPS entre clientes y backend en el entorno desplegado.
- RNF-005: Pruebas que verifiquen las funcionalidades principales.
- RNF-006: Código modular, fácil de mantener y ampliar.
- RNF-007: Cumplimiento del RGPD y la LOPDGDD: consentimiento en el registro, consulta y eliminación de datos personales, y datos de menores según RN-006 y RN-007.
- RNF-008: La web es responsive y usable desde el móvil.

## 9. Reglas de negocio

| Código | Regla               | Descripción |
|--------|---------------------|-------------|
| RN-001 | Duración            | Cada servicio tiene una duración determinada. |
| RN-002 | Horarios            | Hay un horario general que el administrador ajusta por empleado. |
| RN-003 | Confirmación        | La reserva se confirma automáticamente si hay disponibilidad. |
| RN-004 | Cancelaciones       | El cliente puede cancelar hasta 24 horas antes. Pasado ese plazo, solo el administrador o el empleado pueden cancelarla. |
| RN-005 | Cuentas de empleado | Solo el administrador las crea. El empleado recibe una contraseña temporal y la cambia en su primer inicio de sesión. |
| RN-006 | Edad mínima         | Solo personas de 14 años o más pueden crear una cuenta de cliente (art. 7 LOPDGDD). Configurable. |
| RN-007 | Menores de 14 años  | No tienen cuenta propia: un cliente adulto reserva por ellos y figura como responsable. |
| RN-008 | Estados de cita     | Confirmada, Completada, Cancelada o No presentado. |
| RN-009 | Antelación máxima   | Máximo 60 días de antelación (configurable). |
| RN-010 | Intervalos          | Las citas empiezan en intervalos de 30 minutos (configurable). |
| RN-011 | Duración múltiplo   | La duración de cada servicio es múltiplo del intervalo de reserva (RN-010). |

## 10. Casos de uso

IDs fijos: nunca se reutilizan ni se renumeran; si un caso se elimina, se marca
**Obsoleto**. Cliente, Empleado y Administrador heredan del actor general
**Usuario** (generalización), que reúne los casos comunes de cuenta.

| ID     | Caso de uso                                        | Actor              | Requisito      |
|--------|----------------------------------------------------|--------------------|----------------|
| CU-001 | Registrarse                                        | Visitante          | RF-001         |
| CU-002 | Iniciar sesión                                     | Usuario            | RF-002         |
| CU-003 | Cerrar sesión                                      | Usuario            | RF-002         |
| CU-004 | Modificar perfil                                   | Usuario            | RF-016         |
| CU-005 | Consultar servicios y precios                      | Visitante, Cliente | RF-003         |
| CU-006 | Consultar profesionales                            | Visitante, Cliente | RF-004         |
| CU-007 | Consultar horarios disponibles                     | Visitante, Cliente | RF-005         |
| CU-008 | Reservar cita                                      | Cliente            | RF-006, RF-007 |
| CU-009 | Reservar cita para un menor a cargo                | Cliente            | RF-017, RN-007 |
| CU-010 | Consultar próximas citas                           | Cliente            | RF-008         |
| CU-011 | Consultar detalle de una cita                      | Cliente            | RF-008         |
| CU-012 | Cancelar cita                                      | Cliente            | RF-009, RN-004 |
| CU-013 | Consultar agenda                                   | Empleado           | RF-010         |
| CU-014 | Consultar citas asignadas                          | Empleado           | RF-010         |
| CU-015 | Actualizar estado de una cita                      | Empleado           | RF-011, RN-008 |
| CU-016 | Gestionar servicios y precios                      | Administrador      | RF-012         |
| CU-017 | Gestionar empleados (cuentas y servicios asignados)| Administrador      | RF-013, RN-005 |
| CU-018 | Configurar horarios                                | Administrador      | RF-014         |
| CU-019 | Consultar y gestionar reservas                     | Administrador      | RF-015         |
| CU-020 | Recuperar contraseña                               | Usuario            | RF-018         |
| CU-021 | Consultar servicios asignados                      | Empleado           | RF-019         |

## 11. Fuera del alcance inicial

- Pagos online, aplicación iOS y varios establecimientos.
- Promociones avanzadas, mensajería externa y automatizaciones con n8n.
- Notificaciones y recordatorios automáticos (solo se envía el correo de recuperación de contraseña).
- Modificar una cita (en el MVP se cancela y se vuelve a reservar).
- Bloqueo de horarios por parte del empleado.
- Adaptación a citas médicas (datos de salud = categoría especial del RGPD).

## 12. Temas pendientes de decidir

- Jose hará más adelante una revisión más profunda del diagrama de clases (paso 2.4).

## 13. Registro de decisiones

| Fecha      | Decisión |
|------------|----------|
| 2026-10-24 | El proyecto avanza por fases sin saltarse ninguna y se anuncia la fase actual. |
| 2026-10-24 | Solo el administrador crea cuentas de empleado. |
| 2026-10-24 | Edad mínima de cuenta: 14 años; los menores de 14 reservan a través de un adulto. |
| 2026-10-25 | Fase 1 revisada desde cero: Visitante, RF-018/019, RNF-007/008, RN-008 a RN-010. Fase 1 cerrada. |
| 2026-10-25 | El producto pasa a llamarse GestionDeCitas y se diseña de forma genérica; la peluquería es el primer caso. |
| 2026-10-25 | Paso 2.1 aprobado: casos de uso CU-001 a CU-021. |
| 2026-10-25 | Paso 2.2 aprobado: diagramas de casos de uso en `docs/diagramas/`. |
| 2026-10-25 | Paso 2.3, lote 1 aprobado: especificación de CU-001 a CU-004 y CU-020 (en Doc.docx). |
| 2026-10-25 | Paso 2.3, lote 2 aprobado: CU-005 a CU-012. RN-010 pasa de 15 a 30 minutos. |
| 2026-10-25 | Paso 2.3, lote 3 aprobado: CU-013 a CU-015 y CU-021. |
| 2026-10-25 | Paso 2.3 cerrado (lote 4: CU-016 a CU-019). Nueva RN-011: duración múltiplo del intervalo. |
| 2026-10-25 | Paso 2.4 aprobado: diagrama de clases (modelo de dominio). |
| 2026-10-25 | Paso 2.5 aprobado: secuencias Reservar/Cancelar, actividad Disponibilidad y estados de la cita. |
| 2026-10-25 | Paso 2.6 aprobado: base de datos. FASE 2 cerrada; empieza la FASE 3 (Arquitectura). |
| 2026-10-25 | Paso 3.1 aprobado: stack tecnológico; frontend React + TypeScript (Vite). |
| 2026-10-26 | Paso 3.2 aprobado: arquitectura del backend. Plan de un hilo por fase/bloque a partir de la fase 4. |
| 2026-10-26 | Paso 3.3 aprobado: diseño de la API REST. |
| 2026-10-26 | Paso 3.4 aprobado: seguridad. Nueva tabla refresh_token; nuevos endpoints /auth/refresh y /me/datos. |
| 2026-10-26 | Paso 3.5 aprobado: monorepo `gestion-de-citas` en GitHub, ramas feature/* con PR, Conventional Commits y CI con GitHub Actions. FASE 3 cerrada; empieza la FASE 4 (Desarrollo). |
| 2026-10-27 | Entorno instalado en el PC de Jose. Node.js 24 LTS en lugar de 22 (la 22 pasó a mantenimiento). |
| 2026-10-28 | Repositorio creado en GitHub; la documentación pasa a `docs/`. |
| 2026-10-28 | Paso 4.0 aprobado: plan de bloques B1 a B9; primero el backend (B1-B6) y después la web (B7-B9). |
| 2026-10-28 | Spring Boot 4.1 en lugar de 3.x (la 3.5 está al final de su soporte gratuito). |
| 2026-10-28 | Datos iniciales: V2 solo con el registro de `negocio`; primer administrador desde `ADMIN_EMAIL`/`ADMIN_PASSWORD` al arrancar (B2); datos de demo en el perfil `demo`. |
| 2026-10-28 | B1 aprobado: esqueleto del backend en `feature/esqueleto-backend`. |
| 2026-10-28 | B1 fusionado (PR #1). PostgreSQL de Docker en el puerto 5433 del PC para convivir con el PostgreSQL de Odoo de Jose. |
| 2026-10-28 | B2 aprobado: autenticación en `feature/autenticacion`. Cambios sobre el 3.4: refresh token con SHA-256 (no BCrypt), cookie en `/api/v1/auth`, logout público con la cookie y nuevo código 429. El registro no inicia sesión. |
| 2026-10-28 | B2 fusionado (PR #3). |
| 2026-10-28 | B3 aprobado: cuenta y RGPD en `feature/recuperar-password-rgpd`. Migración V4 (`usuario.eliminado_en`, fecha de nacimiento que admite vacío); solo los clientes eliminan su cuenta; al eliminarla, B6 cancelará sus citas futuras; `DELETE /me` con la contraseña en el cuerpo; Mailpit para el correo en local. |
| 2026-10-28 | B4 aprobado: catálogo y empleados en `feature/catalogo-empleados`. Migración V5; profesionales públicos con nombre e inicial del apellido; 409 al desactivar un empleado con citas futuras; endpoint para otra contraseña temporal; intervalo limitado a divisores de 60; datos de demo en el B5. |
| 2026-10-28 | B4 fusionado (PR #5). |
| 2026-10-28 | B5 aprobado: horarios y disponibilidad en `feature/horarios-disponibilidad`. Migración V6 (`ajuste_horario`, cierre único); ajuste por empleado día a día; guardar horarios o cierres con citas afectadas se permite y las lista; horas alineadas al reloj; el ajuste puede salirse del horario general; datos de demo con `DEMO_PASSWORD`. |
| 2026-10-28 | B5 fusionado (PR #6). |
| 2026-10-28 | B6 aprobado: citas en dos PR (`feature/citas` para el cliente y `feature/citas-gestion` para el empleado y el admin). Migración V7 (beneficiario anonimizable); al reservar se vuelve a comprobar la disponibilidad (409); el admin cancela con `PATCH /citas/{id}/estado`; nuevo `GET /admin/clientes?buscar=`; una misma persona no tiene dos citas solapadas; edad del menor según `edadMinimaCuenta`; "Mis citas" incluye las canceladas futuras. |
| 2026-10-28 | B6a fusionado (PR #7). |
| 2026-10-28 | B6b fusionado (PR #8). Backend completo (B1 a B6). |
| 2026-10-31 | B7 aprobado: web base y zona pública en `feature/web-base`. Nuevo `GET /negocio` público; proxy de Vite en desarrollo; CSS Modules sin Tailwind; `/cambiar-password` ya en el B7 (RN-005); política de privacidad provisional; recuperar contraseña (CU-020) se queda en el B8. TypeScript 7 y oxlint (los de la plantilla actual de Vite) en lugar de ESLint, que aún no admite TypeScript 7. |
| 2026-10-31 | B7 fusionado (PR #9). |
| 2026-10-31 | B8 aprobado: zona del cliente en dos PR (`feature/web-cliente` y `feature/web-cliente-perfil`). Sin cambios en el backend: la web calcula el desfase de la hora reservada con `Intl`; `/perfil` para los tres roles con "Eliminar mi cuenta" solo para el cliente; menores con página propia y también desde la reserva; confirmaciones dentro de la página. |
| 2026-10-31 | B8a fusionado (PR #10). |
| 2026-10-31 | B8b fusionado (PR #11). |
| 2026-10-31 | B9 aprobado: zonas del empleado y del admin en tres PR (`feature/web-empleado`, `feature/web-admin-reservas`, `feature/web-admin-gestion`). El admin reserva por un cliente desde `/horarios`; el historial de cambios mostrará quién lo hizo con un `realizadoPorNombre` nuevo en el backend (B9b); agenda por semanas; Completada y No presentado solo desde la hora de inicio; duración del servicio elegida de una lista de múltiplos del intervalo. |
| 2026-10-31 | B9a fusionado (PR #12). |
| 2026-10-31 | B9b fusionado (PR #13). |
| 2026-10-31 | B9c terminado (`feature/web-admin-gestion`): panel del admin. Con él termina el B9 y se cierra la FASE 4 (Desarrollo); la siguiente es la FASE 5 (Pruebas). "Nueva reserva" sale del menú del admin (está en Reservas) para que el menú quepa en una línea. |
| 2026-10-31 | B9c fusionado (PR #14). |
| 2026-10-31 | Paso 5.0 aprobado: plan de la fase 5 (Pruebas) en seis pasos (5a a 5f). Playwright en `e2e/` para las pruebas de punta a punta; umbral de cobertura (80 % backend, 85 % web) después de cubrir los huecos; Mockito solo donde una prueba de integración no llegue; ramas `test/...` para el trabajo que solo añade pruebas. |
| 2026-10-31 | 5a fusionado (PR #15). |
| 2026-10-31 | 5b aprobado: matrices de permisos del backend (54 endpoints × 5 perfiles) y de la web (todas las rutas × 5 perfiles), que fallan si falta un endpoint o una ruta; ArchUnit para las reglas del paso 3.2; Mockito para el envío de correo; mínimo de cobertura 95/85 en el backend y 90/80 en la web; se borra `EstadoCita.ocupa()`, que nadie usaba. |
| 2026-10-31 | 5b fusionado (PR #16). |
| 2026-10-31 | 5c aprobado: pruebas de punta a punta con Playwright en `e2e/` (7 flujos, uno por archivo). Límite de inicios de sesión subido solo en las E2E con `APP_SECURITY_INTENTOSLOGINPORMINUTO=1000`; solo Chromium; base de datos aparte `gestion_de_citas_e2e` en el PC; trabajo `e2e` en la CI en cada PR y en cada push a `main`, después del backend y la web. Sin cambios en el código de la aplicación. |
| 2026-10-31 | 5c fusionado (PR #17). |
| 2026-10-31 | 5d aprobado: proyecto `movil` (390 px) solo con los flujos del cliente; axe en todas las páginas en modo claro y oscuro, con los fallos graves pequeños arreglados en el mismo PR; reserva simultánea desde dos navegadores; seguridad básica (cookie, almacenamiento, cabeceras del backend, sin hashes). Las cabeceras de la web y el análisis de dependencias, en la fase 7. |
| 2026-10-31 | 5d fusionado (PR #18). |
| 2026-10-31 | 5e aprobado: lista de pruebas manuales de una hora (`docs/pruebas/pruebas-manuales.md`, bloques A a H) que pasa el usuario de una vez con el perfil `demo`, en Chrome o Edge, Firefox y el navegador de su móvil. Los defectos se apuntan como M-1, M-2… y se arreglan en `fix/...` con una prueba que los reproduzca (o la línea de la lista, si no se puede automatizar); las mejoras se apuntan para después de la primera versión. |
| 2026-10-31 | Lista de pruebas manuales fusionada (PR #19). |
| 2026-10-31 | D-4 aprobado y arreglado (`fix/e2e-intermitente`): tres pruebas E2E fallaron una vez en la CI del PR #19 porque rellenaban un campo de la página anterior con la misma etiqueta antes de que React Router pintase la nueva. `irA` y `pulsarEnlace` esperan al título h1; adjunto `peticiones-api` en los fallos, registro del backend en el artefacto de la CI y modo `E2E_CPU_LENTA`. Nuevo `docs/pruebas/registro-de-defectos.md` con una ficha por defecto (causa, solución, PR, prueba y lo aprendido), con D-1 a D-3 pasados a fichas. |
| 2026-11-05 | Lista de pruebas manuales pasada por el usuario (Chrome en Windows y en iPhone). Defectos arreglados en `fix/pruebas-manuales`: D-5 (con el backend parado, el 502/503/504 del proxy sin Problem Details se muestra como "sin conexión"), D-6 (la hora elegida sigue por "Regístrate" y vuelve al login), D-7 (la ayuda de "Buscar cliente" dice que solo vale para clientes con cuenta, CU-019) y M-1 (apartado 0 de la lista: usar la web y no Swagger, variables nuevas del `.env`, cómo comprobar la demo y qué arrancar cada vez). Mejoras para después de la v1: fotos, tarjetas de servicio con foto en vez de carrusel y botón para ver la contraseña. M-6 (privacidad) y M-9 (teclado) repetidos por el usuario: no eran defectos. |
| 2026-11-05 | 5e fusionado (PR #21). |
| 2026-11-05 | 5f aprobado: informe de pruebas (`docs/pruebas/informe-de-pruebas.md`) con las cifras de la CI de `main` tras el PR #21; sin pruebas de carga (pocos usuarios a la vez y la reserva simultánea ya está probada); la fase se cierra al fusionar el PR del informe. |
| 2026-11-05 | Fase 5 cerrada: 512 pruebas en el backend (98,1 % líneas, 88,7 % ramas), 299 en la web (92,6 %, 82,2 %) y 25 de punta a punta, todas en verde; 7 defectos encontrados y arreglados (D-1 a D-7). Queda para la fase 7: HTTPS, cabeceras de la web y análisis de dependencias. |
| 2026-11-05 | 5f fusionado (PR #22). |
| 2026-11-09 | Paso 6.0 aprobado: plan de la fase 6 (Documentación) en cuatro pasos (6a a 6d). Decisiones técnicas en fichas ADR; Swagger con descripciones y `openapi.json` exportado con una prueba que avise si se desfasa; capturas con un script de Playwright; manual de usuario corto; README también en inglés (`README.en.md`). Licencia MIT (el repositorio servirá de portfolio). Las propuestas antiguas no se reescriben: llevan un aviso. |
| 2026-11-09 | 6a terminado (`docs/decisiones`): ADR-001 a ADR-016 en `docs/decisiones/`, escritos a partir de las propuestas, con índice y regla para los nuevos. |
| 2026-11-09 | 6a fusionado (PR #23). |
| 2026-11-09 | 6b aprobado y terminado (`docs/tecnica-al-dia`): diagrama ER rehecho desde las migraciones V1 a V7, diagrama de clases al día en draw.io (se hizo también en Mermaid para comparar), diagrama de contenedores nuevo, `docs/api/openapi.json` con `OpenApiActualizadoTest`, que falla si se desfasa (ADR-017), y avisos en las propuestas 2.4, 2.6, 3.2, 3.3 y 3.4. Swagger ya tenía `@Tag` y `@Operation` desde la fase 4: la revisión del 6.0 se equivocó. |
| 2026-11-09 | 6b fusionado (PR #24). Se queda el diagrama de clases en draw.io. |
| 2026-11-09 | 6c aprobado y terminado (`docs/readme`): README nuevo en español e inglés con capturas e insignias de la CI y la licencia, `LICENSE` MIT, índice `docs/README.md`, manual de usuario por perfil y 13 capturas sacadas con `npm run capturas` (Playwright, perfil `demo`, fuera de la CI; fechas que cambian en cada regeneración, modo claro y una en oscuro). |
| 2026-11-13 | D-8: la captura `horarios-oscuro.png` salía con las horas a medio cambiar de color porque se pasaba a oscuro sin recargar y había una transición de 0,15 s; `capturar` usa `animations: 'disabled'`. La web estaba bien (contraste 6,7:1 en oscuro). |
| 2026-11-13 | 6c fusionado (PR #25). |
| 2026-11-14 | 6d terminado (`docs/cierre-fase-6`): `Doc.docx` con la portada al día (versión 0.3, fases 5 y 6), índice de los 17 ADR y resultado de la fase; `AGENTS.md` al día. FASE 6 cerrada; la siguiente es la FASE 7 (Despliegue). |
| 2026-11-14 | Paso 7.0 aprobado: seis pasos (7a a 7f) sin ningún coste. Servidor Oracle Cloud *Always Free* (plan B: Render + Neon), Caddy para el HTTPS y la web, subdominio gratuito de DuckDNS, Brevo gratuito para el correo y perfil `demo` restablecido cada noche (cuentas de cliente y empleado públicas, la de admin solo para Jose). |
| 2026-11-14 | 7a aprobado y hecho: imágenes en GitHub Container Registry publicadas por la CI y base `eclipse-temurin:21-jre`; `docker-compose.prod.yml`, perfil `prod`, D-9 (límite de intentos por la IP del proxy) arreglado y ADR-018. Rama del hilo (`claude/project-thread-qggtz2`), porque el hilo no puede crear ramas `feature/...`. |
| 2026-11-14 | 7a fusionado (PR #27). 7b aprobado y hecho: cabeceras de seguridad y caché en Caddy, pruebas de `e2e/produccion/` contra el Compose de producción en cada PR (trabajo "Producción") y sin receptor de avisos de la CSP. RNF-004 cubierto. |
| 2026-11-14 | 7b fusionado (PR #28). 7c aprobado y hecho: Dependabot semanal, `npm audit` y Trivy en la CI (fallan con avisos altos o críticos que tienen arreglo), análisis semanal y CodeQL. El aviso CVE-2026-78661 dentro de Caddy 2.11.9 (aún sin versión arreglada) queda como excepción hasta el 14/12/2026. |
| 2026-11-14 | 7c fusionado (PR #29). 7d aprobado y hecho: correo real con Brevo gratuito, remitente `gestiondecitas.app@gmail.com`, STARTTLS obligatorio y tiempos máximos en el perfil `prod`; guía paso a paso en `desplegar.md`. |
| 2026-12-07 | 7d fusionado (PR #41) y probado con un correo real. 7e aprobado: scripts del servidor en `deploy/` (preparar, actualizar, copia, restaurar, demo nocturna y DuckDNS), probados en la CI, y guía del servidor. Servidor de 1 CPU y 2 GB en lugar de 4 GB: la aplicación usa unos 500 MB y con 4 GB Oracle podría recuperarlo por inactivo. |
| 2026-12-09 | 7e fusionado (PR #50) y desplegado: servidor ARM de Oracle (1 CPU y 2 GB) con la `v1.0.0-rc.1` en https://gestiondecitas.duckdns.org; HTTPS, cuentas de demo, admin, correo de recuperación y móvil comprobados. Cuenta de Oracle pasada a *Pay As You Go* (con la gratuita, *Out of capacity* en Madrid) con alerta de 1 €, sin coste. La guía recoge lo aprendido (red con el asistente, llave y permisos en Windows, nano) y Git ignora las llaves. |
| 2026-12-09 | 7f aprobado y hecho: workflow *Web pública* con las pruebas de producción contra la dirección real (cada lunes y a mano); cuentas de demo protegidas (sin cambiar contraseña ni perfil ni borrarse) y sin correos a direcciones `.invalid`; contraseña de la demo pública en el README; ADR-019 (Oracle, *Pay As You Go*, DuckDNS) y ADR-020 (Brevo); RNF-004 cerrado; diagrama de contenedores con el servidor real. Al fusionarlo, etiqueta `v1.0.0` con su *release* y el servidor se actualiza con `deploy/actualizar.sh 1.0.0`. FASE 7 cerrada. |
| 2026-12-10 | 7f fusionado (PR #52), etiqueta `v1.0.0` con su release (creada por Jose en GitHub) y servidor actualizado. D-10 aprobado y arreglado: recargar mientras se renovaba la sesión la cerraba (la CI de `main` lo vio una vez); margen de 10 s para una respuesta perdida (migración V8, ADR-021) y la prueba de producción espera antes de recargar. Dependabot deja de proponer Java 24 (PR cerrado) y versiones grandes de PostgreSQL. |
| 2026-12-15 | La excepción de Trivy CVE-2026-78661 caducó y el análisis semanal falló, con un aviso nuevo (CVE-2026-116591, `klauspost/compress`) también dentro de Caddy 2.11.9, que sigue siendo la última. Jose aprueba renovar las dos hasta el 14/01/2027 (opción A): los fallos están en partes de Caddy que no usamos. |
| 2026-12-29 | Puesta al día de seguridad aprobada: un solo PR con los de Dependabot del backend (Spring Boot 4.2.1, que arregla un aviso de permisos y uno crítico de Tomcat; Temurin 21.0.13.1), la web, las pruebas y `npm audit fix` (parse5), porque se bloqueaban entre ellos. La CI reaplica los parches del sistema cada día (`ARG PARCHES`): la caché guardaba un `apt-get upgrade` viejo con el aviso de `login`. En el mismo PR, cinco avisos nuevos de Go dentro de Caddy 2.11.9 (parte HTTP): Caddy se compila con Go 1.27.5 y las librerías arregladas y se quitan las dos excepciones (ADR-022). Al fusionarlo, `v1.0.2`. Node 26, jsdom 31, @hookform/resolvers 7 y @types/node 26 se dejan para otro momento. |
