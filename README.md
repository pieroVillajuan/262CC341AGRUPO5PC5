# SICLO – Backend REST

Sistema Integrado de Control Logístico (SICLO) de **Urbano Express Perú S.A.**
Curso de Ingeniería de Software (CC341) – Grupo 5 · Universidad Nacional de Ingeniería

**Integrantes:** Huanca Figueroa, Sergio Diego · Villajuan Millan, Piero Brando
**Docente:** Zoraida Emperatriz Mamani Rodriguez

Backend del sistema web desarrollado con **Spring Boot 3**, **Maven**, **Spring Data JPA**, **PostgreSQL** y **Swagger (OpenAPI 3)**.
Implementa dos casos de uso del proceso *Gestionar compra a proveedor* (CUN1):

| Caso de uso | Descripción | Endpoints |
|---|---|---|
| CUS 8.0 Registrar Proveedor | Alta de un proveedor en la cartera | `POST /api/proveedores` |
| CUS 1.1 Buscar Proveedor | Consulta por RUC o razón social | `GET /api/proveedores?q=` · `GET /api/proveedores/{id}` |
| CUS 1.0 Solicitar Cotización | Solicitud de precios a uno o más proveedores | `POST /api/solicitudes-cotizacion` · `GET /api/solicitudes-cotizacion` · `GET /api/solicitudes-cotizacion/{id}` |
| Apoyo | Catálogo de productos | `GET /api/productos` |

![Arquitectura](docs/arquitectura.png)

## Tecnologías

| Herramienta | Uso |
|---|---|
| Java 17+ | Lenguaje |
| Maven 3.9 (con Maven Wrapper) | Dependencias y construcción |
| Spring Boot 3.5 | Servidor embebido, configuración automática, API REST |
| Spring Data JPA / Hibernate | Acceso a la base de datos |
| PostgreSQL 16 | Base de datos (puerto 5432) |
| Lombok | Getters, setters, constructores y builders |
| springdoc-openapi | Swagger UI y contrato OpenAPI |
| NetBeans | IDE |

## Requisitos previos (Windows 10/11)

1. **JDK 17 o superior.** Verificar con `java -version`.
2. **PostgreSQL** (puerto 5432) y, opcionalmente, pgAdmin.
3. **NetBeans** (incluye Maven) o Maven instalado y en el `PATH` (`mvn -v`).
4. **Git**.

## Puesta en marcha

### 1. Clonar el repositorio
```
git clone https://github.com/<usuario>/262CC341AGRUPO5PC5.git
cd 262CC341AGRUPO5PC5
```

### 2. Crear la base de datos
```
psql -h localhost -p 5432 -U postgres -c "CREATE DATABASE siclo_db;"
psql -h localhost -p 5432 -U postgres -d siclo_db -f db/siclo_base_de_datos.sql
```
Se crea el esquema `siclo` con 46 tablas, vistas, índices y datos iniciales.

### 3. Crear el archivo `.env`
Copiar `.env.example` como `.env` y completar la contraseña:
```
DB_HOST=localhost
DB_PORT=5432
DB_NAME=siclo_db
DB_USER=postgres
DB_PASSWORD=<contraseña de PostgreSQL>
```
El archivo `.env` está en `.gitignore`, por lo que no se sube al repositorio.

### 4. Ejecutar
- **Con Maven Wrapper (no requiere Maven instalado):**
  ```
  mvnw.cmd spring-boot:run
  ```
- **Con NetBeans:** *File → Open Project*, elegir la carpeta, clic derecho sobre `SicloBackendApplication.java` → *Run File*.

La aplicación queda disponible en el puerto **8080**.

### 5. Probar
| Qué | URL |
|---|---|
| Pantalla del sistema (usuario `mquispe`, clave `siclo123`) | http://localhost:8080/ |
| Swagger UI | http://localhost:8080/swagger-ui.html |
| Contrato OpenAPI | http://localhost:8080/v3/api-docs |

## Estructura del proyecto

```
├── .mvn/wrapper/               configuración de Maven Wrapper
├── mvnw · mvnw.cmd             ejecutables del wrapper
├── pom.xml                     dependencias y plugins
├── .env.example                plantilla de credenciales
├── db/                         script de la base de datos
├── docs/                       diagrama de arquitectura
└── src/main
    ├── java/uni/isw/siclo
    │   ├── SicloBackendApplication.java
    │   ├── controller/         endpoints REST
    │   ├── service/            reglas de los casos de uso
    │   ├── repository/         acceso a datos
    │   ├── model/              entidades JPA
    │   ├── dto/                objetos de entrada y salida
    │   ├── mapper/             conversión entidad ↔ DTO
    │   ├── exception/          errores y códigos HTTP
    │   └── config/             Swagger y CORS
    └── resources
        ├── application.properties
        └── static/             pantalla web (index.html, js/siclo-api.js)
```

## Códigos HTTP

| Código | Cuándo |
|---|---|
| 200 OK | Consulta correcta |
| 201 Created | Proveedor o solicitud creados |
| 400 Bad Request | Datos inválidos o regla de negocio incumplida |
| 404 Not Found | Recurso inexistente |
| 409 Conflict | RUC repetido |
| 500 Internal Server Error | Error inesperado |

Los errores devuelven un JSON con `fecha`, `status`, `error`, `mensaje`, `detalles` y `ruta`.

## Ejemplos

```
curl "http://localhost:8080/api/proveedores?q=llantas"

curl -X POST http://localhost:8080/api/proveedores -H "Content-Type: application/json" ^
  -d "{\"ruc\":\"20601234567\",\"razonSocial\":\"Tornillos y Pernos del Sur S.A.C.\",\"correo\":\"ventas@tornillossur.pe\"}"
```

## Errores frecuentes

| Mensaje | Causa | Solución |
|---|---|---|
| `Failed to configure a DataSource: 'url' attribute is not specified` | No se leyó el `.env` | Ubicar `.env` junto al `pom.xml` |
| `password authentication failed` | Contraseña incorrecta | Corregir `DB_PASSWORD` |
| `Connection refused` | PostgreSQL apagado | Iniciar el servicio |
| `Port 8080 was already in use` | Puerto ocupado | Cerrar el otro programa o cambiar `server.port` |
