template <int N> struct T { int a[N]; };
struct B { static const int bk = 4; enum { e = 5 }; }; struct D : B { struct In { T<bk> v; }; In i; };
int main() { return sizeof(D); }
