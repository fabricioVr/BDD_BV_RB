require 'sinatra'
require 'sinatra/activerecord'
require 'json'
require 'sqlite3'

# Carga dinámica de todos los modelos definidos en models/*.rb
Dir[File.join(File.dirname(__FILE__), '..', 'models', '*.rb')].each { |file| require file }

# Aplicación principal de la API de Biblioteca Virtual
class BibliotecaApp < Sinatra::Base
  # Configuración de la base de datos (SQLite local)
  set :database, {adapter: "sqlite3", database: "biblioteca_virtual.db"}
  
  # Configuración de red y formato de respuesta
  set :port, 4567
  set :bind, 'localhost'
  set :default_content_type, 'application/json'

  # Servir archivos estáticos del directorio /html en / (root)
  set :public_folder, File.expand_path('../html', __dir__)
  set :static, true
  
  # Middleware simple de CORS para desarrollo
  before do
    headers 'Access-Control-Allow-Origin' => '*',
            'Access-Control-Allow-Methods' => 'GET, POST, PUT, DELETE, OPTIONS',
            'Access-Control-Allow-Headers' => 'Content-Type'
  end
  
  # Responder preflight CORS
  options "*" do
    200
  end
  
  # Endpoint raíz: metadatos y mapa de endpoints
  get '/api' do
    {
      mensaje: "API de Biblioteca Virtual",
      version: "1.0.0",
      endpoints: {
        libros: "/api/libros",
        usuarios: "/api/usuarios", 
        prestamos: "/api/prestamos",
        busqueda: "/api/libros/buscar/:query",
        estadisticas: "/api/prestamos/estadisticas"
      }
    }.to_json
  end
  
  # Health check básico con estado de DB
  get '/health' do
    {
      status: "ok",
      timestamp: Time.now.iso8601,
      database: ActiveRecord::Base.connected? ? "connected" : "disconnected"
    }.to_json
  end
  
  # ========= Libros =========
  # Lista libros disponibles (copias > 0)
  get '/api/libros/disponibles' do
    libros = Libro.disponibles
    libros.to_json
  end

  # Filtro por género
  get '/api/libros/genero/:genero' do
    libros = Libro.por_genero(params[:genero])
    libros.to_json
  end

  # Búsqueda por título/autor/ISBN (like)
  get '/api/libros/buscar/:query' do
    query = params[:query]
    libros = Libro.where("titulo LIKE ? OR autor LIKE ? OR isbn LIKE ?", 
                        "%#{query}%", "%#{query}%", "%#{query}%")
    libros.to_json
  end

  # Lista todos los libros
  get '/api/libros' do
    libros = Libro.all
    libros.to_json
  end

  # Obtiene un libro por ID
  get '/api/libros/:id' do
    libro = Libro.find_by(id: params[:id])
    if libro
      libro.to_json
    else
      status 404
      {error: "Libro no encontrado"}.to_json
    end
  end

  # Crea un libro
  post '/api/libros' do
    begin
      data = JSON.parse(request.body.read)
      libro = Libro.new(data)
      if libro.save
        status 201
        libro.to_json
      else
        status 400
        {error: libro.errors.full_messages}.to_json
      end
    rescue JSON::ParserError
      status 400
      {error: "JSON inválido"}.to_json
    end
  end

  # Actualiza un libro por ID
  put '/api/libros/:id' do
    libro = Libro.find_by(id: params[:id])
    if libro
      begin
        data = JSON.parse(request.body.read)
        if libro.update(data)
          libro.to_json
        else
          status 400
          {error: libro.errors.full_messages}.to_json
        end
      rescue JSON::ParserError
        status 400
        {error: "JSON inválido"}.to_json
      end
    else
      status 404
      {error: "Libro no encontrado"}.to_json
    end
  end

  # Elimina un libro por ID
  delete '/api/libros/:id' do
    libro = Libro.find_by(id: params[:id])
    if libro
      libro.destroy
      {message: "Libro eliminado exitosamente"}.to_json
    else
      status 404
      {error: "Libro no encontrado"}.to_json
    end
  end

  # ========= Usuarios =========
  # Usuarios con préstamos activos
  get '/api/usuarios/activos' do
    usuarios = Usuario.activos
    usuarios.to_json
  end

  # Préstamos (todos) de un usuario
  get '/api/usuarios/:id/prestamos' do
    usuario = Usuario.find_by(id: params[:id])
    if usuario
      prestamos = usuario.prestamos.includes(:libro)
      prestamos.to_json
    else
      status 404
      {error: "Usuario no encontrado"}.to_json
    end
  end

  # Préstamos activos de un usuario
  get '/api/usuarios/:id/prestamos-activos' do
    usuario = Usuario.find_by(id: params[:id])
    if usuario
      prestamos = usuario.prestamos_activos.includes(:libro)
      prestamos.to_json
    else
      status 404
      {error: "Usuario no encontrado"}.to_json
    end
  end

  # Lista usuarios
  get '/api/usuarios' do
    usuarios = Usuario.all
    usuarios.to_json
  end

  # Detalle de usuario
  get '/api/usuarios/:id' do
    usuario = Usuario.find_by(id: params[:id])
    if usuario
      usuario.to_json
    else
      status 404
      {error: "Usuario no encontrado"}.to_json
    end
  end

  # Crea usuario
  post '/api/usuarios' do
    begin
      data = JSON.parse(request.body.read)
      usuario = Usuario.new(data)
      if usuario.save
        status 201
        usuario.to_json
      else
        status 400
        {error: usuario.errors.full_messages}.to_json
      end
    rescue JSON::ParserError
      status 400
      {error: "JSON inválido"}.to_json
    end
  end

  # Actualiza usuario
  put '/api/usuarios/:id' do
    usuario = Usuario.find_by(id: params[:id])
    if usuario
      begin
        data = JSON.parse(request.body.read)
        if usuario.update(data)
          usuario.to_json
        else
          status 400
          {error: usuario.errors.full_messages}.to_json
        end
      rescue JSON::ParserError
        status 400
        {error: "JSON inválido"}.to_json
      end
    else
      status 404
      {error: "Usuario no encontrado"}.to_json
    end
  end

  # Elimina usuario
  delete '/api/usuarios/:id' do
    usuario = Usuario.find_by(id: params[:id])
    if usuario
      usuario.destroy
      {message: "Usuario eliminado exitosamente"}.to_json
    else
      status 404
      {error: "Usuario no encontrado"}.to_json
    end
  end

  # ========= Préstamos =========
  # Estadísticas agregadas de préstamos
  get '/api/prestamos/estadisticas' do
    total_prestamos = Prestamo.count
    prestamos_activos = Prestamo.activos.count
    prestamos_devueltos = Prestamo.devueltos.count
    prestamos_vencidos = Prestamo.vencidos.count
    
    {
      total_prestamos: total_prestamos,
      prestamos_activos: prestamos_activos,
      prestamos_devueltos: prestamos_devueltos,
      prestamos_vencidos: prestamos_vencidos,
      porcentaje_devueltos: total_prestamos > 0 ? (prestamos_devueltos.to_f / total_prestamos * 100).round(2) : 0
    }.to_json
  end

  # Listas por estado
  get '/api/prestamos/activos' do
    prestamos = Prestamo.activos.includes(:libro, :usuario)
    prestamos.to_json
  end

  get '/api/prestamos/devueltos' do
    prestamos = Prestamo.devueltos.includes(:libro, :usuario)
    prestamos.to_json
  end

  get '/api/prestamos/vencidos' do
    prestamos = Prestamo.vencidos.includes(:libro, :usuario)
    prestamos.to_json
  end

  # Listado y detalle
  get '/api/prestamos' do
    prestamos = Prestamo.includes(:libro, :usuario).all
    prestamos.to_json
  end

  get '/api/prestamos/:id' do
    prestamo = Prestamo.includes(:libro, :usuario).find_by(id: params[:id])
    if prestamo
      prestamo.to_json
    else
      status 404
      {error: "Préstamo no encontrado"}.to_json
    end
  end

  # Crea préstamo (valida disponibilidad de libro y cupo de usuario)
  post '/api/prestamos' do
    begin
      data = JSON.parse(request.body.read)
      prestamo = Prestamo.new(data)
      if prestamo.save
        status 201
        prestamo.to_json
      else
        status 400
        {error: prestamo.errors.full_messages}.to_json
      end
    rescue JSON::ParserError
      status 400
      {error: "JSON inválido"}.to_json
    end
  end

  # Marca un préstamo como devuelto
  put '/api/prestamos/:id/devolver' do
    prestamo = Prestamo.find_by(id: params[:id])
    if prestamo && prestamo.activo?
      if prestamo.devolver
        {message: "Libro devuelto exitosamente"}.to_json
      else
        status 400
        {error: "Error al devolver el libro"}.to_json
      end
    else
      status 404
      {error: "Préstamo no encontrado o ya devuelto"}.to_json
    end
  end
  
  # Inicialización: conectar DB y crear tablas si faltan
  configure do
    # Establecer conexión a la base de datos
    ActiveRecord::Base.establish_connection(settings.database)
    
    # Migración mínima automática (solo si no existen las tablas)
    unless ActiveRecord::Base.connection.table_exists?(:libros)
      ActiveRecord::Base.connection.create_table :libros do |t|
        t.string :titulo, null: false
        t.string :autor, null: false
        t.string :isbn, null: false
        t.text :descripcion
        t.integer :anio_publicacion
        t.string :genero
        t.integer :copias_disponibles, default: 1
        t.timestamps
      end
    end

    unless ActiveRecord::Base.connection.table_exists?(:usuarios)
      ActiveRecord::Base.connection.create_table :usuarios do |t|
        t.string :nombre, null: false
        t.string :email, null: false
        t.string :telefono
        t.timestamps
      end
    end

    unless ActiveRecord::Base.connection.table_exists?(:prestamos)
      ActiveRecord::Base.connection.create_table :prestamos do |t|
        t.references :libro, null: false, foreign_key: true
        t.references :usuario, null: false, foreign_key: true
        t.date :fecha_prestamo, null: false
        t.date :fecha_devolucion_esperada
        t.date :fecha_devolucion_real
        t.string :estado, default: 'activo'
        t.timestamps
      end
    end
  end
  
  # Ejecutar servidor embebido si se invoca directamente
  if __FILE__ == $0
    puts "🚀 Iniciando API de Biblioteca Virtual..."
    puts "📚 Servidor corriendo en http://localhost:4567"
    puts "📖 Frontend: http://localhost:4567/index.html"
    puts "🏥 Health check en http://localhost:4567/health"
    run!
  end
end
