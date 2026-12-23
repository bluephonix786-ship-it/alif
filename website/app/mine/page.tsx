"use client";
import { View } from "react-native";
import { A, Button, Col, H1, H2, H3, Mono, P, Row, Section, Wrap } from "@/components/ui";
import { opening } from "@/components/Live";
import { C, EMAIL, FAUCET, GITHUB } from "@/lib/site";
import { CONSTELLATIONS, skyName, skyRound } from "@/lib/constellations";
import { useNetwork } from "@/lib/useNetwork";
const why = [["Claim a constellation", "Each epoch is named after one of the 88 constellations. Solve it, and your address stays on that epoch in the public record."], ["Start with everyone else", "Rewards begin close to zero and grow to 15 test ALIF over the first 2,016 epochs, about two weeks. Nobody can prepare a puzzle in advance."], ["Test a new idea", "The puzzle mixes logic, parity and hashing. Build a faster solver and the network will notice, because the difficulty adjusts after every epoch."]];
const CMD = "curl -fLO https://alif.avyron.cloud/mine/alif-miner.zip && unzip -oq alif-miner.zip && bash alif-miner/start.sh --pay-to YOUR_ADDRESS";
const DOCKER = "docker run -d --name alif-miner --restart unless-stopped -v alif-wallet:/data ghcr.io/bluephonix786-ship-it/alif-miner --pay-to YOUR_ADDRESS && docker logs -f alif-miner";
const Code = ({ children }: { children: string }) => <View style={{ marginVertical: 18, borderWidth: 1, borderColor: C.line, backgroundColor: C.panel, borderRadius: 6, padding: 18 }}><Mono style={{ fontSize: 14, lineHeight: 24, ...({ overflowWrap: "anywhere", userSelect: "all" } as object) }}>{children}</Mono></View>;
const steps = [["Your address", "Rewards go to the address you type. Its private key never needs to be on the mining computer."], ["Test BNB for fees", "The miner makes a small wallet for network fees and shows its address. Send it a little free test BNB."], ["Leave it running", "It uses all but one of your processor threads. Add --workers 4 to use only four. Press Ctrl+C to stop, or run docker stop alif-miner if you use Docker."]];
export default function Mine() {
  const { net, failed } = useNetwork(); const e = net?.open ? net.epoch : undefined;
  return <>
    <Wrap style={{ paddingTop: 40, paddingBottom: 48 }}><H1>{e ? `Now solving ${skyName(e)}.` : "Solve an epoch, claim a constellation."}</H1>
      <P style={{ marginTop: 20, fontSize: 19, lineHeight: 31 }}>{e ? `This is epoch ${e.toLocaleString("en-US")}, round ${skyRound(e)} of the sky. The first miner with a valid solution takes it.` : net ? opening(net) : failed ? "The live epoch isn’t available right now. The rules below still apply." : "Finding the current epoch"}</P></Wrap>
    <Section><H2>Why mine now</H2><Row style={{ marginTop: 16 }}>{why.map(([t, b]) => <Col key={t}><H3>{t}</H3><P>{b}</P></Col>)}</Row></Section>
    <Section id="start"><H2>Start mining</H2><P>You need a Linux or macOS computer with Python 3.9 or newer. Paste this into a terminal, with your own wallet address at the end:</P>
      <Code>{CMD}</Code>
      <P>Or, if you use Docker on any computer:</P>
      <Code>{DOCKER}</Code>
      {steps.map(([t, b], i) => <View key={t} style={{ flexDirection: "row", flexWrap: "wrap", columnGap: 32, borderTopWidth: 1, borderColor: C.line, paddingVertical: 18 }}><H3 style={{ width: 300, color: C.gold }}>{`${i + 1}. ${t}`}</H3><P style={{ flexGrow: 1, flexShrink: 1, flexBasis: 320 }}>{b}</P></View>)}
      <P style={{ marginTop: 14 }}>Get test BNB from the <A href={FAUCET}>official faucet</A>. All the code is public: <A href={GITHUB}>read it on GitHub</A>, or download the <A href="/mine/alif-contracts.zip">contracts with their tests</A>.</P></Section>
    <Section><H2>More for problem solvers</H2><P>Half of all ALIF is kept for people whose published solutions meet every reward condition. Miners share 30%, and the project and founder have 10% each, locked in vaults. No problem has been opened for rewards yet. <A href="/science/#rewards">See what a solution must show</A>.</P></Section>
    <Section><H2>What it isn’t</H2><P>Test ALIF has no monetary value. There is no ALIF/USDT market, and no promise that it can ever be exchanged for another token. The contracts haven’t been independently audited. Mining uses a lot of electricity, so take part because the problem interests you, not to earn money.</P></Section>
    <Section><H2>The sky so far</H2><P style={{ marginBottom: 18 }}>{e ? `Gold is solved in round ${skyRound(e)}. Teal is being solved now.` : "Constellations fill in as epochs are solved."}</P>
      <View style={{ flexDirection: "row", flexWrap: "wrap", gap: 8 }}>{CONSTELLATIONS.map((c, i) => { const at = e ? (e - 1) % 88 : -1; const done = i < at, now = i === at; return <View key={c} style={{ borderWidth: 1, borderColor: now ? C.teal : done ? C.gold : C.line, backgroundColor: now ? C.teal : "transparent", borderRadius: 4, paddingVertical: 6, paddingHorizontal: 10 }}><Mono style={{ fontSize: 13, color: now ? "#0b1122" : done ? C.gold : C.soft }} >{c}</Mono></View>; })}</View></Section>
    <Section><H2>Something not working?</H2><P style={{ marginBottom: 20 }}>Send the last lines the miner printed. Never send a private key or a recovery phrase.</P><Button label="Write to us" href={`mailto:${EMAIL}?subject=ALIF%20miner`} /></Section></>;
}
