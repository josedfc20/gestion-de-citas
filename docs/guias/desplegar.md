# Desplegar GestionDeCitas

> Fase 7 (Despliegue). Cómo probar la versión de producción en tu PC (7a),
> qué protege (7b), el correo (7d) y cómo ponerla en un servidor de internet,
> con copias de seguridad y actualizaciones (7e).
> Decisiones: [ADR-018](../decisiones/ADR-018-docker-compose-y-caddy.md) y
> el [plan de la fase 7](../propuestas/7.0-plan-de-despliegue.md).

## 1. Cómo queda montada

```
Navegador ──HTTPS──▶ web (Caddy) ──┬── /          → la web compilada
                                   └── /api/...   → backend (Spring Boot, perfil prod)
                                                       └── postgres (PostgreSQL 16)
```

Todo está en [`docker-compose.prod.yml`](../../docker-compose.prod.yml):

| Servicio | Imagen | Qué hace | Puertos abiertos |
|---|---|---|---|
| `web` | `ghcr.io/josedfc20/gestion-de-citas-web` | Caddy: HTTPS automático, la web y `/api` al backend | 80 (solo redirige) y 443 |
| `backend` | `ghcr.io/josedfc20/gestion-de-citas-backend` | La API con los perfiles `prod` y `demo` | ninguno (red interna) |
| `postgres` | `postgres:16-alpine` | La base de datos, en el volumen `datos-postgres` | ninguno (red interna) |

Las imágenes las construye y publica la CI al crear una etiqueta `v*`; en el
PC se construyen con `--build`. Swagger está apagado en producción: la API
está en [`docs/api/openapi.json`](../api/openapi.json).

## 2. Probarlo en tu PC

Necesitas Docker Desktop arrancado (el mismo de siempre). No hace falta
parar el `docker-compose.yml` de desarrollo: usan otros nombres y no
comparten base de datos.

1. En la raíz del repositorio, copia la plantilla de variables:

   ```powershell
   copy .env.prod.example .env.prod
   ```

2. Abre `.env.prod` (`notepad .env.prod`) y cambia las contraseñas y el
   `JWT_SECRET` (cualquier texto largo sirve para probar). Deja
   `DOMINIO=localhost` y `VERSION=local`. **En el Bloc de notas en español
   se guarda con Ctrl + G** (Ctrl + S no hace nada). Para comprobar que se
   guardó, `dir -Force .env.prod` debe mostrar la hora de ahora. Ningún
   valor puede llevar el símbolo `$`: Docker lo trata como especial.

3. Construye las imágenes y arranca todo (la primera vez tarda unos minutos,
   porque compila el backend y la web dentro de Docker):

   ```powershell
   docker compose -f docker-compose.prod.yml --env-file .env.prod up -d --build --wait
   ```

4. Abre **https://localhost**. Como el certificado es de Caddy y no de una
   autoridad conocida, el navegador avisa una vez: "Configuración avanzada" →
   "Continuar a localhost". En el servidor real el certificado será válido y
   no saldrá el aviso.

5. Entra con una cuenta de demo (`cliente@demo.invalid`, `luis@demo.invalid`…)
   y la contraseña de `DEMO_PASSWORD`, o con el administrador de
   `ADMIN_EMAIL`.

6. Cuando acabes, páralo todo y libera la memoria:

   ```powershell
   docker compose -f docker-compose.prod.yml --env-file .env.prod down
   ```

   Los datos se quedan en los volúmenes para la próxima vez. Para empezar de
   cero, añade `-v` (borra la base de datos de esta prueba, no la de
   desarrollo).

**Si los puertos 80 o 443 están ocupados** (por ejemplo, por IIS u otro
programa), cambia `PUERTO_HTTP` y `PUERTO_HTTPS` en `.env.prod` (por ejemplo
8080 y 8443) y abre `https://localhost:8443`.

**Ver qué pasa por dentro:**

```powershell
docker compose -f docker-compose.prod.yml --env-file .env.prod ps
docker compose -f docker-compose.prod.yml --env-file .env.prod logs -f backend
```

