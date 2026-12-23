"use client";
import { C } from "@/lib/site";
/** The logo's construction: golden rectangle, its squares, and the spiral they produce. */
const PHI = (1 + Math.sqrt(5)) / 2, S = 260, W = S * PHI, X = 8, Y = 60;
const f = (n: number) => n.toFixed(2);
const squares: { x: number; y: number; r: number }[] = []; let d = `M${f(X)} ${f(Y + S)}`;
{ let x = X, y = Y, w = W, h = S, r = S;
  for (let i = 0; i < 8; i++) { let e: [number, number]; const k = i % 4;
    if (k === 0) { squares.push({ x, y, r }); e = [x + r, y]; x += r; w -= r; }
    else if (k === 1) { squares.push({ x, y, r }); e = [x + w, y + r]; y += r; h -= r; }
    else if (k === 2) { squares.push({ x: x + w - r, y, r }); e = [x + w - r, y + h]; w -= r; }
    else { squares.push({ x, y: y + h - r, r }); e = [x, y + h - r]; h -= r; }
    d += ` A${f(r)} ${f(r)} 0 0 1 ${f(e[0])} ${f(e[1])}`; r /= PHI; } }
export function GoldenFigure() {
  const ax = X + S, bw = S / PHI ** 3.4;
  return <svg viewBox={`0 0 ${f(W + 16)} ${S + 120}`} role="img" aria-label="A golden rectangle divided into squares, with a spiral through them and a golden letter alif at the dividing line" style={{ width: "100%", height: "auto", display: "block" }}>
    <g fill="none" stroke={C.line} strokeWidth="1.5">{squares.map((q, i) => <rect key={i} x={f(q.x)} y={f(q.y)} width={f(q.r)} height={f(q.r)} />)}</g>
    <path d={`M${f(ax - bw / 2)} ${Y - 26} L${f(ax + bw / 2)} ${Y - 48} V${Y + S + 26} L${f(ax - bw / 2)} ${Y + S + 48} Z`} fill={C.gold} />
    <path className="draw" pathLength={1} d={d} fill="none" stroke={C.bg} strokeWidth="18" /><path className="draw" pathLength={1} d={d} fill="none" stroke={C.teal} strokeWidth="7" strokeLinecap="round" />
    <circle cx={X + 2} cy={Y + S} r="9" fill={C.teal} />
  </svg>;
}
