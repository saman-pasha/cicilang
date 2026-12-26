extern "C" int printf(const char *, ...);
namespace c0 {
struct path { int v; }; struct F { int w; F(int a) : w(a) {} };
int run() { int r = 0, a[2] = {3, 4}; for (const int &path : a) { F probe(path); r += probe.w; } return r; }
}
namespace c1 {
struct path { int v; }; struct F { int w; F(int a) : w(a) {} };
int run() { int r = 0; for (int path = 0; path < 3; ++path) { F probe(path); r += probe.w; } if (int path = 5) { F probe(path); r += probe.w; } while (int path = r > 5 ? 0 : 1) { F q(path); r += q.w; if (r > 20) break; r = 9; } return r; }
}
namespace c2 {
struct path { int v; }; struct F { int w; F(int a) : w(a) {} }; struct P { int a, b; }; template <class T> struct Q { T t; };
int run() { int r = 0; P ps[2] = {{1, 2}, {3, 4}}; for (auto [path, Q] : ps) { F probe(path); r += probe.w * Q; } for (auto &path : ps) { P c(path); r += c.a; } path pp[2] = {{1}, {2}}; for (path x : pp) { path y(x); r += y.v; } path z{5}; F u(z.v); return r + u.w; }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run());
  printf(" = %d\n", c1::run());
  printf(" = %d\n", c2::run());
}
