/* a syntax error after #line: the error term of cicilang_ast names orig.c, line 40 (1.6.162) */
int ok(void) { return 0; }
#line 40 "orig.c"
int bad(void) { return 1 +; }
