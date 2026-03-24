# EventFlow Database

Реляционная база данных (далее БД) для системы управления мероприятий с поддержкой продажи билетов, аналитики и ролевой модели доступа.

---

## Архитектура

В проекте используются 2 схемы:

- **core** – хранение операционных данных
- **analytics** – слой аналитических данных и отчетов 

В схеме `core` реализована основная логика системы и находятся следующие таблицы:

- **venues** – площадки проведения мероприятий 
- **events** – мероприятия, привязанные к площадкам
- **seats** – места на площадках
- **customers** – покупатели
- **tickets** – билеты связывающие мероприятия и конкретные места 
- **ticket_sales** – продажи, связывающие билеты и покупателей

Таблицы связаны через внешние ключи и отражают типичный процесс продажи билетов:
Мероприятие проводится на площадке, для которой определены места, билеты привязываются к месту и событию, а продажи фиксируют покупку билета покупателем.

---

## Диаграмма базы данных

```mermaid
erDiagram
    VENUES ||--o{ EVENTS : hosts
    VENUES ||--o{ SEATS : contains
    EVENTS ||--o{ TICKETS : includes
    SEATS ||--o{ TICKETS : assigned_to
    CUSTOMERS ||--o{ TICKET_SALES : makes
    TICKETS ||--o{ TICKET_SALES : appears_in

    VENUES {
        int id PK
        text name
        text city
        int capacity
    }

    EVENTS {
        int id PK
        text title
        text category
        timestamp event_date
        int venue_id FK
        numeric base_price
        event_status status
    }

    SEATS {
        int id PK
        int venue_id FK
        text seat_number
        text zone
    }

    CUSTOMERS {
        int id PK
        text full_name
        text email
        timestamp created_at
    }

    TICKETS {
        int id PK
        int event_id FK
        int seat_id FK
        numeric price
        ticket_status status
    }

    TICKET_SALES {
        int id PK
        int ticket_id FK
        int customer_id FK
        timestamp sold_at
        payment_status payment_status
    }
```

---

## Роли и безопасность


В системе реализована ролевая модель доступа с разделением прав и пользователей.

Определены 3 основные роли:

- **event_admin** – полный доступ к данным (select, insert, update, delete) всех схем
- **event_analyst** – доступ к чтению данных (select) для работы с аналитикой всех схем
- **event_sales** – доступ к операционным данным в схеме core (select, insert, update)

Для подключения к базе используются отдельные пользователи с правом LOGIN, которым назначаются соответствующие роли:

- `admin_user` —> `event_admin`
- `analyst_user` —> `event_analyst`
- `sales_user` —> `event_sales`

Права на объекты БД централизованы через роли, что позволяет управлять доступом без дублирования привилегий.

Права на новые таблицы схем применяются автоматически посредством настроенных default privileges.

Также учтены права на SEQUENCE, используемые для генерации идентификаторов, что обеспечит корректную работу операций с insert ролей, имеющих право на запись.

---

## Индексы и оптимизация

В БД реализованы индексы для ускорения выполнения типовых запросов и операций связи таблиц.

Использованы несколько типов индексов:

- **обычный** – применяется для ускорения join-операций по внешним ключам (`event_id`, `customer_id` и др.), а также для фильтрации данных
- **составные** – используется для оптимизации запрос, в которых фильтрация происходит сразу по нескольким полям (например, venue_id и status)
- **частичные (partial indexes)** -  применяется для ускорения наиболее частых сценариев, таких как выборка проданных данных (status = ‘sold’) или  завершенных платежей (payment_status = ‘completed’)

Такой подход позволяет уменьшить размер индексов и повысить производительность запросов.

---

## Аналитика

В системе реализован набор аналитических запросов, направленных на:

- анализ распределения билетов по статусам
- расчет выручки по мероприятиям
- оценку загрузки площадок
- построение рейтингов событий и клиентов

