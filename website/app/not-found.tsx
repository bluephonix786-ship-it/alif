"use client";
import { Button, H1, P, Wrap } from "@/components/ui";
export default function NotFound() { return <Wrap style={{ paddingVertical: 80 }}><H1>That page doesn’t exist.</H1><P style={{ marginVertical: 22 }}>The address may be mistyped, or the page may have moved.</P><Button label="Go to the home page" href="/" /></Wrap>; }
