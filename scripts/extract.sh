#!/usr/bin/env bash
set -euo pipefail

# Uso: ./extract.sh <pasta> <prefixo> <quantidade> [extensao]
#      ./extract.sh -a <pasta>
# Ex.:  ./extract.sh ./downloads parte 12 zip
#       ./extract.sh ./downloads parte 12 tar.gz
#       ./extract.sh -a ./downloads      (extrai todos os compactados da pasta)

USAGE="Uso: $0 <pasta> <prefixo> <quantidade> [extensao=zip]
     $0 -a <pasta>"

ALL=0
if [ "${1:-}" = "-a" ]; then
    ALL=1
    shift
    WHERE_IS="${1:?$USAGE}"
else
    WHERE_IS="${1:?$USAGE}"
    PATTERN="${2:?Prefixo dos arquivos obrigatorio}"
    FILES_QNT="${3:?Quantidade de arquivos obrigatoria}"
    EXT="${4:-zip}"
fi

# Extensões reconhecidas no modo -a (as mais longas primeiro)
KNOWN_EXTS=(tar.gz tar.bz2 tar.xz tgz tbz2 txz tar zip 7z rar gz bz2 xz)

SEVENZ=""

check_and_install_7zip() {
    if command -v 7z &>/dev/null; then
        SEVENZ=7z
        return 0
    elif command -v 7zz &>/dev/null; then
        SEVENZ=7zz
        return 0
    fi

    echo "7-Zip não encontrado. Instalando..."

    if command -v pacman &>/dev/null; then
        sudo pacman -S --noconfirm p7zip
    elif command -v apt &>/dev/null; then
        sudo apt update && sudo apt install -y p7zip-full
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y p7zip p7zip-plugins
    elif command -v zypper &>/dev/null; then
        sudo zypper install -y p7zip-full
    elif command -v apk &>/dev/null; then
        sudo apk add p7zip
    else
        echo "Gerenciador de pacotes não reconhecido. Instale o 7-Zip manualmente." >&2
        exit 1
    fi
    SEVENZ=7z
}

extract_one() {
    local file="$1"
    local ext="$2"

    case "$ext" in
        tar|tar.gz|tgz|tar.bz2|tbz2|tar.xz|txz)
            tar -xf "$file"
            ;;
        rar)
            if command -v unrar &>/dev/null; then
                unrar x -o+ "$file"
            else
                "$SEVENZ" x "$file" -y
            fi
            ;;
        *)
            "$SEVENZ" x "$file" -y
            ;;
    esac
}

# Imprime a extensão reconhecida de um arquivo (vazio se não for compactado)
detect_ext() {
    local lower="${1,,}" e
    for e in "${KNOWN_EXTS[@]}"; do
        if [[ "$lower" == *".$e" ]]; then
            echo "$e"
            return 0
        fi
    done
    return 0
}

process_file() {
    local file="$1" ext="$2"
    echo "Extraindo: $file"
    if extract_one "$file" "$ext"; then
        rm -- "$file"
    else
        echo "Erro ao extrair '$file'. Arquivo mantido." >&2
    fi
}

check_and_install_7zip

cd "$WHERE_IS"

if [ "$ALL" -eq 1 ]; then
    shopt -s nullglob
    found=0
    for file in *; do
        [ -f "$file" ] || continue
        ext=$(detect_ext "$file")
        [ -n "$ext" ] || continue
        found=$((found + 1))
        process_file "$file" "$ext"
    done

    if [ "$found" -eq 0 ]; then
        echo "Nenhum arquivo compactado encontrado em '$WHERE_IS'." >&2
    fi
else
    for ((n = 1; n <= FILES_QNT; n++)); do
        file=$(printf "%s%03d.%s" "$PATTERN" "$n" "$EXT")

        if [ ! -f "$file" ]; then
            echo "Aviso: '$file' não encontrado, pulando." >&2
            continue
        fi

        process_file "$file" "$EXT"
    done
fi
