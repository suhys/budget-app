-- ============================================================
--  보너스 과제
-- ============================================================

-- [보너스 1] 같은 요구를 JOIN과 서브쿼리 두 방식으로 풀기
-- 요구: "한 번이라도 재생된 곡의 제목"

-- (1-A) JOIN 방식 - 중복 제거 필요
SELECT DISTINCT t.title
FROM track t
INNER JOIN play_history ph ON t.id = ph.track_id
ORDER BY t.title;

-- (1-B) 서브쿼리 방식 - IN
SELECT title
FROM track
WHERE id IN (SELECT track_id FROM play_history)
ORDER BY title;

-- 차이: JOIN은 재생 횟수만큼 행이 뻥튀기되어 DISTINCT가 필요하다.
--       서브쿼리(IN)는 track 한 행씩만 검사하므로 중복이 없다.
--       "연결된 상대 테이블의 값도 필요"하면 JOIN, "존재 여부만" 보면 서브쿼리가 깔끔하다.


-- [보너스 2] 데이터 정합성 깨뜨려 보기 (FK 에러 유발)
-- 아래는 일부러 실패하는 INSERT다. 실제로 실행하면 막힌다.
-- INSERT INTO album(id,title,artist_id) VALUES (999,'Ghost Album',12345);
--   → Error: FOREIGN KEY constraint failed
--   이유: artist 테이블에 id=12345가 없어서, 존재하지 않는 부모를 참조할 수 없다.
--   고치는 법: 먼저 artist에 해당 id를 INSERT하거나, 실제 존재하는 artist_id로 바꾼다.


-- [보너스 3] 미니 리포트: 핵심 지표 3개

-- 지표 1) 가장 인기 있는 곡 TOP 3 (재생 횟수 기준)
SELECT t.title AS track, ar.name AS artist, COUNT(ph.id) AS plays
FROM play_history ph
JOIN track t   ON ph.track_id = t.id
JOIN album al  ON t.album_id  = al.id
JOIN artist ar ON al.artist_id = ar.id
GROUP BY t.id, t.title, ar.name
ORDER BY plays DESC
LIMIT 3;

-- 지표 2) 일자별 재생 건수 추이
SELECT date(played_at) AS day, COUNT(*) AS plays
FROM play_history
GROUP BY date(played_at)
ORDER BY day;

-- 지표 3) 요금제별 회원 수와 비율
SELECT plan,
       COUNT(*) AS members,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM member), 1) AS pct
FROM member
GROUP BY plan;
