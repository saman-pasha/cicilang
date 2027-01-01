typedef float v4 __attribute__((vector_size(16)));
typedef int w4 __attribute__((vector_size(16)));
v4 a(v4 x, v4 y) { return __builtin_ia32_shufps(x, y, 300); }
v4 b(v4 x, v4 y, int k) { return __builtin_ia32_shufps(x, y, k); }
v4 c(v4 x, v4 y) { return __builtin_ia32_cmpps(x, y, 32); }
int d(w4 x) { return __builtin_ia32_vec_ext_v4si(x, 4); }
v4 e(v4 x) { return __builtin_ia32_maxps(x); }
int f(v4 x) { return __builtin_ia32_nosuch(x); }
