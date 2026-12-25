struct F1 { using type = int; int foo(int); }; struct F2 { int foo(int); };
template <class T> struct S { static constexpr bool v = requires(T t) { typename T::type; }; };
static_assert(S<F1>::v);
static_assert(!S<F2>::v);
static_assert(!S<int>::v);
template <class T> struct S2 { static constexpr bool v = requires(T t) { t.foo(1); }; };
static_assert(S2<F1>::v);
static_assert(!S2<int>::v);
int main() { return 0; }
