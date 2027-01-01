// an address as a truth value beside an error of its full expression (1.6.214)
void g(int *, char *); int h(int, int); char arr[4]; int fn(void);
void a(void) { g(!arr, 3); }
void b(void) { g(!fn, 3); }
void c(int x) { h(!arr, "s"); }
void d(int x) { h("s", !arr); }
void e(int x) { h(x ? 1 : 2, arr && 1 ? "s" : 0); }
void n(int x) { !arr; x = !arr; x = arr && x; (void) !arr; arr ? x++ : x--; }
void o(int x) { h(!arr, x == x); h(!fn, 300) == 3; !arr == 2; }
void p(int x) { x = !arr, 3; 3, !arr; x + !arr; }
void q(int x) { h(arr ? 1 : 2, "s"); }
