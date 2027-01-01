struct S { int v; };
S f() { return S{1}; }
namespace n { struct M { int v; }; }
int main() {
  n::M m = n::M(f());
  return m.v;
}
