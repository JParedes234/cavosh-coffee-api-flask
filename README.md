# Cavo's Coffee API

Esta es la API para el proyecto **Cavo's Coffee**, desarrollada con **Flask** y **MySQL**. Proporciona endpoints para manejar la autenticación de usuarios.

## Requisitos

El proyecto depende de las siguientes librerías y herramientas:

- **Python 3.x**
- **Flask 3.x**
- **SQLAlchemy**
- **Flask-SQLAlchemy**
- **Flask-RESTful**
- **Flask-Bcrypt**
- **Flask-Cors**
- **Flask-Migrate**
- **PyMySQL**
- **python-dotenv**
- **alembic**
- **Jinja2**, entre otras.

Para ver la lista completa de dependencias, consulta el archivo `requirements.txt`.

## Instalación

1. **Clonar el repositorio:**

   ```bash
   git clone https://github.com/tu-usuario/cavosh-coffee-api.git
   cd cavosh-coffee-api
    ```
2. **Crear un entorno virtual:**

Si no has creado un entorno virtual, puedes hacerlo con `venv`:

    ```bash
    python -m venv venv
    ```

3. **Activar el entorno virtual:**

- En Windows:
    ```
    .\venv\Scripts\activate
    ```

4. **Instalar las dependencias:**

Una vez activado el entorno virtual, instala las dependencias con: 

    ```bash
    pip install -r requirements.txt
    ```

5. **Configuración del entorno:**

Crea un archivo `.env` basado en el archivo `.env.example`:

    ```
        cp .env.example .env
    ```

Asegúrate de completar las variables de entorno en .env (como la configuración de la base de datos).

6. **Ejecutar el script de la base de datos:**

Si es la primera vez que ejecutas el proyecto, necesitarás crear las tablas y la estructura de la base de datos. Puedes hacerlo ejecutando el script SQL manualmente en tu servidor MySQL:

```
mysql -u usuario -p < CavoshBD.sql
```

Esto creará las tablas y la estructura inicial de la base de datos.

Ejecutar la aplicación

Para iniciar la aplicación, ejecuta el siguiente comando:

flask run


La API estará disponible en http://127.0.0.1:5000.

Endpoints
1. Registrar usuario

URL: POST /api/v1/auth/register

Request Body:

{
    "email": "usuario7@example.com",
    "full_name": "Juan Pérez 7",
    "password": "123456"
}


Respuesta exitosa:

{
    "message": "Usuario registrado exitosamente",
    "user": {
        "email": "usuario7@example.com",
        "id": 9
    }
}

2. Iniciar sesión

URL: POST /api/v1/auth/login

Request Body:

{
    "email": "usuario7@example.com",
    "password": "123456"
}


Respuesta exitosa:

{
    "auth_user": "usuario7@example.com",
    "message": "Login exitoso"
}