enum E { A, G = "a" };
enum E e = 1;
int f(enum E x) { return x == G; }
