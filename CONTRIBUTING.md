# Contributing to iAI

Thank you for your interest in contributing to iAI!

## How to Contribute

1. **Fork** the repository and create your branch from `master`.
2. **Make your changes** in a focused, atomic commit.
3. **Test** your changes (run `Invoke-Pester` if tests exist, or manually verify the module loads and functions work).
4. **Update documentation** as needed (README, help comments, CHANGELOG).
5. Submit a **Pull Request** with a clear description of the changes.

## Code Style

- Follow standard PowerShell best practices and the style used in existing functions.
- Use approved verbs for exported functions.
- Include proper comment-based help for all public functions.
- Keep sensitive information out of the code (use the existing credential handling patterns).

## Reporting Issues

Please use the GitHub issue tracker. Include:

- PowerShell version (`$PSVersionTable`)
- Steps to reproduce
- Expected vs actual behavior

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code.

## Questions?

Open a discussion or issue. We're happy to help!
