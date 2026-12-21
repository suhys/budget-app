-- ============================================================
--  음악 스트리밍 서비스 - 핵심 쿼리 16개
--  각 쿼리 위의 주석 = "무엇을 확인하는 쿼리인지" 한 줄 설명
--  구성: 기본 조회 4 · 조인 4 · 집계 4 · 서브쿼리 2 · 수정/삭제 2 · 인덱스 설명
-- ============================================================

PRAGMA foreign_keys = ON;


-- ========== [기본 조회] 4개 (WHERE / ORDER BY / LIMIT) ==========

-- Q1. premium 요금제 회원만 가입일 순으로 조회
SELECT id, name, email, created_at
FROM member
WHERE plan = 'premium'
ORDER BY created_at;

-- Q2. 재생시간이 4분(240초) 이상인 긴 곡 조회 (긴 순서)
SELECT id, title, duration_sec
FROM track
WHERE duration_sec >= 240
ORDER BY duration_sec DESC;

-- Q3. 가장 최근에 발매된 앨범 TOP 5
SELECT id, title, release_date
FROM album
ORDER BY release_date DESC
LIMIT 5;

-- Q4. 'Aurora Lee' 아티스트처럼 2015년 이후 데뷔한 아티스트 조회
SELECT name, country, debut_year
FROM artist
WHERE debut_year >= 2015
ORDER BY debut_year;


-- ========== [조인] 4개 (INNER JOIN 2+ / LEFT JOIN 1+) ==========

-- Q5. (INNER JOIN) 곡 - 앨범 - 아티스트를 연결해 "곡별 아티스트/앨범" 목록
SELECT t.title AS track, al.title AS album, ar.name AS artist
FROM track t
INNER JOIN album  al ON t.album_id  = al.id
INNER JOIN artist ar ON al.artist_id = ar.id
ORDER BY ar.name, al.title, t.track_no;

-- Q6. (INNER JOIN) 재생 기록에 회원 이름과 곡 제목을 붙여 최근 재생 로그 조회
SELECT ph.played_at, m.name AS member, t.title AS track
FROM play_history ph
INNER JOIN member m ON ph.member_id = m.id
INNER JOIN track  t ON ph.track_id  = t.id
ORDER BY ph.played_at DESC
LIMIT 10;

-- Q7. (LEFT JOIN) 모든 회원과 그들이 만든 재생목록 (재생목록 없는 회원도 NULL로 표시)
SELECT m.name AS member, p.name AS playlist
FROM member m
LEFT JOIN playlist p ON m.id = p.member_id
ORDER BY m.name;

-- Q8. (LEFT JOIN + 집계) 앨범별 수록곡 수 (곡이 없는 앨범도 0으로 표시)
SELECT al.title AS album, COUNT(t.id) AS track_count
FROM album al
LEFT JOIN track t ON al.id = t.album_id
GROUP BY al.id, al.title
ORDER BY track_count DESC, al.title;


-- ========== [집계] 4개 (COUNT / SUM / AVG + GROUP BY) ==========

-- Q9. 회원별 총 재생 횟수 (COUNT + GROUP BY, 많이 들은 순)
SELECT m.name AS member, COUNT(ph.id) AS play_count
FROM member m
INNER JOIN play_history ph ON m.id = ph.member_id
GROUP BY m.id, m.name
ORDER BY play_count DESC;

-- Q10. 곡별 재생 횟수 TOP 5 (가장 인기 있는 곡 랭킹)
SELECT t.title AS track, COUNT(ph.id) AS plays
FROM track t
INNER JOIN play_history ph ON t.id = ph.track_id
GROUP BY t.id, t.title
ORDER BY plays DESC
LIMIT 5;

-- Q11. 앨범별 총 재생시간 합계와 평균 (SUM, AVG + GROUP BY)
SELECT al.title AS album,
       COUNT(t.id)        AS tracks,
       SUM(t.duration_sec) AS total_sec,
       ROUND(AVG(t.duration_sec), 1) AS avg_sec
FROM album al
INNER JOIN track t ON al.id = t.album_id
GROUP BY al.id, al.title
ORDER BY total_sec DESC;

-- Q12. 장르별 앨범 수 (COUNT + GROUP BY, 2개 이상인 장르만: HAVING)
SELECT g.name AS genre, COUNT(al.id) AS album_count
FROM genre g
INNER JOIN album al ON g.id = al.genre_id
GROUP BY g.id, g.name
HAVING COUNT(al.id) >= 2
ORDER BY album_count DESC;


-- ========== [서브쿼리] 2개 ==========

-- Q13. 한 번도 재생된 적 없는 곡 찾기 (서브쿼리: NOT IN)
SELECT id, title
FROM track
WHERE id NOT IN (SELECT DISTINCT track_id FROM play_history)
ORDER BY id;

-- Q14. 전체 곡 평균 재생시간보다 긴 곡 (서브쿼리: 스칼라 비교)
SELECT title, duration_sec
FROM track
WHERE duration_sec > (SELECT AVG(duration_sec) FROM track)
ORDER BY duration_sec DESC;


-- ========== [수정/삭제] 2개 (UPDATE / DELETE) ==========
-- 주의: 아래 두 쿼리는 데이터를 실제로 바꾼다. 실행 전/후를 결과 캡처에 함께 남긴다.

-- Q15. (UPDATE) 2번 회원을 free -> premium 요금제로 변경
UPDATE member
SET plan = 'premium'
WHERE id = 2;

-- Q16. (DELETE) 2024-07-21 이전의 오래된 재생 기록 삭제
DELETE FROM play_history
WHERE played_at < '2024-07-21 00:00:00';


-- ========== [인덱스] (스키마에 이미 생성됨 / 적용 이유) ==========
-- CREATE INDEX idx_play_history_played_at ON play_history(played_at);
--   이유: play_history는 가장 큰 테이블이고 "최근 N일" 같은 기간 조회(played_at 범위)가 잦다.
--         인덱스가 없으면 전체 행을 훑지만, 있으면 정렬된 구조에서 해당 범위만 빠르게 찾는다.
-- 확인: 아래로 실행 계획을 보면 SCAN 대신 인덱스 사용이 나타난다.
EXPLAIN QUERY PLAN
SELECT * FROM play_history WHERE played_at >= '2024-07-28 00:00:00';
