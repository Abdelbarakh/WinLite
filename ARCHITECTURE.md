# Architecture
```mermaid
flowchart LR
A[User selection] --> B[Minimal Mode]
B --> C[Request graceful window close]
C --> D[last-session.json]
D --> E[Normal Mode]
E --> F[Start recorded application]
```
Only visible windows are selected. State is overwritten per run. Restart is best-effort, not a complete system rollback.
