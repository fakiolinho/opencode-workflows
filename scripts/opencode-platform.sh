#!/usr/bin/env bash
set -euo pipefail

raw_os=$(uname -s)
case "$raw_os" in
  Darwin*) os=darwin ;;
  Linux*) os=linux ;;
  MINGW* | MSYS* | CYGWIN*) os=windows ;;
  *) os=$(printf '%s' "$raw_os" | tr '[:upper:]' '[:lower:]') ;;
esac

arch=$(uname -m)
case "$arch" in
  aarch64) arch=arm64 ;;
  x86_64) arch=x64 ;;
esac

libc=system
if [ "$os" = linux ]; then
  libc=glibc
  if [ -f /etc/alpine-release ]; then
    libc=musl
  elif command -v ldd >/dev/null 2>&1; then
    ldd_out=$(ldd --version 2>&1 || true)
    case "$ldd_out" in
      *[Mm][Uu][Ss][Ll]*) libc=musl ;;
    esac
  fi
fi

baseline=default
if [ "$arch" = x64 ]; then
  case "$os" in
    linux)
      if ! grep -qwi avx2 /proc/cpuinfo 2>/dev/null; then
        baseline=baseline
      fi
      ;;
    darwin)
      if [ "$(sysctl -n hw.optional.avx2_0 2>/dev/null || echo 0)" != "1" ]; then
        baseline=baseline
      fi
      ;;
    windows)
      ps="(Add-Type -MemberDefinition \"[DllImport(\"\"kernel32.dll\"\")] public static extern bool IsProcessorFeaturePresent(int ProcessorFeature);\" -Name Kernel32 -Namespace Win32 -PassThru)::IsProcessorFeaturePresent(40)"
      out=""
      if command -v powershell.exe >/dev/null 2>&1; then
        out=$(powershell.exe -NoProfile -NonInteractive -Command "$ps" 2>/dev/null || true)
      elif command -v pwsh >/dev/null 2>&1; then
        out=$(pwsh -NoProfile -NonInteractive -Command "$ps" 2>/dev/null || true)
      fi
      out=$(printf '%s' "$out" | tr -d '\r' | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')
      if [ "$out" != "true" ] && [ "$out" != "1" ]; then
        baseline=baseline
      fi
      ;;
  esac
fi

printf '%s-%s-%s-%s\n' "$os" "$arch" "$libc" "$baseline"
