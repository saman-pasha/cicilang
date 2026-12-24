void f(void) { [[__GNUC__::cold]] int x; { int y; [[__GNUC__::cold]] int z; } int k; }
struct S { [[__GNUC__::cold]] int m; int k; };
union U { int a; [[__GNUC__::cold]] int m; };
void g(int a) { if (a) [[__GNUC__::cold]] a = 1; for (;;) { [[__GNUC__::cold]] f(); } }
[[__GNUC__::cold]] int last;
