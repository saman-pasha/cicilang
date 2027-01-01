struct S { int v; };
struct M { int v; };
int main() {
  S s{1};
  M m = static_cast<M>(s);
  return m.v;
}
