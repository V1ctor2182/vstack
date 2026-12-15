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
- 2026-11-22 · shelf (spine wall): hover stacked an overshooting spring lift, a CSS glare streak sweeping the plastic, neighbours leaning away, and a heavy shadow. Victor: "现在这个hover有点丑". Fix: one calm 10px lift with a soft shadow; streak, lean and overshoot removed. Covered by line 9 (fake light gradient) and line 1's opposite (motion overdone, not stiff). The check missed it because hover was only verified as working, never judged for taste.
- 2026-11-29 · latte-art (3D pour tutorial): the pitcher eased to a full stop at every step boundary, wiggled as a perfect constant sine, and turned on one axis only. Victor: "动作非常僵硬". Covered by line 1 (stiff motion). The check missed it because motion was verified only as "time and step change" plus still screenshots; nobody watched it play. Fix: pending.
- 2026-11-30 · latte-art (天鹅 pattern): the simulated swan had a short thick straight neck and a blob head. Victor: "这个天鹅一点都不像天鹅啊". Not a floor line; a likeness failure. The check caught it (reference pair looked at, flagged as not reading as a swan) but the preview was published anyway beside the warning. Lesson: a pattern that does not read as its name at a glance is not shown as playable. Fix: pending.

## 2026-12-01 latte-art swan, after eight simulation passes
Victor on preview version 12: "头那边也不行。翅膀那边也不行，就是都很丑". Three more pure-simulation passes after the rewrite each made measurable progress and each was still ugly to him. My reading (interpretation, mine): I kept tuning one premise (a general flow solver plus hand keys can reach a photo) after it had failed repeatedly, and I judged progress against the previous pass instead of against the photo. Next time: after two failed passes on one premise, show competing still images of different approaches before spending another pass.
