extern "C" int printf(const char *, ...);
struct S { int a; S(int x) : a(x) { printf("m%d ", x); } S() : a(7) { printf("z "); } ~S() { printf("d%d ", a); } };
S rs[3] = { [0] = S(1), [1] = S(2), [2] = S(5) };
int main() { printf("%d %d %d\n", rs[0].a, rs[1].a, rs[2].a); }
