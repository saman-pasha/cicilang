template <typename T, typename U> concept Same = __is_same(T, U);
template <typename T> concept Ret = requires (T t) { typename T::type; { t.f() } -> Same<int>; { t.g() } noexcept; requires sizeof(T) > 4; };
template <typename T> concept Both = Ret<T> && Same<T, int>;
struct A { };
struct B { using type = int; char f(); void g(); };
struct C { using type = int; int f(); void g(); };
struct D { using type = int; int f(); void g() noexcept; };
template <Ret T> void w(T) { }
template <typename T> void z(T) requires Both<T> { }
int main() { w(A()); w(B()); w(C()); w(D()); z(1); static_assert(Ret<A>); static_assert(Both<int>, "both"); }
