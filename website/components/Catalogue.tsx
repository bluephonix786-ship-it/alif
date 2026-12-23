"use client";
import { useEffect, useMemo, useState } from "react";
import { Text, TextInput, View } from "react-native";
import { C, SANS } from "@/lib/site";
import { A, Button, Mono, P } from "./ui";
type Row = [name: string, field: string, source: string, path: string, open: number];
type Data = { commit: string; date: string; statements: number; problems: Row[] };
const REPO = "https://github.com/google-deepmind/formal-conjectures";
const STEP = 30;
export function Catalogue() {
  const [data, setData] = useState<Data | null>(null); const [failed, setFailed] = useState(false);
  const [q, setQ] = useState(""); const [field, setField] = useState("All"); const [shown, setShown] = useState(STEP);
  useEffect(() => { fetch("/data/open-problems.json").then((r) => { if (!r.ok) throw 0; return r.json(); }).then(setData).catch(() => setFailed(true)); }, []);
  const fields = useMemo(() => { const m = new Map<string, number>(); data?.problems.forEach((r) => m.set(r[1], (m.get(r[1]) ?? 0) + 1)); return [["All", data?.problems.length ?? 0] as [string, number], ...[...m].sort((a, b) => b[1] - a[1])]; }, [data]);
  const hits = useMemo(() => { const w = q.toLowerCase().trim().split(/\s+/); return (data?.problems ?? []).filter((r) => (field === "All" || r[1] === field) && w.every((x) => `${r[0]} ${r[2]}`.toLowerCase().includes(x))); }, [data, q, field]);
  if (failed) return <P>The problem list didn’t load. Refresh the page, or read it at <A href={REPO}>Formal Conjectures</A>.</P>;
  if (!data) return <P>Loading the problem list</P>;
  return <View>
    <P style={{ marginBottom: 20 }}>{data.problems.length.toLocaleString("en-US")} problems with {data.statements.toLocaleString("en-US")} statements marked open, each already written in Lean. From <A href={REPO}>Formal Conjectures</A>, a public library that isn’t connected with ALIF. Updated {data.date}. No ALIF reward is offered for these today.</P>
    <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 14, marginBottom: 16 }}>
      <View style={{ flexGrow: 1, flexBasis: 280 }}><Text nativeID="lq" style={{ fontFamily: SANS, color: C.text, marginBottom: 7 }}>Search problems</Text><TextInput aria-labelledby="lq" value={q} onChangeText={(t) => { setQ(t); setShown(STEP); }} style={{ fontFamily: SANS, fontSize: 17, color: C.text, backgroundColor: C.panel, borderWidth: 1, borderColor: "#5b6a8c", borderRadius: 6, padding: 12 }} /></View>
      <View style={{ flexGrow: 1, flexBasis: 220 }}><label htmlFor="field" style={{ fontFamily: SANS, color: C.text, marginBottom: 7, fontSize: 14 }}>Field</label><select id="field" value={field} onChange={(e) => { setField(e.target.value); setShown(STEP); }} style={{ font: `17px ${SANS}`, color: C.text, background: C.panel, border: "1px solid #5b6a8c", borderRadius: 6, padding: 12, height: 48 }}>{fields.map(([f, n]) => <option key={f} value={f}>{`${f} (${n})`}</option>)}</select></View>
    </View>
    <Mono style={{ fontSize: 14, color: C.soft, marginBottom: 10 }} >{hits.length ? `${hits.length.toLocaleString("en-US")} found` : "Nothing matches. Try a shorter word."}</Mono>
    {hits.slice(0, shown).map((r) => <View key={r[3]} style={{ borderTopWidth: 1, borderColor: C.line, paddingVertical: 13, flexDirection: "row", flexWrap: "wrap", columnGap: 24, justifyContent: "space-between" }}><Text style={{ fontFamily: SANS, fontSize: 17, lineHeight: 26, flexShrink: 1, flexBasis: 420, flexGrow: 1 }}><A href={`${REPO}/blob/${data.commit}/${r[3].split("/").map(encodeURIComponent).join("/")}`}>{r[0]}</A></Text><P style={{ fontSize: 15, lineHeight: 26 }}>{`${r[1]}, ${r[2]}`}</P></View>)}
    {hits.length > shown && <View style={{ marginTop: 18 }}><Button ghost label="Show more" onPress={() => setShown(shown + 60)} /></View>}
  </View>;
}
