class BmrCalculatorService
  FORMULAS = %w[mifflin_st_jeor harris_benedict].freeze

  def initialize(patient, formula)
    @patient = patient
    @formula = formula
    @age = patient.age
    @weight = patient.weight
    @height = patient.height
    @gender = patient.gender
  end

  def calculate
    raise ArgumentError, "Invalid formula" unless FORMULAS.include?(@formula)
    raise ArgumentError, "Patient data incomplete" unless valid_patient_data?

    result = case @formula
             when 'mifflin_st_jeor'
               calculate_mifflin_st_jeor
             when 'harris_benedict'
               calculate_harris_benedict
             end

    # Сохраняем результат в базу данных
    bmr_calculation = @patient.bmr_calculations.create!(
      formula: @formula,
      result: result,
      calculated_at: Time.current
    )

    {
      patient_id: @patient.id,
      formula: @formula,
      result: result.round(2),
      calculated_at: bmr_calculation.calculated_at,
      calculation_id: bmr_calculation.id
    }
  end

  private

  def valid_patient_data?
    @age.present? && @weight.present? && @height.present? && @gender.present?
  end

  # Формула Миффлина – Сан Жеора
  # Мужчины: BMR = 10 × вес(кг) + 6.25 × рост(см) - 5 × возраст(лет) + 5
  # Женщины: BMR = 10 × вес(кг) + 6.25 × рост(см) - 5 × возраст(лет) - 161
  def calculate_mifflin_st_jeor
    base = 10 * @weight + 6.25 * @height - 5 * @age
    
    if @gender == 'male'
      base + 5
    else
      base - 161
    end
  end

  # Формула Харриса–Бенедикта
  # Мужчины: BMR = 88.362 + (13.397 × вес в кг) + (4.799 × рост в см) - (5.677 × возраст в годах)
  # Женщины: BMR = 447.593 + (9.247 × вес в кг) + (3.098 × рост в см) - (4.330 × возраст в годах)
  def calculate_harris_benedict
    if @gender == 'male'
      88.362 + (13.397 * @weight) + (4.799 * @height) - (5.677 * @age)
    else
      447.593 + (9.247 * @weight) + (3.098 * @height) - (4.330 * @age)
    end
  end
end
