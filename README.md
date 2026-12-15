# greenprofiler.github.io

Static website and cross-platform CLI installers for [Green Profiler](https://github.com/greenprofiler/greenprofiler), a zero-dependency Rust CLI for process-level CPU energy accounting, static code quality analysis, and multi-user capacity simulation.

- Website: [greenprofiler.github.io](https://greenprofiler.github.io)
- Core CLI repository: [greenprofiler/greenprofiler](https://github.com/greenprofiler/greenprofiler)
- Latest release: [v1.9.2 on GitHub Releases](https://github.com/greenprofiler/greenprofiler/releases/latest)

## CLI installation

The scripts in `install/` download prebuilt `v1.9.2` archives from [GitHub Releases](https://github.com/greenprofiler/greenprofiler/releases/latest) and expose both `greenprofiler` and the short `gp` command.

### macOS and Linux

```bash
curl -fsSL https://greenprofiler.github.io/install/install.sh | bash
```

### Windows (PowerShell)

```powershell
irm https://greenprofiler.github.io/install/install.ps1 | iex
```

### Windows (Command Prompt)

```cmd
curl -fsSL https://greenprofiler.github.io/install/install.cmd -o install.cmd && install.cmd && del install.cmd
```

Open a new terminal (or reload your shell profile) and confirm the binary is on `PATH`:

```bash
greenprofiler version
gp version
```

For offline environments, download the standalone zip archives directly from [GitHub Releases](https://github.com/greenprofiler/greenprofiler/releases/latest).

## Installer behavior

| Script                                       | Supported targets                     | Release archive                                                | Install directory                  | Environment changes                                                                                                                                               |
| -------------------------------------------- | ------------------------------------- | -------------------------------------------------------------- | ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`install/install.sh`](install/install.sh)   | Linux (`x64`), macOS (`x64`, `arm64`) | `GreenProfiler-v1.9.2-{linux-x64,darwin-x64,darwin-arm64}.zip` | `~/.greenprofiler/bin`             | Adds install directory to `PATH` and adds `alias gp="greenprofiler"` in `~/.zshrc`, `~/.config/fish/conf.d/greenprofiler.fish`, `~/.bashrc`, or `~/.bash_profile` |
| [`install/install.ps1`](install/install.ps1) | Windows (`x64`)                       | `GreenProfiler-v1.9.2-windows-x64.zip`                         | `%USERPROFILE%\.greenprofiler\bin` | Appends install directory to User `Path` and adds a `gp` function to PowerShell profile(s) to override the built-in `Get-ItemProperty` alias                      |
| [`install/install.cmd`](install/install.cmd) | Windows (`x64`)                       | `GreenProfiler-v1.9.2-windows-x64.zip`                         | `%USERPROFILE%\.greenprofiler\bin` | Appends install directory to User `Path` and copies both `greenprofiler.exe` and `gp.exe`                                                                         |

## Repository structure

```text
.
├── index.html          # Landing page, OS install switcher, and CLI commands reference
├── assets/
│   ├── leaf.png        # Favicon and navigation icon
│   └── logo.png        # Hero logo
├── install/
│   ├── install.sh      # macOS and Linux installer (bash, zsh, fish)
│   ├── install.ps1     # Windows PowerShell installer
│   └── install.cmd     # Windows Command Prompt installer
├── LICENSE             # MIT License
└── README.md
```

## License

This repository is licensed under the [MIT License](LICENSE). For CLI source code, bug reports, and full documentation, visit [greenprofiler/greenprofiler](https://github.com/greenprofiler/greenprofiler).
