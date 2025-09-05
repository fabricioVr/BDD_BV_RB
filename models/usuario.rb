class Usuario < ActiveRecord::Base
  # Validaciones de datos del usuario
  validates :nombre, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :telefono, format: { with: /\A[\d\s\-\(\)]+\z/, message: "formato inválido" }, allow_blank: true
  
  # Relación 1:N con préstamos; elimina en cascada
  has_many :prestamos, dependent: :destroy
  
  # Usuarios con al menos un préstamo activo
  scope :activos, -> { joins(:prestamos).where(prestamos: { estado: 'activo' }).distinct }
  
  # Préstamos activos del usuario
  def prestamos_activos
    prestamos.where(estado: 'activo')
  end
  
  # ¿Tiene préstamos activos?
  def tiene_prestamos_activos?
    prestamos_activos.exists?
  end
  
  # Regla de negocio: máximo 5 libros activos
  def puede_prestar?
    prestamos_activos.count < 5
  end
  
  # Serialización a JSON con información adicional derivada
  def to_json(options = {})
    super(options.merge(
      methods: [:prestamos_activos_count, :puede_prestar?],
      except: [:created_at, :updated_at]
    ))
  end
  
  private
  
  # Conteo auxiliar para serialización
  def prestamos_activos_count
    prestamos_activos.count
  end
end
