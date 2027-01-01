/* a comma of no effect in an enumerator that is no constant (1.6.188; 1.6.218: the call had an arity that was gone) */
int f(void);
enum { A = (1, 2) + f() };
enum { B = 3, C = (4, B) };
enum { D = f() + (f(), 1) };
int g(int x) { enum { E = (x, 1) + x }; return E; }
