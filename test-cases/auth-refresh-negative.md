# Обновление токенов: негативные кейсы

## REFRESH-002. Повторное использование токена

**Приоритет:** Высокий | **Автоматизация:** Да

**Предусловия:** пользователь вошёл, получен `{{refresh_token}}`.

| Шаг | Ожидаемый результат |
|---|---|
| 1. Отправить `POST /api/v1/auth/refresh` с cookie `refresh_token={{refresh_token}}` | Статус `200 OK` |
| 2. Отправить тот же запрос с тем же токеном | Статус `401 Unauthorized`, `message`: `invalid or expired refresh token` |

## REFRESH-003. Токен после выхода из системы

**Приоритет:** Высокий | **Автоматизация:** Да

**Предусловия:** пользователь вошёл, получен `{{refresh_token}}`.

| Шаг | Ожидаемый результат |
|---|---|
| 1. Отправить `POST /api/v1/auth/logout` с cookie `refresh_token={{refresh_token}}` | Статус `204 No Content` |
| 2. Отправить `POST /api/v1/auth/refresh` с тем же токеном | Статус `401 Unauthorized`, `message`: `invalid or expired refresh token` |

## REFRESH-004. Неизвестный или отсутствующий токен

**Приоритет:** Средний | **Автоматизация:** Да

**Шаги:** для каждого набора отправить `POST /api/v1/auth/refresh`.

| Cookie `refresh_token` | Ожидаемый результат |
|---|---|
| 64 нуля (токена нет в базе) | `401 Unauthorized`, `message`: `invalid or expired refresh token` |
| cookie отсутствует | `400 Bad Request` |
| пустое значение | `401 Unauthorized` |

**Риск:** судя по коду, для пустого значения сервис вернёт `500`.

## REFRESH-005. Просроченный токен

**Приоритет:** Средний | **Автоматизация:** Нет

**Предусловия:** пользователь вошёл, получен `{{refresh_token}}`. Доступна тестовая база.

| Шаг | Ожидаемый результат |
|---|---|
| 1. Сделать токены пользователя просроченными SQL-запросом из примера | Запись обновлена |
| 2. Отправить `POST /api/v1/auth/refresh` с этим токеном | Статус `401 Unauthorized`, `message`: `invalid or expired refresh token` |

```sql
UPDATE tokens
SET expires_at = NOW() - INTERVAL '1 minute'
WHERE user_id = (SELECT user_id FROM users WHERE email = 'user@example.org');
```
