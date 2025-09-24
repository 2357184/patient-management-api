# Создание тестовых данных для демонстрации

# Создаем врачей
doctors = [
  { first_name: 'Иван', last_name: 'Петров', middle_name: 'Сергеевич' },
  { first_name: 'Мария', last_name: 'Иванова', middle_name: 'Александровна' },
  { first_name: 'Алексей', last_name: 'Сидоров', middle_name: 'Владимирович' },
  { first_name: 'Елена', last_name: 'Козлова', middle_name: 'Дмитриевна' },
  { first_name: 'Дмитрий', last_name: 'Морозов', middle_name: 'Игоревич' }
]

created_doctors = doctors.map do |doctor_attrs|
  Doctor.find_or_create_by(
    first_name: doctor_attrs[:first_name],
    last_name: doctor_attrs[:last_name],
    middle_name: doctor_attrs[:middle_name]
  )
end

puts "Создано #{created_doctors.length} врачей"

# Создаем пациентов
patients = [
  {
    first_name: 'Анна',
    last_name: 'Смирнова',
    middle_name: 'Петровна',
    birthday: Date.new(1985, 3, 15),
    gender: 'female',
    height: 165,
    weight: 60.5
  },
  {
    first_name: 'Михаил',
    last_name: 'Волков',
    middle_name: 'Андреевич',
    birthday: Date.new(1990, 7, 22),
    gender: 'male',
    height: 180,
    weight: 75.0
  },
  {
    first_name: 'Ольга',
    last_name: 'Лебедева',
    middle_name: 'Викторовна',
    birthday: Date.new(1978, 11, 8),
    gender: 'female',
    height: 170,
    weight: 68.2
  },
  {
    first_name: 'Сергей',
    last_name: 'Новиков',
    middle_name: 'Алексеевич',
    birthday: Date.new(1995, 1, 30),
    gender: 'male',
    height: 175,
    weight: 70.8
  },
  {
    first_name: 'Татьяна',
    last_name: 'Федорова',
    middle_name: 'Николаевна',
    birthday: Date.new(1982, 9, 12),
    gender: 'female',
    height: 162,
    weight: 55.0
  },
  {
    first_name: 'Владимир',
    last_name: 'Орлов',
    middle_name: 'Сергеевич',
    birthday: Date.new(1988, 4, 5),
    gender: 'male',
    height: 185,
    weight: 82.5
  },
  {
    first_name: 'Екатерина',
    last_name: 'Павлова',
    middle_name: 'Дмитриевна',
    birthday: Date.new(1992, 12, 18),
    gender: 'female',
    height: 168,
    weight: 58.7
  },
  {
    first_name: 'Андрей',
    last_name: 'Соколов',
    middle_name: 'Владимирович',
    birthday: Date.new(1975, 6, 25),
    gender: 'male',
    height: 178,
    weight: 85.3
  }
]

created_patients = patients.map do |patient_attrs|
  Patient.find_or_create_by(
    first_name: patient_attrs[:first_name],
    last_name: patient_attrs[:last_name],
    middle_name: patient_attrs[:middle_name],
    birthday: patient_attrs[:birthday]
  ) do |patient|
    patient.gender = patient_attrs[:gender]
    patient.height = patient_attrs[:height]
    patient.weight = patient_attrs[:weight]
  end
end

puts "Создано #{created_patients.length} пациентов"

# Назначаем врачей пациентам (случайным образом)
created_patients.each do |patient|
  # Каждому пациенту назначаем 1-3 врачей
  doctors_count = rand(1..3)
  assigned_doctors = created_doctors.sample(doctors_count)
  
  assigned_doctors.each do |doctor|
    PatientDoctor.find_or_create_by(patient: patient, doctor: doctor)
  end
end

puts "Назначены врачи пациентам"

# Создаем несколько BMR расчетов для демонстрации
created_patients.sample(5).each do |patient|
  formulas = ['mifflin_st_jeor', 'harris_benedict']
  
  formulas.each do |formula|
    calculator = BmrCalculatorService.new(patient, formula)
    begin
      calculator.calculate
    rescue => e
      puts "Ошибка при расчете BMR для пациента #{patient.full_name}: #{e.message}"
    end
  end
end

puts "Созданы тестовые BMR расчеты"

puts "\nСтатистика:"
puts "Врачей: #{Doctor.count}"
puts "Пациентов: #{Patient.count}"
puts "Связей врач-пациент: #{PatientDoctor.count}"
puts "BMR расчетов: #{BmrCalculation.count}"
