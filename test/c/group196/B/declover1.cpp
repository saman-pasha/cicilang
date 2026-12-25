// overloads that the program only declares are ranked as defined ones (1.6.214)
int f(long); int f(unsigned long);
int g(int, int = 3); int g(int, char);
int h(long);
int h(char *);
int k() { return f(3); }
int k2() { return h(0); }
int k3() { return g(0, 1L); }
