-- 1. Создание базы данных
create database QuestTelemetry;
go

use QuestTelemetry;
go

-- 2. Создание таблицы событий
create table Events 
(
-- Внутренний суррогатный ключ для быстрого поиска и связей
Id bigint identity(1,1) not null,
-- Бизнес-ключ события (уникальный, защита от дублей)
event_id nvarchar(100) not null,
-- Тип события (ограничение значений)
event_type nvarchar(50) not null,
-- Время на устройстве (для фильтрации в API)
occurred_at datetime2(3) not null,
-- Метаданные
app_version nvarchar(50) not null,
quest_id nvarchar(100) not null,
-- Ключ попытки (связывает старт и финиш)
attempt_id nvarchar(100) not null,
-- Время приёма сервером (по умолчанию текущее UTC)
received_at datetime2(3) NOT NULL constraint DF_Events_ReceivedAt default (SYSUTCDATETIME()),
-- Ограничения
constraint PK_Events primary key clustered (Id),
constraint UQ_Events_EventId unique (event_id),
constraint CK_Events_EventType check (event_type IN ('quest_started', 'quest_finished'))
)
    
-- Индекс для быстрой фильтрации по времени события (основной запрос чтения)
create nonclustered index IX_Events_OccurredAt 
on Events (occurred_at)
include (event_id, event_type, quest_id, attempt_id)
go

-- Индекс для поиска по типу события (если фильтр комбинированный)
create nonclustered index IX_Events_EventType_OccurredAt 
on Events (event_type, occurred_at)
include (event_id, quest_id, attempt_id)
go

-- 3 Вставка тестовых данных (сценарий из ТЗ)
-- Используем явные event_id для демонстрации идемпотентности
insert into Events (event_id, event_type, occurred_at, app_version, quest_id, attempt_id, received_at)
VALUES 
-- Сценарий 1: Первая попытка (Старт и Финиш)
('evt-1', 'quest_started',  '2026-12-01 10:00:00', '1.0.0', 'quest-1', 'attempt-1', SYSUTCDATETIME()),
('evt-2', 'quest_finished', '2026-12-01 10:05:00', '1.0.0', 'quest-1', 'attempt-1', SYSUTCDATETIME()),

-- Сценарий 2: Повторное прохождение того же квеста (Старт)
('evt-3', 'quest_started',  '2026-12-01 11:00:00', '1.0.0', 'quest-1', 'attempt-2', SYSUTCDATETIME())
GO

-- 4 Проверка данных
SELECT 
event_id, 
event_type, 
occurred_at, 
quest_id, 
attempt_id, 
received_at
from Events
order by occurred_at
go