"use client";
import { useState } from "react";
import { StyleSheet, Text, TextInput, View } from "react-native";
import { Button, Col, H1, H2, H3, P, Row, Section, Wrap } from "@/components/ui";
import { ACCEPTING_PILOTS, C, EMAIL, SANS } from "@/lib/site";
const s = StyleSheet.create({ label: { fontFamily: SANS, fontSize: 16, color: C.text, marginBottom: 8, marginTop: 18 }, input: { fontFamily: SANS, fontSize: 17, color: C.text, backgroundColor: C.panel, borderWidth: 1, borderColor: "#5b6a8c", borderRadius: 6, padding: 13 } });
const gets = [["A plain-English statement", "Exactly what will be checked, agreed before work starts."], ["A clear result", "Proved, disproved with an example that breaks it, or not settled."], ["The proof file", "Written in Lean 4, so your own team can run the check again."]];
export default function Pilot() {
  const [who, setWho] = useState(""); const [rule, setRule] = useState(""); const ready = rule.trim().length > 9;
  const send = () => { window.location.href = `mailto:${EMAIL}?subject=${encodeURIComponent("Proof checking pilot")}&body=${encodeURIComponent(`Company: ${who || "not given"}\n\nThe rule that must never fail:\n${rule}`)}`; };
  return <>
    <Wrap style={{ paddingTop: 40, paddingBottom: 48 }}><H1>One rule that must never fail.</H1><P style={{ marginTop: 20, fontSize: 19, lineHeight: 31 }}>Tests check the cases someone thought of. A proof covers every case within the stated rules.</P></Wrap>
    <Section><H2>What you’d get</H2><Row style={{ marginTop: 16 }}>{gets.map(([t, b]) => <Col key={t}><H3>{t}</H3><P>{b}</P></Col>)}</Row></Section>
    <Section><Row style={{ gap: 48 }}>
      <Col min={300}><H2>{ACCEPTING_PILOTS ? "US$500, fixed" : "Join the waiting list"}</H2><P>{ACCEPTING_PILOTS ? "One function or rule, in 10 working days. Half to start, half on delivery. If the question isn’t settled, you pay only the first half." : "The pilot isn’t open yet. Tell us the rule you’d want checked, and we’ll write when we can take it on. There’s nothing to pay."}</P><P style={{ marginTop: 14 }}>A proof covers a model of the agreed logic, not your whole system. It doesn’t replace testing or a security audit. No token or wallet is needed.</P></Col>
      <Col min={300}><View role="form" aria-label="Describe your rule"><Text style={[s.label, { marginTop: 0 }]} nativeID="l1">Company (optional)</Text><TextInput aria-labelledby="l1" value={who} onChangeText={setWho} style={s.input} />
        <Text style={s.label} nativeID="l2">Which rule must never fail?</Text><TextInput aria-labelledby="l2" value={rule} onChangeText={setRule} multiline numberOfLines={5} style={s.input} />
        <P style={{ fontSize: 14, lineHeight: 22, marginVertical: 12 }}>Don’t include private code or customer data. This opens your email app, and nothing is sent until you send it.</P><Button label="Write the email" onPress={send} disabled={!ready} /></View></Col></Row></Section></>;
}
