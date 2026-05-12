use master
go

if exists (select 1 from sys.databases where name = 'TheaterGraph')
begin 
   alter database TheaterGraph set single_user with rollback immediate; 
   drop database TheaterGraph;
end
go

create database TheaterGraph;
go

use TheaterGraph;
go


-- Create tables section -------------------------------------------------

-- Table Viewer

CREATE TABLE Viewer
(
 ID Int NOT NULL,
 Name Nvarchar(50) NOT NULL,
 Age Tinyint NOT NULL,
 City Nvarchar(50) NOT NULL,
 CONSTRAINT PK_Viewer PRIMARY KEY (ID)
)
AS NODE
go

-- Table Performance

CREATE TABLE Performance
(
 ID Int NOT NULL,
 Title Nvarchar(100) NOT NULL,
 Genre Nvarchar(50) NOT NULL,
 Duration Int NOT NULL,
 CONSTRAINT PK_Performance PRIMARY KEY (ID)
)
AS NODE
go

-- Table Theater

CREATE TABLE Theater
(
 ID Int NOT NULL,
 Name Nvarchar(100) NOT NULL,
 City Nvarchar(50) NOT NULL,
 Capacity Int NOT NULL,
 CONSTRAINT PK_Theater PRIMARY KEY (ID)
)
AS NODE
go

-- Table Hosts

CREATE TABLE Hosts
(
 PremiereDate Date NOT NULL,
 ShowCount Int DEFAULT 0 NOT NULL
)
AS EDGE
go

-- Add connection constraints for table Hosts

ALTER TABLE Hosts ADD CONSTRAINT EC_Theater_Performance CONNECTION (
  Theater TO Performance)
go

-- Table Visits

CREATE TABLE Visits
(
 VisitDate Date NOT NULL,
 Rating Tinyint CHECK (Rating BETWEEN 1 AND 10),
 TicketPrice Decimal(10,2) NOT NULL
)
AS EDGE
go

-- Add connection constraints for table Visits

ALTER TABLE Visits ADD CONSTRAINT EC_Viewer_Performance CONNECTION (
  Viewer TO Performance)
go

-- Table Recommends

CREATE TABLE Recommends
(
 RecommendationDate Date NOT NULL,
 Comment Nvarchar(200)
)
AS EDGE
go

-- Add connection constraints for table Recommends

ALTER TABLE Recommends ADD CONSTRAINT CC_Viewer_Viewer CONNECTION (
  Viewer TO Viewer)
go

-- ================================================================
-- Задание 3. Заполнение таблиц узлов (не менее 10 строк в каждой)
-- ================================================================

-- Зрители (11 записей для разнообразия)
INSERT INTO Viewer (ID, Name, Age, City) VALUES
 (1, N'Иванов Иван',      25, N'Москва'),
 (2, N'Петров Пётр',      30, N'Москва'),
 (3, N'Сидорова Анна',    22, N'Санкт-Петербург'),
 (4, N'Кузнецов Сергей',  35, N'Москва'),
 (5, N'Смирнова Ольга',   28, N'Казань'),
 (6, N'Васильев Дмитрий', 40, N'Москва'),
 (7, N'Николаева Елена',  27, N'Санкт-Петербург'),
 (8, N'Морозов Алексей',  33, N'Москва'),
 (9, N'Фёдорова Мария',   29, N'Казань'),
(10, N'Попов Николай',    45, N'Москва'),
(11, N'Алексеева Дарья',  31, N'Санкт-Петербург');

-- Спектакли (10)
INSERT INTO Performance (ID, Title, Genre, Duration) VALUES
 (1, N'Гамлет',                  N'Трагедия',       180),
 (2, N'Ромео и Джульетта',       N'Трагедия',       150),
 (3, N'Вишнёвый сад',            N'Драма',          160),
 (4, N'Три сестры',              N'Драма',          170),
 (5, N'Ревизор',                 N'Комедия',        140),
 (6, N'Чайка',                   N'Драма',          150),
 (7, N'Мастер и Маргарита',      N'Мистика',        200),
 (8, N'Дядя Ваня',               N'Драма',          150),
 (9, N'Евгений Онегин',          N'Опера',          180),
(10, N'Борис Годунов',           N'Драма',          190);

-- Театры (10)
INSERT INTO Theater (ID, Name, City, Capacity) VALUES
 (1, N'Большой театр',           N'Москва',         2500),
 (2, N'Малый театр',             N'Москва',         1200),
 (3, N'Театр им. Вахтангова',    N'Москва',         1050),
 (4, N'МХАТ им. Горького',       N'Москва',         1400),
 (5, N'Театр на Таганке',        N'Москва',          900),
 (6, N'Александринский театр',   N'Санкт-Петербург',1500),
 (7, N'Мариинский театр',        N'Санкт-Петербург',2000),
 (8, N'Театр Сатиры',            N'Москва',         1100),
 (9, N'Ленком',                  N'Москва',         1300),
