// an instance whose enumeration's fault is found after its record was noted is no base (1.6.219): D built
template<int N> struct S { enum E : unsigned char { v = N }; };
struct D : S<300> { };
struct F : S<30> { int k = v; };
int main() { D s; F f; return f.k; }
