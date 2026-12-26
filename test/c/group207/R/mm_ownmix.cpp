struct T { int v; T *me; T(int x) : v(x), me(this) {} T(const T &o) : v(o.v), me(this) {} ~T() {} }; T mk(int x) { return T(x); } int g() { return 1; }
void a(bool c) { T t = c ? T(42) : T(58); }
void b(bool c) { T t = (g(), T(42)); }
void d(bool c) { T t = (g(), mk(42)); }
void e(bool c) { T t = c ? mk(42) : T(58); }
void f(bool c) { T t = (g(), c ? T(42) : T(58)); }
