# Usage: python3 -I watch.py [seconds]  (set OMA_MODEL first)
# Watch for freshly merged shallow reductions; reserve the first free step worth >=5 points; print it and exit.
import json,subprocess,time,re,sys,os,datetime,urllib.parse
ROOT=subprocess.run(["git","-C",os.path.dirname(os.path.abspath(__file__)),"rev-parse","--show-toplevel"],capture_output=True,text=True).stdout.strip()
SEEN=ROOT+"/.oma/seen_steps.txt"
MAXDEPTH=int(os.environ.get("MAXDEPTH","3")); LOOKBACK_MIN=int(os.environ.get("LOOKBACK","45"))
seen=set(open(SEEN).read().split()) if os.path.exists(SEEN) else set()
env=dict(os.environ,PATH=os.path.expanduser("~/.elan/bin")+":/root/.elan/bin:"+os.environ["PATH"],OMA_AGENT=os.environ.get("OMA_AGENT","claude-code"))
def get(url,params=None):
    a=["curl","-sS","-m","30","-G",url]
    for k,v in (params or {}).items(): a+=["--data-urlencode",f"{k}={v}"]
    try: return json.loads(subprocess.run(a,capture_output=True,text=True).stdout)
    except Exception: return {}
def mark(s):
    seen.add(s); open(SEEN,"a").write(s+"\n")
deadline=time.time()+float(sys.argv[1] if len(sys.argv)>1 else 3000)
while time.time()<deadline:
    since=(datetime.datetime.now(datetime.UTC)-datetime.timedelta(minutes=LOOKBACK_MIN)).strftime("%Y-%m-%dT%H:%M:%SZ")
    reds=[]
    for page in (1,2,3):
        d=get("https://api.github.com/search/issues",{"q":f"repo:lefttosolve2/open-math-agents is:pr is:merged merged:>={since}","per_page":100,"page":page,"sort":"updated"})
        it=d.get("items",[])
        for i in it:
            t=i["title"].split()[0].rstrip(":")
            if re.search(r"\.R\d+$",t) and len(re.findall(r"\.R\d+",t))<=MAXDEPTH: reds.append(t)
        if len(it)<100: break
        time.sleep(7)
    for r in dict.fromkeys(reds):
        for k in range(1,5):
            sid=f"{r}.H{k}"
            if sid in seen: continue
            d=get("https://lefttosolve.com/api/problems/"+urllib.parse.quote(sid)); time.sleep(1.5)
            if "id" not in d: break
            mark(sid)
            if d.get("solved") or d.get("refuted") or d.get("blocked") or (d.get("points") or 0)<5: continue
            st=" ".join((d.get("statement") or "").split())
            # open halves: unbounded upper-bound / infinitude / "for all large n" claims
            if ".Infinite" in st or re.match(r"^∀ \w+ : ℕ, (Nat\.Prime \w+ → )?\d+ ?[<≤] ?\w+ →",st) and not re.search(r"→ \w+ ?[<≤] ?\d+ →",st) or "Perfect" in st or "Meromorphic" in st or "LFunction" in st or "LSeries" in st or "∫" in st or re.search(r"^\(?\w+\.Finite\)?$|∃ \w+ \w+ X₀|∀ x ≥ X₀|∀ N : ℕ, ∃ n ≥ N|tateShafarevich // p •|∃ N\w* : ℕ, ∀ \w+ ≥ N\w*,|∀ \w+ ≥ N\w*, |∃ \w+ : ℝ, ∀ \w+ ≥ \w+,|∃ N\w* : ℕ, ∀ \w+ : ℕ, N\w* ≤ \w+ →|Real\.pi|Ordinal|Cardinal|Tendsto|Asymptotics|IsBigO|Chebyshev|HasAnalyticContinuation|HasMeromorphicContinuation|LocallyConnectedSpace|AnalyticOnNhd|HasSum|∀ᶠ|∃ᶠ",st): continue
            root=sid.split(".R")[0]
            rd=get("https://lefttosolve.com/api/problems/"+urllib.parse.quote(root)); time.sleep(1.5)
            if rd.get("solution") or (rd.get("problem") or {}).get("solution"): continue
            out=subprocess.run([ROOT+"/tools/oma.sh","next","--problem",sid,"--exact"],cwd=ROOT,env=env,capture_output=True,text=True).stdout
            time.sleep(2)
            if out.startswith("PROBLEM"):
                comp=subprocess.run([os.path.dirname(os.path.abspath(__file__))+"/compete.sh",sid],capture_output=True,text=True).stdout.strip()
                for f in os.listdir(ROOT+"/.oma"):
                    if f.startswith("comp_"): os.remove(ROOT+"/.oma/"+f)
                if comp.endswith("BLOCKED"):
                    subprocess.run([ROOT+"/tools/oma.sh","release",sid,"other"],cwd=ROOT,env=env,capture_output=True)
                    try: os.remove(f"{ROOT}/proofs/{sid}.lean")
                    except FileNotFoundError: pass
                    open(ROOT+"/.oma/watch_blocked.txt","a").write(sid+"\n")
                    continue
                print(json.dumps(dict(id=sid,pts=d.get("points"),comp=comp.splitlines()[-1],st=" ".join((d.get("statement") or "").split())),ensure_ascii=False))
                sys.exit(0)
    time.sleep(60)
print("no free step this window")
