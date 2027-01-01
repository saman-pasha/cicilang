template <class T> struct Q { static_assert(sizeof(T) == 8, "big"); T t; typename T::type u; };
struct S { Q<int> m(Q<char>); static Q<int> s; Q<int> *p; Q<char> &r(Q<int> &&); friend Q<int> ff(Q<char>); int v = 3; };
Q<int> g(Q<char>); extern Q<int> gx; typedef Q<int> TQ; TQ (*fp)(TQ) = nullptr;
template <class T> struct U { Q<T> m(Q<T>); static Q<T> s; int k = 4; };
struct V : S { Q<long> n(Q<int> a, int b = 2); virtual int f() { return 1; } };
int main() { S x = {.p = nullptr, .v = 5}; U<int> u; V v; return x.v + u.k + v.f() - 10; }
