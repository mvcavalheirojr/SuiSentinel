# Contributing to SuiSentinel

We welcome contributions! Please follow the **Git Flow** standard established for this project.

## Development Workflow

1.  **Fork** the repository.
2.  **Clone** your fork.
3.  **Branch off `develop`**:
    ```bash
    git checkout develop
    git checkout -b feature/my-new-feature
    ```
4.  **Implement** your changes.
5.  **Test**:
    - Run Move tests: `sui move test`
    - Run Rust tests: `cargo test`
6.  **Pull Request**: Submit PR targeting the `develop` branch (NOT `main`).

## Code Style
- **Rust**: Use `cargo fmt` before committing.
- **Move**: Follow standard Sui Move naming conventions.

## License
MIT
