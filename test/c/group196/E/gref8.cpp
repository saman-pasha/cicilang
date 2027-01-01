const int &t = 11; int a[t]; static_assert(t == 11); static_assert(sizeof a == 44); constexpr int u = 3; const int &v = u; int b[v]; enum { e = t + 1 }; template <int N> struct A { int k[N]; }; A<t> x; static const long &w = 5; char c[w];
int main() { return sizeof b == 12 && e == 12 && sizeof x == 44 && sizeof c == 5 ? 0 : 1; }
