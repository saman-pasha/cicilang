struct S { int v; };
S f() { return S{1}; }
namespace n { struct M { int v; }; }
int g(n::M m) { return m.v; }
int main() {
  return g(n::M(f()));
}
