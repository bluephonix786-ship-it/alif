"use client";
import { useState } from "react";
import { Pressable, View } from "react-native";
import { Catalogue } from "@/components/Catalogue";
import { Button, H1, H2, H3, Mono, P, Section, Wrap } from "@/components/ui";
import { C, EMAIL } from "@/lib/site";
import { claimed, openPhysics, provable, time, type Problem } from "@/lib/problems";
const groups: { key: string; label: string; intro: string; items?: Problem[]; color: string }[] = [
  { key: "math", label: "Open mathematics", color: C.teal, intro: "" },
  { key: "time", label: "Space and time", color: C.gold, items: time, intro: "Physicists and philosophers still argue about these. Some parts can be turned into theorems. Most need new observations or new ideas." },
  { key: "physics", label: "Open physics", color: C.teal, items: openPhysics, intro: "A proof can show that a theory is consistent. It can’t show that nature works that way. These need experiments and observations, so ALIF can’t settle them." },
  { key: "provable", label: "Relativity and the sky", color: C.gold, items: provable, intro: "Known results that can be written as theorems, and the planned first bounties. Some may already exist in public proof libraries, so each will be checked before a reward is offered." },
  { key: "claimed", label: "Claimed, under review", color: C.gold, items: claimed, intro: "A computer check is strong evidence, but experts still confirm that the formal statement means what it should." },
];
const rules = [
  ["Published paper", "The complete proof appears in a recognised peer-reviewed journal in that field."],
  ["University confirmation", "At least two qualified experts, from two different research universities of the standing of Cambridge or Oxford, confirm in signed statements on their universities’ own websites that the proof is correct. They can’t be authors or have ties to the solver or ALIF."],
  ["Exact match", "The paper settles the problem exactly as ALIF published it."],
  ["Public approval", "Three of five signers propose the payment, and the paper and expert statements are recorded on the chain. Everyone then has 30 days to object before it can be paid."],
];
export default function Science() {
  const [key, setKey] = useState("math");
  const g = groups.find((x) => x.key === key)!;
  return <>
    <Wrap style={{ paddingTop: 40, paddingBottom: 48 }}><H1>Known, unproven, and unknown.</H1><P style={{ marginTop: 20, fontSize: 19, lineHeight: 31 }}>Some questions need a proof. Others need a telescope. This page keeps them apart, and links to the source where there is one.</P></Wrap>
    <Section>
      <View role="tablist" aria-label="Problem groups" style={{ flexDirection: "row", flexWrap: "wrap", gap: 10, marginBottom: 28 }}>
        {groups.map((x) => { const on = x.key === key; return <Pressable key={x.key} role="tab" nativeID={`tab-${x.key}`} aria-selected={on} aria-controls="problem-list" onPress={() => setKey(x.key)} style={{ borderWidth: 1, borderColor: on ? x.color : C.line, backgroundColor: on ? x.color : "transparent", borderRadius: 6, paddingVertical: 11, paddingHorizontal: 16 }}><Mono style={{ color: on ? "#0b1122" : C.soft }}>{x.items ? `${x.label} (${x.items.length})` : x.label}</Mono></Pressable>; })}
      </View>
      <View role="tabpanel" nativeID="problem-list" aria-labelledby={`tab-${key}`}>
        {!g.items ? <Catalogue /> : <><P style={{ marginBottom: 14 }}>{g.intro}</P>
        {g.items.map((p) => <View key={p.name} style={{ flexDirection: "row", flexWrap: "wrap", columnGap: 32, borderTopWidth: 1, borderColor: C.line, paddingVertical: 18 }}><H3 style={{ width: 300, color: g.color }}>{p.name}</H3><P style={{ flexGrow: 1, flexShrink: 1, flexBasis: 320 }}>{p.ask}</P></View>)}</>}
      </View>
      <P style={{ fontSize: 14, lineHeight: 22, marginTop: 20 }}>Mining uses its own endless supply of puzzles, not these problems.</P>
    </Section>
    <Section id="rewards"><H2>No paper, no reward</H2><P>ALIF doesn’t judge proofs itself. Research universities have the specialists, and often the supercomputers, that a hard result needs, and journals put new results through peer review. ALIF relies on their published judgement.</P><P style={{ marginTop: 14 }}>The reward contract is live on the test network, but no problem has been opened for rewards yet. When one is, a solver is paid only when every condition is met.</P>
      <View style={{ marginTop: 20 }}>{rules.map(([t, b]) => <View key={t} style={{ flexDirection: "row", flexWrap: "wrap", columnGap: 32, borderTopWidth: 1, borderColor: C.line, paddingVertical: 18 }}><H3 style={{ width: 300, color: C.gold }}>{t}</H3><P style={{ flexGrow: 1, flexShrink: 1, flexBasis: 320 }}>{b}</P></View>)}</View>
      <P style={{ marginTop: 12 }}>A claim, a preprint or a computer check alone does not qualify, although a computer-checked proof is welcome as extra evidence. Cambridge and Oxford are named only as examples of the standard. Neither has agreed to review work for ALIF or endorses it.</P><View style={{ height: 22 }} /><Button label="Tell us about a published solution" href={`mailto:${EMAIL}?subject=Published%20solution`} /></Section></>;
}
