# Примеры использования API

## Запуск приложения

```bash
# Запуск через Docker Compose (рекомендуется)
docker-compose up -d

# Или локально (требует PostgreSQL)
rails db:create db:migrate db:seed
rails server
```

## Пациенты

### Получение списка пациентов

```bash
# Все пациенты
curl "http://localhost:3000/api/v1/patients"

# С фильтрацией по полу
curl "http://localhost:3000/api/v1/patients?gender=male"

# С фильтрацией по возрасту
curl "http://localhost:3000/api/v1/patients?start_age=25&end_age=40"

# Поиск по имени
curl "http://localhost:3000/api/v1/patients?full_name=Иван"

# С пагинацией
curl "http://localhost:3000/api/v1/patients?limit=5&offset=10"

# Комбинированные фильтры
curl "http://localhost:3000/api/v1/patients?gender=female&start_age=30&limit=3"
```

### Получение конкретного пациента

```bash
curl "http://localhost:3000/api/v1/patients/1"
```

### Создание пациента

```bash
curl -X POST http://localhost:3000/api/v1/patients \
  -H "Content-Type: application/json" \
  -d '{
    "patient": {
      "first_name": "Иван",
      "last_name": "Петров",
      "middle_name": "Сергеевич",
      "birthday": "1990-05-15",
      "gender": "male",
      "height": 180,
      "weight": 75.5
    },
    "doctor_ids": [1, 2]
  }'
```

### Обновление пациента

```bash
curl -X PUT http://localhost:3000/api/v1/patients/1 \
  -H "Content-Type: application/json" \
  -d '{
    "patient": {
      "weight": 76.0
    },
    "doctor_ids": [1, 3]
  }'
```

### Удаление пациента

```bash
curl -X DELETE http://localhost:3000/api/v1/patients/1
```

### История BMR расчетов пациента

```bash
curl "http://localhost:3000/api/v1/patients/1/bmr_history"

# С пагинацией
curl "http://localhost:3000/api/v1/patients/1/bmr_history?limit=5&offset=0"
```

## Врачи

### Получение списка врачей

```bash
# Все врачи
curl "http://localhost:3000/api/v1/doctors"

# С пагинацией
curl "http://localhost:3000/api/v1/doctors?limit=5&offset=0"
```

### Получение конкретного врача

```bash
curl "http://localhost:3000/api/v1/doctors/1"
```

### Создание врача

```bash
curl -X POST http://localhost:3000/api/v1/doctors \
  -H "Content-Type: application/json" \
  -d '{
    "doctor": {
      "first_name": "Анна",
      "last_name": "Иванова",
      "middle_name": "Петровна"
    }
  }'
```

### Обновление врача

```bash
curl -X PUT http://localhost:3000/api/v1/doctors/1 \
  -H "Content-Type: application/json" \
  -d '{
    "doctor": {
      "middle_name": "Александровна"
    }
  }'
```

### Удаление врача

```bash
curl -X DELETE http://localhost:3000/api/v1/doctors/1
```

## BMR расчеты

### Расчет BMR для пациента

```bash
# Формула Миффлина – Сан Жеора
curl -X POST http://localhost:3000/api/v1/bmr_calculations/calculate \
  -H "Content-Type: application/json" \
  -d '{
    "patient_id": 1,
    "formula": "mifflin_st_jeor"
  }'

# Формула Харриса–Бенедикта
curl -X POST http://localhost:3000/api/v1/bmr_calculations/calculate \
  -H "Content-Type: application/json" \
  -d '{
    "patient_id": 1,
    "formula": "harris_benedict"
  }'
```

### Получение всех BMR расчетов

```bash
# Все расчеты
curl "http://localhost:3000/api/v1/bmr_calculations"

# С пагинацией
curl "http://localhost:3000/api/v1/bmr_calculations?limit=10&offset=0"
```

## BMI расчеты

### Расчет BMI

```bash
curl -X POST http://localhost:3000/api/v1/bmi_calculations/calculate \
  -H "Content-Type: application/json" \
  -d '{
    "weight": 75.5,
    "height": 180
  }'
```

## Примеры ответов

### Успешный ответ - список пациентов

```json
{
  "patients": [
    {
      "id": 1,
      "first_name": "Анна",
      "last_name": "Смирнова",
      "middle_name": "Петровна",
      "full_name": "Анна Смирнова Петровна",
      "birthday": "1985-03-15",
      "gender": "female",
      "height": 165,
      "weight": "60.5",
      "age": 40,
      "bmi": "22.22",
      "doctors": [
        {
          "id": 1,
          "first_name": "Иван",
          "last_name": "Петров",
          "middle_name": "Сергеевич",
          "full_name": "Иван Петров Сергеевич"
        }
      ],
      "created_at": "2025-09-23T12:43:18.786Z",
      "updated_at": "2025-09-23T12:43:18.786Z"
    }
  ],
  "total": 8,
  "limit": 20,
  "offset": 0
}
```

### Успешный ответ - BMR расчет

```json
{
  "patient_id": 1,
  "formula": "mifflin_st_jeor",
  "result": "1275.25",
  "calculated_at": "2025-09-23T12:43:59.073Z",
  "calculation_id": 11
}
```

### Успешный ответ - BMI расчет

```json
{
  "bmi": 23.3,
  "category": "normal",
  "source": "local_calculation"
}
```

### Ошибка валидации

```json
{
  "errors": [
    "First name can't be blank",
    "Birthday can't be blank"
  ]
}
```

### Ошибка - запись не найдена

```json
{
  "error": "Patient not found"
}
```

## Коды ответов

- `200 OK` - Успешный запрос
- `201 Created` - Ресурс успешно создан
- `204 No Content` - Ресурс успешно удален
- `400 Bad Request` - Неверные параметры запроса
- `404 Not Found` - Ресурс не найден
- `422 Unprocessable Entity` - Ошибки валидации
- `500 Internal Server Error` - Внутренняя ошибка сервера
