__attribute__((const)) void f(void);
void f(void);
void f(void) {}
void g(void) __attribute__((pure));
typedef void V;
__attribute__((const)) V h(void);
__attribute__((const)) const void *p(void);
[[gnu::const]] void q(void);
__attribute__((const)) void (*fp)(void);
struct S { __attribute__((const)) void (*m)(void); };
__attribute__((const)) void r(void), s(int);
__attribute__((__const__)) void t(void);
__attribute__((const)) static inline void u(void) {}
void __attribute__((pure, const)) k(void);
__attribute__((const, pure)) void k2(void) {}
int main(void) { f(); g(); h(); q(); r(); s(1); t(); u(); k(); k2(); return 0; }
