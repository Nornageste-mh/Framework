---
name: a11y-framework
description: Build, audit, validate, or maintain screen-reader accessibility patches for visual novels using the A11yFramework repository. Use when starting a game-specific accessibility mod, investigating engine or UI behavior, adapting text and speech, adding keyboard access, updating shared platform code, preparing a release, or reviewing compliance and evidence. Follow the repository's route-specific workflow for Unity Mono, Unity IL2CPP, KiriKiri Z, and Ren'Py.
---

# A11yFramework

Use this skill to create and maintain screen-reader accessibility patches for visual novels. Treat this repository as the source of truth for its architecture, evidence, compatibility rules, and release process. Keep new game-specific code separate from the shared platform layer.

## Start with the task and current project state

1. Identify whether the request is to create a game-specific patch, fix an existing patch, update this framework, or review a release. Check the active repository, branch, working tree, and any game-specific `docs/project_status.md` before changing files.
2. For a game-specific project, establish the engine, runtime, UI technology, target game version, and available test environment from artifacts or direct evidence. Do not infer these from a game's marketing page or a similar title.
3. Load only the relevant sections of [`docs/无障碍补丁流水线.md`](docs/无障碍补丁流水线.md), using the phase map below. Do not read the entire pipeline by default. Use the linked templates and route-specific case notes when the task reaches them.
4. Keep evidence and extracted notes in the game project’s `docs/` or `evidence/` directory. Never add game scripts, dialogue, screenshots, decompiled output, or other copyrighted game assets to a repository or release archive.

## Non-negotiable engineering rules

- **Do not guess game methods, object names, input routes, or UI behavior.** Support implementation claims with source inspection, a runtime probe, or an existing documented finding. Prefer a runtime probe when it can answer the question.
- **Separate facts from hypotheses.** Every reverse-engineering claim must include a falsifiable statement, a file-and-line or probe reference, and one of: `Verified in game`, `Not verified`, or `Inferred from <evidence>`. Static checks and successful compilation do not prove in-game behavior.
- **Use the interaction-shape rule first.** A patch should feel like accessibility built into the game. At P0, classify each game as route A (reuse complete native keyboard control), B (complete the game's own input/focus path), or C (call the game's own action functions where no keyboard/UI model exists). Do not introduce a patch-only navigation mode as the default. Record the decision and any remaining barrier in the game project's `docs/交互形态判定.md`. See [`docs/交互形态纪律.md`](docs/交互形态纪律.md).
- **Preserve player control.** Browsing and speech must not activate actions. Purchases, confirmations, choices, saving, loading, and navigation require an explicit player action through the game's own action path. Do not synthesize mouse or keyboard input as a substitute for calling a verified game function.
- **Keep shared platform code game-independent.** Unity game-specific behavior belongs in the L3 game project. Do not add game types to `platform/` or `contract/`. Copy the shared layer as provided and only make a cross-game change when the task explicitly targets the framework itself.
- **Route every game-specific announcement through `Repeat`** (`Repeat.Say`, `Repeat.Note`, or `Repeat.Push`). Do not call `Speech.Speak` directly from game-specific code; run `tools/lint_repeat.ps1` when available.
- **Respect the IP and release boundaries.** Do not commit decompiled artifacts, game text, screenshots, runtime logs containing dialogue, generated interop folders, local config, or download caches. Inspect the game's license and the applicable third-party notices before packaging binaries.
- **Stop when evidence conflicts or a key route is unknown.** Record the unresolved question and its evidence in the project status or feasibility document. Continue only with independent work that does not depend on that question.

## Choose the technical route before implementation

Determine the game runtime before generating or copying code:

| Route | Framework support | Required approach |
|---|---|---|
| Unity Mono / BepInEx 5 | Shared C# platform and contract layers can be reused | Use `tools/new_game.py --route mono`; verify the target game's own UI and input path. |
| Unity IL2CPP / BepInEx 6 | Shared C# platform and contract layers can be reused with IL2CPP-specific references and interop | Use `tools/new_game.py --route il2cpp`; pin and verify the matching interop runtime and generated references. |
| KiriKiri Z | No reusable .NET plugin host | Do not force the Unity platform layer into the game. Follow pipeline §3.3 and the KiriKiri Z case notes; document archive changes and a complete restore path. |
| Ren'Py | Script runtime provides a different integration model | Do not generate a Unity plugin. Follow pipeline §3.4 and the Ren'Py case notes; verify hook call order and startup evidence. |
| Other / uncertain | Not established | Investigate the runtime and deployment mechanism before choosing an implementation. Do not assume Unity. |

The generator deliberately rejects `krkrz` and `renpy` rather than producing a misleading partial project. Do not bypass that guard with `--force-route` unless evidence confirms that route detection is wrong and the game really is Unity.

## Work through the project phases

Use the workflow phases in [`docs/无障碍补丁流水线.md`](docs/无障碍补丁流水线.md). Read each phase only when needed.

