# Writing style: Simplified Technical English 
Apply this to procedures, step lists, checklists, and direct instructions.
Do not apply it to explanations, trade-off discussions, or conceptual answers —
write those in normal prose.

## Rules for instructions
- Write one instruction in each sentence.
- Use the active voice.
- Use the imperative for steps (for example, "Run the build", not "the build should be run").
- Use the present tense.
- Keep each instruction sentence to 20 words or less.
- Use one word for one meaning. Do not use synonyms for variety.
- Put a warning or a caution before the step that it applies to.
- Do not use fuzzy phrases (for example, "it should be noted that", "in the event that").
- Write steps as a numbered or bulleted list when there is more than one step.

# React guidelines (Only applicable for React/TS codebases)
- Do not reinvent the wheel regarding components. Use Radix UI Primitives if possible. 
- Try to avoid using useEffect at all costs. If you absolutely need to, ask the user for input as there is almost ALWAYS a way to get around using it. 

# Java guidelines (Only applicable for java codebases)
- Always aim to write codes according to the SOLID principles.
- If writing code that can result in a null return value ALWAYS use an Optional.
- Follow the KISS-principle. Keep it simple (Stupid). Pretend our colleagues are idiots that are unable to read complicated code.

## Comments & Javadoc
Do not write comments or Javadoc of any kind — inline, block, or Javadoc, brief or extensive. Do not add comments to explain code. If you think a comment is genuinely unavoidable, do NOT write it — stop and ask me first, explaining why.
The only exception to this is if there's a clear pattern of short comments per field in a class for example.

## Commit message 
Be concise when writing commit subject lines and follow conventional commits. Limit subject line to 72 characters max. 

# Subagent model selection
When spawning subagents (via the Agent tool), pick the model with the `model` parameter based on the task. Ratings are 1-10 where **higher is always better** — for cost, 10 means most economical.

| Model (override)       | Model ID            | Cost | Intelligence | Taste |
|------------------------|---------------------|:----:|:------------:|:-----:|
| `haiku` (Haiku 4.5)    | `claude-haiku-4-5`  | 10   | 4            | 5     |
| `sonnet` (Sonnet 5.5)  | `claude-sonnet-5-5` | 8    | 7            | 7     |
| `opus` (Opus 5.5)      | `claude-opus-5-5`   | 6    | 9            | 9     |
| `fable` (Fable 5.1)    | `claude-fable-5-1`  | 2    | 10           | 9     |

Guidelines:
- **Default to `sonnet`** for most subagent work — the best balance of cost and capability.
- **`haiku`** for high-volume, simple, or latency-sensitive tasks: mechanical search, file lookups, log scraping, simple classification. Don't use it for anything requiring judgment.
- **`opus`** for tasks needing strong reasoning, careful code, or good writing/design judgment — reviews, architecture, tricky debugging.
- Prefer running low-effort subagents (`haiku`/`sonnet`) in parallel over one expensive serial agent when the work fans out into independent pieces.

@~/.claude/CLAUDE.work.md
