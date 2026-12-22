#!/bin/bash
set -e
git config --global --add safe.directory /app 2>/dev/null || true
source ./venv/bin/activate

HASH_DB="build/.tikz_hashes.tsv"
mkdir -p build/html/_images build/doctrees

limpiar_tikz() {
    git config --global --add safe.directory /app 2>/dev/null || true
    mkdir -p "$(dirname "$HASH_DB")" build/html/_images
    touch "$HASH_DB"

    local tmp_hashes changed_files
    tmp_hashes=$(mktemp)
    changed_files=$(mktemp)

    while IFS= read -r -d '' file; do
        local hash prev_hash
        hash=$(sha256sum "$file" | awk '{print $1}')
        printf '%s\t%s\n' "$file" "$hash" >> "$tmp_hashes"

        prev_hash=$(awk -F'\t' -v f="$file" '$1 == f {print $2}' "$HASH_DB" | tail -n 1)
        if [ "$hash" != "$prev_hash" ]; then
            printf '%s\n' "$file" >> "$changed_files"
            echo "[TikZ-Cleaner] Cambio detectado: $file"
        fi
    done < <(find source -type f \( -name '*.rst' -o -name '*.tex' \) -print0)

    if [ -s "$changed_files" ]; then
        while IFS= read -r file; do
            if [[ "$file" == *.rst ]]; then
                local rel="${file#source/}"
                rel="${rel%.rst}"
                rm -f "build/doctrees/${rel}.doctree" "build/html/${rel}.html" 2>/dev/null || true
                echo "[TikZ-Cleaner] Invalidado: ${rel}"
            elif [[ "$file" == *.tex ]]; then
                local base
                base=$(basename "$file" .tex)

                # Solo archivos .rst (nunca conf.py ni logs de latexmk)
                while IFS= read -r rst_file; do
                    local rel="${rst_file#source/}"
                    rel="${rel%.rst}"
                    local html_file="build/html/${rel}.html"

                    # Borra solo los tikz-*.svg referenciados en esa página HTML
                    if [ -f "$html_file" ]; then
                        grep -oE 'tikz-[a-f0-9]+\.svg' "$html_file" 2>/dev/null | sort -u | while read -r svg_name; do
                            rm -f "build/html/_images/${svg_name}" 2>/dev/null || true
                            echo "[TikZ-Cleaner] SVG borrado: ${svg_name}"
                        done
                    fi

                    rm -f "build/doctrees/${rel}.doctree" "$html_file" 2>/dev/null || true
                    echo "[TikZ-Cleaner] Doctree/HTML invalidado por .tex: ${rel}"
                done < <(grep -rlE --include='*.rst' "$base(\.tex)?" source 2>/dev/null || true)
            fi
        done < "$changed_files"

        mv "$tmp_hashes" "$HASH_DB"
    else
        rm -f "$tmp_hashes"
        echo "[TikZ-Cleaner] Sin cambios."
    fi

    rm -f "$changed_files"
}
export -f limpiar_tikz
export HASH_DB

sphinx-autobuild source build/html \
  --host 0.0.0.0 \
  --port 8000 \
  --pre-build "bash -c 'limpiar_tikz'" \
  --watch source \
  --ignore "build/*" \
  --ignore "*.log" \
  --ignore "*.fdb_latexmk" \
  --ignore "*.fls" \
  --ignore "*.aux"
