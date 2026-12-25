struct S { int a; };
int f() { static S s = 4; return s.a; }
