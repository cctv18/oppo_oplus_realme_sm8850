#!/usr/bin/env bash
set -euo pipefail

patch_dir="$(cd "$2" && pwd)"
cd "$1"

apply_patch_once() {
  local file="$patch_dir/$1"
  if patch -p1 --batch --forward --reverse --dry-run --fuzz=0 < "$file" >/dev/null 2>&1; then
    echo "补丁已应用: $1"
    return 0
  fi
  echo "应用压缩补丁: $1"
  patch -p1 --batch --forward --dry-run --fuzz=3 < "$file"
  patch -p1 --batch --forward --fuzz=3 --no-backup-if-mismatch < "$file"
}

apply_patch_once 001-lz4.patch
# Only vendor F2FS trees that build a second copy of the accelerator need this change.
if grep -qF 'lz4armv8/' fs/f2fs/Makefile fs/f2fs/compress.c; then
  apply_patch_once 001-lz4-f2fs.patch
fi
apply_patch_once 002-zstd.patch
apply_patch_once 002-zstd-bmi2.patch
apply_patch_once 003-zstd-zram-backend.patch
