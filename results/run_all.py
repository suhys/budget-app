import sqlite3, re, sys, io

con = sqlite3.connect(":memory:")
con.execute("PRAGMA foreign_keys = ON")

# 1) build schema + data
for fn in ("schema.sql", "sample_data.sql"):
    con.executescript(open(fn, encoding="utf-8").read())

def table(cur):
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    widths = [len(c) for c in cols]
    for r in rows:
        for i, v in enumerate(r):
            widths[i] = max(widths[i], len(str(v)))
    line = "+".join("-"*(w+2) for w in widths)
    out = [line]
    out.append("| " + " | ".join(c.ljust(widths[i]) for i,c in enumerate(cols)) + " |")
    out.append(line)
    for r in rows:
        out.append("| " + " | ".join(str(v).ljust(widths[i]) for i,v in enumerate(r)) + " |")
    out.append(line)
    out.append(f"({len(rows)} rows)")
    return "\n".join(out)

# row counts
print("=== 테이블별 행 수 ===")
for t in ["genre","artist","member","album","track","playlist","playlist_track","play_history"]:
    n = con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
    print(f"{t:16} {n:3} rows")

# FK enforcement proof
print("\n=== FK 동작 확인 (없는 artist_id=999 참조 시도) ===")
try:
    con.execute("INSERT INTO album(id,title,artist_id) VALUES (99,'bad',999)")
    print("ERROR: 막히지 않음(문제)")
except sqlite3.IntegrityError as e:
    print("정상 차단:", e)

# UNIQUE proof
print("\n=== UNIQUE 동작 확인 (중복 email 시도) ===")
try:
    con.execute("INSERT INTO member(id,email,name) VALUES (99,'yuseung@example.com','dup')")
    print("ERROR: 막히지 않음(문제)")
except sqlite3.IntegrityError as e:
    print("정상 차단:", e)
con.rollback()
