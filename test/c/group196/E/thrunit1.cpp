extern "C" int printf(const char *, ...);
struct S { int a; S(int x); ~S(); }; S::S(int x) : a(x) { printf("m%d ", x); } S::~S() { printf("d%d ", a); }
thread_local S s(4); thread_local int c = 3; namespace n { thread_local int d = printf("i "); }
int fa() { return s.a + c + n::d; }
