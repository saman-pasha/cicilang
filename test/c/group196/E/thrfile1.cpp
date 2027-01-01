extern "C" int printf(const char *, ...);
struct S { int a; S(int x) : a(x) { printf("m%d ", x); } ~S() { printf("d%d ", a); } };
thread_local S s(4); namespace n { thread_local S t = S(5); } struct M { static thread_local S u; }; thread_local S M::u(6); static thread_local S w{7};
int main() { printf("| "); printf("%d %d %d %d\n", s.a, n::t.a, M::u.a, w.a); }
