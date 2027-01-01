int b(void) { int x = late(2); int (*p)(int) = late; return p(3) + x; }
int late(int x) { return x; }
