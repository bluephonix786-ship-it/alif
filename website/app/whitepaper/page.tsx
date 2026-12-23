import { readFileSync } from "node:fs";
import { join } from "node:path";
import type { Metadata } from "next";
import { marked } from "marked";
import { Button, H1, P, Row, Section, Wrap } from "@/components/ui";
export const metadata: Metadata = { title: "Whitepaper", description: "How ALIF works, how the supply is split, what the founder receives, and what isn’t built yet." };
const id = (t: string) => t.toLowerCase().replace(/[^a-z0-9]+/g, "-");
const md = readFileSync(join(process.cwd(), "content/whitepaper.md"), "utf8");
const heads = [...md.matchAll(/^## (.+)$/gm)].map((m) => m[1]);
const html = (marked.parse(md, { async: false }) as string)
  .replace(/<h2>(.*?)<\/h2>/g, (_, t) => `<h2 id="${id(t)}">${t}</h2>`)
  .replace(/<table>/g, '<div class="scroll" tabindex="0" role="region" aria-label="Table"><table>').replace(/<\/table>/g, "</table></div>");
export default function Whitepaper() {
  return <>
    <Wrap style={{ paddingTop: 40, paddingBottom: 48 }}><H1>ALIF whitepaper</H1>
      <P style={{ marginTop: 20, marginBottom: 26, fontSize: 19, lineHeight: 31 }}>Public draft, December 24, 2026. How ALIF works, how solutions are judged, and where the project stands.</P>
      <Row style={{ gap: 14 }}><Button label="Download the PDF" href="/whitepaper/alif-whitepaper.pdf" /><Button label="Read the risks" href="#risks-and-how-we-manage-them" ghost /></Row></Wrap>
    <Section><div className="paper-grid"><nav aria-label="Contents" className="toc">{heads.map((h) => <a key={h} href={`#${id(h)}`}>{h}</a>)}</nav><article className="paper" dangerouslySetInnerHTML={{ __html: html }} /></div></Section>
  </>;
}
