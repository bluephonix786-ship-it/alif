"use client";
import { usePathname } from "next/navigation";
import { Image, StyleSheet, Text, View } from "react-native";
import { C, EMAIL, SANS, GITHUB } from "@/lib/site";
import { A, P, Wrap } from "./ui";
const links = [["/science/", "Science"], ["/creator/", "Creator"], ["/mine/", "Mine"], ["/network/", "Network"], ["/whitepaper/", "Whitepaper"], ["/pilot/", "Pilot"], ["/explorer", "Explorer"]] as const;
const s = StyleSheet.create({
  bar: { flexDirection: "row", flexWrap: "wrap", alignItems: "center", justifyContent: "space-between", paddingVertical: 18, gap: 14 },
  brand: { flexDirection: "row", alignItems: "center", gap: 12 }, name: { fontFamily: SANS, fontWeight: "700", fontSize: 19, color: C.text, letterSpacing: 1 },
  nav: { flexDirection: "row", flexWrap: "wrap", columnGap: 20, rowGap: 0, flexShrink: 1 }, link: { fontFamily: SANS, fontSize: 16, color: C.soft, paddingVertical: 6 },
});
export function Header() {
  const path = usePathname();
  return <View role="banner"><Wrap style={s.bar}>
    <View role="link" {...({ href: "/" } as object)} style={s.brand}><Image source={{ uri: "/brand/alif-logo.svg" }} accessibilityLabel="" style={{ width: 42, height: 42 }} /><Text style={s.name}>ALIF</Text></View>
    <View role="navigation" style={s.nav}>{links.map(([href, label]) => <Text key={href} role="link" {...({ href } as object)} aria-current={path === href ? "page" : undefined} style={[s.link, path === href && { color: C.gold }]}>{label}</Text>)}</View>
  </Wrap></View>;
}
export const Footer = () => <View role="contentinfo" style={{ borderTopWidth: 1, borderColor: C.line, paddingVertical: 34 }}><Wrap>
  <P style={{ fontSize: 15, lineHeight: 24 }}>ALIF runs on a test network. Test ALIF has no monetary value and is not for sale. The contracts have not been independently audited.</P>
  <P style={{ fontSize: 15, marginTop: 10 }}>Contact: <A href={`mailto:${EMAIL}`}>{EMAIL}</A>. Code: <A href={GITHUB}>GitHub</A></P>
</Wrap></View>;
