int g(void); int f(int (*p)(void)) { *p = g; return 0; }
