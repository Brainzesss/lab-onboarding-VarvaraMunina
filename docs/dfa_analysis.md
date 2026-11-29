# Анализ потоков данных (DFA)

## Def-Use цепочки

| Переменная | Def | Use |
|---|---|---|
| log_entry | стр. 2: log_entry = "Start processing" | нет (перезапись до чтения) |
| log_entry | стр. 10: log_entry = "...status: " + status | стр. 13: file.write(log_entry) |
| status | стр. 5: status = "approved" (внутри if) | стр. 10, стр. 15 |
| balance | стр. 6: balance = get_balance(user_id) | стр. 7 |
| new_balance | стр. 7: new_balance = balance - amount | стр. 8 |
| file | стр. 12: file = open(...) | стр. 13: file.write(...) |

## Дефекты

1. Неинициализированная переменная: `status` определяется только внутри `if amount > 0`, а используется на стр. 10 вне блока. При `amount <= 0` → UnboundLocalError.
2. Мертвое присваивание: `log_entry = "Start processing"` перезаписывается на стр. 10 до любого чтения.
3. Утечка ресурса: `file = open(...)` не закрывается — нет `file.close()` и нет `with open(...)`.
