"use client";
import { View } from "react-native";
import { ADDR, C, SCAN, TX } from "@/lib/site";
import { skyName } from "@/lib/constellations";
import { useNetwork, useSolved, type Net } from "@/lib/useNetwork";
import { A, Col, Mono, P, Row } from "./ui";
const n = (v: number, d = 1) => v.toLocaleString("en-US", { maximumFractionDigits: d });
const when = (t: number) => new Date(t * 1000).toLocaleString("en-GB", { day: "numeric", month: "long", hour: "2-digit", minute: "2-digit" });
export const opening = (x: Net) => (x.opensAt * 1000 > Date.now() ? `Mining opens on ${when(x.opensAt)}, your local time.` : "Mining is ready to open. The first miner to connect opens it for everyone.");
export function Live() {
  const { net, failed } = useNetwork();
  const v = (f: (x: Net) => string) => (net ? f(net) : failed ? "Unavailable" : "Loading");
  const items = [["Current epoch", v((x) => n(x.epoch))], ["Constellation", v((x) => skyName(x.epoch))], ["Reward this epoch", v((x) => `${n(x.reward, 4)} ALIF`)], ["ALIF mined", v((x) => n(x.mined, 2))], ["Problems published", v((x) => n(x.problems))], ["Paid to solvers", v((x) => `${n(x.paid)} ALIF`)]];
  return <View aria-live="polite"><Row>{items.map(([k, val]) => <Col key={k} min={190} style={{ borderLeftWidth: 2, borderColor: C.gold, paddingLeft: 16 }}><P style={{ fontSize: 15, lineHeight: 22 }}>{k}</P><Mono style={{ fontSize: 20, lineHeight: 32 }}>{val}</Mono></Col>)}</Row>
    {net && !net.open ? <P style={{ marginTop: 18, color: C.text }}>{opening(net)}</P> : null}
    <P style={{ fontSize: 14, lineHeight: 22, marginTop: 18 }}>{failed ? (net ? "The public nodes aren’t answering. These are the last numbers read. This retries every 30 seconds." : "None of the public test network nodes answered. This retries every 30 seconds.") : "Read directly from the BNB Smart Chain testnet contracts."}</P></View>;
}
export function Miners() {
  const { net } = useNetwork();
  const open = !!net?.open;
  const { solved, failed } = useSolved(open);
  const more = <A href={`${SCAN}${ADDR.mining}#events`}>See every epoch on BscScan</A>;
  if (net && !open) return <P>{opening(net)} Solved epochs and their miners will be listed here.</P>;
  if (!solved) return <P>{failed ? <>The public nodes can’t list solved epochs right now. {more}.</> : "Loading"}</P>;
  if (!solved.length) return <P>No epoch was solved in the last few hours. {more}.</P>;
  return <><View role="table" aria-label="Latest solved epochs">
    {solved.map((s) => <View role="row" key={s.tx} style={{ flexDirection: "row", flexWrap: "wrap", columnGap: 24, borderTopWidth: 1, borderColor: C.line, paddingVertical: 12 }}>
      <View role="cell" style={{ width: 210 }}><Mono style={{ fontSize: 14, color: C.gold }}>{`${n(s.epoch)} ${skyName(s.epoch)}`}</Mono></View>
      <View role="cell" style={{ width: 150 }}><Mono style={{ fontSize: 14 }}><A href={SCAN + s.miner}>{`${s.miner.slice(0, 8)}…${s.miner.slice(-4)}`}</A></Mono></View>
      <View role="cell" style={{ width: 130 }}><Mono style={{ fontSize: 14 }}>{`${n(s.reward, 4)} ALIF`}</Mono></View>
      <View role="cell"><Mono style={{ fontSize: 14 }}><A href={TX + s.tx}>Transaction</A></Mono></View></View>)}</View>
    <P style={{ fontSize: 14, lineHeight: 22, marginTop: 14 }}>{more}.</P></>;
}
