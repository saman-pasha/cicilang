extern "C" int printf(const char *, ...); extern "C" void free(void *);
struct It { int *p; It(int *q) : p(q) {} };
struct A { int e[3]; It begin() { return It(e); } int *b2() { return e; } };
int main() { A a{{1, 2, 3}}; It i = a.begin(); free(i.p); }
