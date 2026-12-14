# Вход: позитивные кейсы

## LOGIN-001. Вход с валидными данными

**Приоритет:** Высокий | **Автоматизация:** Частично

**Предусловия:** пользователь `{{email}}` с паролем `{{password}}` зарегистрирован.

| Шаг | Ожидаемый результат |
|---|---|
| 1. Отправить `POST /api/v1/auth/login` с телом из примера | Статус `200 OK` |
| 2. Проверить тело ответа | Есть только поле `access_token` в формате JWT. Поля `refresh_token` нет |
| 3. Проверить заголовок `Set-Cookie` | Передан `refresh_token` с атрибутами `HttpOnly`, `SameSite=Lax`, `Path=/api/v1/auth/`. `Max-Age` около 7 дней |
| 4. Выполнить SQL-запрос из примера | Создана новая запись. `refresh_token_hash` содержит 64 символа и не совпадает со значением из cookie |

```json
{
  "email": "user@example.org",
  "password": "password"
}
```

```sql
SELECT t.refresh_token_hash, t.expires_at
FROM tokens t
JOIN users u ON u.user_id = t.user_id
WHERE u.email = 'user@example.org'
ORDER BY t.created_at DESC
LIMIT 1;
```

## LOGIN-002. Повторный вход того же пользователя

**Приоритет:** Средний | **Автоматизация:** Частично

**Предусловия:** пользователь зарегистрирован и уже вошёл, `refresh_token` первого входа сохранён.

| Шаг | Ожидаемый результат |
|---|---|
| 1. Ещё раз отправить `POST /api/v1/auth/login` | Статус `200 OK`, выдан новый `refresh_token` |
| 2. Отправить `POST /api/v1/auth/refresh` с токеном первого входа | Статус `200 OK`: первая сессия продолжает работать |
