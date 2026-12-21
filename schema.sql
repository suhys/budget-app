-- ============================================================
--  음악 스트리밍 서비스 - 스키마 생성 스크립트
--  DB: SQLite 3
--  실행 순서: 이 파일을 위에서 아래로 그대로 실행하면 된다.
--  (FK가 참조하는 부모 테이블을 먼저 만든다: genre/artist/member -> album -> track -> playlist -> ...)
-- ============================================================

-- SQLite는 기본적으로 외래 키 제약을 끄고 시작한다.
-- 아래 PRAGMA로 켜야 "없는 값 참조"가 실제로 막힌다. (DB 전용 설정)
PRAGMA foreign_keys = ON;

-- 다시 만들 때를 대비해 자식 테이블부터 역순으로 삭제
DROP TABLE IF EXISTS play_history;
DROP TABLE IF EXISTS playlist_track;
DROP TABLE IF EXISTS playlist;
DROP TABLE IF EXISTS track;
DROP TABLE IF EXISTS album;
DROP TABLE IF EXISTS artist;
DROP TABLE IF EXISTS genre;
DROP TABLE IF EXISTS member;


-- ---------- 1) genre : 장르 (부모) ----------
CREATE TABLE genre (
    id    INTEGER PRIMARY KEY,          -- PK (SQLite에서 INTEGER PRIMARY KEY는 자동 증가)
    name  TEXT NOT NULL UNIQUE          -- NOT NULL + UNIQUE (장르명 중복 금지)
);


-- ---------- 2) artist : 아티스트 (부모) ----------
CREATE TABLE artist (
    id          INTEGER PRIMARY KEY,
    name        TEXT NOT NULL,          -- NOT NULL
    country     TEXT,
    debut_year  INTEGER
);


-- ---------- 3) member : 회원 (부모) ----------
CREATE TABLE member (
    id          INTEGER PRIMARY KEY,
    email       TEXT NOT NULL UNIQUE,   -- UNIQUE (이메일 중복 가입 금지)
    name        TEXT NOT NULL,
    plan        TEXT NOT NULL DEFAULT 'free'   -- 'free' / 'premium'
                CHECK (plan IN ('free', 'premium')),  -- CHECK 제약: 허용 값만
    created_at  DATE NOT NULL DEFAULT (date('now'))
);


-- ---------- 4) album : 앨범 (artist 1 : N album) ----------
CREATE TABLE album (
    id            INTEGER PRIMARY KEY,
    title         TEXT NOT NULL,
    artist_id     INTEGER NOT NULL,     -- FK → artist.id  (한 아티스트가 여러 앨범)
    genre_id      INTEGER,              -- FK → genre.id   (한 장르에 여러 앨범)
    release_date  DATE,
    FOREIGN KEY (artist_id) REFERENCES artist(id),
    FOREIGN KEY (genre_id)  REFERENCES genre(id)
);


-- ---------- 5) track : 곡 (album 1 : N track) ----------
CREATE TABLE track (
    id            INTEGER PRIMARY KEY,
    title         TEXT NOT NULL,
    album_id      INTEGER NOT NULL,     -- FK → album.id   (한 앨범에 여러 곡)
    track_no      INTEGER NOT NULL,     -- 앨범 내 트랙 순번
    duration_sec  INTEGER NOT NULL CHECK (duration_sec > 0),  -- 재생시간(초), 양수만
    FOREIGN KEY (album_id) REFERENCES album(id)
);


-- ---------- 6) playlist : 재생목록 (member 1 : N playlist) ----------
CREATE TABLE playlist (
    id          INTEGER PRIMARY KEY,
    name        TEXT NOT NULL,
    member_id   INTEGER NOT NULL,       -- FK → member.id  (한 회원이 여러 재생목록)
    created_at  DATE NOT NULL DEFAULT (date('now')),
    FOREIGN KEY (member_id) REFERENCES member(id)
);


-- ---------- 7) playlist_track : 재생목록-곡 (N:M 연결 테이블) ----------
-- playlist 1:N  ─┐
--                 ├─> playlist_track  (재생목록과 곡의 다대다를 두 개의 1:N으로 푼다)
-- track    1:N  ─┘
CREATE TABLE playlist_track (
    playlist_id  INTEGER NOT NULL,      -- FK → playlist.id
    track_id     INTEGER NOT NULL,      -- FK → track.id
    position     INTEGER NOT NULL,      -- 재생목록 내 순서
    PRIMARY KEY (playlist_id, track_id),            -- 복합 PK (같은 곡 중복 추가 금지)
    FOREIGN KEY (playlist_id) REFERENCES playlist(id),
    FOREIGN KEY (track_id)    REFERENCES track(id)
);


-- ---------- 8) play_history : 재생 기록 (member 1:N, track 1:N) ----------
CREATE TABLE play_history (
    id         INTEGER PRIMARY KEY,
    member_id  INTEGER NOT NULL,        -- FK → member.id  (한 회원이 여러 번 재생)
    track_id   INTEGER NOT NULL,        -- FK → track.id   (한 곡이 여러 번 재생됨)
    played_at  DATETIME NOT NULL,
    FOREIGN KEY (member_id) REFERENCES member(id),
    FOREIGN KEY (track_id)  REFERENCES track(id)
);


-- ---------- 인덱스 ----------
-- play_history는 "회원별 / 곡별 / 날짜별" 조회가 가장 잦은 큰 테이블이다.
-- played_at으로 기간 조회(최근 30일 등)가 많으므로 인덱스를 건다.
-- 인덱스가 없으면 전체 행을 다 훑지만(Full Scan), 있으면 해당 범위만 빠르게 찾는다.
CREATE INDEX idx_play_history_played_at ON play_history(played_at);
CREATE INDEX idx_play_history_member    ON play_history(member_id);
CREATE INDEX idx_track_album            ON track(album_id);
