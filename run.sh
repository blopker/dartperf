#!/bin/bash
set -e

VERSIONS="3.0.7 3.1.5 3.2.6 3.3.4 3.4.4 3.5.4 3.6.2 3.7.3 3.8.3 3.9.4 3.10.9 3.11.2"
WARMUP=1
RUNS=5

echo "=== Dart Performance Benchmark ==="
echo ""

# --- JIT Benchmark (using pre-compiled snapshots) ---
echo ">>> JIT Benchmark (jit-snapshot)"
jit_args=()
for ver in $VERSIONS; do
  dart_bin="/opt/dart-$ver/dart-sdk/bin/dart"
  snapshot="/benchmark-jit-$ver.jit"
  if [ -x "$dart_bin" ] && [ -f "$snapshot" ]; then
    jit_args+=(-n "jit-$ver" "$dart_bin $snapshot")
  else
    echo "SKIP jit-$ver (dart=$( [ -x "$dart_bin" ] && echo ok || echo missing) snapshot=$( [ -f "$snapshot" ] && echo ok || echo missing))"
  fi
done

if [ ${#jit_args[@]} -eq 0 ]; then
  echo "ERROR: No JIT snapshots found!"
  ls -la /benchmark-jit-* 2>/dev/null || echo "No snapshot files exist"
  exit 1
fi

hyperfine --warmup "$WARMUP" --runs "$RUNS" --export-markdown /results-jit.md \
  "${jit_args[@]}"

echo ""

# --- AOT Benchmark ---
echo ">>> AOT Benchmark (compiled exe)"
aot_args=()
for ver in $VERSIONS; do
  exe="/benchmark-aot-$ver"
  if [ -x "$exe" ]; then
    aot_args+=(-n "aot-$ver" "$exe")
  fi
done

hyperfine --warmup "$WARMUP" --runs "$RUNS" --export-markdown /results-aot.md \
  "${aot_args[@]}"

echo ""
echo "=== Markdown Tables ==="
echo ""
echo "### JIT Results"
cat /results-jit.md
echo ""
echo "### AOT Results"
cat /results-aot.md
