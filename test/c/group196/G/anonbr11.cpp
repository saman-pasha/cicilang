// two local classes of one name whose members take an assigned list otherwise: refused by name, never built by the other's (1.6.196)
int f() { struct S { int a; struct { int b, c; }; int d; }; S s; s = { 1, { 2 }, 4 }; return s.d; }
int g() { struct S { struct { int b, c; }; int a[2]; int d; }; S s; s = { { 1 }, { 2 }, 4 }; return s.d; }
int main() { return f() + g(); }
