struct S { int v; };
S f() { return S{1}; }
struct M { int v; };
int main() {
  M m = ::M(f());
  return m.v;
}