(10, N'Театр им. Пушкина',       N'Москва',          800);
GO

-- ================================================================
-- Задание 4. Заполнение таблиц рёбер
-- ================================================================

-- Театры ставят спектакли (Hosts: Theater -> Performance)
INSERT INTO Hosts ($from_id, $to_id, PremiereDate, ShowCount)
SELECT t.$node_id, p.$node_id, DATEFROMPARTS(2025, p.ID % 12 + 1, 1), p.ID * 10
FROM dbo.Theater t
JOIN dbo.Performance p ON t.ID = p.ID;  -- каждый спектакль в своём театре (условно)

-- Дополнительные постановки: некоторые спектакли идут в нескольких театрах
INSERT INTO Hosts ($from_id, $to_id, PremiereDate, ShowCount) VALUES
 ((SELECT $node_id FROM Theater WHERE ID=1), (SELECT $node_id FROM Performance WHERE ID=3), '2024-09-15', 40),
 ((SELECT $node_id FROM Theater WHERE ID=3), (SELECT $node_id FROM Performance WHERE ID=1), '2025-01-20', 30),
 ((SELECT $node_id FROM Theater WHERE ID=6), (SELECT $node_id FROM Performance WHERE ID=7), '2024-11-01', 50);

-- Зрители посещают спектакли (Visits: Viewer -> Performance)
-- Ручное заполнение: ровно 20 записей
INSERT INTO Visits ($from_id, $to_id, VisitDate, Rating, TicketPrice)
VALUES
-- Иванов Иван (ID=1) – 2 посещения
((SELECT $node_id FROM Viewer WHERE ID = 1), (SELECT $node_id FROM Performance WHERE ID = 1), '2025-03-10', 9, 1200.00),
((SELECT $node_id FROM Viewer WHERE ID = 1), (SELECT $node_id FROM Performance WHERE ID = 2), '2025-03-18', 8, 950.00),

-- Петров Пётр (ID=2) – 3 посещения
((SELECT $node_id FROM Viewer WHERE ID = 2), (SELECT $node_id FROM Performance WHERE ID = 1), '2025-03-12', 6, 1100.00),
((SELECT $node_id FROM Viewer WHERE ID = 2), (SELECT $node_id FROM Performance WHERE ID = 4), '2025-03-22', 9, 1300.00),
((SELECT $node_id FROM Viewer WHERE ID = 2), (SELECT $node_id FROM Performance WHERE ID = 5), '2025-04-01', 8, 700.00),

-- Сидорова Анна (ID=3) – 3 посещения
((SELECT $node_id FROM Viewer WHERE ID = 3), (SELECT $node_id FROM Performance WHERE ID = 2), '2025-03-15', 8, 1000.00),
((SELECT $node_id FROM Viewer WHERE ID = 3), (SELECT $node_id FROM Performance WHERE ID = 7), '2025-04-12', 10, 1800.00),
((SELECT $node_id FROM Viewer WHERE ID = 3), (SELECT $node_id FROM Performance WHERE ID = 9), '2025-04-20', 9, 1600.00),

-- Кузнецов Сергей (ID=4) – 2 посещения
((SELECT $node_id FROM Viewer WHERE ID = 4), (SELECT $node_id FROM Performance WHERE ID = 5), '2025-03-28', 6, 600.00),
((SELECT $node_id FROM Viewer WHERE ID = 4), (SELECT $node_id FROM Performance WHERE ID = 6), '2025-04-08', 8, 850.00),

-- Смирнова Ольга (ID=5) – 2 посещения
((SELECT $node_id FROM Viewer WHERE ID = 5), (SELECT $node_id FROM Performance WHERE ID = 4), '2025-03-18', 9, 1350.00),
((SELECT $node_id FROM Viewer WHERE ID = 5), (SELECT $node_id FROM Performance WHERE ID = 7), '2025-04-14', 10, 1700.00),

-- Васильев Дмитрий (ID=6) – 2 посещения
((SELECT $node_id FROM Viewer WHERE ID = 6), (SELECT $node_id FROM Performance WHERE ID = 8), '2025-04-16', 6, 720.00),
((SELECT $node_id FROM Viewer WHERE ID = 6), (SELECT $node_id FROM Performance WHERE ID = 1), '2025-04-22', 8, 1050.00),

