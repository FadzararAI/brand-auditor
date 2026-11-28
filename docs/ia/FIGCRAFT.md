# FigCraft working rules (brand-auditor)

## Do

- Work on page **Wireframes** only for IA / wireframes.
- Reuse **Components**: Button, Input, Card, Navigation bar, Image, List item (`instance.create`).
- Use styles: `Wire/Ink`, `Wire/Mid`, `Wire/Line`, `Wire/Fill`, `Wire/Paper` + Heading/Body/Label text styles.
- Auto layout frames; hug/fill sizing; verify with inspect.

## Don’t

- Don’t keep creating pages (`UI Design`, `Wireframes Complete`, …).
- Don’t rebuild buttons as raw grey rectangles when a Button component exists.
- Don’t treat colored UI Design as the wireframe source of truth.

## Commands

```bash
figcraft --control 7979
# then drive via control port or:
figcraft-cli mcp --attach 7979
```

Page wireframes script: `scripts/figcraft_page_wireframes.ps1`  
(Sitemaps are markdown only — do not put sitemap boards on the canvas.)
