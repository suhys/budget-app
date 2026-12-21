# 음악 스트리밍 DB (디지털 서랍장 만들기)

백엔드 프레임워크 없이 **SQL만으로** 관계형 데이터베이스를 설계하고,
요구사항을 쿼리로 해결하는 과제입니다. DB는 **SQLite 3**을 사용합니다.

## 주제
음악 스트리밍 서비스 — 회원이 곡을 재생하고 재생목록을 만드는 도메인.

## 제출물
| 파일 | 내용 |
|---|---|
| `schema.sql` | 테이블 8개 생성 (PK/FK/제약조건, 인덱스) |
| `sample_data.sql` | 샘플 데이터 (각 테이블 10행 이상) |
| `queries.sql` | 핵심 쿼리 16개 |
| `bonus.sql` | 보너스 과제 3개 |
| `results/query_results.txt` | 쿼리 16개 실행 결과 |
| `results/bonus_results.txt` | 보너스 실행 결과 |
| `ERD.md` | ERD 다이어그램 (Mermaid) + 1:N 관계 정리 |
| `DESIGN_NOTES.md` | 설계 노트 + 회고 (컬럼 타입 근거 · DB vs 엑셀 · 복잡 쿼리 단계 분해 · PK/FK · JOIN 차이) |
| `results/screenshots/` | 쿼리 실행 결과 스크린샷 (PNG 6장) |

## 실행 방법

### 방법 A — DBeaver / TablePlus / DataGrip
1. 새 SQLite DB 파일 생성 (예: `music.db`)
2. `schema.sql` → `sample_data.sql` → `queries.sql` 순서로 실행

### 방법 B — sqlite3 CLI
```bash
sqlite3 music.db ".read build.sql"     # schema + sample_data 한 번에
sqlite3 music.db ".read queries.sql"   # 쿼리 실행
```
> `build.sql`은 `schema.sql`과 `sample_data.sql`을 순서대로 읽는 래퍼입니다.

### 방법 C — Python (설치 없이)
```bash
python3 results/capture.py        # 스키마+데이터 빌드 후 쿼리 결과를 results/에 저장
```

## 테이블 구성 (8개)
| 테이블 | 역할 | 행 수 |
|---|---|---|
| genre | 장르 | 10 |
| artist | 아티스트 | 10 |
| member | 회원 | 10 |
| album | 앨범 (artist·genre의 자식) | 12 |
| track | 곡 (album의 자식) | 20 |
| playlist | 재생목록 (member의 자식) | 10 |
| playlist_track | 재생목록-곡 연결 (N:M) | 26 |
| play_history | 재생 기록 (member·track의 자식) | 30 |

## 제약조건
| 종류 | 적용 위치 |
|---|---|
| PRIMARY KEY | 모든 테이블 |
| FOREIGN KEY | album(artist_id, genre_id), track(album_id), playlist(member_id), playlist_track(playlist_id, track_id), play_history(member_id, track_id) |
| NOT NULL | genre.name, artist.name, member.email/name, album.title, track.title 등 |
| UNIQUE | genre.name, member.email |
| CHECK | member.plan (free/premium), track.duration_sec (> 0) |
| INDEX | play_history(played_at), play_history(member_id), track(album_id) |

> SQLite는 FK가 기본으로 꺼져 있어 `PRAGMA foreign_keys = ON;`을 먼저 실행해야
> "없는 값 참조"가 실제로 막힙니다. (DB 전용 설정 — 주석으로 표시)

## 쿼리 16개 구성
- 기본 조회 4 (WHERE / ORDER BY / LIMIT)
- 조인 4 (INNER JOIN 3, LEFT JOIN 2)
- 집계 4 (COUNT / SUM / AVG + GROUP BY / HAVING)
- 서브쿼리 2 (NOT IN, 스칼라 비교)
- 수정·삭제 2 (UPDATE, DELETE)
- 인덱스 실행 계획 확인 1 (EXPLAIN QUERY PLAN)

각 쿼리 위에 "무엇을 확인하는 쿼리인지" 한 줄 설명이 있습니다.
