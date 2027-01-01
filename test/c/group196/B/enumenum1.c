enum E { A, B }; enum F { C1, D1 };
enum E e1(enum F f) { return f; }
void e3(enum E);
int e2(enum F f) { enum E e = f; e = f; e = C1; e3(f); e3(D1); return e; }
int main(void) { return 0; }
