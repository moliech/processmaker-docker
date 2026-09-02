# 🚀 ProcessMaker 3.8.3 en Docker (Debian 11 + PHP 7.4 + MariaDB)

Este repositorio permite desplegar fácilmente **ProcessMaker 3.8.3 Community Edition** en un entorno Docker totalmente aislado, utilizando **Debian 11 (Bullseye)** y **PHP 7.4**, optimizado para pruebas, tareas académicas y desarrollo de procesos de negocio (BPM).

---

## 📋 Requisitos Previos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (con WSL 2 activado en Windows)
- [Git](https://git-scm.com/)

---

## 📁 Estructura del Proyecto

```text
docker-processmaker/
├── docker-compose.yml   # Orquestación de servicios (Servidor App + MariaDB 10.5)
├── Dockerfile           # Construcción de la imagen basada en Debian 11 + Apache + PHP 7.4
├── processmaker.conf    # Configuración de VirtualHost para Apache
├── entrypoint.sh        # Script de arranque (Cron + Apache)
└── README.md            # Documentación y guía de uso
```

---

## 🚀 Instalación Rápida

### 1. Clonar el repositorio
```bash
git clone https://github.com/moliech/processmaker-docker.git
cd processmaker-docker
```

### 2. Construir y levantar los contenedores
```bash
docker compose up -d --build
```

### 3. Acceder desde el navegador
Ingresa a la siguiente dirección en tu navegador:
👉 **[http://localhost:8050](http://localhost:8050)**

---

## ⚙️ Asistente de Instalación Web (Wizard)

Al ingresar por primera vez a `http://localhost:8050`, sigue el asistente con los siguientes parámetros:

1. **Pasos 1 a 3**: Haz clic en *Next* y acepta la licencia.
2. **Paso 4 (Configuración de Base de Datos)**:
   * **Host Name**: `db` *(⚠️ Usar `db` ya que MariaDB corre en su propio contenedor)*
   * **Port**: `3306`
   * **Username**: `pmuser`
   * **Password**: `cotecnova`
   * Haz clic en **Test Connection** y luego en **Next**.
3. **Paso 5 (Configuración del Workspace)**:
   * **Workspace Name**: `workflow`
   * **Admin Username**: `admin`
   * **Admin Password**: *(Define tu contraseña)*
   * **Workflow Database Name**: `pmdb`
   * ☑️ Marca la casilla: **Delete database if it exists**
   * ☑️ Marca la casilla: **The MySQL user from the previous step will be the database owner**
   * Haz clic en **Check Workspace Configuration** y luego en **Finish**.

---

## 🛠️ Comandos de Gestión

* **Iniciar el entorno**:
  ```bash
  docker compose start
  ```
* **Detener el entorno**:
  ```bash
  docker compose stop
  ```
* **Acceder a la terminal del servidor Debian (App)**:
  ```bash
  docker exec -it processmaker_app bash
  ```
* **Ver logs de los contenedores**:
  ```bash
  docker compose logs -f
  ```
* **Destruir contenedores manteniendo los datos**:
  ```bash
  docker compose down
  ```

---

## ⚡ Configuración del Worker (Supervisor)

Para evitar que los casos se queden en estado **Draft** al derivar tareas:

1. Ingresar al contenedor:
   ```bash
   docker exec -it processmaker_app bash
   ```
2. Instalar e iniciar Supervisor (en Docker se usa `service` en lugar de `systemctl`):
   ```bash
   apt update && apt -y install supervisor
   service supervisor start
   ```
3. Crear archivo `/etc/supervisor/conf.d/laravel-worker-workflow.conf`:
   ```ini
   [program:laravel-worker-workflow]
   user=www-data
   directory=/opt/processmaker/
   command=/opt/processmaker/processmaker artisan queue:work --workspace=workflow
   stdout_logfile=/opt/processmaker/shared/log/worker-workflow.log
   autostart=true
   autorestart=true
   ```
4. Crear log y aplicar cambios:
   ```bash
   touch /opt/processmaker/shared/log/worker-workflow.log
   chown www-data:www-data /opt/processmaker/shared/log/worker-workflow.log
   supervisorctl reread && supervisorctl update && supervisorctl status
   ```

---

## 📧 Configuración del Servidor de Correo (SMTP / Gmail)

Para notificar a los usuarios por correo (asignación de tareas, mensajes, etc.):

1. **Generar contraseña de aplicación en Google:**
   - Habilita la *Autenticación en 2 Pasos (2FA)* en tu cuenta de Gmail.
   - Ve a [Seguridad de tu Cuenta de Google](https://myaccount.google.com/security) y busca **Contraseñas de aplicación**.
   - Genera una clave para ProcessMaker y copia el código de 16 caracteres.

2. **Configurar en ProcessMaker:**
   - En el panel web, ve a **Admin** ➔ **Settings** ➔ **Email Servers**.
   - Diligenciar:
     - **Email Engine:** `SMTP (PHPMailer)`
     - **Server:** `smtp.gmail.com`
     - **Port:** `587`
     - **Require authentication:** ☑️ *(Marcar)*
     - **Sender Account:** `tu_correo@gmail.com`
     - **Password:** *(Tu contraseña de aplicación de 16 caracteres)*
     - **Sender Email:** `tu_correo@gmail.com`
     - **Sender Name:** `Notificaciones ProcessMaker`
     - **Use Secure Connection:** `TLS`

3. **Ajustar frecuencia de envío (Task Scheduler):**
   - Ve a **Admin** ➔ **Task Scheduler** ➔ **Emails and notifications**.
   - En **Case emails**, edita ⚙️ y cambia la periodicidad a **Every minute** (Cada minuto).

4. **Monitoreo de logs:**
   - Revisa el estado de envío en **Admin** ➔ **Logs** ➔ **Emails**.

---

## 📄 Licencia y Créditos
- ProcessMaker es una marca registrada de ProcessMaker Inc.
- Configuración para Debian 11 y Docker mantenida por [@moliech](https://github.com/moliech).
