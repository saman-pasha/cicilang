/* a check error after #line: cicilang_ir names where(bad, here(orig.c, 40)) (1.6.162) */
int ok(void) { return 0; }
#line 40 "orig.c"
int bad(void) { return undeclared_x; }
