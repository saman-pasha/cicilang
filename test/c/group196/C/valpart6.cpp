// 1.6.214: ... of a lambda's call, and in a template's instance
struct P { int v; int a[2]; }; P gp;
template <class T> void f(T t) { T(t).v = 1; }
int main() {
  auto mk = [] { return P{}; }; auto rf = []() -> P & { return gp; };
  mk().v = 2;
  mk().a[1]++;
  rf().v = 3;
  [] { return P{}; }().v = 4;
}
