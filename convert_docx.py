"""
Convert .docx to .tex using transpect/docx2tex and merge into target .tex.

Usage: python convert_docx.py <docx_path> <target_tex_path> [docx2tex_dir] [java_home]
"""
import subprocess, sys, os, re, shutil, tempfile, zipfile

DOCX2TEX = r"D:\PJT_CodeX\docx2tex"
JAVA_HOME = r"D:\PJT_CodeX\java17\jdk-17.0.19+10-jre"

def find_java():
    """Locate java.exe, checking JAVA_HOME first."""
    paths = [
        os.path.join(JAVA_HOME, "bin", "java.exe"),
        os.path.join(os.environ.get("JAVA_HOME", ""), "bin", "java.exe"),
        "java.exe",
    ]
    for p in paths:
        try:
            subprocess.run([p, "-version"], capture_output=True, timeout=10)
            return p
        except Exception:
            continue
    return None

def run_docx2tex(docx_path, docx2tex_dir):
    """Run d2t.bat and return path to generated .tex file."""
    # Copy docx into docx2tex dir
    docx_name = os.path.basename(docx_path)
    dest_docx = os.path.join(docx2tex_dir, docx_name)
    shutil.copy2(docx_path, dest_docx)

    java_bin = os.path.dirname(find_java())

    # Run d2t.bat with java in PATH
    env = os.environ.copy()
    env["PATH"] = java_bin + ";" + env.get("PATH", "")

    bat = os.path.join(docx2tex_dir, "d2t.bat")
    result = subprocess.run(
        [bat, docx_name],
        cwd=docx2tex_dir,
        env=env,
        capture_output=True,
        text=True,
        timeout=120,
        shell=True,
    )

    tex_name = os.path.splitext(docx_name)[0] + ".tex"
    tex_path = os.path.join(docx2tex_dir, tex_name)

    if not os.path.exists(tex_path):
        print(f"ERROR: d2t.bat failed\nSTDOUT:\n{result.stdout}\nSTDERR:\n{result.stderr}")
        sys.exit(1)

    print(result.stdout)
    return tex_path

def extract_body(tex_content):
    """Extract content between \begin{document} and \end{document}."""
    m = re.search(r"\\begin\{document\}(.*?)\\end\{document\}", tex_content, re.DOTALL)
    if m:
        return m.group(1).strip()
    return ""

def merge_into_target(body, target_path):
    """Insert body before \end{document} in target .tex."""
    with open(target_path, "r", encoding="utf-8") as f:
        target = f.read()

    end = target.rfind(r"\end{document}")
    if end < 0:
        print("ERROR: target .tex has no \\end{document}")
        sys.exit(1)

    new_content = target[:end] + "\n\n% ==== docx2tex conversion ====\n" + body + "\n\n" + target[end:]

    with open(target_path, "w", encoding="utf-8") as f:
        f.write(new_content)

    print(f"OK: merged {len(body)} chars into {target_path}")


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)

    docx_path = sys.argv[1]
    target_tex = sys.argv[2]
    d2t_dir = sys.argv[3] if len(sys.argv) > 3 else DOCX2TEX
    jhome = sys.argv[4] if len(sys.argv) > 4 else JAVA_HOME
    JAVA_HOME = jhome

    java = find_java()
    if not java:
        print("ERROR: Java not found. Install JRE 17+ or set JAVA_HOME.")
        sys.exit(1)
    print(f"Java: {java}")

    tex_path = run_docx2tex(docx_path, d2t_dir)

    with open(tex_path, "r", encoding="utf-8") as f:
        body = extract_body(f.read())

    merge_into_target(body, target_tex)
