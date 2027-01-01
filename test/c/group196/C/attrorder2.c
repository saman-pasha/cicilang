__attribute__((cold))
int f(int a) __attribute__((unused)) { return a; }
int g(int a) __attribute__((unused)) { return a; }
__attribute__((cold)) int h(int a) __attribute__((unused)) { return a; }
__attribute__((cold))
int k(int a)
__attribute__((unused)) __attribute__((hot))
{ return a; }
