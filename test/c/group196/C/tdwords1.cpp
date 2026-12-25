// 1.6.214: the words of a type that a typedef names: its name alone, no (aka 'struct T'), the implicit members' notes at its key
typedef struct { int a; } T; typedef struct { int a; } U; typedef enum { e1, e2 } E; typedef union { int i; float f; } V; namespace n { typedef struct { int q; } W; }
int f(T); void g(E); void h(T *);
void m() { f(3); T t = 5; U u = t; g(1); E e = 3; h(&u); t.nope = 1; V v = t; u = t; t + 1; !t; n::W w = t; w.nope = 2; e = t; T *p = &u; if (t) {} e.x = 1; (void) (t == u); int k = t; const T c{1}; T bad{1, 2}; E e3 = v; }