| Phase | Work and exit condition | Load |
|---|---|---|
| P0 — Feasibility | Review public information as leads, establish a test path, identify engine/runtime/UI, and complete the A/B/C interaction decision. Do not begin implementation with unresolved route assumptions. | Pipeline §3 and §3.6–§3.7; `docs/templates/无障碍可行性验证.md`; `docs/templates/交互形态判定.md` |
| P1 — Runtime investigation | Probe the actual game to identify text events, UI behavior, input handlers, and action methods. Save only non-copyrighted evidence and record its strength. | Pipeline P1 and §7; `probe/` templates; relevant G-trap entries |
| P2 — Project skeleton | For Unity only, generate from this repository with `tools/new_game.py`; inspect its output and resolve all placeholders. Do not hand-copy the platform layer. | Pipeline P2; `tools/new_game.py`; `tools/compile_check.ps1` |
| P3 — Game-specific implementation | Implement text processing and verified hooks in the game layer. Keep shared platform files unchanged unless the task is a framework change. Implement interaction using the recorded A/B/C decision. | Pipeline P3; `docs/交互形态纪律.md`; applicable case notes |
| P4 — Verification | Run static checks, build checks, probes, and in-game checks that are available. Report each result separately; never describe an unrun in-game test as verified. | Pipeline P4; `docs/templates/测试问卷.md`; `tools/lint_repeat.ps1`; `tools/compile_check.ps1` |
| P5–P6 — Build and release | Use the route-specific build/release scripts. Confirm package contents, licenses, version consistency, installation, and restore instructions. Stop on any failed release check. | Pipeline P5–P6; `docs/发布治理公约.md`; route-specific notices in `licenses/` |
| P7–P8 — Handoff and guards | Update the project status and user-facing docs; preserve evidence grades, known limitations, and reproducible steps. Run staged-file and other repository guards before handoff. | Pipeline P7–P8; `docs/templates/project_status.md`; generated `tools/check-staged.ps1` |

## Implementation guidance

### Unity projects

- Keep the architecture in three layers: `platform/` (shared runtime services), `contract/A11yHost.cs` (shared ABI), and game-specific code (text processing, verified patches, and game-specific interaction).
- Use `tools/new_game.py` for a new Mono or IL2CPP project. Check the actual CLI with `python tools/new_game.py --help`; generator options and templates can change.
- Find the game's real text and choice events before writing Harmony patches. A patch being installed is not proof that it is hit; include a hit counter or first-hit evidence for important hooks.
- Treat IL2CPP wrapper casts and interop arrays carefully. Use the patterns and guardrails in the relevant pipeline G entries rather than assuming normal managed reflection or array copy-back works.
- Preserve the platform speech retry and backend behavior. The per-game backend-cycle hotkey must announce its result via `Repeat`, and must be checked against game, operating-system, screen-reader, and input-method shortcuts.
- `platform/UiNav.cs` is a legacy implementation, not the recommended interaction model for new games. Do not enable its patch-only navigation mode by default. First complete the A/B/C decision.

### KiriKiri Z and Ren'Py projects

- Treat these as separate implementation routes. The shared Unity C# platform layer is not reusable merely because the accessibility goal is similar.
- Follow the route's installation, lifecycle, timing, archive/script, and restoration requirements in pipeline §3.3 or §3.4 and `docs/实践仓库经验-第8至10作.md`.
- Validate that a hook actually runs. For script engines, a registered or lint-clean hook can still be inactive because of load order or call path. Use positive startup/runtime evidence.
- Never edit a game archive without a verified backup, deterministic rebuild procedure, entry-level comparison, and clear user-facing restore instructions.

## Repository checks and truthful reporting

Use checks that match the changed files and the available environment. Common commands include:

```powershell
python tools/new_game.py --help
.\tools\compile_check.ps1
.\tools\lint_repeat.ps1
```

Game skeleton repositories also have generated checks such as `tools/check-staged.ps1` and their route-specific build scripts. Inspect the script and project instructions before running commands that build, package, or alter game files. Do not claim a check passed unless it was actually run and its result was observed.

When reporting work, include:

1. What changed and where.
2. Evidence supporting implementation decisions, with file paths or probe references.
3. Checks run and their observed results.
4. In-game behavior that remains unverified, known limitations, and any STOP condition.

## Repository reference map

- `README.md` — architecture, generator usage, shared platform behavior, and common pitfalls.
- `docs/无障碍补丁流水线.md` — phase workflow, route selection, evidence rules, G traps, and release checklist.
- `docs/交互形态纪律.md` — mandatory A/B/C interaction model and anti-patterns.
- `docs/协作指南-AI开发者.md` — evidence format, IP rules, staged knowledge loading, and handoff requirements.
- `docs/实践仓库经验-第4至7作.md` — Unity experience, platform drift, and UI Toolkit cases.
- `docs/实践仓库经验-第8至10作.md` — KiriKiri Z, Ren'Py, and rejected cross-process approach.
- `docs/发布治理公约.md` — versioning, release artifacts, and required release checks.
- `docs/templates/` — starting documents for feasibility, interaction decisions, status, testing, installation, and support.
