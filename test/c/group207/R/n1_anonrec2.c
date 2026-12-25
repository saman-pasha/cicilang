struct s { struct { int a; } p; struct { int a; } q; } v; struct { int a; } x, x2; struct { int a; } y;
typedef struct { int a; } T; typedef struct { int a; } U; T t; U u;
int main(void) { return _Generic(v.q, __typeof__(v.p): 1, __typeof__(v.q): 2) - 2 + _Generic(x, __typeof__(y): 1, __typeof__(x2): 5) - 5 + _Generic(u, T: 1, U: 7) - 7 + _Generic(&u, T *: 1, U *: 7) - 7 + _Generic(x, __typeof__(y): 1, default: 3) - 3 + __builtin_types_compatible_p(T, U) + __builtin_types_compatible_p(__typeof__(x), __typeof__(y)); }
