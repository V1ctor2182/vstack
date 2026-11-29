#!/usr/bin/env node
// Renders a repo's ARCHITECTURE.md as a themed HTML page to publish as its map artifact.
// Usage: node scripts/map-page.mjs <path/to/ARCHITECTURE.md> [fallback title] > map.html
import { readFileSync } from 'node:fs'
const [src, name] = process.argv.slice(2)
const md = readFileSync(src, 'utf8').split('\n')
const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
const inline = s => esc(s).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
let out = [], i = 0, title = name
while (i < md.length) {
  const l = md[i]
  if (l.startsWith('```mermaid')) { const b = []; i++; while (!md[i].startsWith('```')) b.push(md[i++]); out.push(`<div class="scroll"><pre class="mermaid">${esc(b.join('\n'))}</pre></div>`); i++; continue }
  if (l.startsWith('# ')) { title = l.slice(2).replace(/^Architecture:\s*/, ''); out.push(`<h1>${inline(title)}</h1><p class="eyebrow">Architecture map</p>`); i++; continue }
  if (l.startsWith('## ')) { out.push(`<h2>${inline(l.slice(3))}</h2>`); i++; continue }
  if (l.startsWith('> ')) { out.push(`<p class="stamp">${inline(l.slice(2))}</p>`); i++; continue }
  if (l.startsWith('|')) { const rows = []; while (md[i]?.startsWith('|')) rows.push(md[i++]); const cells = r => r.slice(1, -1).split('|').map(c => c.trim()); const [h, , ...b] = rows; out.push(`<div class="scroll"><table><thead><tr>${cells(h).map(c => `<th>${inline(c)}</th>`).join('')}</tr></thead><tbody>${b.map(r => `<tr>${cells(r).map(c => `<td>${inline(c)}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`); continue }
  if (l.startsWith('- ')) { const items = []; while (md[i]?.startsWith('- ')) items.push(md[i++].slice(2)); out.push(`<ul>${items.map(t => `<li>${inline(t)}</li>`).join('')}</ul>`); continue }
  if (l.trim()) { out.push(`<p>${inline(l)}</p>`) }
  i++
}
process.stdout.write(`<title>${esc(title)} map</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600&family=IBM+Plex+Mono:wght@400;500&display=swap">
<style>
/* Layout: one reading column, tables and the diagram scroll inside their own frame */
:root{--bg:#f6f7f9;--surface:#ffffff;--fg:#1b2330;--muted:#5d6878;--line:#dde2e9;--accent:#2f5fd0;--code:#eef1f6;
--sans:"IBM Plex Sans",system-ui,sans-serif;--mono:"IBM Plex Mono",ui-monospace,monospace}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--bg:#11151c;--surface:#171c25;--fg:#e4e8ef;--muted:#99a3b3;--line:#2a313d;--accent:#7ea2ff;--code:#1f2632;color-scheme:dark}}
:root[data-theme="dark"]{--bg:#11151c;--surface:#171c25;--fg:#e4e8ef;--muted:#99a3b3;--line:#2a313d;--accent:#7ea2ff;--code:#1f2632;color-scheme:dark}
body{background:var(--bg);color:var(--fg);font:15px/1.6 var(--sans)}
main{max-width:980px;margin:0 auto;padding-block:40px 64px;padding-left:max(16px,env(safe-area-inset-left,0px));padding-right:max(16px,env(safe-area-inset-right,0px));display:flex;flex-direction:column;gap:14px}
h1{font-size:2rem;font-weight:600;margin:0;text-wrap:balance}
.eyebrow{margin:-8px 0 0;font:500 12px var(--mono);letter-spacing:.08em;text-transform:uppercase;color:var(--muted)}
.stamp{margin:0;font:13px var(--mono);color:var(--muted)}
h2{font-size:1.15rem;font-weight:600;margin:28px 0 0;padding-top:16px;border-top:1px solid var(--line)}
p,li{max-width:70ch;margin:0}
ul{margin:0;padding-left:1.2em;display:flex;flex-direction:column;gap:6px}
code{font:.9em var(--mono);background:var(--code);padding:1px 5px;border-radius:4px}
strong{font-weight:600}
.scroll{overflow-x:auto;min-width:0}
table{border-collapse:collapse;width:100%;font-size:14px;background:var(--surface);border:1px solid var(--line)}
th,td{text-align:left;vertical-align:top;padding:8px 10px;border-bottom:1px solid var(--line)}
th{font:500 12px var(--mono);letter-spacing:.04em;text-transform:uppercase;color:var(--muted);white-space:nowrap}
td:first-child{font-weight:500;white-space:nowrap}
pre.mermaid{background:var(--surface);border:1px solid var(--line);padding:16px;margin:0;min-width:640px}
footer{margin-top:24px;font-size:13px;color:var(--muted)}
</style>
<main>
${out.join('\n')}
<script type="module">
import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@11.4.1/dist/mermaid.esm.min.mjs'
const dark = document.documentElement.dataset.theme === 'dark' || (document.documentElement.dataset.theme !== 'light' && matchMedia('(prefers-color-scheme: dark)').matches)
mermaid.initialize({ startOnLoad: false, theme: dark ? 'dark' : 'neutral' })
try { await mermaid.run({ querySelector: 'pre.mermaid' }) } catch {}
</script>
<footer>Rendered from <code>ARCHITECTURE.md</code> in the repo, which is the source. Don't edit this page by hand.</footer>
</main>
`)
