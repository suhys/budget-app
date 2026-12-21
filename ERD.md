# ERD — 음악 스트리밍 DB

```mermaid
erDiagram
    genre    ||--o{ album         : "분류"
    artist   ||--o{ album         : "발매"
    album    ||--o{ track         : "수록"
    member   ||--o{ playlist      : "소유"
    member   ||--o{ play_history  : "재생"
    track    ||--o{ play_history  : "재생됨"
    playlist ||--o{ playlist_track: "포함"
    track    ||--o{ playlist_track: "담김"

    genre {
        int  id PK
        text name "NOT NULL, UNIQUE"
    }
    artist {
        int  id PK
        text name "NOT NULL"
        text country
        int  debut_year
    }
    member {
        int  id PK
        text email "NOT NULL, UNIQUE"
        text name  "NOT NULL"
        text plan  "CHECK free/premium"
        date created_at
    }
    album {
        int  id PK
        text title "NOT NULL"
        int  artist_id FK
        int  genre_id  FK
        date release_date
    }
    track {
        int  id PK
        text title "NOT NULL"
        int  album_id FK
        int  track_no
        int  duration_sec "CHECK > 0"
    }
    playlist {
        int  id PK
        text name "NOT NULL"
        int  member_id FK
        date created_at
    }
    playlist_track {
        int playlist_id PK,FK
        int track_id    PK,FK
        int position
    }
    play_history {
        int      id PK
        int      member_id FK
        int      track_id  FK
        datetime played_at
    }
```

## 1:N 관계 정리
| 부모 (1) | 자식 (N) | 의미 |
|---|---|---|
| artist | album | 한 아티스트가 여러 앨범 |
| genre | album | 한 장르에 여러 앨범 |
| album | track | 한 앨범에 여러 곡 |
| member | playlist | 한 회원이 여러 재생목록 |
| member | play_history | 한 회원이 여러 번 재생 |
| track | play_history | 한 곡이 여러 번 재생됨 |

`playlist_track`은 재생목록과 곡의 **N:M** 관계를 두 개의 1:N으로 푼 연결 테이블입니다.
