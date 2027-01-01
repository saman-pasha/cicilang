// Classes that a later line completes, used where C++ asks them not complete (1.6.214): prototypes, pointers, references, static members, an extern object, a typedef, a
// template's text and its class's, whose instances come after the class, a class's own pointer, a friend, and a class of a namespace beside a file's.
extern "C" int printf(const char *, ...);
struct A;
struct P { A *a; int get(); };
struct C { static A sa; static int f(A); A g(A); A &r; };
extern A ex;
typedef A B;
A *bump(struct A *);
int take(B);
template <class T> int g(T *p) { T c = *p; return c.k + (int) sizeof(T); }
template <class T> struct Q { T *p; int m() { T c = *p; return p->k + c.k; } };
Q<A> *q;
int (*fp)(A *) = &g<A>;
int early(A *a) { return g(a); }
int h(A *a);
namespace n { struct A; int past(A *); struct A { int w; }; int past(A *a) { A b = *a; return b.w; } }
struct N;
struct N { N *next; int v; };
struct M { N n; M *m; };
struct A { int k; };
A ex = { 7 };
A C::sa = { 9 };
int C::f(A a) { return a.k; }
A C::g(A a) { a.k += r.k; return a; }
int P::get() { return a->k; }
A *bump(A *a) { a->k++; return a; }
int take(B b) { return b.k; }
int h(A *a) { Q<A> z; z.p = a; return z.m() + g(a); }
class K;
void set(K *);
class K { friend void set(K *); int k; public: K() : k(0) {} int get() { return k; } };
void set(K *p) { p->k = 1; K o; *p = o; p->k += 4; }
int main() {
    A a = { 1 }, b = { 3 };
    P p = { &a };
    C c = { b };
    N y = { 0, 5 };
    M m = { y, 0 };
    n::A w = { 11 };
    K k;
    set(&k);
    printf("%d %d %d %d\n", p.get(), bump(&a)->k, take(b), h(&b) + fp(&b) + early(&b));
    printf("%d %d %d %d\n", C::f(ex), C::f(C::sa), c.g(a).k, m.n.v);
    printf("%d %d\n", n::past(&w), k.get());
    return 0;
}
