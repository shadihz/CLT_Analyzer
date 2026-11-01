# How to start the new chat (flawless start)

(Updated after B2. Works for Opus / any model in claude.ai, and for Claude Code: in Claude Code just open the local CLT_Analyzer folder, say 'read docs/PROJECT_CONTEXT.md first, section 11', and skip the attachments below.)

## 1. Attach these files in ONE message, in this order
1. PROJECT_CONTEXT.md   - the assistant reads this first (it replaces the old chat history)
2. ROADMAP.md           - plan, user decisions, accuracy policy
3. CLT_Analyzer.zip     - the code package (contains docs/, devtools/, validation/)
4. CLT_remaining_work.xlsx - only if the tracker should be updated in that session

Do NOT attach: CLT_Laminate_Analyzer_single_file.m (outdated), README_CLT_Analyzer.md (inside the zip).
Attach only when needed: the two documents created earlier (export them from the old chat as Markdown or Word): "Complete documentation" (when documentation must change) and "How to compare experimental data with the model" (when experimental data arrives).

## 2. First message (copy, fill the brackets)
I continue the CLT Analyzer project (MATLAB R2025b). Attached in this order: PROJECT_CONTEXT.md, ROADMAP.md, CLT_Analyzer.zip [, CLT_remaining_work.xlsx].
Before doing anything: (1) read PROJECT_CONTEXT.md and ROADMAP.md, (2) extract the zip into your working folder with python3 devtools/pkgtool.py restore, (3) run python3 devtools/pkgtool.py check and tell me the result, (4) summarise in at most 6 lines what the project is, the working protocol and the next sprint. Do not read other files until I give you the task.
My latest runValidation result: [paste the summary line, and any FAIL rows]. My feedback on the last deliverables: [cutouts, save/load, in-plane check, legends ... ].
Task: [for example: Sprint 1 - A5 smoke test with golden results, then A1 transverse shear inputs]. Work in small verified steps, short answers, update CHANGELOG, MODULES and the tracker, deliver the zip.

## 3. What the assistant must do at the start (checklist, also in PROJECT_CONTEXT section 8)
- Never rely on the sandbox between steps: if the working folder is missing, restore from the uploaded zip.
- Do not claim anything is tested in MATLAB unless the user pasted the output.
- Before ending a session: update PROJECT_CONTEXT section 9 (status), CHANGELOG, the tracker; rebuild the zip with pkgtool; hand the files back (zip, PROJECT_CONTEXT.md, ROADMAP.md, xlsx).

## 4. Habits that save tokens
- Paste only the summary line and FAIL rows of runValidation, not the whole table.
- One topic per message; screenshots only for visual problems.
- Ask for the PROJECT_CONTEXT.md update at the end of each session and use the new version next time.
