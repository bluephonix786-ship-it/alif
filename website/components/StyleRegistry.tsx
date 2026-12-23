"use client";
import { useServerInsertedHTML } from "next/navigation";
import { StyleSheet } from "react-native";
/** Puts React Native Web styles into the static HTML, so pages look right before JavaScript loads. */
export function StyleRegistry({ children }: { children: React.ReactNode }) {
  useServerInsertedHTML(() => {
    const sheet = (StyleSheet as unknown as { getSheet(): { id: string; textContent: string } }).getSheet();
    return <style id={sheet.id} dangerouslySetInnerHTML={{ __html: sheet.textContent }} />;
  });
  return <>{children}</>;
}
