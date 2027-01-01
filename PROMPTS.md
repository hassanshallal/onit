## Initial prompt:

Read /workspace/onit/README.md, /workspace/onit/AGENTS.md, /workspace/onit/.blood-ref/TOOLCHAIN-README.md, /workspace/onit/.blood-ref/guide.md, /workspace/onit/.blood-ref/guide-std.md, and list the files under /workspace/onit/.blood-ref/share/.

Task: Propose a Blood-only implementation plan for OnIt in /workspace/onit.
Hard rules:
- Use Blood (.blood) only; do NOT create TypeScript, JavaScript, HTML, CSS, package.json, or tsconfig.json.
- Cite exact syntax, types, and CLI commands you observed in .blood-ref/ (do not guess from memory).
- Map each README feature (auth/account CRUD, task CRUD + filtering + repeatable + optional location + due-1-day reminder hook, n-day completion stats, file export, welcome email hook) to Blood modules and tests.
- Stop after presenting the plan and wait for my approval before creating or editing files.



# Trobleshooting prompt
cd workspace/onit, read the documentations for the blood programming language in .blood-ref folder, then read the README.md to understand what the app is supposed to do, then run blood check, blood test, and blood run and troubleshoot all errors to fix everything.