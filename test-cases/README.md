# Тест-кейсы для auth-service

Объект тестирования: REST API сервиса [auth-service](https://github.com/vo1dFl0w/auth-service), базовый путь `/api/v1/auth`.

Ожидаемые результаты составлены по OpenAPI и коду сервиса. Как поднять сервис, описано в [README коллекции](../postman/README.md).

| Эндпоинт | Позитивные | Негативные |
|---|---|---|
| `POST /register` | [REG-001 – REG-004](auth-register-positive.md) | [REG-005 – REG-007](auth-register-negative.md) |
| `POST /login` | [LOGIN-001 – LOGIN-002](auth-login-positive.md) | [LOGIN-003 – LOGIN-005](auth-login-negative.md) |
| `GET /me` | [ME-001](auth-me-positive.md) | [ME-002 – ME-005](auth-me-negative.md) |
| `POST /refresh` | [REFRESH-001](auth-refresh-positive.md) | [REFRESH-002 – REFRESH-005](auth-refresh-negative.md) |
| `POST /logout` | [LOGOUT-001 – LOGOUT-002](auth-logout-positive.md) | [LOGOUT-003 – LOGOUT-004](auth-logout-negative.md) |

## Обозначения

- `{{email}}`, `{{password}}`: данные тестового пользователя. По умолчанию `user@example.org` и `password`.
- `{{access_token}}`, `{{refresh_token}}`: токены, полученные при входе.
- **Автоматизация:** «Да» означает, что кейс есть в Postman-коллекции. «Частично» означает, что проверки базы выполняются вручную.
