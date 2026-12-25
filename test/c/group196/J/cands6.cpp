// a class's copy-initialization from a value that no constructor takes, a return's and a global's too
struct S { int a; }; struct T { int b; };
struct K { K(S); K(T *); K(const K &); K(int, int); };
struct E { explicit E(int); E(char *); };
void f(K); void g(const K &); void h(K &);
int n(T &t) {
  K a = t;
  K b = 1;
  E e = 1;
  f(t);
  g(t);
  h(t);
  f(1);
  return 0; }
K q = 1;
E w = 2;
K ret() { return 1; }
E ret2() { return 1; }
E ret3(T &t) { return t; }
struct M { K k = 1; };
