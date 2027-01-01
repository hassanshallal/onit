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

# Redundancy prompt
cd workspace/onit, you have a working blood simple app with successful blood check, blood test, and blood run, use the .blood-ref to find documenations as of how to use the blood language, then make sure that every line of code is necessary for the current simple version and if you find redundant lines, just remove them and rerun blood check, blood test, and blood run to make sure no functionality was lost and no error was introduced aa result of the cleaning process

# Test coverage prompt
cd workspace/onit, always refer to the .blood-ref as current documenations for the current release of the blood programming language.

Make sure you add more tests in the tests.blood file for any functions that are not already tested in that file, use blood test to confirm new tests are passing, no changes to the source code at this point unless it is very necessary, in this case make sure blood check, blood run and blood lint run successfully.