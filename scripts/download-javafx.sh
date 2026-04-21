#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

JAVA_FX_VERSION="${JAVA_FX_VERSION:-21.0.10}"
SDK_DIR_NAME="javafx-sdk-21"
INSTALL_DIR="${REPO_ROOT}/lib/${SDK_DIR_NAME}"
LIB_DIR="${INSTALL_DIR}/lib"
ARCHIVE_BASENAME="openjfx-${JAVA_FX_VERSION}"
TEMP_DIR="${REPO_ROOT}/lib/.javafx-download"

detect_classifier() {
    local os_name arch_name
    os_name="$(uname -s)"
    arch_name="$(uname -m)"

    case "${os_name}" in
        Darwin)
            case "${arch_name}" in
                arm64|aarch64) echo "osx-aarch64" ;;
                x86_64) echo "osx-x64" ;;
                *)
                    echo "Unsupported macOS architecture: ${arch_name}" >&2
                    exit 1
                    ;;
            esac
            ;;
        Linux)
            case "${arch_name}" in
                x86_64) echo "linux-x64" ;;
                aarch64|arm64) echo "linux-aarch64" ;;
                *)
                    echo "Unsupported Linux architecture: ${arch_name}" >&2
                    exit 1
                    ;;
            esac
            ;;
        *)
            echo "Unsupported operating system: ${os_name}" >&2
            echo "Use the PowerShell script on Windows, or install the JavaFX SDK manually." >&2
            exit 1
            ;;
    esac
}

require_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "Required command not found: $1" >&2
        exit 1
    fi
}

main() {
    local classifier archive_name download_url archive_path extracted_dir

    if [[ -f "${LIB_DIR}/javafx.base.jar" ]]; then
        echo "JavaFX SDK already present at ${INSTALL_DIR}"
        exit 0
    fi

    require_command curl
    require_command unzip

    classifier="$(detect_classifier)"
    archive_name="${ARCHIVE_BASENAME}_${classifier}_bin-sdk.zip"
    download_url="https://download2.gluonhq.com/openjfx/${JAVA_FX_VERSION}/${archive_name}"
    archive_path="${TEMP_DIR}/${archive_name}"
    extracted_dir="${TEMP_DIR}/javafx-sdk-${JAVA_FX_VERSION}"

    rm -rf "${TEMP_DIR}"
    mkdir -p "${TEMP_DIR}" "${REPO_ROOT}/lib"

    echo "Downloading JavaFX SDK ${JAVA_FX_VERSION} for ${classifier}"
    echo "URL: ${download_url}"
    curl -fL "${download_url}" -o "${archive_path}"

    echo "Extracting archive"
    unzip -q "${archive_path}" -d "${TEMP_DIR}"

    if [[ ! -d "${extracted_dir}" ]]; then
        echo "Expected extracted directory not found: ${extracted_dir}" >&2
        exit 1
    fi

    rm -rf "${INSTALL_DIR}"
    mv "${extracted_dir}" "${INSTALL_DIR}"
    rm -rf "${TEMP_DIR}"

    echo "JavaFX SDK installed at ${INSTALL_DIR}"
    echo "Next: ant run -Dmain.class=com.example.Main"
}

main "$@"
