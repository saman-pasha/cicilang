struct item { int a; }; union U { int b; }; enum E { x };
item v; U u; E e; nope n;
int f(void) { item w; w.a = 1; { struct in { int c; }; in q; q.c = 2; } in r; return w.a; }
