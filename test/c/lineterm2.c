/* a syntax error after #line: the tree read before it, in the error term, carries #line's lines: good at 40 (1.6.162) */
#line 40 "orig.c"
int good(void) { return 0; }
int bad(void) { return 1 +; }
