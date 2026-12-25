// 1.6.214: the size of a type of the class, in its enumerators, static members, bounds and default arguments
extern "C" int printf(const char *, ...);
struct S { double v; }; struct T { char q[3]; };
struct A { struct S { int v; }; typedef short T; enum { E = sizeof(S), F = sizeof(T), G = alignof(S) }; static const int k = sizeof(S); char p[sizeof(S)]; int b : sizeof(T); static constexpr int m = sizeof(T) + 1; int f(int x = sizeof(S)) { return x; } int g() { enum { E2 = sizeof(S) }; return E2; } };
struct B { struct S { int v; } s; typedef short T; enum { E = sizeof(S), F = sizeof(T), G = alignof(S) }; static const int k = sizeof(S); char p[sizeof(S)]; int b : sizeof(T); static constexpr int m = sizeof(T) + 1; int f(int x = sizeof(S)) { return x; } int g() { enum { E2 = sizeof(S) }; return E2; } };
int main() { A a; B b; printf("%d %d %d %d %d %d %d %d\n", A::E, A::F, A::G, A::k, (int)sizeof(a.p), A::m, a.f(), a.g()); printf("%d %d %d %d %d %d %d %d\n", B::E, B::F, B::G, B::k, (int)sizeof(b.p), B::m, b.f(), b.g()); return 0; }
