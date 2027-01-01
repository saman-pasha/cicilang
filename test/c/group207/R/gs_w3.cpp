#include "gs_tarm.h"
bool f(); struct T { int k; T(int); ~T(); };
void w(int x, int *p) { f() ? throw 1 : x; f() ? throw 1 : (void)0; (f() ? throw 1 : x), x++; for (; f(); f() ? throw 1 : x) {} (void)(f() ? x : throw 1); f() ? x : throw 1; (f() ? throw 1 : x); f() ? throw 1 : T(3); x = (f() ? throw 1 : x, 4); int a[3]; a[f() ? throw 1 : 2] = 1; if (f() ? throw 1 : x) {} if (f() ? throw 1 : x = 3) {} unsigned char c = f() ? throw 1 : 300; char d{f() ? throw 1 : 300}; bool b = f() ? throw 1 : p; }
int r1(int x) { return f() ? throw 1 : "s"; } const T &r2() { return f() ? throw 1 : T(2); } int &r3(int x) { return f() ? throw 1 : x; } int &r4() { return f() ? throw 1 : 5; }
