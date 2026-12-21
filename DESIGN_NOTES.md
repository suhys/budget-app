# 설계 노트 & 회고

평가 보완 항목(#8 컬럼 타입 근거 · #10 DB vs 엑셀 · #11 PK vs FK · #12 JOIN 차이 · #14 복잡 쿼리 단계 · #15 회고)을 정리한 문서입니다.

---

## 1. 데이터베이스 vs 엑셀 (왜 DB로 나눠 저장하나) — #10

엑셀로도 음악 기록을 관리할 수 있습니다. 하지만 한 시트에 전부 적으면 이렇게 됩니다.

| played_at | member | member_email | track | album | artist | genre |
|---|---|---|---|---|---|---|
| 2024-07-20 | Yuseung | yuseung@… | Sunrise | First Light | Aurora Lee | K-Pop |
| 2024-07-21 | Yuseung | yuseung@… | Sunrise | First Light | Aurora Lee | K-Pop |

문제 세 가지:
- **중복**: 같은 곡·앨범·아티스트 정보가 재생될 때마다 반복됩니다. Sunrise를 5번 들으면 'Aurora Lee'가 5번 적힙니다.
- **수정 이상(異常)**: 아티스트 이름이 바뀌면 그 아티스트가 나온 **모든 행**을 찾아 고쳐야 합니다. 하나라도 놓치면 같은 아티스트가 두 이름으로 존재합니다.
- **무결성 보장 불가**: 엑셀은 "없는 회원이 재생했다"는 잘못된 행을 막지 못합니다. 오타로 `membr`라고 적어도 그냥 저장됩니다.

DB는 이걸 **테이블을 쪼개고 관계로 연결**해서 해결합니다.
- 아티스트 정보는 `artist` 테이블에 **한 번만** 저장하고, 앨범은 `artist_id`(숫자)로 **가리키기만** 합니다. → 중복 제거
- 아티스트 이름을 바꾸면 `artist` 한 행만 고치면 끝 → 수정 이상 없음
- `FOREIGN KEY` 덕분에 존재하지 않는 회원·곡을 참조하는 재생 기록은 **저장 자체가 거부**됩니다 → 무결성 보장

**한 줄 요약**: 엑셀과 DB의 차이는 데이터 양이 아니라 **"관계를 표현하고 규칙(무결성)을 강제할 수 있는가"**입니다.

---

## 2. 컬럼 타입을 이렇게 고른 이유 — #8

타입은 "그 값으로 무엇을 할 것인가(비교·정렬·계산·검색)"를 기준으로 골랐습니다.

| 컬럼 | 타입 | 고른 이유 |
|---|---|---|
| `*.id` | INTEGER | PK. SQLite에서 `INTEGER PRIMARY KEY`는 자동 증가하고 내부 rowid와 같아 조회가 가장 빠름. 문자 id보다 저장·비교가 가볍다 |
| `member.email`, `artist.name` | TEXT | 길이가 가변인 문자열. 길이 제한이 꼭 필요하면 `VARCHAR(n)`을 쓰지만 SQLite는 길이를 강제하지 않아 TEXT로 통일 |
| `track.duration_sec` | INTEGER | 재생시간을 **초 단위 정수**로. `SUM`·`AVG` 계산이 바로 되고, '3:21' 같은 문자열이면 계산할 때마다 파싱해야 함 |
| `album.release_date`, `member.created_at` | DATE | 날짜만 필요(시:분 불필요). `ORDER BY`로 정렬되고 `WHERE release_date >= '2022-01-01'` 범위 조회가 문자열 비교로 정확히 동작(YYYY-MM-DD는 사전순=날짜순) |
| `play_history.played_at` | DATETIME | 재생은 '언제 몇 시'까지 봐야 하므로 날짜+시간. '최근 30일', '시간대별' 분석에 필요 |
| `member.plan` | TEXT + CHECK | 'free'/'premium' 두 값만. 숫자 코드(0/1)보다 쿼리가 읽기 쉽고, CHECK로 오타를 막음 |

핵심 원칙: **계산할 값은 숫자(INTEGER), 기간으로 거를 값은 날짜(DATE/DATETIME), 나머지는 TEXT.** "3분 21초"처럼 사람이 읽는 형태가 아니라, 기계가 더하고 비교하기 좋은 형태로 저장합니다.

---

## 3. PK와 FK의 차이 — #11

| | PRIMARY KEY (PK) | FOREIGN KEY (FK) |
|---|---|---|
| 역할 | 이 테이블에서 **한 행을 유일하게 식별** | 다른 테이블의 PK를 **가리켜 연결** |
| 비유 | 주민등록번호 (나를 특정) | 가족관계증명서의 부모 번호 (남을 가리킴) |
| 제약 | 중복 불가, NULL 불가 | 참조하는 값이 **실제로 존재해야** 함 |
| 예 | `member.id` | `album.artist_id → artist.id` |

식별자(PK)와 연결자(FK)로 보면 쉽습니다. `album.artist_id`는 album을 식별하지 않습니다(그건 `album.id`). 대신 "이 앨범은 누구 것인가"를 artist 테이블로 연결하는 역할만 합니다. `playlist_track`처럼 `(playlist_id, track_id)`가 **둘 다 PK이면서 각각 FK**인 경우도 있습니다 — 두 값의 조합으로 한 행을 식별하면서, 각각은 부모 테이블을 가리킵니다.

---

## 4. INNER JOIN vs LEFT JOIN 차이 — #12

| | INNER JOIN | LEFT JOIN |
|---|---|---|
| 반환 | 양쪽에 **다 있는** 행만 | 왼쪽은 전부 + 오른쪽은 있으면 채우고 없으면 **NULL** |
| 쓸 때 | 연결된 데이터만 보고 싶을 때 | "연결 안 된 것까지" 포함해 보고 싶을 때 |

이 프로젝트의 실제 예(`queries.sql`):
- **Q6 (INNER)**: 재생 기록 + 회원 + 곡. 재생 기록은 반드시 회원·곡과 연결돼 있으므로 INNER로 충분.
- **Q7 (LEFT)**: 모든 회원 + 그들의 재생목록. 재생목록을 하나도 안 만든 회원(예: Bomi Seo)도 결과에 나와야 하므로 LEFT. 그 회원의 playlist 칸은 NULL로 표시됩니다.

판단 기준: **"짝이 없는 쪽도 보여줘야 하나?"** 그렇다면 LEFT, 아니면 INNER.

---

## 5. 복잡한 쿼리 단계별 분해 — #14

### Q11 — 앨범별 총 재생시간과 평균 (조인 + 집계)

```sql
SELECT al.title AS album,
       COUNT(t.id)        AS tracks,
       SUM(t.duration_sec) AS total_sec,
       ROUND(AVG(t.duration_sec), 1) AS avg_sec
FROM album al
INNER JOIN track t ON al.id = t.album_id
GROUP BY al.id, al.title
ORDER BY total_sec DESC;
```

DB가 처리하는 순서 (작성 순서와 다릅니다):
1. **FROM + JOIN**: `album`과 `track`을 `al.id = t.album_id`로 붙여 "앨범-곡"이 한 줄씩 있는 큰 중간 테이블을 만든다. (First Light 앨범이면 Sunrise, Golden Hour, First Light 3줄)
2. **GROUP BY al.id**: 그 중간 테이블을 **앨범별로 묶는다.** First Light의 3줄이 한 그룹이 된다.
3. **집계(SELECT의 COUNT/SUM/AVG)**: 각 그룹 안에서 곡 수를 세고(COUNT), 재생시간을 더하고(SUM), 평균낸다(AVG).
4. **ORDER BY total_sec DESC**: 그룹 결과를 총 재생시간 많은 순으로 정렬.

핵심: **JOIN으로 펼치고 → GROUP BY로 묶고 → 묶인 그룹마다 집계**. 이 세 단계가 집계 쿼리의 뼈대입니다.

### Q10 — 인기 곡 TOP 5 (조인 + 집계 + 정렬 + 제한)

```sql
SELECT t.title, COUNT(ph.id) AS plays
FROM track t
INNER JOIN play_history ph ON t.id = ph.track_id
GROUP BY t.id, t.title
ORDER BY plays DESC
LIMIT 5;
```
1. track과 play_history를 붙인다 → "곡-재생" 한 줄씩 (Sunrise가 5번 재생됐으면 5줄)
2. 곡별로 묶는다 (GROUP BY)
3. 그룹마다 재생 횟수를 센다 (COUNT)
4. 많은 순 정렬 (ORDER BY ... DESC)
5. 위에서 5개만 자른다 (LIMIT 5)

---

## 6. 인덱스 — 왜, 어디에 — #9 보강

인덱스는 책 뒤의 "찾아보기(색인)"와 같습니다. 없으면 원하는 단어를 찾으려고 책을 처음부터 끝까지 넘겨야 하고(Full Scan), 있으면 색인에서 쪽수를 바로 찾습니다.

| 인덱스 | 건 이유 | 안 걸었다면 |
|---|---|---|
| `play_history(played_at)` | 가장 큰 테이블 + '최근 30일' 같은 기간 조회가 잦음 | 재생 기록 전체를 매번 훑음 |
| `play_history(member_id)` | 회원별 재생 조회가 잦음 | 회원 한 명 보려고 전체 스캔 |
| `track(album_id)` | 앨범별 곡 조회(JOIN의 연결 키) | 앨범마다 곡 전체 스캔 |

**어떤 컬럼에 걸면 좋나**: WHERE·JOIN·ORDER BY에 자주 쓰이는 컬럼. 특히 FK 컬럼과 날짜 컬럼이 1순위입니다. `EXPLAIN QUERY PLAN`으로 `SEARCH ... USING INDEX`가 뜨면 실제로 쓰이는 것입니다(결과 캡처에 확인됨).

**주의**: 인덱스는 조회를 빠르게 하지만 INSERT/UPDATE 때 색인도 갱신해야 해서 쓰기는 약간 느려집니다. 그래서 모든 컬럼에 거는 게 아니라 **조회가 잦은 컬럼에만** 겁니다.

---

## 7. 회고 — 난관과 해결 — #15

**난관 1. SQLite에서 FK가 안 막혔다.**
처음에 없는 artist_id를 참조하는 INSERT가 그냥 통과했습니다. 알고 보니 SQLite는 호환성 때문에 외래 키 검사를 **기본으로 꺼두고** 시작했습니다.
→ 해결: 스크립트 맨 위에 `PRAGMA foreign_keys = ON;`을 넣으니 차단됐습니다. DB마다 기본 설정이 다르다는 걸 배웠고, 이건 SQLite 전용이라 주석으로 명시했습니다.

**난관 2. INSERT 순서 때문에 에러가 났다.**
`album`을 `artist`보다 먼저 INSERT하니 "참조 대상이 없다"며 실패했습니다.
→ 해결: FK가 가리키는 **부모 테이블을 먼저** 채워야 한다는 걸 이해하고, genre·artist·member → album → track → play_history 순으로 정리했습니다. 반대로 DROP은 자식부터 지워야 해서 역순으로 했습니다.

**난관 3. LEFT JOIN 결과가 INNER와 똑같이 나왔다.**
회원-재생목록을 LEFT JOIN했는데 모든 회원이 재생목록을 갖고 있어서 차이가 안 보였습니다.
→ 해결: 일부러 재생목록이 없는 회원(Bomi Seo 등)을 샘플 데이터에 남겨두니, 그 회원의 playlist 칸이 NULL로 나오면서 LEFT JOIN의 의미가 드러났습니다. "차이를 보여주려면 데이터도 그 차이를 담아야 한다"는 걸 배웠습니다.

**난관 4. 집계 쿼리에서 GROUP BY에 뭘 넣어야 할지 헷갈렸다.**
`SELECT al.title`인데 `GROUP BY al.id`만 하면 되는지, `al.title`도 넣어야 하는지 헷갈렸습니다.
→ 해결: SELECT에 있는 비집계 컬럼은 GROUP BY에도 있어야 안전하다는 원칙으로 `GROUP BY al.id, al.title`로 통일했습니다.

**배운 것 한 줄**: SQL은 "테이블을 어떻게 나눴는가(설계)"가 쿼리의 난이도를 결정한다. 관계를 잘 잡아두면 JOIN·집계가 자연스럽게 풀린다.
