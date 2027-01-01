extern "C" int printf(const char *, ...);
namespace n { int x[2] = { 1, 2 }; int y = 3; }
int x[3] = { 4, 5, 6 };
struct S { int f() { int s = 0; for (int & x : n::x) { x++; s += x; } return s; } int g() { int s = 0; for (int x : ::x) s += x; return s; } };
int main() { S s; int a = s.f(); int b = s.g(); int t = 0; for (int x : x) t += x; for (auto & x : ::x) x *= 2; for (auto x : n::x) t += x; printf("%d %d %d %d\n", a, b, t, ::x[1]); 
  int x[2] = { 7, 8 }; for (int x : x) t += x; for (int &x : ::x) t += x; printf("%d\n", t); }
