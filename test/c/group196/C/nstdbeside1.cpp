// A NAMESPACE'S TYPEDEF OF THE NAME OF ANOTHER SCOPE'S CLASS OR ENUMERATION (1.6.214): the namespace's own in its functions, records and
// nested namespaces, `::N' the other
extern "C" int printf(const char *, ...);
struct N1 { int a; }; namespace n1 { typedef int N1; int g() { N1 x = 4; ::N1 y = { 3 }; return x * 10 + y.a; } struct K1 { N1 v; }; N1 h(N1 k) { return k; } }
int run1() { N1 y = { 3 }; n1::N1 x = 4; n1::K1 k = { 5 }; printf("%d %d %d %d %d\n", n1::g(), y.a, x, k.v, n1::h(6)); return 0; }
enum class N2 { a, b }; namespace n2 { using N2 = double; N2 f(N2 x) { return x / 2; } namespace m2 { N2 z = 1.5; } } using namespace n2;
int run2() { ::N2 y = ::N2::b; n2::N2 x = 4.5; printf("%d %g %g %g\n", (int)y, x, f(3), n2::m2::z); return 0; }
namespace a3 { struct N3 { int k; }; } namespace b3 { typedef long N3; } namespace c3 { using a3::N3; N3 q = { 3 }; } namespace d3 { using b3::N3; N3 q = 7; }
int run3() { using namespace d3; printf("%d3 %ld %d3 %d3\n", c3::q.k, d3::q, (int)sizeof(a3::N3), (int)sizeof(b3::N3)); return 0; }
int main() { return run1() | run2() | run3(); }
