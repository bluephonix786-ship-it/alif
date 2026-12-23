"use client";
import { View } from "react-native";
import { Live, Miners } from "@/components/Live";
import { A, H1, H2, H3, Mono, P, Section, Wrap } from "@/components/ui";
import { ADDR, C, GITHUB, SCAN, SOURCE } from "@/lib/site";
const rows = [
  ["Token", ADDR.token, "At most 21,000,000 ALIF can ever be created. No transfer tax, pause switch, blacklist or administrator minting."],
  ["Mining", ADDR.mining, "Can create at most 6,300,000. Checks every answer and adjusts the difficulty after each epoch."],
  ["Solver rewards", ADDR.solver, "Can create at most 10,500,000. Pays only for published, confirmed solutions, after 30 days of public review."],
  ["Project vault", ADDR.projectVault, "Holds 2,100,000. Nothing unlocks for 90 days, then it unlocks evenly until day 730."],
  ["Founder vault", ADDR.founderVault, "Holds 2,100,000 on the same schedule."],
  ["Multisig", ADDR.safe, "Three of five keys must agree. The team holds all five on the test network."],
];
export default function Network() {
  return <>
    <Wrap style={{ paddingTop: 40, paddingBottom: 48 }}><H1>Every number, straight from the chain.</H1></Wrap>
    <Section><Live /></Section>
    <Section><H2>Latest solved epochs</H2><View style={{ height: 10 }} /><Miners /></Section>
    <Section><H2>Public contracts</H2><P style={{ marginBottom: 18 }}>These are on BNB Smart Chain testnet, chain ID 97. The published source of the token, mining, rewards and vault contracts matches the code on the chain exactly. <A href={GITHUB}>See the whole project on GitHub</A>.</P>
      {rows.map(([n, a, d]) => <View key={a} style={{ borderTopWidth: 1, borderColor: C.line, paddingVertical: 18 }}><H3>{n}</H3><Mono style={{ fontSize: 14, lineHeight: 24, ...({ overflowWrap: "anywhere" } as object) }}><A href={SCAN + a}>{a}</A></Mono><P style={{ marginTop: 4 }}>{d}{a === ADDR.safe ? null : <> <A href={SOURCE + a}>Read its code</A>.</>}</P></View>)}</Section></>;
}
