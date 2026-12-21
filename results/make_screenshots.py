import sqlite3
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager

# Korean font: try to find one; fall back fine since most labels are ascii/sql
for fp in ["/usr/share/fonts/truetype/nanum/NanumGothic.ttf",
           "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"]:
    try:
        font_manager.fontManager.addfont(fp); 
        matplotlib.rcParams["font.family"] = font_manager.FontProperties(fname=fp).get_name()
        break
    except Exception: pass
matplotlib.rcParams["axes.unicode_minus"] = False

con = sqlite3.connect(":memory:"); con.execute("PRAGMA foreign_keys=ON")
for fn in ("schema.sql","sample_data.sql"):
    con.executescript(open(fn,encoding="utf-8").read())

def shot(title, sql, filename):
    cur = con.execute(sql)
    cols = [d[0] for d in cur.description]
    rows = [["NULL" if v is None else str(v) for v in r] for r in cur.fetchall()]
    n = len(rows)
    fig_h = 0.45 * (n + 2) + 1.0
    fig, ax = plt.subplots(figsize=(9, fig_h))
    ax.axis("off")
    ax.set_title(title, fontsize=12, fontweight="bold", loc="left", pad=14)
    tbl = ax.table(cellText=rows, colLabels=cols, loc="upper left", cellLoc="left", colLoc="left")
    tbl.auto_set_font_size(False); tbl.set_fontsize(10); tbl.scale(1, 1.4)
    for (r, c), cell in tbl.get_cells().items() if hasattr(tbl,'get_cells') else tbl.get_celld().items():
        cell.set_edgecolor("#cccccc")
        if r == 0:
            cell.set_facecolor("#4f46e5"); cell.set_text_props(color="white", fontweight="bold")
        elif r % 2 == 0:
            cell.set_facecolor("#f3f4f6")
    tbl.auto_set_column_width(col=list(range(len(cols))))
    fig.text(0.01, 0.01, f"SQLite · {n} rows", fontsize=8, color="#666")
    plt.savefig(f"results/screenshots/{filename}", dpi=130, bbox_inches="tight")
    plt.close()
    print("saved", filename, f"({n} rows)")

shot("Q1. premium 회원 조회 (WHERE + ORDER BY)",
     "SELECT id,name,email,created_at FROM member WHERE plan='premium' ORDER BY created_at", "q01_premium_members.png")
shot("Q5. 곡-앨범-아티스트 (INNER JOIN 2개)",
     "SELECT t.title AS track, al.title AS album, ar.name AS artist FROM track t JOIN album al ON t.album_id=al.id JOIN artist ar ON al.artist_id=ar.id ORDER BY ar.name LIMIT 12", "q05_inner_join.png")
shot("Q7. 회원별 재생목록 (LEFT JOIN · NULL 포함)",
     "SELECT m.name AS member, p.name AS playlist FROM member m LEFT JOIN playlist p ON m.id=p.member_id ORDER BY m.name", "q07_left_join.png")
shot("Q10. 인기 곡 TOP 5 (COUNT + GROUP BY)",
     "SELECT t.title AS track, COUNT(ph.id) AS plays FROM track t JOIN play_history ph ON t.id=ph.track_id GROUP BY t.id ORDER BY plays DESC LIMIT 5", "q10_top_tracks.png")
shot("Q11. 앨범별 재생시간 (SUM·AVG + GROUP BY)",
     "SELECT al.title AS album, COUNT(t.id) AS tracks, SUM(t.duration_sec) AS total_sec, ROUND(AVG(t.duration_sec),1) AS avg_sec FROM album al JOIN track t ON al.id=t.album_id GROUP BY al.id ORDER BY total_sec DESC", "q11_album_duration.png")
shot("Q13. 재생 안 된 곡 (서브쿼리 NOT IN)",
     "SELECT id,title FROM track WHERE id NOT IN (SELECT DISTINCT track_id FROM play_history) ORDER BY id", "q13_subquery.png")
