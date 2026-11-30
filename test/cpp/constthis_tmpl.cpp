// A FUNCTION TEMPLATE'S INSTANCE THAT CALLS A NON-CONST MEMBER OF A CONST REFERENCE (1.6.83), at the body's line
struct S { int v; int get() { return v; } };
template <class T>
int f(const T &t) {
  int k = 1;
  return t.get() + k;
}
int main() {
  S s{};
  return f(s);
}
