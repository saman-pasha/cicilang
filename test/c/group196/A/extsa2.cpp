/* GNU's __extension__ before a static assertion, in C++ (1.6.218) */
__extension__ static_assert(1, "x");
__extension__ typedef long long ll;
__extension__ int g;
__extension__ static inline int f(void) { __extension__ static_assert(1, "y"); __extension__ int z = 4; return __extension__ (z + 1); }
struct s { __extension__ static_assert(1, "z"); __extension__ union { int a; float b; }; __extension__ long long c; __extension__ int d : 3; };
__extension__ struct t { int a; };
__extension__ __extension__ int h;
int main(void) { __extension__ struct s v = { 3 }; for (int i = 0; i < 2; i++) v.a++; return f() + v.a + __extension__ sizeof(struct t) - 14; }
