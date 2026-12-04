# AxiTests

A collection of complete Axi projects for testing the Axi CLI, interpreter, imports, and native build pipeline.

## Automated builds

GitHub Actions automatically downloads and installs the latest Axi Windows x64 release, then builds every project containing an `axi.toml` on pushes, pull requests, and manual workflow runs.

The workflow is located at `.github/workflows/build-tests.yml`.

## Build locally

Install Axi and make sure `axi.bat` is available on your PATH. Then run this from the repository root in PowerShell:

```powershell
.\build-tests.ps1
```

Native builds require Windows and Microsoft C++ Build Tools with `cl.exe` available.

## Run a project

Open a project directory in PowerShell and run:

```powershell
axi check
axi run
axi build
```

For a single-file test, run the source file directly:

```powershell
axi check src/main.axi
axi run src/main.axi
axi build src/main.axi
```

## Projects

| Project | Coverage |
| --- | --- |
| `01_HelloWorld` | Project manifest, entry point, output |
| `02_Variables` | Variables, strings, numbers, concatenation |
| `03_Arithmetic` | Numeric expressions and precedence |
| `04_Functions` | Function declarations, calls, return values |
| `05_Builtins` | Standard built-in functions |
| `06_Arrays` | Array literals and array standard library |
| `07_Strings` | String standard library |
| `08_StdlibMath` | Standard-library imports |
| `09_MultiFile` | Relative source imports |
| `10_Combined` | A small integrated application |

Each directory is an independent Axi project with its own `axi.toml` and `src/main.axi`. Tests are intentionally small so failures are easy to isolate.
