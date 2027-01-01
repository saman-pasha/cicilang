extern int a;
extern int a __attribute__((section("a")));
int f(int);
int f(int) __attribute__((regparm(2)));
extern int s __attribute__((section("a")));
extern int s __attribute__((section("b")));
