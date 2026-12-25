typedef unsigned char U8;
int a() { return U8{300}; }
int b() { U8 c{300}; return c; }
int c() { auto x = U8{300}; return x; }
int d() { int x = U8{300}; return x; }
void h(int); void e() { h(U8{300}); h(U8{1.5}); }
int f() { using S = short; return S{70000} + 1; }
U8 g() { return {300}; }
int i() { return (int)U8{300}; }
struct T { U8 m; }; int j() { T t{300}; return t.m; }
int k() { return static_cast<int>(U8{300}); }
