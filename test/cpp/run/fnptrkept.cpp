// pointers to functions that their functions fit, beside 1.6.73's rule of a function of another type
#include <cstdio>
#include <string>
typedef int I;
struct K { int v; };
int a1(const int x) { return x + 1; }
int a2(I x) { return x * 2; }
int a3(const K &k) { return k.v; }
int a4(int *p) { return *p; }
long a5(const char *s) { return (long)std::string(s).size(); }
void a6(int &r) noexcept { r = 7; }
int a7(std::string s) { return (int)s.size(); }
struct M { int (*cb)(int); void set(int (*f)(int)) { cb = f; } int run(int x) { return cb(x); } };
int main() {
  int (*p1)(int) = a1; int (*p2)(int) = &a2; int (*p3)(const K &) = a3; int (*p4)(int *) = a4;
  long (*p5)(const char *) = a5; void (*p6)(int &) = a6; void (*p6n)(int &) noexcept = a6; int (*p7)(std::string) = a7;
  int z = 3, w = 0; K k{9}; M m; m.set(a1); M *pm = &m; pm->set(a2);
  p6(w); p6n(w);
  std::printf("%d %d %d %d %ld %d %d %d\n", p1(1), p2(2), p3(k), p4(&z), p5("abc"), w, p7("xy"), m.run(5));
  return 0;
}
