enum E { A, F = 1.5, B };
enum E e = 1;
int f(enum E x) { return x == F; }
