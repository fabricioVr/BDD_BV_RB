# 📚 API de Biblioteca Virtual en Ruby
# echo por fv
Una API RESTful completa para gestionar una biblioteca virtual construida con Ruby, Sinatra y SQLite.

## 🚀 Características

- **Gestión de Libros**: CRUD completo para libros
- **Gestión de Usuarios**: Registro y gestión de usuarios
- **Sistema de Préstamos**: Control de préstamos y devoluciones
- **Búsqueda**: Búsqueda de libros por título, autor o ISBN
- **Base de Datos**: SQLite con ActiveRecord
- **API RESTful**: Endpoints JSON bien estructurados
- **CORS habilitado**: Para desarrollo frontend

## 📋 Requisitos

- Ruby 2.7 o superior
- Bundler (para gestionar gemas)

## 🛠️ Instalación

1. **Instalar dependencias**:
```bash
bundle install
```

2. **Poblar la base de datos con datos de ejemplo**:
```bash
ruby seed.rb
```

3. **Iniciar el servidor**:
```bash
ruby main.rb
```

El servidor estará disponible en: `http://localhost:4567`

## 📖 Endpoints de la API

### 📚 Libros

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/libros` | Obtener todos los libros |
| GET | `/api/libros/:id` | Obtener un libro específico |
| POST | `/api/libros` | Crear un nuevo libro |
| PUT | `/api/libros/:id` | Actualizar un libro |
| DELETE | `/api/libros/:id` | Eliminar un libro |
| GET | `/api/libros/buscar/:query` | Buscar libros |
| GET | `/api/libros/disponibles` | Obtener libros disponibles |
| GET | `/api/libros/genero/:genero` | Obtener libros por género |

### 👥 Usuarios

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/usuarios` | Obtener todos los usuarios |
| GET | `/api/usuarios/:id` | Obtener un usuario específico |
| POST | `/api/usuarios` | Crear un nuevo usuario |
| PUT | `/api/usuarios/:id` | Actualizar un usuario |
| DELETE | `/api/usuarios/:id` | Eliminar un usuario |
| GET | `/api/usuarios/:id/prestamos` | Obtener préstamos de un usuario |
| GET | `/api/usuarios/:id/prestamos-activos` | Obtener préstamos activos de un usuario |
| GET | `/api/usuarios/activos` | Obtener usuarios con préstamos activos |

### 📖 Préstamos

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/prestamos` | Obtener todos los préstamos |
| GET | `/api/prestamos/:id` | Obtener un préstamo específico |
| POST | `/api/prestamos` | Crear un nuevo préstamo |
| PUT | `/api/prestamos/:id/devolver` | Devolver un libro |
| GET | `/api/prestamos/activos` | Obtener préstamos activos |
| GET | `/api/prestamos/devueltos` | Obtener préstamos devueltos |
| GET | `/api/prestamos/vencidos` | Obtener préstamos vencidos |
| GET | `/api/prestamos/estadisticas` | Obtener estadísticas de préstamos |

## 📝 Ejemplos de Uso

### Crear un libro
```bash
curl -X POST http://localhost:4567/api/libros \
  -H "Content-Type: application/json" \
  -d '{
    "titulo": "Nuevo Libro",
    "autor": "Autor Ejemplo",
    "isbn": "978-1234567890",
    "descripcion": "Descripción del libro",
    "anio_publicacion": 2024,
    "genero": "Ficción",
    "copias_disponibles": 5
  }'
```

### Crear un usuario
```bash
curl -X POST http://localhost:4567/api/usuarios \
  -H "Content-Type: application/json" \
  -d '{
    "nombre": "Juan Pérez",
    "email": "juan.perez@email.com",
    "telefono": "555-0123"
  }'
```

### Crear un préstamo
```bash
curl -X POST http://localhost:4567/api/prestamos \
  -H "Content-Type: application/json" \
  -d '{
    "libro_id": 1,
    "usuario_id": 1
  }'
```

### Buscar libros
```bash
curl http://localhost:4567/api/libros/buscar/Quijote
```

## 🗄️ Estructura de la Base de Datos

### Tabla: libros
- `id` (Primary Key)
- `titulo` (String, Required)
- `autor` (String, Required)
- `isbn` (String, Required, Unique)
- `descripcion` (Text)
- `anio_publicacion` (Integer)
- `genero` (String)
- `copias_disponibles` (Integer, Default: 1)
- `created_at` (DateTime)
- `updated_at` (DateTime)

### Tabla: usuarios
- `id` (Primary Key)
- `nombre` (String, Required)
- `email` (String, Required, Unique)
- `telefono` (String)
- `created_at` (DateTime)
- `updated_at` (DateTime)

### Tabla: prestamos
- `id` (Primary Key)
- `libro_id` (Foreign Key)
- `usuario_id` (Foreign Key)
- `fecha_prestamo` (Date, Required)
- `fecha_devolucion_esperada` (Date)
- `fecha_devolucion_real` (Date)
- `estado` (String, Default: 'activo')
- `created_at` (DateTime)
- `updated_at` (DateTime)

## 🔧 Desarrollo

### Estructura del Proyecto
```
├── main.rb                    # Archivo principal de la aplicación
├── config.rb                  # Configuración de la aplicación
├── seed.rb                    # Script para poblar datos de ejemplo
├── Gemfile                    # Dependencias de Ruby
├── app/
│   └── biblioteca_app.rb      # Aplicación principal Sinatra
├── models/
│   ├── libro.rb              # Modelo Libro
│   ├── usuario.rb            # Modelo Usuario
│   └── prestamo.rb           # Modelo Prestamo
├── api/
│   ├── libros_controller.rb  # Controlador de libros
│   ├── usuarios_controller.rb # Controlador de usuarios
│   └── prestamos_controller.rb # Controlador de préstamos
└── biblioteca_virtual.db      # Base de datos SQLite
```

### Comandos Útiles

- **Reiniciar servidor**: `Ctrl + C` y luego `ruby main.rb`
- **Ver logs**: Los logs aparecen en la consola
- **Recrear base de datos**: Eliminar `biblioteca_virtual.db` y ejecutar `ruby seed.rb`
- **Health check**: `curl http://localhost:4567/health`
- **Ver estadísticas**: `curl http://localhost:4567/api/prestamos/estadisticas`

## 🚀 Despliegue

Para producción, se recomienda usar:
- **Puma** como servidor web
- **Nginx** como proxy reverso
- **PostgreSQL** o **MySQL** como base de datos

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.
