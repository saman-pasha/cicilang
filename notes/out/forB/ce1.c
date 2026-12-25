int f(void);
int g(void) { enum { A = (1, 2) + f() }; return A; }
int a[(1, 2) + f()];
struct s { int b : (1, 2) + f(); };
_Static_assert((1, 2) + f(), "");
int h(int x) { switch (x) { case (1, 2) + f(): return 1; } return 0; }
enum { P = f() ? (1, 2) : 3, Q = (f(), 1) };
enum { Z = (3, 4) / 0 };