-- Николаева Елена (ID=7) – 2 посещения
((SELECT $node_id FROM Viewer WHERE ID = 7), (SELECT $node_id FROM Performance WHERE ID = 9), '2025-04-22', 9, 1550.00),
((SELECT $node_id FROM Viewer WHERE ID = 7), (SELECT $node_id FROM Performance WHERE ID = 2), '2025-04-25', 7, 980.00),

-- Морозов Алексей (ID=8) – 1 посещение
((SELECT $node_id FROM Viewer WHERE ID = 8), (SELECT $node_id FROM Performance WHERE ID = 10),'2025-04-24', 8, 1300.00),

-- Фёдорова Мария (ID=9) – 1 посещение
((SELECT $node_id FROM Viewer WHERE ID = 9), (SELECT $node_id FROM Performance WHERE ID = 5), '2025-04-09', 7, 650.00),

-- Попов Николай (ID=10) – 1 посещение
((SELECT $node_id FROM Viewer WHERE ID = 10), (SELECT $node_id FROM Performance WHERE ID = 6), '2025-04-19', 7, 820.00),

-- Алексеева Дарья (ID=11) – 1 посещение
((SELECT $node_id FROM Viewer WHERE ID = 11), (SELECT $node_id FROM Performance WHERE ID = 4), '2025-04-05', 8, 1100.00);
GO

-- Рекомендации зрителей (Recommends: Viewer -> Viewer)
-- Цепочка: 1->2, 2->3, 3->4, 4->5, 5->6, 6->7, 7->8, 8->9, 9->10, а также 1->3, 2->5, 3->7
INSERT INTO Recommends ($from_id, $to_id, RecommendationDate, Comment)
VALUES
 ((SELECT $node_id FROM Viewer WHERE ID=1), (SELECT $node_id FROM Viewer WHERE ID=2), '2025-04-01', N'Отличные постановки классики'),
 ((SELECT $node_id FROM Viewer WHERE ID=2), (SELECT $node_id FROM Viewer WHERE ID=3), '2025-04-02', N'Советую сходить на оперу'),
 ((SELECT $node_id FROM Viewer WHERE ID=3), (SELECT $node_id FROM Viewer WHERE ID=4), '2025-04-03', N'В Москве много хороших театров'),
 ((SELECT $node_id FROM Viewer WHERE ID=4), (SELECT $node_id FROM Viewer WHERE ID=5), '2025-04-04', N'Попробуй "Ревизора"'),
 ((SELECT $node_id FROM Viewer WHERE ID=5), (SELECT $node_id FROM Viewer WHERE ID=6), '2025-04-05', N'Театр на Таганке впечатляет'),
 ((SELECT $node_id FROM Viewer WHERE ID=6), (SELECT $node_id FROM Viewer WHERE ID=7), '2025-04-06', N'Мариинка – лучшая опера'),
 ((SELECT $node_id FROM Viewer WHERE ID=7), (SELECT $node_id FROM Viewer WHERE ID=8), '2025-04-07', N'Посмотри "Мастер и Маргарита"'),
 ((SELECT $node_id FROM Viewer WHERE ID=8), (SELECT $node_id FROM Viewer WHERE ID=9), '2025-04-08', N'Драма в МХАТе великолепна'),
 ((SELECT $node_id FROM Viewer WHERE ID=9), (SELECT $node_id FROM Viewer WHERE ID=10),'2025-04-09', N'Рекомендую Ленком'),
 ((SELECT $node_id FROM Viewer WHERE ID=1), (SELECT $node_id FROM Viewer WHERE ID=3), '2025-04-10', N'Анна разбирается в театре'),
 ((SELECT $node_id FROM Viewer WHERE ID=2), (SELECT $node_id FROM Viewer WHERE ID=5), '2025-04-11', N'Ольга ищет комедии'),
 ((SELECT $node_id FROM Viewer WHERE ID=3), (SELECT $node_id FROM Viewer WHERE ID=7), '2025-04-12', N'Елене понравится опера');
GO

-- ================================================================
-- Задание 5. Запросы с MATCH (не менее 5, цепочки из ≥3 узлов)
-- ================================================================

-- 5.1. Спектакли, которые посетили зрители, получившие рекомендации от Иванова
-- Цепочка: Viewer1 -[Recommends]-> Viewer2 -[Visits]-> Performance
SELECT v1.Name AS [Кто рекомендовал],
       v2.Name AS [Кому рекомендовано],
       p.Title AS [Спектакль],
       vis.Rating,
       vis.TicketPrice
