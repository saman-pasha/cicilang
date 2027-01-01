void f(void) { static int a = (int){1}; static int b = *&(int){1}; static struct { int a; } s = *&(struct { int a; }){1}; }
