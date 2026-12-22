extern "C" int printf(const char *, ...);
extern "C" int pthread_create(unsigned long *, const void *, void *(*)(void *), void *); extern "C" int pthread_join(unsigned long, void **);
struct C { int v; C() : v(5) {} };
int bump() { thread_local C c; return ++c.v; }
struct D { int v; D(int k) : v(k) { printf("D%d ", v); } ~D() { printf("~D%d ", v); } };
int dt(int k) { static thread_local D d(k); d.v++; return d.v; }
int arr(int k) { thread_local C a[2]; return ++a[k].v; }
int plain(int k) { static D d(k); return ++d.v; }
struct K { int v; constexpr K(int i) : v(i) {} ~K() { printf("~K%d ", v); } };
int ck() { thread_local K k(3); return ++k.v; }
void *th(void *) { printf("t %d %d %d %d %d\n", bump(), dt(30), arr(1), plain(40), ck()); return 0; }
int main() { bump(); bump(); dt(10); arr(1); plain(20); ck(); printf("m %d\n", bump()); unsigned long t; pthread_create(&t, 0, th, 0); pthread_join(t, 0); printf("\n"); pthread_create(&t, 0, th, 0); pthread_join(t, 0); printf("\nm %d %d %d %d %d\n", bump(), dt(0), arr(1), plain(0), ck()); }
