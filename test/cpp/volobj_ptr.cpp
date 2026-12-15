// refused: the same call through a pointer to a volatile object (1.6.152)
struct A { int f() { return 1; } };
int main() { volatile A a; volatile A *p = &a; return p->f(); }
