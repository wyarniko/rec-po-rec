# Triage labels

| Роль | Статус в локальном трекере | Значение |
|---|---|---|
| needs-triage | needs-triage | Требуется первичная оценка |
| needs-info | needs-info | Требуется дополнительная информация |
| ready-for-agent | ready-for-agent | Задача описана и готова для агента |
| ready-for-human | ready-for-human | Требуется выполнение человеком |
| wontfix | wontfix | Задача не будет выполняться |

В локальном Markdown статус записывается как `**Status:** <status>`. Зависимости проверяются отдельно: `ready-for-agent` не отменяет блокирующие задачи.
