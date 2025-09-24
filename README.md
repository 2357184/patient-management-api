# Patient Management API

Backend-приложение на Ruby on Rails для управления пациентами с возможностью расчета BMR и BMI.

## Технологии

- Ruby on Rails 7.1.5 (API mode)
- PostgreSQL
- Docker & Docker Compose
- RSpec для тестирования

## Функциональность

### 1. Управление пациентами и врачами

- **CRUD для пациентов** с полями: имя, фамилия, отчество, дата рождения, пол, рост, вес
- **CRUD для врачей** с полями: имя, фамилия, отчество
- **Связь многие-ко-многим** между пациентами и врачами
- **Уникальность пациентов** по комбинации: имя + фамилия + отчество + дата рождения

### 2. Фильтрация и пагинация

- **Фильтрация пациентов** по:
  - Полному имени (поиск по всем частям имени)
  - Полу (точное совпадение)
  - Диапазону возраста (start_age, end_age)
- **Пагинация** с параметрами limit и offset

### 3. Расчет BMR (Базовый уровень метаболизма)

Поддерживаемые формулы:
- **Миффлина – Сан Жеора** (`mifflin_st_jeor`)
- **Харриса–Бенедикта** (`harris_benedict`)

Результаты сохраняются в БД с привязкой к пациенту.

### 4. История BMR расчетов

- Получение истории расчетов по ID пациента
- Пагинация результатов

### 5. Расчет BMI (Индекс массы тела)

- Интеграция с внешним API
- Fallback на локальный расчет при недоступности API

## API Endpoints

### Пациенты
- `GET /api/v1/patients` - список пациентов с фильтрацией и пагинацией
- `GET /api/v1/patients/:id` - информация о пациенте
- `POST /api/v1/patients` - создание пациента
- `PUT /api/v1/patients/:id` - обновление пациента
- `DELETE /api/v1/patients/:id` - удаление пациента
- `GET /api/v1/patients/:id/bmr_history` - история BMR расчетов

### Врачи
- `GET /api/v1/doctors` - список врачей с пагинацией
- `GET /api/v1/doctors/:id` - информация о враче
- `POST /api/v1/doctors` - создание врача
- `PUT /api/v1/doctors/:id` - обновление врача
- `DELETE /api/v1/doctors/:id` - удаление врача

### BMR расчеты
- `POST /api/v1/bmr_calculations/calculate` - расчет BMR для пациента
- `GET /api/v1/bmr_calculations` - список всех расчетов

### BMI расчеты
- `POST /api/v1/bmi_calculations/calculate` - расчет BMI

## Установка и запуск

### Требования
- Docker
- Docker Compose

### Запуск

1. Клонируйте репозиторий
2. Перейдите в директорию проекта
3. Запустите приложение одной командой:

```bash
docker-compose -f docker-compose.yml up -d
```

Приложение будет доступно по адресу: http://localhost:3000

База данных автоматически создается и заполняется тестовыми данными при первом запуске.

## Примеры использования API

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

### Получение списка пациентов с фильтрацией

```bash
curl "http://localhost:3000/api/v1/patients?full_name=Иван&gender=male&start_age=25&end_age=40&limit=10&offset=0"
```

### Расчет BMR

```bash
curl -X POST http://localhost:3000/api/v1/bmr_calculations/calculate \
  -H "Content-Type: application/json" \
  -d '{
    "patient_id": 1,
    "formula": "mifflin_st_jeor"
  }'
```

### Расчет BMI

```bash
curl -X POST http://localhost:3000/api/v1/bmi_calculations/calculate \
  -H "Content-Type: application/json" \
  -d '{
    "weight": 75.5,
    "height": 180
  }'
```

## Тестирование

Запуск тестов:

```bash
docker-compose exec web bundle exec rspec
```

## Архитектура

Проект следует принципам SOLID и использует:

- **Service Objects** для бизнес-логики (BMR/BMI расчеты)
- **Scopes** в моделях для фильтрации
- **Factory Bot** для тестовых данных
- **Валидации** на уровне модели
- **Обработка ошибок** в контроллерах

## Структура проекта

```
app/
├── controllers/api/v1/     # API контроллеры
├── models/                 # Модели данных
├── services/              # Сервисы для бизнес-логики
db/
├── migrate/               # Миграции БД
├── seeds.rb              # Тестовые данные
spec/                     # Тесты
├── models/               # Тесты моделей
├── factories/            # Фабрики для тестов
docker-compose.yml        # Конфигурация Docker
Dockerfile               # Образ приложения
```

## Переменные окружения

Файл `.env` уже настроен с дефолтными значениями:

```
DATABASE_URL=postgres://postgres:password@db:5432/patient_management_development
POSTGRES_DB=patient_management_development
POSTGRES_USER=postgres
POSTGRES_PASSWORD=password
```
