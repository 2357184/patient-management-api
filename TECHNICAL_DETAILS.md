# Технические детали реализации

## Архитектура приложения

### Модели данных

#### Patient (Пациент)
- **Поля**: first_name, last_name, middle_name, birthday, gender, height, weight
- **Валидации**: 
  - Обязательные поля: first_name, last_name, birthday, gender, height, weight
  - Уникальность по комбинации: first_name + last_name + middle_name + birthday
  - Валидация пола: только 'male' или 'female'
  - Валидация роста: от 0 до 300 см
  - Валидация веса: от 0 до 1000 кг
- **Связи**: many-to-many с Doctor через PatientDoctor, has_many BmrCalculation
- **Методы**: full_name, age, bmi
- **Скоупы**: by_gender, by_age_range, by_full_name

#### Doctor (Врач)
- **Поля**: first_name, last_name, middle_name
- **Валидации**: Обязательные поля: first_name, last_name
- **Связи**: many-to-many с Patient через PatientDoctor
- **Методы**: full_name

#### PatientDoctor (Связь пациент-врач)
- **Поля**: patient_id, doctor_id
- **Связи**: belongs_to Patient, belongs_to Doctor

#### BmrCalculation (Расчет BMR)
- **Поля**: patient_id, formula, result, calculated_at
- **Валидации**: 
  - Обязательные поля: patient_id, formula, result, calculated_at
  - Валидация формулы: только 'mifflin_st_jeor' или 'harris_benedict'
- **Связи**: belongs_to Patient
- **Скоупы**: recent, by_formula

### Контроллеры

#### Api::V1::PatientsController
- **Методы**: index, show, create, update, destroy, bmr_history
- **Фильтрация**: по полному имени, полу, диапазону возраста
- **Пагинация**: limit/offset
- **Обработка врачей**: через параметр doctor_ids

#### Api::V1::DoctorsController
- **Методы**: index, show, create, update, destroy
- **Пагинация**: limit/offset

#### Api::V1::BmrCalculationsController
- **Методы**: calculate, index
- **Валидация формул**: проверка поддерживаемых формул
- **Обработка ошибок**: ArgumentError, RecordNotFound

#### Api::V1::BmiCalculationsController
- **Методы**: calculate
- **Валидация параметров**: weight и height должны быть положительными числами

### Сервисы

#### BmrCalculatorService
- **Назначение**: Расчет базового уровня метаболизма
- **Поддерживаемые формулы**:
  - Миффлина – Сан Жеора: 10×вес + 6.25×рост - 5×возраст + (5 для мужчин / -161 для женщин)
  - Харриса–Бенедикта: различные коэффициенты для мужчин и женщин
- **Функции**: валидация данных, расчет, сохранение результата в БД

#### BmiCalculatorService
- **Назначение**: Расчет индекса массы тела
- **Источники**: внешний API (с fallback на локальный расчет)
- **Формула**: вес(кг) / (рост(м))²
- **Категории**: underweight, normal, overweight, obese

## База данных

### Схема

```sql
-- Пациенты
CREATE TABLE patients (
  id SERIAL PRIMARY KEY,
  first_name VARCHAR(255) NOT NULL,
  last_name VARCHAR(255) NOT NULL,
  middle_name VARCHAR(255),
  birthday DATE NOT NULL,
  gender VARCHAR(10) NOT NULL,
  height INTEGER NOT NULL,
  weight DECIMAL(5,2) NOT NULL,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- Врачи
CREATE TABLE doctors (
  id SERIAL PRIMARY KEY,
  first_name VARCHAR(255) NOT NULL,
  last_name VARCHAR(255) NOT NULL,
  middle_name VARCHAR(255),
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- Связь пациент-врач
CREATE TABLE patient_doctors (
  id SERIAL PRIMARY KEY,
  patient_id INTEGER REFERENCES patients(id),
  doctor_id INTEGER REFERENCES doctors(id),
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- BMR расчеты
CREATE TABLE bmr_calculations (
  id SERIAL PRIMARY KEY,
  patient_id INTEGER REFERENCES patients(id),
  formula VARCHAR(50) NOT NULL,
  result DECIMAL(8,2) NOT NULL,
  calculated_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);
```

### Индексы

- Уникальный индекс на patients(first_name, last_name, middle_name, birthday)
- Индекс на patients(gender) для фильтрации
- Индекс на patients(birthday) для фильтрации по возрасту
- Внешние ключи автоматически индексируются

## Принципы SOLID

### Single Responsibility Principle (SRP)
- Каждый контроллер отвечает за один ресурс
- Сервисы выполняют одну конкретную задачу (расчет BMR/BMI)
- Модели содержат только логику, связанную с данными

### Open/Closed Principle (OCP)
- Сервисы легко расширяются новыми формулами расчета
- Контроллеры можно расширять новыми методами без изменения существующих

### Liskov Substitution Principle (LSP)
- Все сервисы следуют одинаковому интерфейсу
- Модели наследуют от ApplicationRecord

### Interface Segregation Principle (ISP)
- API разделен на логические группы (пациенты, врачи, расчеты)
- Каждый контроллер предоставляет только необходимые методы

### Dependency Inversion Principle (DIP)
- Контроллеры зависят от абстракций (сервисов), а не от конкретных реализаций
- Использование dependency injection через параметры

## Обработка ошибок

### На уровне контроллеров
- `rescue_from ActiveRecord::RecordNotFound` - 404 Not Found
- `rescue_from ActionController::ParameterMissing` - 400 Bad Request
- Валидация параметров в каждом методе

### На уровне сервисов
- `ArgumentError` для неверных параметров
- Проверка корректности данных перед расчетами

### HTTP статус коды
- 200 OK - успешный запрос
- 201 Created - ресурс создан
- 204 No Content - ресурс удален
- 400 Bad Request - неверные параметры
- 404 Not Found - ресурс не найден
- 422 Unprocessable Entity - ошибки валидации
- 500 Internal Server Error - внутренняя ошибка

## Тестирование

### RSpec
- Модельные тесты: валидации, связи, методы, скоупы
- Factory Bot для создания тестовых данных
- Faker для генерации случайных данных

### Покрытие
- Тесты моделей: валидации, связи, бизнес-логика
- Фабрики для всех моделей
- Базовые тесты контроллеров (можно расширить)

## Производительность

### Оптимизации запросов
- `includes(:doctors)` для предзагрузки связанных врачей
- `includes(:patient)` для предзагрузки пациентов в BMR расчетах
- Индексы на часто используемые поля для фильтрации

### Пагинация
- Использование LIMIT/OFFSET для всех списков
- Возврат общего количества записей для UI

### Кэширование
- Возможность добавления Redis для кэширования частых запросов
- Кэширование результатов BMR расчетов (уже сохраняются в БД)

## Безопасность

### Валидация входных данных
- Strong parameters в контроллерах
- Валидации на уровне модели
- Проверка типов данных

### SQL Injection
- Использование параметризованных запросов через ActiveRecord
- Валидация всех пользовательских входных данных

### CORS
- Настроен для разработки (origins: '*')
- В продакшене следует ограничить конкретными доменами

## Масштабируемость

### Горизонтальное масштабирование
- Stateless API позволяет запускать несколько инстансов
- База данных может быть вынесена на отдельный сервер

### Вертикальное масштабирование
- Оптимизированные запросы с индексами
- Возможность добавления connection pooling

### Мониторинг
- Логирование всех запросов через Rails logger
- Возможность добавления метрик производительности
