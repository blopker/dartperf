# Dart Performance Over Time

Benchmarking Dart runtime performance across every point release from 3.0 to 3.11, testing both JIT (via jit-snapshot) and AOT (native exe).

## Benchmark

A single combined workload stressing CPU and memory allocation:

- **Binary trees** (depth 19) — heavy heap allocation + GC pressure
- **Matrix multiplication** (512x512) — pure CPU arithmetic
- **Sieve of Eratosthenes** (30M) — memory access + branching

## How it works

A single Docker image installs all 12 Dart SDKs side-by-side, pre-compiles the benchmark as both AOT executables and JIT snapshots, then uses [hyperfine](https://github.com/sharkdp/hyperfine) inside the container to get reliable timings without measuring Docker overhead.

## Usage

```
make run
```

This builds the Docker image and runs the full benchmark suite. First build downloads all SDKs and takes a while; subsequent runs use the Docker cache.

## Results (Apple M-series, Docker arm64)

**JIT and AOT runtime performance is flat from Dart 3.0 to 3.11.** No meaningful improvement across 12 releases — all versions fall within noise.

### JIT (jit-snapshot)

| Version | Mean [s] | Min [s] | Max [s] | Relative |
|:--------|-------:|------:|------:|--------:|
| 3.0.7   | 2.77 ± 0.42 | 2.03 | 3.09 | 1.13 |
| 3.1.5   | 2.95 ± 0.51 | 2.33 | 3.56 | 1.20 |
| 3.2.6   | 2.60 ± 0.28 | 2.38 | 3.07 | 1.06 |
| 3.3.4   | 2.50 ± 0.52 | 1.93 | 3.20 | 1.01 |
| 3.4.4   | 2.68 ± 0.57 | 1.86 | 3.31 | 1.09 |
| 3.5.4   | 2.75 ± 0.47 | 2.10 | 3.28 | 1.12 |
| 3.6.2   | 2.46 ± 0.45 | 1.81 | 2.97 | 1.00 |
| 3.7.3   | 2.82 ± 0.44 | 2.13 | 3.24 | 1.15 |
| 3.8.3   | 2.72 ± 0.42 | 2.23 | 3.10 | 1.10 |
| 3.9.4   | 2.99 ± 0.35 | 2.40 | 3.23 | 1.21 |
| 3.10.9  | 2.57 ± 0.39 | 2.00 | 2.90 | 1.04 |
| 3.11.2  | 2.98 ± 0.60 | 2.29 | 3.58 | 1.21 |

### AOT (native exe)

| Version | Mean [s] | Min [s] | Max [s] | Relative |
|:--------|-------:|------:|------:|--------:|
| 3.0.7   | 3.00 ± 0.24 | 2.74 | 3.27 | 1.06 |
| 3.1.5   | 3.14 ± 0.45 | 2.38 | 3.54 | 1.11 |
| 3.2.6   | 2.84 ± 0.60 | 2.11 | 3.36 | 1.00 |
| 3.3.4   | 3.01 ± 0.40 | 2.44 | 3.49 | 1.06 |
| 3.4.4   | 3.00 ± 0.37 | 2.58 | 3.43 | 1.06 |
| 3.5.4   | 3.00 ± 0.22 | 2.82 | 3.37 | 1.06 |
| 3.6.2   | 2.84 ± 0.39 | 2.53 | 3.49 | 1.00 |
| 3.7.3   | 3.04 ± 0.28 | 2.73 | 3.38 | 1.07 |
| 3.8.3   | 2.83 ± 0.47 | 2.34 | 3.44 | 1.00 |
| 3.9.4   | 3.27 ± 0.28 | 2.81 | 3.52 | 1.16 |
| 3.10.9  | 3.09 ± 0.26 | 2.89 | 3.52 | 1.09 |
| 3.11.2  | 3.04 ± 0.44 | 2.42 | 3.57 | 1.07 |

## Notes

- Earlier testing with `dart run` (no snapshot) showed a ~2x JIT speedup at 3.5, but this was entirely startup/compilation overhead — not runtime performance.
- Variance is high due to Docker's virtualization layer on macOS. Increase runs in `run.sh` for tighter numbers.
- The Dart team's current roadmap focuses on Wasm/web performance and tooling speed rather than native VM/AOT runtime improvements.
