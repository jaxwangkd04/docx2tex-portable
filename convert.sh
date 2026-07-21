# ============================================================
# docx2tex Portable - Self-contained DOCX to LaTeX converter
# Usage: ./convert.sh myfile.docx [output_dir]
# ============================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DOCX="$1"
OUT_DIR="$2"

if [ -z "$DOCX" ]; then
    echo "Usage: ./convert.sh myfile.docx [output_dir]"
    exit 1
fi

# Step 1: Ensure Java
JRE_DIR="$SCRIPT_DIR/jre"
JAVA_EXE=""

if [ -d "$JRE_DIR" ]; then
    JAVA_EXE=$(find "$JRE_DIR" -name "java" -type f 2>/dev/null | head -1)
fi

if [ -z "$JAVA_EXE" ]; then
    echo "[1/3] Java JRE not found. Downloading Eclipse Temurin 17..."
    JRE_URL="https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jre/hotspot/normal/eclipse?project=jdk"
    JRE_ARCHIVE="$SCRIPT_DIR/jre.tar.gz"
    curl -L -o "$JRE_ARCHIVE" "$JRE_URL"
    mkdir -p "$JRE_DIR"
    tar -xzf "$JRE_ARCHIVE" -C "$JRE_DIR" --strip-components=1
    rm "$JRE_ARCHIVE"
    JAVA_EXE="$JRE_DIR/bin/java"
    echo "       Java installed."
else
    echo "[1/3] Java found at $JAVA_EXE"
fi

# Step 2: Ensure docx2tex
D2T_DIR="$SCRIPT_DIR/docx2tex"

if [ ! -f "$D2T_DIR/d2t" ]; then
    echo "[2/3] docx2tex not found. Cloning from GitHub..."
    rm -rf "$D2T_DIR"
    git clone https://github.com/transpect/docx2tex "$D2T_DIR"
    cd "$D2T_DIR"
    git submodule update --init --recursive
    cd "$SCRIPT_DIR"
    echo "       docx2tex installed."
else
    echo "[2/3] docx2tex found."
fi

# Step 3: Copy docx and run
echo "[3/3] Running conversion..."
cp "$DOCX" "$D2T_DIR/"

DOCX_NAME=$(basename "$DOCX")
export PATH="$(dirname "$JAVA_EXE"):$PATH"

cd "$D2T_DIR"

if [ -z "$OUT_DIR" ]; then
    ./d2t "$DOCX_NAME"
else
    ./d2t "$DOCX_NAME" "" "$OUT_DIR"
fi

cd "$SCRIPT_DIR"

TEX_NAME="${DOCX_NAME%.docx}.tex"
if [ -f "$D2T_DIR/$TEX_NAME" ]; then
    echo ""
    echo "============================================"
    echo " Conversion complete!"
    echo " Output: $D2T_DIR/$TEX_NAME"
    echo "============================================"
fi
