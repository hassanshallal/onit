# OnIt Architecture Rules
- Primary language: Blood (`.blood`).
- Implement account registration/login, session handling, task CRUD, filtering, completion-history stats, file export, and reminder scheduling in Blood modules.
- Do not scaffold React, Vite, Next.js, `package.json`, or `tsconfig.json`.
- If a browser view is required, either return server-rendered HTML/SVG from Blood or keep UI assets strictly isolated from core logic.
- Verify changes with `blood check`, `blood test`, and `blood build`.
- Before inventing CLI flags or project layout, read `/workspace/onit/.blood-ref/cli.txt`.
- Only use subcommands and flags confirmed in `cli.txt` or `blood --help`.
- If a Blood language construct is not shown in local files or docs inside the container, inspect existing `.blood` files first and ask before guessing.
