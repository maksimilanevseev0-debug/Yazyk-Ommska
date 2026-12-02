База данных для сервиса телеметрии мобильного приложения с городскими квестами: приём, хранение и чтение событий прохождения квестов (quest_started / quest_finished).

Ограничения и индексы
PK PK_Events (Id) — кластерный.

UNIQUE UQ_Events_EventId (event_id) — идемпотентность на уровне БД.

CHECK CK_Events_EventType — допустимы только два типа события.

IX_Events_OccurredAt (occurred_at + INCLUDE) — основной индекс для GET /v1/telemetry/events (фильтр по периоду).

IX_Events_EventType_OccurredAt (event_type, occurred_at + INCLUDE) — для комбинированного фильтра по типу и периоду.

Логика данных
Один attempt_id объединяет пару quest_started + quest_finished одной попытки.

Повторное прохождение того же квеста → новый attempt_id.

Повторная отправка события с тем же event_id не создаёт дубль (гарантия UNIQUE).

Фильтрация в API — по occurred_at (время устройства), поэтому «запоздавшие» события находятся по корректному периоду.

Тестовые данные
3 события из сценария ТЗ:

evt-1 — старт, attempt-1, 10:00

evt-2 — финиш, attempt-1, 10:05

evt-3 — повторный старт, attempt-2, 11:00

Один квест (quest-1), две попытки; завершена первая.
