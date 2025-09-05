class Prestamo < ActiveRecord::Base
  # Relaciones obligatorias
  belongs_to :libro
  belongs_to :usuario
  
  # Validaciones de integridad y reglas de negocio en creación
  validates :fecha_prestamo, presence: true
  validates :libro_id, presence: true
  validates :usuario_id, presence: true
  validate :libro_disponible, on: :create
  validate :usuario_puede_prestar, on: :create
  
  # Scopes por estado/fecha
  scope :activos, -> { where(estado: 'activo') }
  scope :devueltos, -> { where(estado: 'devuelto') }
  scope :vencidos, -> { where('fecha_devolucion_esperada < ? AND estado = ?', Date.today, 'activo') }
  
  # Automatiza fechas/estado y sincroniza stock del libro
  before_create :set_fechas
  after_create :actualizar_disponibilidad_libro
  after_update :actualizar_disponibilidad_libro, if: :saved_change_to_estado?
  
  # Estados
  def activo?
    estado == 'activo'
  end
  
  def vencido?
    activo? && fecha_devolucion_esperada < Date.today
  end
  
  # Métricas de mora
  def dias_vencido
    return 0 unless vencido?
    (Date.today - fecha_devolucion_esperada).to_i
  end
  
  def multa
    return 0 unless vencido?
    dias_vencido * 1.0 # 1 unidad por día de retraso
  end
  
  # Operación de devolución
  def devolver
    return false unless activo?
    update(
      fecha_devolucion_real: Date.today,
      estado: 'devuelto'
    )
  end
  
  # Serialización con datos enriquecidos e inclusión de asociaciones
  def to_json(options = {})
    super(options.merge(
      methods: [:activo?, :vencido?, :dias_vencido, :multa],
      include: [:libro, :usuario]
    ))
  end
  
  private
  
  # Setea fechas por defecto y estado inicial
  def set_fechas
    self.fecha_prestamo = Date.today
    self.fecha_devolucion_esperada = Date.today + 14 # 2 semanas
    self.estado = 'activo'
  end
  
  # Ajusta stock del libro según estado del préstamo
  def actualizar_disponibilidad_libro
    if estado == 'activo'
      libro.prestar
    elsif estado == 'devuelto'
      libro.devolver
    end
  end
  
  # Validación: el libro debe estar disponible
  def libro_disponible
    return unless libro
    unless libro.disponible?
      errors.add(:libro, "no está disponible")
    end
  end
  
  # Validación: el usuario no debe exceder el límite
  def usuario_puede_prestar
    return unless usuario
    unless usuario.puede_prestar?
      errors.add(:usuario, "ya tiene el máximo de libros prestados")
    end
  end
end
