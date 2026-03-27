/// Combined CPU + memory allocation benchmark for Dart.
/// - Binary trees: heavy allocation and GC pressure
/// - Matrix multiplication: pure CPU arithmetic
/// - Sieve of Eratosthenes: memory + branching

void main() {
  // --- Binary Trees (depth 18) ---
  const int minDepth = 4;
  const int maxDepth = 19;

  final stretchDepth = maxDepth + 1;
  var check = itemCheck(bottomUpTree(stretchDepth));

  final longLivedTree = bottomUpTree(maxDepth);

  for (var depth = minDepth; depth <= maxDepth; depth += 2) {
    final iterations = 1 << (maxDepth - depth + minDepth);
    check = 0;
    for (var i = 1; i <= iterations; i++) {
      check += itemCheck(bottomUpTree(depth));
    }
  }
  // Use longLivedTree to prevent optimization
  final treeCheck = itemCheck(longLivedTree) + check;

  // --- Matrix Multiplication (512x512) ---
  const n = 512;
  final a = List.generate(n, (i) => List.generate(n, (j) => (i * j + 1) * 0.001));
  final b = List.generate(n, (i) => List.generate(n, (j) => (i - j + 1) * 0.001));
  final c = List.generate(n, (_) => List.filled(n, 0.0));

  for (var i = 0; i < n; i++) {
    for (var k = 0; k < n; k++) {
      final aik = a[i][k];
      for (var j = 0; j < n; j++) {
        c[i][j] += aik * b[k][j];
      }
    }
  }

  // --- Sieve of Eratosthenes (10 million) ---
  const sieveSize = 30000000;
  final sieve = List.filled(sieveSize, true);
  sieve[0] = false;
  sieve[1] = false;
  for (var i = 2; i * i < sieveSize; i++) {
    if (sieve[i]) {
      for (var j = i * i; j < sieveSize; j += i) {
        sieve[j] = false;
      }
    }
  }
  var primeCount = 0;
  for (var i = 0; i < sieveSize; i++) {
    if (sieve[i]) primeCount++;
  }

  // Print results to prevent dead-code elimination
  print('tree=$treeCheck matrix=${c[n ~/ 2][n ~/ 2].toStringAsFixed(2)} primes=$primeCount');
}

// --- Binary tree helpers ---
class TreeNode {
  final TreeNode? left, right;
  TreeNode(this.left, this.right);
}

TreeNode bottomUpTree(int depth) {
  if (depth <= 0) return TreeNode(null, null);
  return TreeNode(bottomUpTree(depth - 1), bottomUpTree(depth - 1));
}

int itemCheck(TreeNode node) {
  if (node.left == null) return 1;
  return 1 + itemCheck(node.left!) + itemCheck(node.right!);
}
