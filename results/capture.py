import sqlite3, re

con = sqlite3.connect(":memory:")
con.execute("PRAGMA foreign_keys = ON")
for fn in ("schema.sql","sample_data.sql"):
    con.executescript(open(fn,encoding="utf-8").read())

def fmt(cur):
    cols=[d[0] for d in cur.description] if cur.description else []
    rows=cur.fetchall()
    if not cols: return "(no result set)"
    w=[len(c) for c in cols]
    for r in rows:
        for i,v in enumerate(r): w[i]=max(w[i],len(str(v)))
    line="+"+"+".join("-"*(x+2) for x in w)+"+"
    o=[line,"| "+" | ".join(c.ljust(w[i]) for i,c in enumerate(cols))+" |",line]
    for r in rows: o.append("| "+" | ".join(str(v).ljust(w[i]) for i,v in enumerate(r))+" |")
    o.append(line+f"\n({len(rows)} rows)")
    return "\n".join(o)

text=open("queries.sql",encoding="utf-8").read()
blocks=[p for p in re.split(r'\n(?=-- Q\d+\.)', text) if re.match(r'-- Q\d+\.',p.strip())]

out=["="*70," 음악 스트리밍 DB - 쿼리 16개 실행 결과"," DB: SQLite 3","="*70]
for b in blocks:
    lines=b.strip().splitlines()
    desc=lines[0]
    body="\n".join(l for l in lines[1:] if not l.strip().startswith("--"))
    stmts=[s.strip() for s in body.split(";") if s.strip()]
    out+=["\n"+"-"*70,desc,"-"*70]
    for sql in stmts:
        out.append("[SQL]\n"+sql+";")
        out.append("[결과]")
        try:
            up=sql.upper()
            if up.startswith(("UPDATE","DELETE")):
                cur=con.execute(sql); con.commit()
                out.append(f"{cur.rowcount} row(s) affected.")
                if "member" in sql:
                    out.append("확인: "+str(con.execute("SELECT id,name,plan FROM member WHERE id=2").fetchone()))
                if "play_history" in sql:
                    out.append("확인: 남은 play_history = "+str(con.execute("SELECT COUNT(*) FROM play_history").fetchone()[0])+"행")
            elif up.startswith("EXPLAIN"):
                for row in con.execute(sql).fetchall():
                    out.append("  "+" | ".join(str(x) for x in row))
                out.append("→ detail에 'USING INDEX idx_play_history_played_at'가 보이면 인덱스가 쓰인 것")
            else:
                out.append(fmt(con.execute(sql)))
        except Exception as e:
            out.append("ERROR: "+str(e))
open("results/query_results.txt","w",encoding="utf-8").write("\n".join(out))
print("OK, lines:",len(out))
