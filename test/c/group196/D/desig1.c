struct { int a; } z = { .q = 1 }; struct { struct { int a; } n; } y = { .n.q = 1 }; typedef struct { int k; } T; T t = { .j = 3 }; union { int u; } u = { .v = 2 };
void f(void) { struct { int a; } l = { .b = 1 }; T m = { .j = 1 }; (void) (T){ .z = 1 }; }
