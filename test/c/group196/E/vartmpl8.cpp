extern "C" int printf(const char *, ...);
struct S { int v; constexpr S(int x) : v(x) {} }; template <int N> constexpr S tv[2] = {S(N), N + 1}; static_assert(tv<3>[1].v == 4); struct A { int a, b; }; template <int N> constexpr A tw[2] = {{N, 1}, {N + 1, 2}}; static_assert(tw<3>[1].a == 4);
struct P { template <class T> static constexpr bool is = false; template <class T> static constexpr bool is<T *> = true; template <> constexpr bool is<int> = true; static constexpr int k = 4; };
int main() { printf("%d %d %d %d %d\n", tv<5>[1].v, P::is<int *>, P::is<int>, P::is<char>, P::k); }
template <class T> struct Tr { template <class U> static constexpr int rk = 0; template <class U> static constexpr int rk<U *> = 1 + rk<U>; template <class U> static constexpr int rk<const U> = 100 + rk<U>; }; static_assert(Tr<int>::rk<int **> == 2 && Tr<char>::rk<const int *> == 101 && Tr<char>::rk<int *const> == 101 && Tr<long>::rk<int> == 0);
