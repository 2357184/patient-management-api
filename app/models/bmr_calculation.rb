class BmrCalculation < ApplicationRecord
  belongs_to :patient

  # Валидации
  validates :formula, presence: true, inclusion: { in: %w[mifflin_st_jeor harris_benedict] }
  validates :result, presence: true, numericality: { greater_than: 0 }
  validates :calculated_at, presence: true

  # Скоупы
  scope :recent, -> { order(calculated_at: :desc) }
  scope :by_formula, ->(formula) { where(formula: formula) if formula.present? }
end