При реализации аналитики используются агрегатные функции и оконные выражения, включая:
- `GROUP BY`
- `FILTER`
- `COALESCE`
- `COUNT`
- оконные функции `RANK` и `PARTITION BY`

Агрегация данных применяется для расчета метрик, таких как количество проданных билетов и общая выручка, `FILTER` позволяет учитывать только релевантные записи (например, проданные билеты или завершенные платежи), а `COALESCE` используется для корректной обработки отсутствующих значений (`NULL`).

Оконные функции применяются для построения рейтингов, как по всем событиям, так и по отдельным категориям, что позволяет получать более гибкую аналитику.

---

## Примеры запросов

### 1.Распределение билетов по статусам
```sql
	select
	    e.title,
	    count(t.id) as total_tickets,
	    count(*) filter (where t.status = 'sold') as sold_tickets,
	    count(*) filter (where t.status = 'available') as available_tickets,
	    count(*) filter (where t.status = 'reserved') as reserved_tickets
	from events e
	left join tickets t on t.event_id = e.id
	group by e.title
	order by sold_tickets desc, e.title;
```
### 2.Выручка по мероприятиям
```sql
	select
	    e.title,
	    count(*) filter (where t.status = 'sold') as sold_tickets,
	    coalesce(
	        sum(t.price) filter (where t.status = 'sold'),
	        0
	    ) as total_revenue
	from events e
	left join tickets t on t.event_id = e.id
	group by e.title
	order by total_revenue desc, e.title;
```
### 3.Заполняемость площадок
```sql
	select
	    e.title,
	    v.capacity,
	    count(t.id) as total_tickets,
	    round(
	        count(*) filter (where t.status = 'sold') * 100.0 / v.capacity,
	        2
	    ) as fill_rate
	from events e
	left join tickets t on t.event_id = e.id
	join venues v on v.id = e.venue_id
	group by e.title, v.capacity
	order by fill_rate desc, e.title;
```
### 4.Рейтинг событий по выручке
```sql
	select
	    title,
	    total_revenue,
	    rank() over (order by total_revenue desc) as revenue_rank
	from (
	    select
	        e.title as title,
	        coalesce(
	            sum(t.price) filter (where t.status = 'sold'),
	            0
	        ) as total_revenue
	    from events e
	    left join tickets t on t.event_id = e.id
	    group by e.title
	) sub;
```
### 5.Рейтинг внутри категории
```sql
	select
	    title,
	    category,
	    total_revenue,
	    rank() over (
	        partition by category
	        order by total_revenue desc
	    ) as revenue_rank_in_category
	from (
	    select
	        e.title as title,
	        e.category as category,
	        coalesce(
	            sum(t.price) filter (where t.status = 'sold'),
	            0
	        ) as total_revenue
	    from events e
	    left join tickets t on t.event_id = e.id
	    group by e.title, e.category
	) t;
```
### 6.Рейтинг клиентов
```sql
	select
	    name,
	    tickets_count,
	    total_spent,
	    rank() over (order by total_spent desc, name) as customer_rank
	from (
	    select
	        c.full_name as name,
	        count(*) filter (where ts.payment_status = 'completed') as tickets_count,
	        coalesce(
	            sum(t.price) filter (where ts.payment_status = 'completed'),
	            0
	        ) as total_spent
	    from customers c
	    join ticket_sales ts on ts.customer_id = c.id
	    join tickets t on t.id = ts.ticket_id
	    group by c.full_name
	) t;
```
---

## Запуск проекта

```bash
sudo -u postgres dropdb eventflow
sudo -u postgres createdb eventflow

sudo -u postgres psql -d eventflow -f 01_schema.sql
sudo -u postgres psql -d eventflow -f 05_seed_data.sql
sudo -u postgres psql -d eventflow -f 03_indexes.sql
sudo -u postgres psql -d eventflow -f 04_roles.sql
sudo -u postgres psql -d eventflow -f 07_analytics.sql
```
