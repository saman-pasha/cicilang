template <class T> constexpr bool has_foo = requires(T t) { typename T::type; t.foo(1); };
struct F1 { using type = int; int foo(int); }; struct F2 { int foo(int); };
static_assert(has_foo<F1> && !has_foo<F2> && !has_foo<int>);
template <class T> struct S { static constexpr bool v = requires(T t) { typename T::type; }; };
static_assert(S<F1>::v && !S<F2>::v && !S<int>::v);
int main() { return has_foo<F2>; }
