import sqlite3, re
con=sqlite3.connect(":memory:"); con.execute("PRAGMA foreign_keys=ON")
for fn in ("schema.sql","sample_data.sql"): con.executescript(open(fn,encoding="utf-8").read())
def fmt(c):
    cols=[d[0] for d in c.description]; rows=c.fetchall()
    w=[len(x) for x in cols]
    for r in rows:
        for i,v in enumerate(r): w[i]=max(w[i],len(str(v)))
    ln="+"+"+".join("-"*(x+2) for x in w)+"+"
    o=[ln,"| "+" | ".join(x.ljust(w[i]) for i,x in enumerate(cols))+" |",ln]
    for r in rows: o.append("| "+" | ".join(str(v).ljust(w[i]) for i,v in enumerate(r))+" |")
    return "\n".join(o+[ln,f"({len(rows)} rows)"])
text=open("bonus.sql",encoding="utf-8").read()
stmts=[s.strip() for s in text.split(";") if s.strip() and not all(l.strip().startswith("--") for l in s.strip().splitlines())]
out=["="*60," 보너스 과제 실행 결과","="*60]
# FK break demo
out+=["\n[보너스 2] FK 깨뜨리기 실제 실행:"]
try:
    con.execute("INSERT INTO album(id,title,artist_id) VALUES (999,'Ghost Album',12345)")
except sqlite3.IntegrityError as e:
    out.append("  차단됨 → "+str(e))
for s in stmts:
    sel="\n".join(l for l in s.splitlines() if not l.strip().startswith("--")).strip()
    if not sel.upper().startswith("SELECT"): continue
    out+=["\n[SQL]\n"+sel+";","[결과]",fmt(con.execute(sel))]
open("results/bonus_results.txt","w",encoding="utf-8").write("\n".join(out))
print("bonus captured")
