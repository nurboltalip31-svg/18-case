SET search_path TO eventflow, public; -- SET search_path: сұраныс іздейтін схемалар тізбегін орнату

-- ============================================================================
-- Орта деңгей 1: Іс-шараларды бюджеті бойынша масштабқа бөлу (CASE логикасы)
-- Командалар мағынасы:
--   SELECT ... FROM ... : бағандарды таңдау (выбор) және дереккөз кестені көрсету
--   CASE WHEN ... THEN ... ELSE ... END : шартты тексеру және мәнді тағайындау (условная логика)
--   ORDER BY ... DESC : нәтижені кему ретімен сұрыптау
-- Орындалу реті:
--   1. FROM events кестесінен жолдар алынады.
--   2. CASE WHEN шарты әр жолдың planned_budget мәнін тексеріп, масштаб атауын қайтарады.
--   3. SELECT нәтижелік бағандарды шығарады, ORDER BY бюджеті үлкеннен кішіге қарай реттейді.
-- ============================================================================
SELECT
    event_title,
    planned_budget,
    CASE
        WHEN planned_budget >= 5000000 THEN 'Крупный масштаб'
        WHEN planned_budget >= 1500000 THEN 'Средний масштаб'
        ELSE 'Камерный формат'
    END AS event_scale
FROM events
ORDER BY planned_budget DESC;


-- ============================================================================
-- Орта деңгей 2: Қатысушыларды корпоративтік және жеке түрге бөлу (CASE + COALESCE/NULL тексеру)
-- Командалар мағынасы:
--   SELECT ... FROM ... : қажетті өрістерді таңдау (выбор)
--   CASE WHEN ... OR ... THEN ... ELSE ... END : бірнеше шарт арқылы санатқа бөлу
--   ORDER BY ... ASC : өсу ретімен сұрыптау
-- Орындалу реті:
--   1. FROM participants кестесінен қатысушылар алынады.
--   2. CASE шарты company_name бос (NULL) немесе 'Independently' екенін тексереді.
--   3. SELECT қатысушы дерегі мен санатын шығарады, ORDER BY participant_id бойынша реттейді.
-- ============================================================================
SELECT
    participant_id,
    full_name,
    company_name,
    CASE
        WHEN company_name IS NULL OR company_name = 'Independently' THEN 'Частный участник'
        ELSE 'Корпоративный участник'
    END AS participant_type
FROM participants
ORDER BY participant_id ASC;


-- ============================================================================
-- Орта деңгей 3: Іс-шаралардың рентабельділігі (ROI), кірісі мен шығысы
-- Командалар мағынасы:
--   WITH ... AS (...) : уақытша атауланған ішкі сұраныс (CTE — Common Table Expression) құру
--   JOIN / LEFT JOIN : кестелерді кілттер арқылы біріктіру (LEFT JOIN сол жақтағы барлық жолды сақтайды)
--   WHERE ... GROUP BY ... : жолдарды сүзу және топтау
--   SUM() / COALESCE() / NULLIF() / ROUND() : қосынды, NULL-ды 0-ге ауыстыру, нөлге бөлуден қорғау, дөңгелектеу
-- Орындалу реті:
--   1. ticket_rev CTE төленген ('paid') төлемдерді event_id бойынша қосады.
--   2. sponsor_rev CTE демеушілік сомаларды event_id бойынша қосады.
--   3. expense_sum CTE нақты шығындарды event_id бойынша қосады.
--   4. Негізгі SELECT events кестесін үш CTE-мен LEFT JOIN арқылы біріктіріп, таза пайда мен ROI есептейді.
-- ============================================================================
WITH ticket_rev AS (
    SELECT
        r.event_id,
        SUM(pay.amount) AS ticket_revenue
    FROM registrations AS r
    JOIN payments AS pay
        ON pay.registration_id = r.registration_id
    WHERE pay.payment_status = 'paid'
    GROUP BY r.event_id
),
sponsor_rev AS (
    SELECT
        event_id,
        SUM(sponsorship_amount) AS sponsor_revenue
    FROM event_sponsors
    GROUP BY event_id
),
expense_sum AS (
    SELECT
        event_id,
        SUM(amount) AS total_expenses
    FROM event_expenses
    GROUP BY event_id
)
SELECT
    e.event_title,
    COALESCE(tr.ticket_revenue, 0) AS ticket_revenue,
    COALESCE(sr.sponsor_revenue, 0) AS sponsor_revenue,
    COALESCE(tr.ticket_revenue, 0) + COALESCE(sr.sponsor_revenue, 0) AS total_income,
    COALESCE(es.total_expenses, 0) AS total_expenses,
    (COALESCE(tr.ticket_revenue, 0) + COALESCE(sr.sponsor_revenue, 0))
        - COALESCE(es.total_expenses, 0) AS net_profit,
    ROUND(
        (
            (COALESCE(tr.ticket_revenue, 0) + COALESCE(sr.sponsor_revenue, 0))
            - COALESCE(es.total_expenses, 0)
        ) * 100.0
        / NULLIF(COALESCE(es.total_expenses, 0), 0),
        2
    ) AS roi_pct
