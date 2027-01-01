// ... its names declared again in the body, and what it binds none of, clang++'s words
struct O { bool h; int v; };
int f(O o) {
  for (auto [i, j] = o; j < 3; j++) {
    int i = 3;
  }
  for (auto [i, j] = o; i;) { { int j = 1; } i = false; }
  for (auto [i, j, k] = o; i;) i = false;
  for (auto &[i, j] = O{true, 1}; i;) i = false;
  return 0;
}
