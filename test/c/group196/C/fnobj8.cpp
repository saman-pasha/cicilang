void f(int); void (*fp)(int) = f; void f(int) { }
bool d(void *p) { return fp == p; }
bool d2(void *p) { return p != fp; }
bool d3(const void *p) { return p == f; }
void *h(bool c, void *p) { return c ? p : 0; }
int main() { return d((void *)f) && !d2((void *)f) && d3((const void *)f) ? 0 : 1; }
