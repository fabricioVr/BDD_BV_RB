#!/usr/bin/env ruby

# Script para poblar la base de datos con datos de ejemplo
# - Conecta a la DB
# - (Re)crea tablas (modo force:true para ambiente local)
# - Inserta datos de ejemplo de libros, usuarios y préstamos

require 'sinatra/activerecord'
require 'json'

# Cargar configuración general
require_relative 'config'

# Cargar modelos para que existan las clases ActiveRecord
Dir[File.join(__dir__, 'models', '*.rb')].each { |file| require file }

# Establecer conexión usando config.rb
ActiveRecord::Base.establish_connection(database_config)

# Modelos mínimos (duplicados a propósito por independencia del script)
class Libro < ActiveRecord::Base
  validates :titulo, presence: true
  validates :autor, presence: true
  validates :isbn, presence: true, uniqueness: true
end

class Usuario < ActiveRecord::Base
  validates :nombre, presence: true
  validates :email, presence: true, uniqueness: true
end

class Prestamo < ActiveRecord::Base
  belongs_to :libro
  belongs_to :usuario
  validates :fecha_prestamo, presence: true
end

# Crea tablas from-scratch y puebla datos de ejemplo
def poblar_datos_ejemplo
  puts "📚 Creando tablas de la base de datos..."
  
  # Fuerza recreación de tablas para entorno local (borra datos previos)
  ActiveRecord::Base.connection.create_table :libros, force: true do |t|
    t.string :titulo, null: false
    t.string :autor, null: false
    t.string :isbn, null: false
    t.text :descripcion
    t.integer :anio_publicacion
    t.string :genero
    t.integer :copias_disponibles, default: 1
    t.timestamps
  end

  ActiveRecord::Base.connection.create_table :usuarios, force: true do |t|
    t.string :nombre, null: false
    t.string :email, null: false
    t.string :telefono
    t.timestamps
  end

  ActiveRecord::Base.connection.create_table :prestamos, force: true do |t|
    t.references :libro, null: false, foreign_key: true
    t.references :usuario, null: false, foreign_key: true
    t.date :fecha_prestamo, null: false
    t.date :fecha_devolucion_esperada
    t.date :fecha_devolucion_real
    t.string :estado, default: 'activo'
    t.timestamps
  end
  
  puts "📚 Poblando base de datos con datos de ejemplo..."
  
  # Crear libros de ejemplo
  libros = [
    {
      titulo: "El Quijote",
      autor: "Miguel de Cervantes",
      isbn: "978-84-376-0494-7",
      descripcion: "Obra maestra de la literatura española",
      anio_publicacion: 1605,
      genero: "Novela",
      copias_disponibles: 3
    },
    {
      titulo: "Cien años de soledad",
      autor: "Gabriel García Márquez",
      isbn: "978-84-397-2077-7",
      descripcion: "Novela del realismo mágico",
      anio_publicacion: 1967,
      genero: "Realismo mágico",
      copias_disponibles: 2
    },
    {
      titulo: "Don Juan Tenorio",
      autor: "José Zorrilla",
      isbn: "978-84-376-0495-4",
      descripcion: "Drama romántico español",
      anio_publicacion: 1844,
      genero: "Teatro",
      copias_disponibles: 1
    },
    {
      titulo: "Rayuela",
      autor: "Julio Cortázar",
      isbn: "978-84-397-2078-4",
      descripcion: "Novela experimental",
      anio_publicacion: 1963,
      genero: "Novela experimental",
      copias_disponibles: 2
    },
    {
      titulo: "Pedro Páramo",
      autor: "Juan Rulfo",
      isbn: "978-84-397-2079-1",
      descripcion: "Novela mexicana del siglo XX",
      anio_publicacion: 1955,
      genero: "Novela",
      copias_disponibles: 1
    }
  ]
  
  libros.each do |libro_data|
    libro = Libro.create!(libro_data)
    puts "✅ Libro creado: #{libro.titulo}"
  end
  
  # Crear usuarios de ejemplo
  usuarios = [
    { nombre: "María García",  email: "maria.garcia@email.com",  telefono: "555-0101" },
    { nombre: "Carlos López",  email: "carlos.lopez@email.com",  telefono: "555-0102" },
    { nombre: "Ana Martínez",  email: "ana.martinez@email.com", telefono: "555-0103" },
    { nombre: "Luis Rodríguez", email: "luis.rodriguez@email.com", telefono: "555-0104" }
  ]
  
  usuarios.each do |usuario_data|
    usuario = Usuario.create!(usuario_data)
    puts "✅ Usuario creado: #{usuario.nombre}"
  end
  
  # Crear algunos préstamos de ejemplo
  prestamos = [
    { libro_id: 1, usuario_id: 1, fecha_prestamo: Date.today - 5,  fecha_devolucion_esperada: Date.today + 9, estado: 'activo' },
    { libro_id: 2, usuario_id: 2, fecha_prestamo: Date.today - 10, fecha_devolucion_esperada: Date.today + 4, estado: 'activo' }
  ]
  
  prestamos.each do |prestamo_data|
    prestamo = Prestamo.create!(prestamo_data)
    puts "✅ Préstamo creado: #{prestamo.usuario.nombre} → #{prestamo.libro.titulo}"
  end
  
  puts "\n🎉 Base de datos poblada exitosamente!"
  puts "📊 Estadísticas:"
  puts "   - Libros: #{Libro.count}"
  puts "   - Usuarios: #{Usuario.count}"
  puts "   - Préstamos: #{Prestamo.count}"
end

# Punto de entrada del script de seed
if __FILE__ == $0
  puts "🌱 Iniciando proceso de seed..."
  puts "📊 Configuración: #{ENVIRONMENT}"
  puts "=" * 50
  
  poblar_datos_ejemplo
  
  puts "\n🎉 ¡Proceso completado exitosamente!"
end
