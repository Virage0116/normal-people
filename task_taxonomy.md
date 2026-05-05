# Task Taxonomy

> **Reality check:** in daily use, most captures will be **custom or random** , the capturer hits record on a moment, or types their own question, often under a custom theme like "Paris trip with Mom." This taxonomy is the **inspiration library and cold start engine**, not the front door of the app. It powers the "need an idea?" drawer on home and seeds custom theme suggestions. Treat the entries below as well stocked starting points, not as the canon of what the app is for.

Four axes per task:
- **Cultural context:** Western or Asian (Chinese). Picked once during onboarding, changeable later.
- **Depth:** quick (under 2 min), medium (2 to 10 min), deep (10 to 30+ min)
- **Modality:** text, audio, photo, scan, video
- **Theme:** the 11 standard themes below, **plus capturer authored custom themes** (e.g. "Paris trip with Mom", "the move out of the old house").

Each entry: **depth · modality · theme · est. time** plus example prompts.

> Capturer can always **swap modality** (read a quick prompt aloud as audio) or **swap to a different prompt** with one tap (the "not this one, give me another" button). Defaults below are the recommended modality.

---

## Cultural context: Western vs Asian (Chinese)

Picked during subject onboarding. Drives which prompt variants surface, what holiday packs activate, and which themes lean heavier in the early feed.

**What changes between contexts**
- **Family**: Western prompts default to immediate family (mother, father, siblings). Asian (Chinese) prompts include extended family roles where the role itself carries meaning (外婆, 奶奶, 大姨, 二叔), and lean into family hierarchy and obligation as topics.
- **Food**: Western examples include things like Sunday roast, holiday cookies, "what your mother cooked." Asian (Chinese) examples include 包饺子, 年夜饭, 老火汤, regional specialties, "the dish only your grandmother could make right."
- **Holidays**: Western pack covers Thanksgiving, Christmas, Mother's Day, birthdays. Asian (Chinese) pack covers 春节 / Lunar New Year, 中秋, 清明, 端午, family birthday traditions.
- **Beliefs**: Western prompts default to questions around personal religion / doubt. Asian (Chinese) prompts include 风水, ancestor remembrance, fate vs effort, what one owes one's parents.
- **Places**: Asian (Chinese) variant assumes 老家 (hometown / village) is a meaningful concept and surfaces prompts about it; Western variant treats place more as childhood neighborhood or first apartment.
- **Career**: Asian (Chinese) variant is more likely to surface 下乡 / Cultural Revolution / migration / first job after school assignment, depending on subject's birth year. Western variant defaults to first job, longest job, retirement.
- **Regrets / advice**: tone shifts. Asian (Chinese) variants are more often phrased in advice-to-descendants framing rather than personal therapy framing.

**Implementation note**
Each PromptTemplate in the bundled JSON carries a `culturalContext` field: `western`, `asian_chinese`, or `universal`. The engine filters by the subject's setting and never surfaces the wrong context. Universal prompts (e.g. "what was your favorite saying?") show in either.

> v1 ships only Western and Asian (Chinese). Other locales (Asian Indian, Latino, Black American, etc.) are post v1.

---

## Custom themes (capturer authored)

The fixed 11 themes do not cover real life. The capturer can create a **custom theme** any time. Examples:
- "Paris trip with Mom" (one upcoming week, then archived)
- "Cleaning out the old house"
- "Mom's cancer diagnosis year"
- "Visits to Grandma in the hospital"
- "Grandkids visiting in summer"

Behavior:
- Custom theme appears as a chip in the home feed alongside built in themes.
- Capturer can write their own prompts under it ("ask Mom what she remembers about Rue de Rivoli") OR pick from suggested prompts the engine generates by mixing built in prompts with the theme label.
- Custom themes have a **time window** (optional): "active for the next 7 days" or "active until I archive it." Active windows boost surface priority during that window.
- Archived custom themes still attach to past Responses for search.

Schema: stored as `Tag(kind: custom)` with optional `activeFrom` / `activeUntil` dates, joined to Responses via `ResponseTag`. Capturer authored prompts are PromptTemplate rows with `isUserAuthored = true`.

---

## Quick swap

