"use client";
import { View } from "react-native";
import { Button, H1, H2, H3, P, Row, Section, Wrap } from "@/components/ui";
import { C } from "@/lib/site";
type Arg = { name: string; from: string[]; so: string };
const start: Arg[] = [
  { name: "Allah is independent of time and space", from: ["Allah created everything other than Himself, including time and space.", "Nothing depends on what it creates."], so: "Allah does not depend on time or space." },
  { name: "Allah depends on nothing else", from: ["Allah created everything other than Himself.", "Nothing depends on what it creates."], so: "Allah needs nothing: not matter, not energy, not the laws of nature." },
  { name: "Allah is uncreated", from: ["Allah created everything other than Himself.", "What is created depends on its creator, and never the reverse.", "Nothing creates itself."], so: "Nothing created Allah." },
  { name: "Only Allah is uncreated", from: ["Allah created everything other than Himself."], so: "Anything uncreated is Allah." },
  { name: "Everything depends on Allah", from: ["Allah created everything other than Himself.", "What is created depends on its creator."], so: "Everything else depends on Allah." },
];
const reason: Arg[] = [
  { name: "The Proof of the Truthful, after Ibn Sina", from: ["Something exists that might not have existed.", "If such things exist, something explains all of them together.", "What explains them all is not one of them."], so: "There is a being that explains all contingent things and is not contingent." },
  { name: "The kalam argument, after al-Ghazali", from: ["Whatever begins to exist has a cause other than itself.", "The universe began to exist."], so: "The universe has a cause other than itself." },
  { name: "The Creator of time", from: ["Nothing depends on what it creates.", "The Creator created time."], so: "The Creator does not depend on time." },
  { name: "The argument from mutual hindrance", from: ["Whatever an almighty being wills comes to be.", "Two distinct almighty beings could will opposite things."], so: "There is at most one almighty being." },
  { name: "No endless borrowing", from: ["Suppose everything only has existence by receiving it at an earlier step, counting from a first step."], so: "Then nothing would exist. Existence needs a source that did not borrow it." },
];
const List = ({ items }: { items: Arg[] }) => <>{items.map((a) => <View key={a.name} style={{ borderTopWidth: 1, borderColor: C.line, paddingVertical: 22, flexDirection: "row", flexWrap: "wrap", columnGap: 40 }}>
  <H3 style={{ width: 320, color: C.gold }}>{a.name}</H3>
  <View style={{ flexGrow: 1, flexShrink: 1, flexBasis: 340 }}>{a.from.map((f) => <P key={f}>{f}</P>)}<P style={{ color: C.text, marginTop: 8 }}>{a.so}</P></View></View>)}</>;
export default function Creator() {
  return <>
    <Wrap style={{ paddingTop: 40, paddingBottom: 48 }}><H1>Allah, the Creator of time and space.</H1><P style={{ marginTop: 20, marginBottom: 26, fontSize: 19, lineHeight: 31 }}>Muslim scholars reasoned about the Creator for centuries. These ten arguments are written in Lean 4, and a computer has checked that each conclusion follows from its starting points.</P>
      <Row style={{ gap: 14 }}><Button label="Read the checked arguments" href="/proofs/Creator.lean" /></Row></Wrap>
    <Section><H2>Starting from Allah as the Creator</H2><P style={{ marginBottom: 18 }}>If Allah created everything other than Himself, these follow.</P><List items={start} /></Section>
    <Section><H2>Reasoning towards the Creator</H2><P style={{ marginBottom: 18 }}>These begin with the world and ask what must be true.</P><List items={reason} /></Section>
    <Section><H2>What a computer can and can’t show</H2><P>It can show that the reasoning has no gaps. It can’t show that the starting points are true, and philosophers of many views debate them. That is a matter of reason, evidence and faith.</P><P style={{ marginTop: 14 }}>Scripture isn’t quoted here or treated as something to test. No ALIF is mined, paid or offered for anything on this page.</P></Section></>;
}