**Comprobar que está bien protegida** (cabeceras, HTTPS, CSP y sesión): con
todo arrancado, pasa las pruebas de producción, como explica
[`pruebas-e2e.md`, apartado 10](pruebas-e2e.md#10-pruebas-de-producción-paso-7b).

## 3. Las cabeceras de seguridad (paso 7b)

Caddy las pone en todas las respuestas (`frontend/Caddyfile`):

| Cabecera | Qué le dice al navegador |
|---|---|
| `Strict-Transport-Security: max-age=31536000` | Durante un año, esta dirección solo por HTTPS |
| `Content-Security-Policy` | Solo ejecutar y cargar lo que venga de esta dirección; nada en línea |
| `X-Content-Type-Options: nosniff` | No adivinar el tipo de los archivos |
| `Referrer-Policy: strict-origin-when-cross-origin` | Al salir a otra web, solo el dominio |
| `Permissions-Policy` | Sin cámara, micrófono, ubicación, pagos ni USB |
| `Cross-Origin-Opener-Policy: same-origin` | Otras pestañas no tocan la nuestra |

Además, `/assets/*` se guarda un año en la caché del navegador (sus nombres
cambian con cada versión) e `index.html` nunca, para que una versión nueva se
vea al momento.

## 4. Correo (paso 7d)

El único correo que envía la aplicación es el de **recuperar la contraseña**.
En desarrollo va a Mailpit; en producción sale por **Brevo** (plan gratuito)
por SMTP, siempre cifrado (STARTTLS obligatorio en el perfil `prod`) y con
tiempos máximos de 5 s para conectar y 10 s para enviar.

1. **Remitente.** Una cuenta de Gmail creada solo para la aplicación
   (la nuestra es `gestiondecitas.app@gmail.com`). No
   uses una de iCloud ni de Yahoo: sus reglas antifraude (DMARC) piden
   retener los correos que dicen venir de ellos y salen de otro servidor,
   así que irían a spam.
2. **Cuenta en Brevo.** Date de alta en [brevo.com](https://www.brevo.com)
   con el plan *Free*.
3. **Verificar el remitente.** En Brevo, *Senders, domains & dedicated IPs*
   → *Senders* → *Add a sender*, con la dirección de Gmail del paso 1. Brevo
   manda un correo a esa dirección: abre el enlace para verificarla.
4. **Clave SMTP.** En *SMTP & API* → pestaña *SMTP* → *Generate a new SMTP
   key*. Copia la clave en ese momento (no se vuelve a ver) y el *Login* que
   aparece en la misma página.
5. **`.env.prod`.** Rellena `MAIL_USERNAME` (el *Login*), `MAIL_PASSWORD`
   (la clave SMTP) y `MAIL_FROM` (el remitente). `MAIL_HOST` y `MAIL_PORT`
   ya vienen puestos. La clave es un secreto: nunca va a Git ni a un chat.
6. **Probarlo.** Con tu correo personal como `ADMIN_EMAIL`, arranca el
   Compose de producción, entra en https://localhost, pulsa "¿Has olvidado
   tu contraseña?" y pon ese correo. Debe llegar en un minuto (mira también
   en spam la primera vez) y el enlace debe abrir la página para elegir una
   contraseña nueva.

**Si no llega:** `docker compose -f docker-compose.prod.yml --env-file .env.prod logs backend`
muestra "No se pudo enviar el correo de recuperación de contraseña" con el
motivo: `Authentication failed` (el *Login* o la clave SMTP están mal),
`sender not verified` o parecido (falta el paso 3) o un tiempo agotado (el
servidor no llega a Brevo: revisa la red o el cortafuegos).

## 5. En un servidor (paso 7e)

La aplicación de producción vive en un servidor gratuito de **Oracle Cloud**
(*Always Free*), con un nombre gratuito de **DuckDNS** y el certificado HTTPS
de Let's Encrypt, que Caddy pide solo. El servidor no compila nada: descarga
las imágenes que publica la CI. Propuesta:
[7.5-7e-servidor-y-puesta-en-marcha.md](../propuestas/7.5-7e-servidor-y-puesta-en-marcha.md).

```
Internet ──▶ <subdominio>.duckdns.org ──▶ Servidor Oracle (Ubuntu, ARM, 1 CPU y 2 GB)
                                          ├─ Cortafuegos: 22 (SSH con llave), 80 y 443
                                          ├─ /opt/gestion-de-citas: el repositorio y .env.prod
                                          ├─ Docker Compose: web + backend + postgres
                                          └─ cron: 03:00 copia · 04:00 demo · cada 5 min DuckDNS
```

Los scripts del servidor están en [`deploy/`](../../deploy):

| Script | Qué hace | Cuándo |
|---|---|---|
| `preparar-servidor.sh` | Instala Docker y git, abre 80 y 443 en el cortafuegos de Ubuntu, añade 2 GB de swap, pone la hora de Madrid, activa las actualizaciones de seguridad, descarga el repositorio en `/opt/gestion-de-citas` e instala las tareas de cron | Una vez, en un servidor nuevo |
| `actualizar.sh <versión>` | Copia de seguridad, trae los scripts de esa versión, cambia `VERSION` en `.env.prod`, descarga las imágenes y reinicia | Al arrancar por primera vez y en cada versión nueva |
| `copia-seguridad.sh` | `pg_dump` comprimido en `copias/`; borra las de más de 7 días | Cada noche a las 03:00 |
| `restablecer-demo.sh` | Vacía la base de datos y reinicia el backend, que vuelve a crear el admin y los datos de demo. Se niega si `PERFILES` no incluye `demo` | Cada noche a las 04:00 |
| `restaurar.sh <copia>` | Carga una copia (pide escribir `SI`) | A mano, si hace falta |
| `duckdns.sh` | Avisa a DuckDNS de la IP del servidor | Cada 5 minutos |

La CI prueba la copia, la restauración y el restablecimiento de la demo en
cada PR, contra el mismo Compose de producción (trabajo "Producción").

> **La demo se restablece cada noche.** Lo que cambien los visitantes dura
> como mucho un día, y **la contraseña del admin vuelve a ser la de
> `ADMIN_PASSWORD`** cada noche: si la cambias desde la aplicación, el cambio
> dura hasta las 04:00.

### 5.1 Publicar las imágenes

El servidor descarga las imágenes de GitHub, así que primero hay que
publicarlas:

1. En GitHub, en el repositorio: **Releases** → **Draft a new release**.
2. En *Choose a tag* escribe la versión con una `v` delante (la primera,
   `v1.0.0-rc.1`) → *Create new tag on publish*. Título: el mismo. Marca
   **Set as a pre-release** si la versión lleva `-rc`. **Publish release**.
3. En la pestaña **Actions** se ejecuta la CI de esa etiqueta. Cuando acaba en
   verde, las imágenes están en la pestaña **Packages** del perfil.
4. **Solo la primera vez:** abre cada paquete (`gestion-de-citas-backend` y
   `gestion-de-citas-web`) → **Package settings** → *Danger Zone* → **Change
   visibility** → **Public**. Así el servidor las descarga sin contraseña. No
   llevan secretos: los secretos están en el `.env.prod` del servidor.

### 5.2 Cuenta de Oracle Cloud

1. Entra en [oracle.com/cloud/free](https://www.oracle.com/cloud/free/) →
   **Start for free**.
2. **Home region:** la más cercana (por ejemplo *Spain Central (Madrid)*).
   **No se puede cambiar después** y los servidores gratuitos solo se crean
   en ella.
3. La tarjeta es **solo para verificar** que eres una persona: Oracle hace un
   cargo de prueba que devuelve.
4. **Pasa la cuenta a *Pay As You Go*** (☰ → *Billing & Cost Management* →
   *Upgrade and Manage Payment*; como particular, *Individual* y *Tax
   information is not available*). Con la cuenta gratuita, crear el servidor
   ARM suele fallar durante días con *Out of capacity*; con la de pago se
   creó al primer intento. Lo de esta guía **sigue sin costar nada**: Oracle
   no cobra lo que está dentro de los límites gratuitos. El cambio hace una
   **retención de unos 93 € en la tarjeta**, que el banco devuelve en unos
   días, y tarda unos minutos (llega un correo).
5. **Alerta de presupuesto de 1 €**, para enterarte si algo se cobra:
   ☰ → *Billing & Cost Management* → **Budgets** → *Create Budget*: nombre
   `alerta-1-euro`, *Compartment* el raíz, importe `1`, y en *Budget alert
   rule* tipo *Actual Spend*, *Percentage of budget* `1` y tu correo.

### 5.3 Crear el servidor

**Primero la red** (si la crea el formulario del servidor, no deja elegir la
IP pública ni la llave): ☰ → **Networking** → **Virtual cloud networks** →
**Start VCN Wizard** → *Create VCN with Internet Connectivity*, con el nombre
`gestion-de-citas-red` y el resto como viene → **Create**.

**La llave SSH**, en PowerShell, si aún no la tienes (deja la contraseña vacía
pulsando Enter dos veces):

```powershell
mkdir $HOME\.ssh -Force
ssh-keygen -t ed25519 -f $HOME\.ssh\gestion-de-citas.key
```

Crea dos archivos: `gestion-de-citas.key` (la privada: **es la llave del
servidor, no la compartas ni la guardes dentro del proyecto**) y
`gestion-de-citas.key.pub` (la pública, que se sube a Oracle y no es secreta).

Después, el servidor: **☰ → Compute → Instances → Create instance**.

| Campo | Qué elegir |
|---|---|
| *Name* | `gestion-de-citas` |
| *Image* | **Canonical Ubuntu 24.04** (no la *Minimal* ni otra versión) |
| *Shape* | *Virtual machine* → **Ampere** → **VM.Standard.A1.Flex**, con **1 OCPU** y **2 GB** de memoria; debe poner *Always Free-eligible*. Nunca pulses *Upgrade* aquí |
| *Networking* | **Select existing virtual cloud network** → `gestion-de-citas-red` → **Select existing subnet** → la *public subnet*, con la IP pública automática |
| *SSH keys* | **Upload public key files (.pub)** → `C:\Users\<tú>\.ssh\gestion-de-citas.key.pub` |
| *Boot volume* | Lo que viene (50 GB entran en el plan gratuito) |

En **Review**, antes de **Create**, comprueba *Public IPv4 address: Yes*, que
hay una llave en *SSH keys* y que *View estimated cost* da 0. A los pocos
minutos sale *Running* y, en *Details*, su **Public IPv4 address**: apúntala.

Si sale **"Out of capacity"**, Oracle no tiene máquinas ARM libres en ese
momento (Madrid solo tiene una zona). Con la cuenta de pago (5.2) no
debería pasar; si pasa, vuelve a intentarlo a otra hora. *Madrid 3* y las
demás regiones no sirven: el servidor gratuito solo se crea en la región
de origen.

**Por qué 1 CPU y 2 GB y no más:** Oracle puede recuperar un servidor
gratuito que en 7 días use menos del 20 % de CPU, de red y (en ARM) de
memoria
([condiciones](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm)).
La aplicación, en reposo, usa alrededor de 500 MB (medido con `docker stats`) y Ubuntu unos 250 MB más: en 2 GB es más del 30 %, y en 4 GB se quedaría en el límite. Los límites de memoria del Compose (1,4 GB entre los tres) caben en 2 GB, y `preparar-servidor.sh` añade 2 GB de *swap* por si algún día falta.

### 5.4 Abrir 80 y 443 en Oracle

Oracle tiene su propio cortafuegos delante del servidor (el de Ubuntu lo abre
`preparar-servidor.sh`):

1. En la página del servidor, pulsa la **subnet** → **Security Lists** →
   *Default Security List* → **Add Ingress Rules**.
2. Regla 1: *Source CIDR* `0.0.0.0/0`, *IP Protocol* **TCP**, *Destination
   Port Range* `80,443`.
3. **+ Another Ingress Rule**. Regla 2: `0.0.0.0/0`, **UDP**, puerto `443`
   (HTTP/3).
4. **Add Ingress Rules**. El 22 (SSH) ya viene abierto; nada más.

### 5.5 El nombre en DuckDNS

1. Entra en [duckdns.org](https://www.duckdns.org) con tu cuenta de
   **GitHub**.
2. Escribe el subdominio que quieras (por ejemplo `gestiondecitas`) →
   **add domain**. Tu dirección será `https://gestiondecitas.duckdns.org`.
3. En *current ip* pon la IP pública del servidor → **update ip**.
4. Apunta el **token** que sale arriba. Es un secreto: va solo en el
   `.env.prod` del servidor.

### 5.6 Entrar en el servidor desde Windows

En PowerShell, una sola vez: la llave solo debe poder leerla tu usuario (si
no, ssh dice *Permission denied* o *Bad permissions* y la ignora):

```powershell
icacls $HOME\.ssh\gestion-de-citas.key /reset
icacls $HOME\.ssh\gestion-de-citas.key /inheritance:r
icacls $HOME\.ssh\gestion-de-citas.key /grant:r "$(whoami):(R)"
```

`icacls $HOME\.ssh\gestion-de-citas.key` debe mostrar una sola línea, la
tuya. Para entrar, **cambia `203.0.113.10` por la IP del servidor** (o pon
`gestiondecitas.duckdns.org`; la primera vez pregunta si te fías del
servidor: `yes`):

```powershell
ssh -i $HOME\.ssh\gestion-de-citas.key ubuntu@203.0.113.10
```

Estás dentro cuando la línea empieza por `ubuntu@gestion-de-citas:~$`. Para
salir: `exit`. **Al entrar siempre empiezas en tu carpeta personal (`~`)**:
antes de usar `deploy/...`, ve a la de la aplicación con
`cd /opt/gestion-de-citas`.

### 5.7 Preparar el servidor (una vez)

Dentro del servidor:

```bash
curl -fsSL https://raw.githubusercontent.com/josedfc20/gestion-de-citas/main/deploy/preparar-servidor.sh -o preparar.sh
sudo bash preparar.sh
```

Tarda de 5 a 10 minutos (si sale una pantalla preguntando qué servicios
reiniciar, Enter). Al acabar, reinicia el servidor para aplicar las
actualizaciones (`sudo reboot`), espera un par de minutos y vuelve a entrar:
así además Docker funciona sin `sudo` (`docker ps` no debe dar error). Si al
entrar ofrece una versión nueva de Ubuntu (`do-release-upgrade`), no la
instales.

### 5.8 El `.env.prod` del servidor

Primero lo que no tienes que escribir tú (el dominio, la versión, el
subdominio y dos claves aleatorias que nunca necesitas saber):

```bash
cd /opt/gestion-de-citas
cp .env.prod.example .env.prod
chmod 600 .env.prod
sed -i "s|^DOMINIO=.*|DOMINIO=gestiondecitas.duckdns.org|; s|^VERSION=.*|VERSION=1.0.0-rc.1|; s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=$(openssl rand -hex 24)|; s|^JWT_SECRET=.*|JWT_SECRET=$(openssl rand -hex 32)|; s|^DUCKDNS_SUBDOMINIO=.*|DUCKDNS_SUBDOMINIO=gestiondecitas|" .env.prod
nano .env.prod
```

`nano` es el editor del servidor: te mueves con las flechas (el ratón no
sirve) y pegas con clic derecho. **Para guardar: Ctrl + O, Enter, y abajo
debe salir `[ Wrote N lines ]`**; Ctrl + X sale. Comprueba que se guardó con
`ls -l .env.prod`: la hora debe ser la de ahora. Rellena:

| Variable | Valor |
|---|---|
| `ADMIN_EMAIL`, `ADMIN_PASSWORD` | Tu correo y una contraseña **solo para el servidor** |
| `DEMO_PASSWORD` | `Demo-Peluqueria-2026`: **es pública** (va en el README y la usa el workflow *Web pública*, apartado 5.14). Nunca una tuya |
| `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM` | Los mismos de Brevo que en tu PC (apartado 4) |
| `DUCKDNS_SUBDOMINIO`, `DUCKDNS_TOKEN` | El subdominio sin `.duckdns.org` y el token (apartado 5.5) |

Ningún valor puede llevar `$`. Comprueba DuckDNS (si no dice nada, va bien):

```bash
deploy/duckdns.sh
```

### 5.9 Arrancar

```bash
deploy/actualizar.sh 1.0.0-rc.1
```

Descarga las imágenes y arranca todo (unos minutos la primera vez; al final
dice *Actualizado a la versión 1.0.0-rc.1*). Comprueba:

1. **https://gestiondecitas.duckdns.org** abre con el candado, sin avisos.
2. Entras con `cliente@demo.invalid` (y `luis@`, `ana@` y `marta@demo.invalid`
   como empleados) con la contraseña de `DEMO_PASSWORD` tal como está en el
   archivo (`grep '^DEMO_PASSWORD=' .env.prod`).
3. Entras como admin con tu `ADMIN_EMAIL`.
4. "¿Has olvidado tu contraseña?" **con tu `ADMIN_EMAIL`** te manda el correo,
   y el enlace abre la página de tu dirección. Ojo: así cambias la contraseña
   **del admin** (hasta el restablecimiento de las 04:00). Con las cuentas de
   demo no llega nada: sus correos acaban en `.invalid`, un dominio que no
   existe.
5. Desde el móvil, con datos y sin wifi, también abre.

Las tareas de cron ya están instaladas (`crontab -l` las muestra). Lo que
han hecho:

```bash
journalctl -t gestiondecitas --since today
```

### 5.10 Actualizar a una versión nueva

1. Publica la versión (apartado 5.1), por ejemplo `v1.0.1`.
2. En el servidor:

   ```bash
   cd /opt/gestion-de-citas
   deploy/actualizar.sh 1.0.1
   ```

Antes de nada hace una copia de seguridad. Si la versión nueva falla, vuelve
a la anterior con `deploy/actualizar.sh 1.0.0`; si además cambió la base de
datos (una migración nueva), restaura la copia de justo antes (apartado
5.11), porque las migraciones solo van hacia delante.

### 5.11 Copias de seguridad

Se guardan en `/opt/gestion-de-citas/copias/`, una por noche, durante 7
días. Hacer una ahora: `deploy/copia-seguridad.sh`.

**Bajarte una a tu PC** (en PowerShell, en tu PC):

```powershell
scp -i $HOME\.ssh\gestion-de-citas.key "ubuntu@203.0.113.10:/opt/gestion-de-citas/copias/*.sql.gz" .
```

**Restaurar una** (en el servidor; borra los datos actuales):

```bash
deploy/restaurar.sh                                         # lista las copias
deploy/restaurar.sh copias/gestion_de_citas-2026-12-08_030000.sql.gz
```

### 5.12 Si algo falla

```bash
cd /opt/gestion-de-citas
docker compose -f docker-compose.prod.yml --env-file .env.prod ps            # estado
docker compose -f docker-compose.prod.yml --env-file .env.prod logs -f backend
docker stats --no-stream                                                      # memoria
```

| Qué pasa | Qué mirar |
|---|---|
| La dirección no abre nada | `nslookup gestiondecitas.duckdns.org` debe dar la IP del servidor (si no, `deploy/duckdns.sh`). Después, las reglas del apartado 5.4 |
| El navegador avisa del certificado | `logs web`: Caddy explica por qué Let's Encrypt no se lo dio. Casi siempre es que el 80 no está abierto (5.4) o que `DOMINIO` está mal |
| El backend no arranca (`unhealthy`) | `logs backend`: normalmente un valor de `.env.prod` |
| No llegan los correos | Apartado 4, "Si no llega" |
| Oracle avisa de que el servidor está inactivo | `free -h`: en *used* debe haber más de 410 MB (el 20 % de 2 GB). Si Oracle lo recupera, se crea otro siguiendo esta guía: los datos de la demo se regeneran solos |
| No puedes entrar por SSH | Que la llave sea la buena y la IP la del servidor. Desde la consola de Oracle hay una *Cloud Shell* para entrar sin SSH |

### 5.13 Seguridad del servidor

- Solo se entra con **tu llave SSH** (Oracle no deja entrar con contraseña).
  Si la pierdes, en la consola de Oracle se puede añadir otra.
- `.env.prod` con `chmod 600`: solo lo lee tu usuario. Nunca va a Git.
- Ubuntu instala solo las actualizaciones de seguridad cada día. Algunas
  piden reiniciar; de vez en cuando: `sudo reboot` (la aplicación vuelve a
  arrancar sola).
- Abiertos a internet solo el 22, el 80 (redirige a HTTPS) y el 443. La base
  de datos y el backend no se ven desde fuera.

### 5.14 Vigilar la web pública (paso 7f)

El workflow **Web pública** (`.github/workflows/produccion-publica.yml`)
pasa las pruebas de producción (HTTPS, cabeceras, CSP y una sesión de
cliente que reserva y cancela) contra `https://gestiondecitas.duckdns.org`:

- **Cada lunes** por la mañana, solo.
- **A mano**: en GitHub, pestaña *Actions* → *Web pública* → *Run workflow*.

Si falla, GitHub te manda un correo. Entra en la ejecución y descarga
*informe-web-publica* para ver qué pasó; después mira el apartado 5.12.

Usa la contraseña pública de la demo (`Demo-Peluqueria-2026`). Si quieres
probar también las páginas del administrador, crea dos secretos del
repositorio (*Settings* → *Secrets and variables* → *Actions*):
`PROD_ADMIN_EMAIL` y `PROD_ADMIN_PASSWORD`. Sin ellos esa prueba se salta.
Recuerda que la contraseña del admin vuelve a `ADMIN_PASSWORD` cada noche.
