"use client";
import type { ReactNode } from "react";
import { Pressable, StyleSheet, Text, View, type TextStyle, type ViewStyle } from "react-native";
import { C, MONO, SANS } from "@/lib/site";
const web = (s: Record<string, unknown>) => s as TextStyle & ViewStyle;
const s = StyleSheet.create({
  wrap: { width: "100%", maxWidth: 1120, marginHorizontal: "auto", paddingHorizontal: 22 },
  section: { paddingVertical: 56, borderTopWidth: 1, borderColor: C.line },
  h1: { ...web({ fontSize: "clamp(2.5rem, 6.4vw, 4.6rem)", lineHeight: "1.06em", textWrap: "balance" }), fontFamily: SANS, fontWeight: "700", letterSpacing: -1.6, color: C.text },
  h2: { ...web({ fontSize: "clamp(1.7rem, 3.6vw, 2.5rem)", lineHeight: "1.16em", textWrap: "balance" }), fontFamily: SANS, fontWeight: "700", letterSpacing: -0.7, color: C.text, marginBottom: 14 },
  h3: { fontFamily: SANS, fontWeight: "650" as TextStyle["fontWeight"], fontSize: 20, lineHeight: 26, color: C.text, marginBottom: 6 },
  p: { fontFamily: SANS, fontSize: 17, lineHeight: 28, color: C.soft, maxWidth: 680 },
  mono: { fontFamily: MONO, color: C.text, fontSize: 15 },
  btn: { alignSelf: "flex-start", backgroundColor: C.gold, borderRadius: 6, paddingVertical: 15, paddingHorizontal: 24 },
  ghost: { backgroundColor: "transparent", borderWidth: 1, borderColor: C.soft },
  btnText: { fontFamily: SANS, fontWeight: "700", fontSize: 16, color: "#0b1122" },
  row: { flexDirection: "row", flexWrap: "wrap", gap: 28 },
});
type T = { children: ReactNode; style?: TextStyle };
export const Wrap = ({ children, style }: { children: ReactNode; style?: ViewStyle }) => <View style={[s.wrap, style]}>{children}</View>;
export const Section = ({ children, id }: { children: ReactNode; id?: string }) => <View role="region" nativeID={id} style={s.section}><Wrap>{children}</Wrap></View>;
export const H1 = ({ children }: T) => <Text role="heading" aria-level={1} style={s.h1}>{children}</Text>;
export const H2 = ({ children }: T) => <Text role="heading" aria-level={2} style={s.h2}>{children}</Text>;
export const H3 = ({ children, style }: T) => <Text role="heading" aria-level={3} style={[s.h3, style]}>{children}</Text>;
export const P = ({ children, style }: T) => <Text style={[s.p, style]}>{children}</Text>;
export const Mono = ({ children, style }: T) => <Text style={[s.mono, style]}>{children}</Text>;
export const Row = ({ children, style }: { children: ReactNode; style?: ViewStyle }) => <View style={[s.row, style]}>{children}</View>;
export const Col = ({ children, min = 260, grow = 1, style }: { children: ReactNode; min?: number; grow?: number; style?: ViewStyle }) => <View style={[web({ flexGrow: grow, flexShrink: 1, flexBasis: min, minWidth: `min(100%, ${min}px)` }), style]}>{children}</View>;
export function Button({ label, href, ghost, onPress, disabled }: { label: string; href?: string; ghost?: boolean; onPress?: () => void; disabled?: boolean }) {
  const link = href ? ({ href } as object) : {};
  return <Pressable role={href ? "link" : "button"} {...link} onPress={onPress} disabled={disabled} style={({ pressed }) => [s.btn, ghost && s.ghost, (pressed || disabled) && { opacity: 0.55 }]}><Text style={[s.btnText, ghost && { color: C.text }]}>{label}</Text></Pressable>;
}
export const A = ({ href, children }: { href: string; children: ReactNode }) => <Text role="link" {...({ href } as object)} style={[{ color: C.teal }, web({ textDecorationLine: "underline", textUnderlineOffset: 3 })]}>{children}</Text>;
