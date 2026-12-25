// two local classes of one name and of the same members' names, whose anonymous struct holds others of them: an assigned list that
// they take otherwise is refused by name, never built by the other's (1.6.196)
int f() { struct S { int a; struct { int b, c; }; int d; }; S s; s = { 1, { 2 }, 4 }; return s.d; }
int g() { struct S { struct { int a, b; }; int c, d; }; S s; s = { { 1 }, 3, 4 }; return s.d; }
int main() { return f() + g(); }
