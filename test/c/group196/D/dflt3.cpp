// ... of a file's enumerator, thread's object, reference, array and function, of a namespace's, of a class's static member, constant and enumerator (1.6.196)
#include <cstdio>
#include <string>
enum G { EN = 6 }; int x = 5; thread_local int th = 9; int &rf = x; int arr[2] = { 3, 4 }; struct P { int q; } pq = { 11 };
int h1(int a = EN, int b = th, int c = rf) { return a * 100 + b * 10 + c; } int h2(int a = arr[1] + pq.q) { return a; } int g(int a) { return a + 100; } int h3(int (*p)(int) = g, int a = g(1)) { return p(a); }
namespace n { int ny = 21; int h(int a = ny, int b = x) { return a + b; } }
struct S { static int k; static const int ck = 13; enum { SE = 17 }; int m(int a = k, int b = ck, int c = SE) { return a * 10000 + b * 100 + c; } static int st(int a = k) { return a; } int d = x; int e = k; S() { } S(int x) : v(x) { } int v = 0; }; int S::k = 8;
struct A { int a; int b = x; int c = g(1); };
int lam(int (*p)() = [] { int x = 2; return x + 1; }) { return p(); }
int main() {
  int EN = 1, x = 1, th = 1, rf = 1, arr[2] = { 0, 0 }, pq = 0, ny = 0, k = 0, ck = 0, SE = 0, npos = 1; { int g = 4; std::printf("%d %d\n", h3(), g); }
  std::printf("%d %d %d\n", h1(), h2(), n::h()); S s, t(3); std::printf("%d %d %d %d %d %d\n", s.m(), S::st(), s.d, s.e, t.d, t.e); A a{1}; A b = { 2 }; std::printf("%d %d %d\n", a.b, a.c, b.b);
  std::string w = "hello"; std::printf("%s %d %d\n", w.substr(npos).c_str(), (int)w.find("l"), lam()); return EN + x + th + rf + arr[0] + pq + ny + k + ck + SE - 4;
}
