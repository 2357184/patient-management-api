class Doctor < ApplicationRecord
  # Связи
  has_many :patient_doctors, dependent: :destroy
  has_many :patients, through: :patient_doctors

  # Валидации
  validates :first_name, presence: true, length: { maximum: 255 }
  validates :last_name, presence: true, length: { maximum: 255 }
  validates :middle_name, length: { maximum: 255 }

  # Методы
  def full_name
    [first_name, last_name, middle_name].compact.join(' ')
  end
end
