template <int N> struct alignas(N) T { int a; };
T<16> ok;
T<6> y;
