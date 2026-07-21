# docx2tex Portable

Self-contained DOCX to LaTeX converter. Converts `.docx` files (with MathType equations) to `.tex` with proper LaTeX math mode — no manual Java installation required.

## Quick Start

```cmd
git clone https://github.com/YOUR_USERNAME/docx2tex-portable.git
cd docx2tex-portable
convert.bat myfile.docx
```

On first run, the script automatically:
1. Downloads Eclipse Temurin JRE 17 (~40 MB, one-time)
2. Clones [transpect/docx2tex](https://github.com/transpect/docx2tex) with submodules
3. Runs the conversion

Output: `docx2tex/myfile.tex`

## Requirements

- **Windows**: Git, PowerShell (built-in)
- **Linux/Mac**: Git, curl, tar (built-in)

No pre-installed Java needed.

## Usage

```
convert.bat myfile.docx [output_directory]
```

### With Codex (AI assistant)

Place `SKILL.md` into `~/.codex/skills/docx2tex-converter/` and Codex will
automatically use this pipeline when asked to convert docx to tex.

## What it does

The core conversion is powered by [transpect/docx2tex](https://github.com/transpect/docx2tex),
which properly handles:
- **MathType OLE equations** → native LaTeX `\mathcal{}`, `\mathbf{}`, subscripts, etc.
- Chinese text encoding
- Paragraph styles, fonts, and basic formatting

This is NOT the same as pandoc which converts MathType equations to embedded images.

## Structure

```
docx2tex-portable/
├── convert.bat          # Windows entry point
├── convert.sh           # Linux/Mac entry point
├── .gitignore           # Ignores jre/ and docx2tex/
├── README.md
└── SKILL.md             # Codex skill definition
```

On first run, the following are auto-created:
```
docx2tex-portable/
├── jre/                 # Downloaded JRE (not in git)
└── docx2tex/            # Cloned tool (not in git)
```
