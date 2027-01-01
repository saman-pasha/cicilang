typedef int TI;
void f1(__attribute__((noreturn)) int x);
void f2(int x __attribute__((noreturn)));
void f3(__attribute__((noreturn)) int *x, char c);
void f4(__attribute__((preserve_none)) int x);
void f5(__attribute__((noreturn)) int a[3]);
void f6(__attribute__((noreturn)) TI t);
void f7(__attribute__((noreturn)) int);
void f8(__attribute__((noreturn)) const char *s, __attribute__((noreturn)) unsigned u);
void f9(int __attribute__((noreturn)) *p);
void f10(__attribute__((vectorcall)) int v);
void f11(__attribute__((cold, noreturn)) int v);
int g1(__attribute__((noreturn)) int x) { return x; }
int main(void) { return 0; }
