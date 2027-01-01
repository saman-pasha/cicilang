// 1.6.214: a trailing result in a pointer's and a reference's declarator
extern "C" int printf(const char *, ...);
int f(int x) { return x; }
auto (*fp)(int) -> int = f;
auto (*gp)(int, char) -> double;
auto (*&rp)(int) -> int = fp;
struct S { auto (*m)(int) -> int = f; };
int g(auto (*p)(int) -> int) { return p(3); }
int (&row(int (&m)[2][3], int i))[3] { return m[i]; }
int (*prow(int (&m)[2][3], int i))[3] { return &m[i]; }
int main() {
  auto (*l)(int) -> int = f; S s;
  printf("%d %d %d %d %d %d\n", l(1), s.m(2), g(f), fp(4), rp(5), gp != nullptr);
  int m[2][3] = {{1, 2, 3}, {4, 5, 6}}; row(m, 1)[2] = 60;
  printf("%d %d\n", m[1][2], (*prow(m, 0))[1]);
}
