struct V { int k; virtual int f(this V &s) { return 1; } static int g(this V &s) { return 1; } int h(this V &s) const { return 1; } int i(int, this V &s) { return 1; } int m(this V &s) & { return 1; } };
struct W { int k; int j(this const W &s = {}) { return 1; } int o(this W &s) volatile { return 1; } };
struct X { int k; friend int ff(this X &s) { return 1; }
  X(this X &s) {} X(const X &) {} };
int z(this int i) { return i; }
int main() { return 0; }