FROM Viewer AS v1,
     Recommends AS rec,
     Viewer AS v2,
     Visits AS vis,
     Performance AS p
WHERE MATCH(v1-(rec)->v2-(vis)->p)
  AND v1.Name = N'Иванов Иван';

-- 5.2. Театры Москвы, в которых идут спектакли, посещённые зрителями младше 30 лет
-- Цепочка: Viewer -[Visits]-> Performance <-[Hosts]- Theater
SELECT DISTINCT v.Name AS [Зритель], v.Age,
                p.Title AS [Спектакль],
                t.Name AS [Театр], t.City
FROM Viewer AS v,
     Visits AS vis,
     Performance AS p,
     Hosts AS h,
     Theater AS t
WHERE MATCH(v-(vis)->p<-(h)-t)
  AND t.City = N'Москва'
  AND v.Age < 30;

-- 5.3. Пары зрителей (рекомендатель – получатель), посетившие один и тот же спектакль
-- Два блока MATCH: первый связывает зрителей через рекомендацию, второй и третий – через посещения
SELECT v1.Name AS [Рекомендатель], v2.Name AS [Получатель],
       p.Title AS [Спектакль],
       vis1.Rating AS [Оценка 1], vis2.Rating AS [Оценка 2]
FROM Viewer AS v1,
     Recommends AS rec,
     Viewer AS v2,
     Visits AS vis1,
     Visits AS vis2,
     Performance AS p
WHERE MATCH(v1-(rec)->v2)
  AND MATCH(v1-(vis1)->p)
  AND MATCH(v2-(vis2)->p);

-- 5.4. Непосещённые спектакли в театрах города проживания зрителя
-- Цепочка: Theater -[Hosts]-> Performance, плюс условие отсутствия записи о посещении
SELECT DISTINCT v.Name AS [Зритель], v.City,
                p.Title AS [Непосещённый спектакль],
                t.Name AS [Театр]
FROM Viewer v,
     Theater t,
     Hosts h,
     Performance p
WHERE MATCH(t-(h)->p)
  AND t.City = v.City
  AND NOT EXISTS (
      SELECT 1 FROM Visits vis
      WHERE vis.$from_id = v.$node_id AND vis.$to_id = p.$node_id
  );

-- 5.5. Цепочка «театр → спектакль → зритель → рекомендация» для театров Санкт-Петербурга
-- MATCH: Theater -[Hosts]-> Performance <-[Visits]- Viewer1 -[Recommends]-> Viewer2
SELECT t.Name AS [Театр],
       p.Title AS [Спектакль],
       v1.Name AS [Зритель],
       v2.Name AS [Получил рекомендацию],
       rec.Comment
FROM Theater AS t,
     Hosts AS h,
     Performance AS p,
     Visits AS vis,
     Viewer AS v1,
     Recommends AS rec,
     Viewer AS v2
WHERE MATCH(t-(h)->p<-(vis)-v1-(rec)->v2)
  AND t.City = N'Санкт-Петербург';

-- ================================================================
-- Задание 6. Запросы с SHORTEST_PATH (2 запроса)
-- ================================================================

-- 6.1. Кратчайший путь рекомендаций от Иванова до Попова (шаблон "+")
WITH T1 AS (
    SELECT
        STRING_AGG(v2.Name, ' -> ') WITHIN GROUP (GRAPH PATH) AS [Цепочка рекомендаций],
        LAST_VALUE(v2.Name) WITHIN GROUP (GRAPH PATH) AS [Конечный зритель]
    FROM Viewer AS v1,
         Recommends FOR PATH AS rec,
         Viewer FOR PATH AS v2
    WHERE MATCH(SHORTEST_PATH(v1(-(rec)->v2)+))
      AND v1.Name = N'Иванов Иван'
)
SELECT
    N'Иванов Иван' AS [Начальный зритель],
    [Цепочка рекомендаций],
    [Конечный зритель]
FROM T1
WHERE [Конечный зритель] = N'Попов Николай';


-- 6.2. Все зрители, достижимые от Иванова не более чем за 3 шага рекомендаций (шаблон "{1,3}")
SELECT v1.Name AS [Начальный зритель],
       STRING_AGG(v2.Name, ' -> ') WITHIN GROUP (GRAPH PATH) AS [Путь рекомендаций],
       LAST_VALUE(v2.Name) WITHIN GROUP (GRAPH PATH) AS [Достигнутый зритель]
FROM Viewer AS v1,
     Recommends FOR PATH AS rec,
     Viewer FOR PATH AS v2
WHERE MATCH(SHORTEST_PATH(v1(-(rec)->v2){1,3}))
  AND v1.Name = N'Иванов Иван';