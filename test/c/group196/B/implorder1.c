// an assignment to a name that nothing declares, before its value's words (1.6.214)
int f(int a) { { bad = foo(3); }
 { bad = foo(4); foo(7); } return foo(5); }
int g(int a) { bad = bad2; bad += foo(3); bad = a + bad3;
 worse = a / 0; worse = foo(bad4);
 int c; c = foo(bad5); return c; }
int h(int a) { bad = printf("%d", 1.0); a = bad5 = 3; return bad5 == foo(1); }
