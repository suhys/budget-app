-- ============================================================
--  음악 스트리밍 서비스 - 샘플 데이터 입력 스크립트
--  실행 순서 주의: 부모 테이블(genre, artist, member)을 먼저 채운 뒤
--  자식 테이블(album -> track -> playlist -> playlist_track -> play_history) 순으로 넣는다.
--  각 테이블 10행 이상.
-- ============================================================

PRAGMA foreign_keys = ON;

-- ---------- genre (10행) ----------
INSERT INTO genre (id, name) VALUES
(1,'K-Pop'),(2,'Hip-Hop'),(3,'Rock'),(4,'Jazz'),(5,'Classical'),
(6,'R&B'),(7,'Electronic'),(8,'Ballad'),(9,'Indie'),(10,'Folk');

-- ---------- artist (10행) ----------
INSERT INTO artist (id, name, country, debut_year) VALUES
(1,'Aurora Lee','KR',2015),
(2,'The Midnight Keys','US',2009),
(3,'Blue Harmony','KR',2018),
(4,'Nova Beat','US',2012),
(5,'Sora Kim','KR',2020),
(6,'Echo Valley','UK',2011),
(7,'Jun Park','KR',2016),
(8,'Luna Sato','JP',2014),
(9,'River Stone','US',2007),
(10,'Mint Garden','KR',2019);

-- ---------- member (10행) ----------
INSERT INTO member (id, email, name, plan, created_at) VALUES
(1,'yuseung@example.com','Yuseung Suh','premium','2024-01-05'),
(2,'mina@example.com','Mina Choi','free','2024-02-11'),
(3,'david@example.com','David Kim','premium','2024-02-20'),
(4,'sora@example.com','Sora Han','free','2024-03-02'),
(5,'leo@example.com','Leo Jung','premium','2024-03-15'),
(6,'hana@example.com','Hana Lee','free','2024-04-01'),
(7,'tom@example.com','Tom Baker','premium','2024-04-18'),
(8,'yuna@example.com','Yuna Park','free','2024-05-09'),
(9,'chris@example.com','Chris Ng','premium','2024-05-22'),
(10,'bomi@example.com','Bomi Seo','free','2024-06-01');

-- ---------- album (12행) : artist 1:N album, genre 1:N album ----------
INSERT INTO album (id, title, artist_id, genre_id, release_date) VALUES
(1,'First Light',1,1,'2021-03-10'),
(2,'Night Drive',2,7,'2020-09-01'),
(3,'Harmony',3,1,'2022-05-20'),
(4,'Beat Machine',4,2,'2019-11-11'),
(5,'Quiet Room',5,8,'2023-01-15'),
(6,'Valley Echoes',6,3,'2018-07-07'),
(7,'Seoul Nights',7,6,'2022-10-30'),
(8,'Moonlight',8,4,'2021-12-24'),
(9,'Old River',9,10,'2017-04-04'),
(10,'Fresh Mint',10,9,'2023-06-18'),
(11,'Second Light',1,1,'2023-03-10'),  -- Aurora Lee의 두 번째 앨범(1:N 증명)
(12,'Deep Beat',4,7,'2021-08-08');     -- Nova Beat의 두 번째 앨범

-- ---------- track (20행) : album 1:N track ----------
INSERT INTO track (id, title, album_id, track_no, duration_sec) VALUES
(1,'Sunrise',1,1,201),
(2,'Golden Hour',1,2,222),
(3,'First Light',1,3,195),
(4,'Highway',2,1,240),
(5,'Neon',2,2,255),
(6,'Together',3,1,208),
(7,'Harmony',3,2,215),
(8,'Drop It',4,1,189),
(9,'Bass Line',4,2,176),
(10,'Silence',5,1,230),
(11,'Breathe',5,2,244),
(12,'Mountain',6,1,268),
(13,'Echo',6,2,251),
(14,'Seoul Rain',7,1,233),
(15,'Late Night',7,2,219),
(16,'Moonlight',8,1,277),
(17,'Old River',9,1,260),
(18,'Mint Tea',10,1,198),
(19,'Second Sun',11,1,205),
(20,'Deep Dive',12,1,248);

-- ---------- playlist (10행) : member 1:N playlist ----------
INSERT INTO playlist (id, name, member_id, created_at) VALUES
(1,'Morning Boost',1,'2024-06-10'),
(2,'Focus',1,'2024-06-12'),
(3,'Workout',2,'2024-06-15'),
(4,'Chill',3,'2024-06-20'),
(5,'Drive',4,'2024-07-01'),
(6,'Study',5,'2024-07-03'),
(7,'Party',6,'2024-07-08'),
(8,'Sleep',7,'2024-07-11'),
(9,'Rainy Day',8,'2024-07-15'),
(10,'Favorites',9,'2024-07-20');

-- ---------- playlist_track (약 20행) : N:M 연결 ----------
INSERT INTO playlist_track (playlist_id, track_id, position) VALUES
(1,1,1),(1,2,2),(1,6,3),
(2,10,1),(2,11,2),(2,3,3),
(3,8,1),(3,9,2),(3,4,3),
(4,16,1),(4,12,2),
(5,4,1),(5,5,2),(5,14,3),
(6,10,1),(6,7,2),
(7,8,1),(7,5,2),(7,18,3),
(8,16,1),(8,11,2),
(9,13,1),(9,17,2),
(10,1,1),(10,19,2),(10,20,3);

-- ---------- play_history (30행) : member 1:N, track 1:N ----------
INSERT INTO play_history (id, member_id, track_id, played_at) VALUES
(1,1,1,'2024-07-20 08:01:00'),
(2,1,2,'2024-07-20 08:05:00'),
(3,1,1,'2024-07-21 08:00:00'),
(4,2,8,'2024-07-21 18:30:00'),
(5,2,9,'2024-07-21 18:34:00'),
(6,3,16,'2024-07-22 23:10:00'),
(7,3,12,'2024-07-22 23:15:00'),
(8,4,4,'2024-07-23 09:00:00'),
(9,4,5,'2024-07-23 09:04:00'),
(10,5,10,'2024-07-24 14:00:00'),
(11,5,11,'2024-07-24 14:05:00'),
(12,1,6,'2024-07-25 08:10:00'),
(13,6,8,'2024-07-25 20:00:00'),
(14,7,16,'2024-07-26 22:00:00'),
(15,1,1,'2024-07-27 08:02:00'),
(16,2,4,'2024-07-27 19:00:00'),
(17,3,13,'2024-07-28 21:00:00'),
(18,8,17,'2024-07-28 12:00:00'),
(19,9,1,'2024-07-29 07:30:00'),
(20,5,7,'2024-07-29 15:00:00'),
(21,1,2,'2024-07-30 08:03:00'),
(22,4,14,'2024-07-30 09:10:00'),
(23,7,11,'2024-07-30 23:00:00'),
(24,2,8,'2024-07-31 18:00:00'),
(25,3,16,'2024-08-01 23:00:00'),
(26,5,10,'2024-08-01 14:10:00'),
(27,1,1,'2024-08-02 08:00:00'),
(28,6,5,'2024-08-02 20:30:00'),
(29,9,20,'2024-08-03 10:00:00'),
(30,1,6,'2024-08-03 08:20:00');