On every prompt screen, a small **"swap"** button (↻) does one of three things:
1. **Same theme, different prompt:** taps once → engine picks the next best prompt in the same theme + depth bucket.
2. **Different depth:** long press → "I have less time" / "I have more time" → engine swaps to a quick or deep variant.
3. **Different theme entirely:** swipe → engine picks the freshest prompt from the most under captured theme.

Swapped prompts are not penalized (no "skip" recorded). The original prompt stays in the feed for next time.

---

## CHILDHOOD

**quick · text · childhood · 30 sec**
- "What was the name of the street you grew up on?"
- "What did your mother call you when she was angry?"
- "What was for breakfast in your house growing up?"

**medium · audio · childhood · 3 to 5 min**
- "Tell me about the house you grew up in. Walk me through it room by room."
- "Who was your best friend at age 10? What were they like?"
- "What is one smell that takes you straight back to childhood?"

**deep · video · childhood · 15 to 25 min**
- "Tell me the story of a day you got in trouble as a kid. Start at the beginning."
- "Walk me through one full day in your life when you were 12."
- (Shared activity) "Look through this photo album with me and tell me whatever comes up."

---

## FAMILY

**quick · text · family · 30 sec**
- _Western:_ "What is your mother's maiden name?" / "How did your parents meet?" / "What did your dad do for a living?"
- _Asian (Chinese):_ "外婆叫什么名字?" / "爷爷奶奶是怎么认识的?" / "爸爸年轻的时候做什么工作?"

**medium · audio · family · 3 to 5 min**
- _Western:_ "Describe your mother in five sentences." / "Tell me about your siblings, in birth order."
- _Asian (Chinese):_ "Tell me about your 大姨 / 二叔 , what were they like?" / "你们家以前过年是怎么过的?"

**deep · video · family · 20 min**
- _Universal:_ "Tell me about the day your first child was born." / "What was the hardest year your family went through?"
- _Asian (Chinese) addition:_ "Tell me about leaving the 老家 , how old were you, what do you remember?"
- (Shared activity) "Let's open an old family photo together and you tell me who everyone is."

---

## CAREER

**quick · text · career · 30 sec**
- "What was your first job?"
- "How much did you get paid the first week?"
- "Did you ever get fired?"

**medium · audio · career · 5 min**
- "Walk me through the day you got the job you stayed in the longest."
- "Who was the worst boss you ever had?"
- "What did you actually do all day, in detail, in your main job?"

**deep · video · career · 20 min**
- _Universal:_ "Tell me the story of your career from age 18 to retirement." / "Tell me about a decision at work you still think about."
- _Asian (Chinese), if subject's birth year fits:_ "下乡是什么时候去的?那段时间是怎么过的?" / "毕业以后第一份工作是国家分配的吗?是怎么分到那里的?"

---

## BELIEFS

**quick · text · beliefs · 1 min**
- "Do you believe in God? Has that changed?"
- "What is one thing you used to believe and no longer do?"

**medium · audio · beliefs · 5 min**
- "What do you think happens after we die?"
- "What is the closest you have come to changing your mind on something big?"

**deep · audio · beliefs · 15 min**
- "Tell me about your relationship with religion across your whole life."
- "What is one belief you held strongly that turned out to be wrong?"

---

## FOOD

**quick · photo · food · 1 min**
- "Take a photo of what's on the table tonight and ask Mom what it reminds her of."
- "Photograph her favorite mug and ask the story."

**medium · audio · food · 5 to 8 min**
- _Universal:_ "What did your mother cook that no one else can?" / "What was the first dish you ever cooked alone?"
- _Asian (Chinese):_ "妈妈以前最拿手的菜是什么?" / "包饺子是跟谁学的?" / "什么菜一吃就想起老家?"

**deep · video · food · 30 min** (shared activity)
- _Western:_ "Cook one of her signature dishes together and record the whole thing, including the chatter."
- _Asian (Chinese):_ "一起包饺子 / 做年夜饭 / 煲老火汤 and record her telling you the steps as you go."
- "Sit at the kitchen table and have her teach you the recipe by voice while you write it down."

---

## PLACES

**quick · photo · places · 1 min**
- "Photograph the view from her kitchen window. Ask what it looked like 30 years ago."

**medium · audio · places · 5 min**
- _Western:_ "Tell me about the first place you ever lived on your own." / "What is a place you visited once that you have never forgotten?"
- _Asian (Chinese):_ "老家是什么样的?" / "Tell me about the village or town you grew up in , how big was it, who lived next door?"

