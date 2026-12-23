// a static assertion's condition is contextually converted to bool (1.6.196), and clang++'s words of it
struct B { constexpr explicit operator bool() const { return true; } }; constexpr B b; int x; void f();
static_assert(1.5);
static_assert("x");
static_assert(nullptr == nullptr);
static_assert(+[] { });
static_assert(&x);
static_assert(&x != nullptr);
static_assert(f != nullptr);
static_assert(B{});
static_assert(b);
static_assert(&"x"[0]);
static_assert("");
static_assert(0.25f);
int *hh(); static_assert(hh != nullptr);
template<int N> struct S { static_assert(&x != 0, "no"); static_assert(N); int a; }; S<2> s;
void g() { static_assert("in a block"); static_assert(b); }
