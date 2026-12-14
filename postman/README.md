# Postman-коллекция для auth-service

Функциональные API-тесты сервиса авторизации [auth-service](https://github.com/vo1dFl0w/auth-service).

## Что покрыто

| Папка | Эндпоинт | Что проверяется |
|---|---|---|
| 01 Register | `POST /register` | Успешная регистрация, границы пароля, SQL-инъекции, занятый email, 9 невалидных наборов |
| 02 Login | `POST /login` | Успешный вход, атрибуты cookie, 11 наборов с ошибками |
| 03 Me | `GET /me` | Данные владельца токена, запрос без токена, 4 вида недействительных токенов |
| 04 Refresh | `POST /refresh` | Обновление токенов, повторное использование, несуществующий токен, нет cookie |
| 05 Logout | `POST /logout` | Выход, отзыв refresh_token, повторный выход, нет cookie |

Для каждого ответа дополнительно проверяется, что есть `X-Request-ID` и нет хэша пароля.

Не покрыто: вход через Google, просроченные токены, хранение хэшей в базе (проверяется вручную, запросы ниже).

## Как устроены тесты

- **Таблицы кейсов.** Однотипные проверки собраны в массив `cases` во вкладке Pre-request. Чтобы добавить кейс, достаточно добавить строку.
- **Независимые папки.** Каждая папка сама создаёт пользователей с уникальным email. Базу перед запуском чистить не нужно.
- **Остановка прогона.** Если не работает базовая регистрация или вход, остальные тесты не запускаются.

## Запуск

### 1. Поднять сервис

```bash
git clone https://github.com/vo1dFl0w/auth-service
cd auth-service
cp .env.example .env
```

Задайте или добавьте в `.env`:

```dotenv
SERVER_ENV=local
SERVER_HTTP_PORT=8080
JWT_SECRET=local_test_secret
POSTGRES_HOST=database
POSTGRES_PASSWORD=local_test_password
GOOGLE_OAUTH_CLIENT_ID=stub
GOOGLE_OAUTH_CLIENT_SECRET=stub
GOOGLE_OAUTH_SCOPES=email
```

Сначала запустите базу, затем остальное:

```bash
docker compose up -d database
docker compose up --build
```

### 2. Запустить тесты

**Postman:** импортируйте `collections/auth-service.postman_collection.json`, откройте Collection Runner и запустите папки 01–05.

Кнопка Send выполняет только одну строку таблицы `cases`, следующее нажатие берёт следующую.

**Newman:**

```bash
newman run collections/auth-service.postman_collection.json \
  --folder "01 Register" --folder "02 Login" --folder "03 Me" \
  --folder "04 Refresh" --folder "05 Logout"
```

## Data-driven коллекция

`collections/auth-service-data-driven.postman_collection.json` проверяет те же эндпоинты, но кейсы хранятся отдельно от скриптов: в переменных коллекции. Копии таблиц лежат в `test-data/`.

| Эндпоинт | Позитивные кейсы | Негативные кейсы |
|---|---|---|
| `POST /register` | [register_positive](test-data/register_positive.json): 5 | [register_negative](test-data/register_negative.json): 11 |
| `POST /login` | [login_positive](test-data/login_positive.json): 2 | [login_negative](test-data/login_negative.json): 11 |
| `GET /me` | [me_positive](test-data/me_positive.json): 2 | [me_negative](test-data/me_negative.json): 5 |
| `POST /refresh` | [refresh_positive](test-data/refresh_positive.json): 2 | [refresh_negative](test-data/refresh_negative.json): 4 |
| `POST /logout` | [logout_positive](test-data/logout_positive.json): 3 | [logout_negative](test-data/logout_negative.json): 1 |

### Формат кейса

```json
{
  "name_test": "Неверный пароль",
  "email": "{{test_user_email}}",
  "password": "wrongpassword",
  "expected": {
    "status": 401,
    "error": "wrong email or password"
  }
}
```

| Поле | Назначение |
|---|---|
| `name_test` | Название кейса в отчёте |
| `is_smoke` | Если такой позитивный кейс вернул неверный статус, остальные кейсы таблицы пропускаются |
| `email`, `password`, `authorization`, `refresh_token` | Данные запроса. `null` в `authorization` и `refresh_token` убирает заголовок |
| `expected.status` | Ожидаемый статус |
| `expected.fields` | Точный набор полей ответа |
| `expected.error` | Точный текст поля `message` |

Значения в `{{...}}` подставляет Pre-request: он создаёт пользователя и получает токены.

### Как выполняется

1. Pre-request берёт кейс с индексом `test_case_idx` и готовит данные.
2. Post-response сверяет ответ с `expected`.
3. Если кейсы остались, запрос запускается снова через `setNextRequest`.

Запускайте в Collection Runner или Newman: кнопка Send не переходит к следующему запросу сама. Если прогон прервали, сбросьте `test_case_idx` в `0`.

### Как добавить кейс

Добавьте объект в файл из `test-data/`, затем скопируйте всё содержимое файла в одноимённую переменную коллекции. Сами файлы Postman не читает.

Перед экспортом проверьте, что таблицы сохранены в самой коллекции: локальные значения переменных в экспорт не попадают.

## Переменные основной коллекции

| Переменная | Назначение |
|---|---|
| `base_url` | Адрес сервиса, по умолчанию `http://localhost:8080` |
| `password` | Пароль тестовых пользователей |

Остальные переменные заполняются скриптами.

## Проверка хранения в базе

```bash
docker exec -it database psql -U admin -d auth-service-db
```

```sql
-- Пароль хранится как bcrypt-хэш: значение начинается с $2a$
SELECT email, password_hash FROM users ORDER BY created_at DESC LIMIT 1;

-- Токен хранится как SHA-256: 64 символа, не совпадает со значением из cookie
SELECT refresh_token_hash, length(refresh_token_hash) FROM tokens ORDER BY created_at DESC LIMIT 1;
```
