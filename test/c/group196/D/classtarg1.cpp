template <int N> struct T { int a[N]; };
struct G { static constexpr int k = 3; typedef T<k> TK; TK t; void g(T<k> x) { T<k> y; y.a[2] = x.a[0]; } };
template <class X> struct H { static constexpr int k = 3; T<k> t; };
struct B { static const int bk = 4; enum { e = 5 }; }; struct D : B { T<bk> t; T<e> u; struct In { T<bk> v; }; In i; };
int main() { return sizeof(G) + sizeof(H<int>) + sizeof(D); }
