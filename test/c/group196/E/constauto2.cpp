struct S { static constexpr int v = 7; static const int w = 8; enum { E = 9 }; int k; }; template <int N> struct Int { static constexpr int v = N; }; 
S mk() { return S{}; }
int main() {
 S t; static_assert(t.v == 7);
 static_assert(t.w == 8);
 static_assert(t.E == 9);
 auto s = Int<7>(); static_assert(s.v == 7);
 Int<4> i; static_assert(i.v == 4);
 auto u = mk(); static_assert(u.v == 7);

 int a[t.v]; static_assert(sizeof(a) == 28); }
