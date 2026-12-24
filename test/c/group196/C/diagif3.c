int f(int x) __attribute__((diagnose_if(x > 5, "too big", "warning")));
int g(int x) __attribute__((diagnose_if(x > 5, "no", "error")));
int h(int x) __attribute__((overloadable, enable_if(x > 5, "big only")));
int main(void) { return f(9) + f(1) + g(9); }