FROM events AS e
LEFT JOIN ticket_rev AS tr ON tr.event_id = e.event_id
LEFT JOIN sponsor_rev AS sr ON sr.event_id = e.event_id
LEFT JOIN expense_sum AS es ON es.event_id = e.event_id
ORDER BY net_profit DESC;


-- ============================================================================
-- Орта деңгей 4: Залдардың толу пайызы және билет квотасының орындалуы
-- Командалар мағынасы:
--   WITH ... AS (...) : аралық есептеулер үшін уақытша CTE блоктары
--   JOIN / LEFT JOIN : байланысты кестелерді біріктіру
--   COUNT() / SUM() : санау және қосу агрегаттық функциялары
--   IN (...) : көрсетілген мәндер тізімі бойынша сүзу
-- Орындалу реті:
--   1. event_quota CTE әр іс-шара бойынша жалпы билет квотасын (quota_qty) есептейді.
--   2. sold_tickets CTE 'active' және 'used' күйіндегі билеттер санын санайды.
--   3. Негізгі SELECT events, halls, venues кестелерін біріктіріп, зал мен квотаның толу % табады.
-- ============================================================================
WITH event_quota AS (
    SELECT
        event_id,
        SUM(quota_qty) AS total_quota
    FROM ticket_types
    GROUP BY event_id
),
sold_tickets AS (
    SELECT
        r.event_id,
        COUNT(t.ticket_id) AS tickets_issued
    FROM registrations AS r
    JOIN tickets AS t
        ON t.registration_id = r.registration_id
    WHERE t.ticket_status IN ('active', 'used')
    GROUP BY r.event_id
)
SELECT
    e.event_title,
    v.city,
    h.hall_name,
    h.capacity AS hall_capacity,
    COALESCE(eq.total_quota, 0) AS total_quota,
    COALESCE(st.tickets_issued, 0) AS tickets_issued,
    ROUND(COALESCE(st.tickets_issued, 0) * 100.0 / NULLIF(h.capacity, 0), 2) AS hall_occupancy_pct,
    ROUND(COALESCE(st.tickets_issued, 0) * 100.0 / NULLIF(eq.total_quota, 0), 2) AS quota_sold_pct
FROM events AS e
JOIN halls AS h ON h.hall_id = e.hall_id
JOIN venues AS v ON v.venue_id = h.venue_id
LEFT JOIN event_quota AS eq ON eq.event_id = e.event_id
LEFT JOIN sold_tickets AS st ON st.event_id = e.event_id
ORDER BY hall_occupancy_pct DESC;


-- ============================================================================
-- Орта деңгей 5: Санаттар бойынша билет түсімі, орташа чек және орташа баға (HAVING)
-- Командалар мағынасы:
--   GROUP BY ... : көрсетілген бағандар бойынша топтау
--   HAVING ... : топталған агрегаттық нәтижелерді сүзу (WHERE-ден кейін орындалады)
--   AVG() / COUNT() / SUM() : орташа мән, саны және қосындысы
-- Орындалу реті:
--   1. paid_by_event CTE әр іс-шараның төленген төлемдер саны мен сомасын есептейді.
--   2. rating_by_event CTE әр іс-шара бойынша пікірлер саны мен орташа рейтингін табады.
--   3. Негізгі SELECT санаттар бойынша топтайды, HAVING арқылы түсімі > 0 санаттарды қалдырады.
--   4. Орташа чек (avg_ticket_check) пен орташа бағаны (weighted_avg_rating) есептеп шығарады.
-- ============================================================================
WITH paid_by_event AS (
    SELECT
        r.event_id,
        COUNT(pay.payment_id) AS paid_cnt,
        SUM(pay.amount) AS paid_sum
    FROM registrations AS r
    JOIN payments AS pay
        ON pay.registration_id = r.registration_id
    WHERE pay.payment_status = 'paid'
    GROUP BY r.event_id
),
rating_by_event AS (
    SELECT
        event_id,
        COUNT(feedback_id) AS fb_cnt,
        AVG(rating) AS avg_rating
    FROM feedback
    GROUP BY event_id
)
SELECT
    ec.category_name,
    COALESCE(SUM(pbe.paid_cnt), 0) AS paid_orders_count,
    COALESCE(SUM(pbe.paid_sum), 0) AS total_ticket_revenue,
    ROUND(
        COALESCE(SUM(pbe.paid_sum), 0) / NULLIF(SUM(pbe.paid_cnt), 0),
        2
    ) AS avg_ticket_check,
    ROUND(
        SUM(COALESCE(rbe.avg_rating, 0) * COALESCE(rbe.fb_cnt, 0))
        / NULLIF(SUM(rbe.fb_cnt), 0),
        2
    ) AS weighted_avg_rating
FROM event_categories AS ec
LEFT JOIN events AS e ON e.category_id = ec.category_id
LEFT JOIN paid_by_event AS pbe ON pbe.event_id = e.event_id
LEFT JOIN rating_by_event AS rbe ON rbe.event_id = e.event_id
GROUP BY ec.category_id, ec.category_name
HAVING COALESCE(SUM(pbe.paid_sum), 0) > 0
ORDER BY total_ticket_revenue DESC;