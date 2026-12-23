#!/usr/bin/env python3
"""Rebuild public/data/open-problems.json from a clone of google-deepmind/formal-conjectures.
Usage: python3 build_catalogue.py PATH_TO_CLONE"""
import collections, json, os, re, subprocess, sys
R = sys.argv[1]; H = subprocess.check_output(["git", "-C", R, "log", "-1", "--format=%H %cs"], text=True).split()
F = {3:"Logic",5:"Combinatorics",6:"Algebra",8:"Algebra",11:"Number theory",12:"Algebra",13:"Algebra",14:"Algebraic geometry",15:"Algebra",16:"Algebra",17:"Algebra",18:"Algebra",19:"Algebra",20:"Group theory",22:"Group theory",26:"Analysis",28:"Analysis",30:"Analysis",31:"Analysis",32:"Analysis",33:"Analysis",34:"Analysis",35:"Analysis",37:"Dynamics",39:"Analysis",40:"Analysis",41:"Analysis",42:"Analysis",43:"Analysis",46:"Analysis",47:"Analysis",49:"Analysis",51:"Geometry",52:"Geometry",53:"Geometry",54:"Topology",55:"Topology",57:"Topology",58:"Topology",60:"Probability",62:"Probability",65:"Computing",68:"Computing",70:"Physics",76:"Physics",80:"Physics",81:"Physics",82:"Physics",83:"Physics",85:"Physics",90:"Computing",91:"Computing",94:"Computing"}
C = {"ErdosProblems":"Erdős Problems","OEIS":"OEIS","Wikipedia":"Wikipedia","Arxiv":"Research papers","Paper":"Research papers","Kourovka":"Kourovka Notebook","GreensOpenProblems":"Green’s 100 problems","WrittenOnTheWallII":"Written on the Wall II","Books":"Books","Mathoverflow":"MathOverflow","OpenQuantumProblems":"Open quantum problems","OptimizationConstants":"Optimisation constants","Millennium":"Millennium problems","LittProblems":"Litt’s problems","HilbertProblems":"Hilbert’s problems"}
SKIP = {"FormalConjectures/Millennium/RiemannHypothesis.lean", "FormalConjectures/Millennium/NavierStokes.lean"}  # shown as claimed, under review
out, total = [], 0
for d, _, fs in os.walk(os.path.join(R, "FormalConjectures")):
    for f in fs:
        p = os.path.relpath(os.path.join(d, f), R)
        if not f.endswith(".lean") or p in SKIP: continue
        t = open(os.path.join(R, p), encoding="utf-8").read()
        tags = re.findall(r"@\[category research open([^\]]*)", t)
        if not tags: continue
        m = re.search(r"/-!\s*#\s*(.+)", t); name = m[1].strip() if m else "Erdős Problem " + f[:-5]
        name = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", name); name = re.sub(r"\\(?:mathbb|mathrm|text|operatorname)\{([^}]*)\}", r"\1", name)
        name = re.sub(r"[$*`]", "", name).strip().rstrip(".")
        name = re.sub(r"\\pmod\{?([^}\s]*)\}?", r"(mod \1)", name); name = re.sub(r"\\frac \{?(\d+)\}? \{?(\d+)\}?", r"\1/\2", name)
        for a, b in (("phi","φ"),("pi","π"),("tau","τ"),("sum","Σ"),("cdot","·"),("equiv","≡"),("pm","±"),("leq","≤"),("le","≤"),("geq","≥"),("ge","≥"),("times","×"),("infty","∞"),("ldots","…"),("dots","…"),("sigma","σ"),("alpha","α"),("beta","β"),("ell","ℓ"),("sqrt","√"),("in","∈")): name = re.sub(r"\\" + a + r"(?![A-Za-z])", b, name)
        name = name.replace("\\", "").replace("--", "–")
        codes = [int(x) for a in tags for x in re.findall(r"\d+", (re.search(r"AMS ([\d ]+)", a) or ["", ""])[1])]
        fld = "Physics" if any(F.get(c) == "Physics" for c in codes) else (F.get(collections.Counter(codes).most_common(1)[0][0], "Other") if codes else "Other")
        out.append([name, fld, C.get(p.split("/")[1], "Other"), p, len(tags)]); total += len(tags)
nat = lambda r: [int(x) if x.isdigit() else x.lower() for x in re.split(r"(\d+)", r[0])]
out.sort(key=lambda r: (0 if r[2] in ("Millennium problems", "Wikipedia") else 1, [str(x).zfill(9) for x in nat(r)]))
json.dump({"commit": H[0], "date": H[1], "statements": total, "problems": out}, open("public/data/open-problems.json", "w"), ensure_ascii=False, separators=(",", ":"))
print(len(out), "problems,", total, "open statements", H[1])
