// (1.6.218) a function that an earlier declaration makes static, defined with no static
static int help(int);
int fa(void) { return help(1); }
int help(int a) { return a + 1; }