**deep · video · places · 20 min** (shared activity)
- "Walk through the neighborhood she grew up in (or a Google Maps street view of it) and narrate."
- "Drive past a meaningful house and have her tell the story."

---

## RELATIONSHIPS

**quick · text · relationships · 1 min**
- "How did you and Dad meet?"
- "Who was your first crush?"

**medium · audio · relationships · 5 min**
- "Tell me about your first date with Dad."
- "Who is a friend you lost touch with that you still think about?"

**deep · audio · relationships · 15 to 20 min**
- "Tell me the full story of how you and Dad got together, from first sight to wedding."
- "Tell me about a friendship that shaped who you became."

---

## ADVICE

**quick · text · advice · 30 sec**
- "What is one thing you would tell your 25 year old self?"
- "What is your favorite saying?"

**medium · audio · advice · 5 min**
- "What advice would you give me about marriage?"
- "What advice would you give my future kids?"

**deep · video · advice · 15 min**
- "Sit down and tell me the five things you most want me to remember after you are gone."

---

## DAILY LIFE

**quick · photo · daily life · 1 min**
- "Photograph one object on her dresser and ask the story."
- "Photograph her medication shelf, ask which one she hates most." (light, often funny)

**medium · audio · daily life · 3 min**
- "Walk me through your morning, in order, in detail."
- "What is the small thing you most look forward to each day?"

**deep · video · daily life · 20 min** (shared activity)
- "Watch one of her favorite old movies together for 20 minutes and let her narrate."
- "Sit on the porch and just talk, no prompt, recording on."

---

## REGRETS

> Always preceded by mood check. Never surfaced as the first prompt of a session.

**quick · text · regrets · 1 min**
- "What is one small thing you wish you had done differently?"

**medium · audio · regrets · 5 to 8 min**
- "Is there someone you wish you had said something to before they died?"
- "What is a chance you did not take that you wish you had?"

**deep · audio · regrets · 15 min**
- "Tell me about a regret that has stayed with you, only as much as you want to share."

---

## HOPES

**quick · text · hopes · 1 min**
- "What is one thing you hope for me?"
- "What do you hope your great grandkids will know about you?"

**medium · audio · hopes · 5 min**
- "What do you hope the family does after you are gone?"
- "If you could leave one tradition behind, what would it be?"

**deep · video · hopes · 15 min**
- "Sit down and record a message for your great grandchild who has not been born yet."

---

## SCAN themed (cross theme)

> Scan is the modality, theme is whatever the artifact is about.

- **quick · scan · 1 min:** "Scan one old photo, ask who is in it."
- **medium · scan · 5 to 10 min:** "Scan this letter and have her read it aloud while you record."
- **deep · scan · 30+ min:** "Open a full album and go page by page, recording her commentary on each."

---

## SHARED ACTIVITY (cross theme, deep, video first)

These are anchor experiences. Often the most valuable captures.

- Cooking together (food + family + daily life)
- Looking through photo albums (family + childhood + places)
- Watching an old film she loved (beliefs + advice + daily life)
- Driving past meaningful locations (places + childhood + relationships)
- Holiday meal table talk (family + advice + hopes)

---

## Worked example: a custom theme

**Theme:** "Paris trip with Mom"
**Created:** 7 days before the trip. Active window: trip start to trip + 14 days.

**Auto suggested prompts the engine generates by mixing built ins with the theme label:**
- _quick · text:_ "What is one thing you most want to see in Paris with Mom?"
- _quick · photo:_ "Photograph what you ate for breakfast on day 1, ask Mom what she thinks."
- _medium · audio:_ "Walk back to the hotel and ask Mom what surprised her today."
- _medium · audio:_ "Has Mom been to Paris before? Ask her what was different then."
- _deep · video:_ "Sit at a café and let her tell you about the most beautiful place she has ever been, before today."
- _deep · video · shared activity:_ "Walk through a museum together and let her narrate what she likes and does not like."

**Capturer authored prompts under this theme** (anything they type stays under the same custom theme tag for search later):
- "Ask Mom which painting was her favorite at the d'Orsay."
- "Get her to describe what the Seine smells like."

After the trip, the theme can be archived. All Responses captured under it remain searchable by "Paris trip with Mom" forever.
