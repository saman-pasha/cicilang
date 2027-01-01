// a namespace's objects by clang++'s symbols (1.6.172): each declarator of a declaration, an `extern' definition, the objects that a
// declaration defines with their type, a function's prototype among the declarators, nested and inline namespaces
int f() { return 6; }
namespace n {
int a = 1, b = 2, *pa = &a, arr[2] = {1, 2};
extern const int k = 3;
extern const int two = 2, three = f();
extern int v = 5;
struct S { int v; } s1 = {1}, s2 = {2}, *sp = &s2;
enum E { A, B } e1 = A, e2 = B;
enum class F : char { X, Y } f1 = F::X, f2 = F::Y;
union U { int i; char c; } u1 = {65}, u2 = {66};
decltype(s1) d1 = {7}, d2 = {8};
int g1 = 1, fn(int), g2 = 2;
int fn(int x) { return x + g2; }
namespace in { double x = 1.5, y = 2.5; extern const long big = 1L << 40, small = 1; }
inline namespace v1 { int i1 = 1, i2 = 2; }
}
namespace m { extern const int k = 30; int a = 10, b = 20; }
int use() { return n::a + n::b + *n::pa + n::arr[1] + n::k + n::two + n::three + n::v + n::s1.v + n::s2.v + n::sp->v + n::e1 + n::e2 + (int)n::f1 + (int)n::f2
  + n::u1.i + n::u2.i + n::d1.v + n::d2.v + n::g1 + n::fn(1) + (int)n::in::x + (int)n::in::y + (int)n::in::big + (int)n::in::small + n::i1 + n::i2 + m::k + m::a + m::b; }
