void f(int); int x; void (*fp)(int) = f;
bool a(int *p) { return fp == p; }
bool b(int *p) { return p != fp; }
bool c(int *p) { return p == f; }
bool d(void *p) { return fp == p; }
bool e(int *p) { return fp < p; }
bool g() { return fp == nullptr || fp == 0; }
