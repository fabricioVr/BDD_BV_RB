class Libro < ActiveRecord::Base
  # Validaciones de presencia y unicidad básicas
  validates :titulo, presence: true
  validates :autor, presence: true
  validates :isbn, presence: true, uniqueness: true
  
  # Relación 1:N con préstamos; elimina en cascada los préstamos del libro
  has_many :prestamos, dependent: :destroy
  
  # Scopes de consulta comunes
  scope :disponibles, -> { where('copias_disponibles > 0') }
  scope :por_genero, ->(genero) { where(genero: genero) }
  scope :por_autor, ->(autor) { where('autor LIKE ?', "%#{autor}%") }
  
  # Estado de disponibilidad según copias
  def disponible?
    copias_disponibles > 0
  end
  
  # Disminuye una copia al prestar (si hay stock)
  def prestar
    return false unless disponible?
    update(copias_disponibles: copias_disponibles - 1)
  end
  
  # Incrementa una copia al devolver
  def devolver
    update(copias_disponibles: copias_disponibles + 1)
  end
  
  # Serialización a JSON ocultando timestamps y exponiendo disponible?
  def to_json(options = {})
    super(options.merge(
      methods: [:disponible?],
      except: [:created_at, :updated_at]
    ))
  end
end
