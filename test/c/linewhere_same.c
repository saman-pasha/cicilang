/* a check error after #line with no file: cicilang_ir names where(bad, line(40)) (1.6.162) */
int ok(void) { return 0; }
#line 40
int bad(void) { return undeclared_x; }
