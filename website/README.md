# ALIF website

Next.js with React Native components (React Native for Web), built as a static site.

- Edit it: Node.js 20.9 or newer, then `npm install` and `npm run dev`. Build with `npm run build`.
- Science list: `lib/problems.ts`. Colours, addresses and the pilot switch: `lib/site.ts`.
- `ACCEPTING_PILOTS` is `false`, so the pilot page shows a waiting list.
- Update the open problem list: `git clone --depth 1 https://github.com/google-deepmind/formal-conjectures` then `python3 build_catalogue.py formal-conjectures` and rebuild.
- Checked proofs: `public/proofs/Creator.lean`, verified with Lean 4.36.0. Check again with `lean public/proofs/Creator.lean`.

Problem titles come from Formal Conjectures by The Formal Conjectures Authors (Apache 2.0 and CC BY 4.0; Wikipedia, MathOverflow and OEIS material CC BY-SA 4.0). ALIF is not connected with that project.
- Whitepaper: edit `content/whitepaper.md`, run `npm run build`, then remake the PDF with `python3 build_whitepaper_pdf.py` (needs `pip install markdown playwright`) and build again.
