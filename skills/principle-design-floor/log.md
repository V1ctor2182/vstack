# Design complaint log

Victor's complaints about UI, newest last. **principle-design-floor** explains how entries become floor lines.

Entry format:

```
## YYYY-MM-DD · project
- On screen: what it looked like
- Victor: "his words"
- Fixed by: what he accepted
- Floor line: # or none
```

## Seed: research, 2026-11-18

Victor's research read 846 Claude sessions and 389 Codex sessions, keeping his own messages that called a UI ugly, cheap, low quality, or AI-ish. Only text was read, not screenshots, and the counts are hand-classified. Projects come from each session's folder. "Codex" means the session didn't record one.

### 1. Stiff or laggy motion (9)
- 2026-11-02 · victor-studio: "不要每次都重新刷新页面"
- 2026-11-03 · research: "lags for like 1s"
- 2026-11-04 · victor-studio: "很僵硬", "一直会闪的白屏"
- 2026-11-05 · where2meet: "slide的有点卡"
- 2026-11-18 · worktree session: "每次都是一样的重复的动画 有点无聊"

### 2. Extra explanatory text, AI voice (7)
- 2026-09-09 · nomi: "too much word and ugly" (settings page explanations)
- 2026-10-02 · where2meet: "I do not want homepage to have too many texts"
- 2026-11-06 · victor-studio: "名字不要是 Talkatory Motion Study，就直接写"
- 2026-11-16 · Codex: "Drag illustrations, or use arrow keys... 这个删了", "Essays, notes, and readings. 这个删了"

### 3. Boxes and lines everywhere (6)
- 2026-11-11 · jobfeed: every block a rounded card
- 2026-11-16 · Codex: "不要有太多的线"
- 2026-11-17 · Codex: "评论的框框有点丑"
- 2026-11-18 · worktree session: "不要有这种大方边框什么的 太丑了"
- zombie-farm: a 2px brown border on every element

### 4. Overlap or clipping (6)
- 2026-10-08 · minty: "click on a table it covers up the right side tables"
- 2026-11-01 · nomi: "dropdown会被挡住"
- 2026-11-05 · where2meet: "button 有被切掉"
- 2026-11-16 · Codex: "sticker 不能放在文字上面"
- 2026-11-17 · Codex: "贴纸都是重叠到一起的"

### 5. No focus, crowded (6)
- 2026-10-06 · plans: "information is too crowded"
- 2026-10-07 · onboarding-demo: "too long and no focus"
- 2026-11-05 · where2meet: "没有重点", "share tickets 的地址还是不够明显"

### 6. Too many colors, too bright, dead black (5)
- 2026-09-18 · nomi: "too black"
- 2026-11-05 · where2meet: "颜色不要太亮"
- 2026-11-16 · Codex: "颜色不要这样有明显区别"
- Chess board version used nine colors

### 7. Hard to read (5)
- 2026-10-05 · zombie-farm: "text and font too hard to see"
- 2026-11-08 · victor-studio: "像素实在太低了"
- 2026-11-08 · Codex: "project的那个页面看不太清楚"

### 8. Emoji as icons (4)
- 2026-08-30 · fimo: "use real logos"
- 2026-11-05 · zombie-farm: "功能图标用 SVG"
- 2026-11-06 · victor-studio: "github用Logo"

### 9. Fake materials (3)
- 2026-11-18 · worktree sessions: "看起来很廉价", "丑丑丑" (right after grain and clay speckles were added), "很劣质 没有vibe"

### Not floor lines
- **Too timid** ("再大气一点", "占满整个屏幕", "不是一个小的bento"). Taste, not a failure. Belongs in a project's DESIGN.md.
- **Removing everything** (2026-11-11 · jobfeed). "AI味太濃了", then, after the agent stripped the page to black on white: "多一点图，还是原版先". This is the source of the floor's "Don't over-correct" line.
- **Things he asked for**: one accent color ("数字那边加点我这个红色的颜色，然后做点缀"), irregular layouts, volume ("肥肥的那种"), content shown directly ("预览放旁边就行"). These guard against over-correcting. They aren't rules.

## Entries

- 2026-12-17 · nomi: note cards. Selecting a card unfolded a row of seven buttons inside it ("→日记", "→记忆", "→任务" and icons), which made the card taller and pushed its neighbours. Cards had boxes inside boxes, coloured bars, tag pills and monospace links. "那个下面那个变成日记、记忆什么的，这就好丑，然后交互感觉很差", "感觉这卡片就很丑，交互感觉没有很 smooth". Covered by floor lines 1 and 3. The check missed it because ui-floor was not run and the selected state was only checked for function. Redesigned as two-layer cards that keep their size, with one corner menu. Not confirmed by Victor yet.
