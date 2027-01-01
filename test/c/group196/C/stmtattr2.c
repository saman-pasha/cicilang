int f(int); void g(void);
int h(int x) { __attribute__((noinline)) f(x);
    __attribute__((always_inline)) f(x);
    __attribute__((cold)) f(x);
    __attribute__((aligned(8))) x = 1;
    __attribute__((unused)) { x++; }
    __attribute__((nomerge)) x++;
    __attribute__((noreturn)) g();
    __attribute__((cold));
    __attribute__((assume(x > 0))) x++;
    __attribute__((assume));
    return x; }
