struct M { ~M() {} int v; };
union U { M m; int i; };
struct W { U u; int k; int get() { return k; } };
int main() {
  W w{{}, 1};
  return w.get();
}
