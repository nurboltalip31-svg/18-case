# EventFlow — Event Management & Analytics System (Case 18)

Практический проект по проектированию реляционной базы данных (3NF) и бизнес-аналитике для компании по организации мероприятий: концертов, конференций, форумов и воркшопов.

---

## О проекте

Система **EventFlow** охватывает полный жизненный цикл проведения мероприятий:
* учёт категорий событий, площадок и залов с их вместимостью;
* планирование мероприятий, сроков и бюджетов;
* регистрация участников, выпуск билетов разных категорий и учёт оплат;
* работа со спонсорами и учёт спонсорских контрактов;
* контроль расходов по статьям затрат и распределение персонала;
* сбор оценок и отзывов участников после завершения событий.

---

## Архитектура проекта

```text
eventflow-event-analytics/
│
├── README.md
│
├── docs/
│   ├── project_brief.md
│   ├── database_documentation.md
│   ├── erd.png
│   └── final_report.pdf
│
├── database/
│   ├── 01_create_tables.sql
│   ├── 02_insert_data.sql
│   └── 03_constraints.sql
│
├── queries/
│   ├── 01_basic_queries.sql
│   ├── 02_filtering.sql
│   ├── 03_aggregation.sql
│   ├── 04_joins.sql
│   ├── 05_case_update_delete.sql
│   └── 06_business_analysis.sql
│
├── results/
│   ├── query_results/
│   └── analysis_summary.md
│
└── presentation/
    └── final_presentation.pdf
```

---

## Схема базы данных (`eventflow`)

База данных состоит из **15 нормализованных таблиц**:
* **Справочники и инфраструктура:** `event_categories`, `venues`, `halls`, `employees`, `sponsors`
* **Ядро мероприятий:** `events`, `ticket_types`, `event_sponsors`, `event_expenses`, `event_staff`
* **Участники и продажи:** `participants`, `registrations`, `tickets`, `payments`, `feedback`

---

## Инструкция по запуску

1. **Создание структуры БД:** выполните `database/01_create_tables.sql` для создания схемы `eventflow` и всех таблиц.
2. **Заполнение данными:** выполните `database/02_insert_data.sql` для загрузки тестового набора записей.
3. **Настройка ограничений:** выполните `database/03_constraints.sql` для применения `FOREIGN KEY`, `UNIQUE` и `CHECK`.
4. **Запуск аналитики:** выполняйте SQL-запросы из папки `queries/` по порядку от `01_basic_queries.sql` до `06_business_analysis.sql`.

---

## Ключевые аналитические отчёты

* Классификация мероприятий по масштабу бюджета и сегментация участников (`CASE WHEN`).
* Финансовый баланс и рентабельность мероприятий с учётом билетной выручки, спонсорских взносов и расходов.
* Заполняемость залов и процент реализации билетных квот.
* Спонсорская активность и средний взнос по категориям мероприятий (`GROUP BY` + `HAVING`).
