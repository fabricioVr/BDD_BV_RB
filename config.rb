# Configuración para desarrollo de la API de Biblioteca Virtual

# Entorno y red
ENVIRONMENT = ENV['RACK_ENV'] || 'development'
PORT = ENV['PORT'] || 4567
HOST = ENV['HOST'] || 'localhost'

# Configuración de la base de datos por entorno
DATABASE_CONFIG = {
  development: {
    adapter: 'sqlite3',
    database: 'biblioteca_virtual.db',
    pool: 5,
    timeout: 5000
  },
  test: {
    adapter: 'sqlite3',
    database: 'biblioteca_virtual_test.db',
    pool: 5,
    timeout: 5000
  },
  production: {
    adapter: 'postgresql',
    host: ENV['DB_HOST'] || 'localhost',
    port: ENV['DB_PORT'] || 5432,
    database: ENV['DB_NAME'] || 'biblioteca_virtual',
    username: ENV['DB_USER'] || 'postgres',
    password: ENV['DB_PASSWORD'] || '',
    pool: 20,
    timeout: 5000
  }
}

# Metadatos de la aplicación
APP_CONFIG = {
  name: 'Biblioteca Virtual API',
  version: '1.0.0',
  description: 'API RESTful para gestión de biblioteca virtual',
  author: 'Tu Nombre',
  email: 'tu.email@ejemplo.com',
  license: 'MIT'
}

# Política CORS por defecto (alivianada para desarrollo)
CORS_CONFIG = {
  allowed_origins: ['*'], # En producción, especificar dominios específicos
  allowed_methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowed_headers: ['Content-Type', 'Authorization'],
  max_age: 86400
}

# Logging (no implementado aún, placeholders)
LOGGING_CONFIG = {
  level: ENV['LOG_LEVEL'] || 'info',
  format: '%Y-%m-%d %H:%M:%S',
  file: 'logs/app.log'
}

# Seguridad (placeholders para futura integración)
SECURITY_CONFIG = {
  session_secret: ENV['SESSION_SECRET'] || 'biblioteca_virtual_secret_key',
  bcrypt_cost: 12,
  jwt_secret: ENV['JWT_SECRET'] || 'biblioteca_virtual_jwt_secret',
  jwt_expiration: 24 * 60 * 60 # 24 horas en segundos
}

# Límites de negocio
LIMITS_CONFIG = {
  max_books_per_user: 5,
  max_loan_days: 14,
  max_renewals: 2,
  fine_per_day: 1.0 # en la moneda local
}

# Notificaciones (no implementado, solo config)
NOTIFICATION_CONFIG = {
  email_enabled: false,
  sms_enabled: false,
  push_enabled: false,
  reminder_days_before: 3
}

# Helpers para acceder a la configuración

def database_config
  DATABASE_CONFIG[ENVIRONMENT.to_sym] || DATABASE_CONFIG[:development]
end

def app_config
  APP_CONFIG
end

def cors_config
  CORS_CONFIG
end

def logging_config
  LOGGING_CONFIG
end

def security_config
  SECURITY_CONFIG
end

def limits_config
  LIMITS_CONFIG
end

def notification_config
  NOTIFICATION_CONFIG
end

# Utilidades de validación/diagnóstico

def validate_config
  puts "🔧 Validando configuración..."
  puts "  Entorno: #{ENVIRONMENT}"
  puts "  Puerto: #{PORT}"
  puts "  Host: #{HOST}"
  puts "  Base de datos: #{database_config[:database]}"
  puts "  ✅ Configuración válida"
end

# Muestra info básica de la app si se ejecuta directamente

def app_info
  puts "📚 #{app_config[:name]} v#{app_config[:version]}"
  puts "📝 #{app_config[:description]}"
  puts "👤 #{app_config[:author]}"
  puts "📧 #{app_config[:email]}"
  puts "📄 Licencia: #{app_config[:license]}"
end

if __FILE__ == $0
  app_info
  puts
  validate_config
end
