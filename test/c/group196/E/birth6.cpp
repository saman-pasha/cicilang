// static locals whose items the run time makes
extern "C" int printf(const char *, ...);
struct S { int a; ~S() { printf("d%d ", a); } }; int h() { return 5; } struct H { S s; int k; };
int f() { static S c{h()}; static S q = {h() + 1}; static H e = {{h()}, h()}; return c.a + q.a + e.k; }
int main() { printf("%d ", f()); printf("%d | ", f()); }
