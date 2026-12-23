struct S { int a; };
int f(void) { struct S s = {1}; int x = s; char c = 300; return x + c; }
int g(void) { struct S s = {1}; return s.b; }
int h(void) { char d = 301; int k = *3; return d + k; }
int i(int *p) { char e = 302; p = p * 2; return e; }
int main(void) { return f(); }
