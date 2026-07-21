---
name: docx2tex-converter
description: >
  Convert Chinese academic .docx files (with MathType OLE equations) to LaTeX
  using the transpect/docx2tex pipeline, which properly parses MathType
  equations into native LaTeX math mode (not images). Handles Java
  installation, docx2tex setup, conversion, and merging into an existing .tex
  file. Use when the user asks to convert a .docx to .tex, append docx content
  to a LaTeX paper, or convert Word equations to LaTeX formulas.
---

# DOCX to LaTeX Converter

Converts .docx files containing MathType equations to LaTeX using the
[transpect/docx2tex](https://github.com/transpect/docx2tex) pipeline.

## Prerequisites

- **Java JRE 17+** (Eclipse Temurin recommended). The pipeline uses XML
  Calabash which runs on Java.
- **docx2tex** cloned to a known location. Default expected at
  `D:\PJT_CodeX\docx2tex`.

## Workflow

### 1. Ensure Java is available

Check `java -version`. If not installed, download Eclipse Temurin JRE 17:

```powershell
$url = "https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jre/hotspot/normal/eclipse?project=jdk"
Invoke-WebRequest -Uri $url -OutFile "$env:TEMP\jre17.zip"
Expand-Archive -Path "$env:TEMP\jre17.zip" -DestinationPath "D:\PJT_CodeX\java17" -Force
```

Set PATH before running docx2tex:
```cmd
set PATH=D:\PJT_CodeX\java17\jdk-17.0.19+10-jre\bin;%PATH%
```

### 2. Ensure docx2tex is available

Clone if missing:
```cmd
git clone https://github.com/transpect/docx2tex D:\PJT_CodeX\docx2tex
cd D:\PJT_CodeX\docx2tex
git submodule update --init --recursive
```

### 3. Convert the .docx

Place the .docx file inside the docx2tex directory, then run:

```cmd
cd D:\PJT_CodeX\docx2tex
d2t.bat myfile.docx
```

Output is `myfile.tex` in the same directory.

### 4. Merge into target .tex

Extract the body (between `\begin{document}` and `\end{document}`) from the
generated .tex and insert it before `\end{document}` in the target paper:

```python
body = generated_content.split(r'\begin{document}')[1].split(r'\end{document}')[0]
target = target[:target.rfind(r'\end{document}')] + '\n' + body + '\n' + target[target.rfind(r'\end{document}'):]
```

### 5. Post-processing notes

The generated .tex uses `\({\ensuremath{...}}\)` for inline math and
`\begin{equation}...\end{equation}` for display math. These work in most
document classes. No conversion needed.

Image references use `\includegraphics{...}` paths relative to the media
extraction directory. Adjust paths to match the target paper's figure
directory.

## Key advantages over pandoc

- **MathType OLE equations** are properly parsed and converted to native
  LaTeX math mode (pandoc converts them to embedded .wmf images).
- Preserves `\mathcal`, `\mathbf`, `\mathrm`, subscripts, superscripts,
  braces, and set notation correctly.
- Handles Chinese text encoding properly.
