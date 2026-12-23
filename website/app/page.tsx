"use client";
import { View } from "react-native";
import { GoldenFigure } from "@/components/GoldenFigure";
import { Live } from "@/components/Live";
import { Button, Col, H1, H2, H3, P, Row, Section, Wrap } from "@/components/ui";
const parts = [
  ["Mining", "Computers race to solve logic puzzles that are hard to solve and quick to check. The contract checks every answer itself, then pays the miner. Rewards grow to 15 test ALIF over the first two weeks."],
  ["Science bounties", "More than 1,400 open mathematics problems in one searchable list, plus the big questions of space and time. Half of all ALIF is kept for solvers. No reward is open yet, and each one will need a peer-reviewed paper and confirmation from independent university experts."],
  ["Proof checking", "A planned service for teams with one rule that must never fail. A proof covers every case within the stated rules."],
];
export default function Home() {
  return <>
    <Wrap style={{ paddingTop: 44, paddingBottom: 72 }}><Row style={{ alignItems: "center", gap: 48 }}>
      <Col min={340} grow={1.618}><H1>Don’t trust the answer. Check the proof.</H1>
        <P style={{ marginTop: 22, marginBottom: 30, fontSize: 19, lineHeight: 31 }}>ALIF is a test network built around problems that are hard to solve and easy to verify.</P>
        <Row style={{ gap: 14 }}><Button label="Start mining" href="/mine/#start" /><Button ghost label="See the science" href="/science/" /></Row></Col>
      <Col min={300} grow={1}><GoldenFigure /></Col></Row></Wrap>
    <Section><H2>On the test network now</H2><View style={{ height: 14 }} /><Live /></Section>
    <Section><H2>Three uses for one idea</H2><Row style={{ marginTop: 18 }}>{parts.map(([t, b]) => <Col key={t}><H3>{t}</H3><P>{b}</P></Col>)}</Row></Section>
    <Section><H2>Reasoning from the Creator</H2><P style={{ marginBottom: 22 }}>Classical arguments about Allah as the Creator, independent of time and space, written so a computer can check every step.</P><Button ghost label="Read the arguments" href="/creator/" /></Section>
    <Section><H2>Where ALIF stands today</H2><P>ALIF is an early project on a test network. The contracts pass our tests, and an independent audit comes before launch. The team runs the main server and holds all five control keys today. At launch, five separate people must hold them. The customer checking service is still to be built.</P></Section>
  </>;
}
