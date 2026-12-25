// overloads that differ by a value and a reference alone, each declared and not defined, and two templates of such parameters: no one is better
struct S { int a; }; struct K { K(int); K(const K &); int a; };
int f(S); int f(const S &); int g(int); int g(const int &); int h(K); int h(const K &); int h2(K); int h2(K &);
int a(S s, K k, int i) { return f(s); }
int b(S s, K k, int i) { return g(i); }
int c(S s, K k, int i) { return h(k); }
int d(S s, K k, int i) { return h2(k); }
int e(S s, K k, int i) { return f(S()) + g(3); }
