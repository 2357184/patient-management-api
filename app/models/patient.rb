class Patient < ApplicationRecord
  # Связи
  has_many :patient_doctors, dependent: :destroy
  has_many :doctors, through: :patient_doctors
  has_many :bmr_calculations, dependent: :destroy

  # Валидации
  validates :first_name, presence: true, length: { maximum: 255 }
  validates :last_name, presence: true, length: { maximum: 255 }
  validates :middle_name, length: { maximum: 255 }
  validates :birthday, presence: true
  validates :gender, presence: true, inclusion: { in: %w[male female] }
  validates :height, presence: true, numericality: { greater_than: 0, less_than: 300 }
  validates :weight, presence: true, numericality: { greater_than: 0, less_than: 1000 }

  # Уникальность по комбинации полей
  validates :first_name, uniqueness: { 
    scope: [:last_name, :middle_name, :birthday],
    message: "Patient with this combination already exists"
  }

  # Скоупы для фильтрации
  scope :by_gender, ->(gender) { where(gender: gender) if gender.present? }
  scope :by_age_range, ->(start_age, end_age) do
    if start_age.present? && end_age.present?
      start_date = Date.current - end_age.years
      end_date = Date.current - start_age.years
      where(birthday: start_date..end_date)
    elsif start_age.present?
      end_date = Date.current - start_age.years
      where('birthday <= ?', end_date)
    elsif end_age.present?
      start_date = Date.current - end_age.years
      where('birthday >= ?', start_date)
    end
  end
  scope :by_full_name, ->(name) do
    if name.present?
      where(
        "LOWER(CONCAT(first_name, ' ', last_name, ' ', COALESCE(middle_name, ''))) LIKE ?",
        "%#{name.downcase}%"
      )
    end
  end

  # Методы
  def full_name
    [first_name, last_name, middle_name].compact.join(' ')
  end

  def age
    return nil unless birthday
    
    today = Date.current
    age = today.year - birthday.year
    age -= 1 if today < birthday + age.years
    age
  end

  def bmi
    return nil unless height && weight
    
    height_in_meters = height / 100.0
    (weight / (height_in_meters ** 2)).round(2)
  end
end
