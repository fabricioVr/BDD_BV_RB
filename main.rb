#!/usr/bin/env ruby

# Punto de entrada de la API de Biblioteca Virtual
# - Carga configuración, modelos y la app Sinatra
# - Arranca el servidor cuando se ejecuta directamente

require 'sinatra'
require 'sinatra/activerecord'
require 'json'
require 'sqlite3'

# Cargar configuración global (puertos, DB, etc.)
require_relative 'config'

# Cargar todos los modelos disponibles
Dir[File.join(__dir__, 'models', '*.rb')].each { |file| require file }

# Cargar la aplicación principal (rutas y boot)
require_relative 'app/biblioteca_app'

# Ejecutar servidor si este archivo es el proceso principal
if __FILE__ == $0
  puts "📚 Biblioteca Virtual API v#{app_config[:version]}"
  puts "🔧 Entorno: #{ENVIRONMENT}"
  puts "🚀 Iniciando servidor en http://#{HOST}:#{PORT}"
  puts "📖 Documentación: http://#{HOST}:#{PORT}"
  puts "🏥 Health check: http://#{HOST}:#{PORT}/health"
  puts "=" * 50
  
  BibliotecaApp.run!
end
