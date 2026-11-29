struct S { int v; };
struct O { struct N { int v; }; int m(S s); };
int O::m(S s) {
  N n = static_cast<N>(s);
  return n.v;
}
int main() { O o; return o.m(S{1}); }
