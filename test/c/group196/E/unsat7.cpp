template <typename T> concept Small = sizeof(T) <= 4;
template <typename T, typename U> concept Same = __is_same(T, U);
struct S { int v; double size(); };
static_assert(requires(S s, int n) { s.v; requires sizeof(S) == 2; { s.v + n } -> Same<int>; });
static_assert(requires { requires Small<double>; typename S; });
static_assert(requires(S s) { { s.size() } noexcept; });
static_assert(requires(S s) { { s.size() } -> Small; });
static_assert(requires(S s) { { s.size() } noexcept -> Small; } && 1);
static_assert(!requires(S s) { s.v; });
static_assert(requires { typename S::type; });
bool b1 = requires(S s) { s.foo(); };
bool b2 = requires(int n) { n.foo; };
bool b3 = requires { nosuch(1); };
bool b4 = requires(S s) { s + s; };
bool b5 = requires { typename S::Q; };
template <typename T> bool f() { return requires(T t) { t.foo(); }; }
int main() { if (requires(S s) { s.bar(); }) return 1; auto l = [](auto x) { return requires { x.foo(); }; }; return f<S>() + l(1) + b1; }
