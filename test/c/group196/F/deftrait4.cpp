template <class T> struct V { V() requires (sizeof(T) == 4) {} int k; }; template <class T> struct X { X() requires (sizeof(T) == 4) {} X(int) requires (sizeof(T) == 8) {} }; template <class T> struct Y { int k; Y(const Y &) requires (sizeof(T) == 4) {} };
static_assert(__is_constructible(V<int>)); static_assert(!__is_constructible(V<char>));
static_assert(!__is_constructible(X<long>)); static_assert(!__is_constructible(X<char>));
static_assert(!__is_aggregate(V<char>));
template <class T> struct W { W() requires (sizeof(T) > 4) = default; W(int) {} }; struct P { W<char> w; }; struct Q { W<long> w; }; static_assert(!__is_constructible(W<char>) && __is_constructible(W<long>) && !__is_constructible(P) && __is_constructible(Q) && !__is_constructible(W<char>[2]) && __is_constructible(W<long>[2]) && __is_trivially_constructible(W<long>) && !__is_nothrow_constructible(V<char>));
int main() { V<int> a; return a.k = 0; }
