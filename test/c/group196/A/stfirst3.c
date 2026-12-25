// (1.6.218) a function that an earlier declaration makes static, defined with no static
static int help(int);
int fa(void);
int main(void) { return help(1) + fa() - 3; }
int help(int a) { return a; }
