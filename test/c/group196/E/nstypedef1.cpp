// typedefs of one name in two namespaces
extern "C" int printf(const char *, ...);
typedef int T; using U = char; namespace n { typedef long T; using U = double; int k() { return sizeof(T) + sizeof(U); } T f(U u) { return u * 2; } struct S { T a; U b; }; } namespace m { typedef short T; T g(T t) { return t; } namespace d { using T = char; int s() { return sizeof(T); } } int s() { return sizeof(T); } }
int g(T t) { return sizeof(t); } int main() { n::T a = 1; n::U b = 2.5; m::T c = 3; printf("%d %d %d %d %d %d %d %d %g %d\n", (int) sizeof(T), (int) sizeof(U), n::k(), (int) sizeof(a), (int) sizeof(b), (int) sizeof(c), g(1), (int) sizeof(n::S), b, (int) n::f(2.5)); printf("%d %d %d\n", m::d::s(), m::s(), (int) sizeof(m::d::T)); { typedef n::T W; W w = 5; printf("%d\n", (int) sizeof w); } }
