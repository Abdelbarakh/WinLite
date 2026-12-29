<p align="center"><img src="logo.svg" alt="WinLite logo" width="100"></p>

**[Live project website](https://abdelbarakh.github.io/WinLite/)** · [How it works — 11 languages](HOW_IT_WORKS.md) · [Technical architecture](ARCHITECTURE.md)

# WinLite
A recovered Windows 11 user-session prototype (22 November 2026). **Work in progress; not validated on Windows.** It prompts the user to select applications and requests graceful window closure. Normal Mode reopens saved executable paths. No Windows service, registry, startup or power-plan changes. No performance gains have been measured.

## Quick start (personal Windows test VM only)
Review the scripts before use. Save work and close sensitive tabs first. Use PowerShell according to the machine's existing execution policy. The original CMD wrappers are withheld because they bypassed execution policy.
```powershell
.\Minimal-Mode.ps1
.\Normal-Mode.ps1
```
Do not run on managed devices without authorization. The current Normal Mode trusts paths in the local state file; inspect and protect it. Reopening does not restore unsaved work or browser tabs. Do not treat the script as a validated rollback tool.

## Documentation
[Status](STATUS.md) | [Roadmap](ROADMAP.md) | [Security](SECURITY.md) | [Architecture](ARCHITECTURE.md) | [Case study](CASE_STUDY.md)

The original source was recovered without its Git history. Personal AI-assisted development; individual authorship split not independently established.

