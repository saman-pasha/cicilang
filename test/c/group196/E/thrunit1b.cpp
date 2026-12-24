extern "C" int printf(const char *, ...);
struct S { int a; S(int x); ~S(); }; extern thread_local S s; extern thread_local int c; namespace n { extern thread_local int d; } int fa();
int main() { printf("| "); s.a++; c++; n::d++; printf("%d %d %d %d\n", s.a, c, n::d, fa()); }
