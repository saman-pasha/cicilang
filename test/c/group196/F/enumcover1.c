enum E { A, B, C }; typedef enum { P, Q } T;
int f1(enum E e) { switch (e) { case A: return 1; case B: return 2; case C: return 3; } }
int f2(enum E e) { switch (e) { case A: return 1; case B: return 2; } }
int f3(T t) { switch (t) { case P: return 1; case Q: break; } }
int f4(T t) { switch (t) { case P: { return 1; } case Q: if (t) return 2; else return 3; } }
int f5(int t) { switch (t) { case P: return 1; case Q: return 2; } }
int f6(void) { T t = P; switch (t) { case P ... Q: return 2; } }
int f7(T t) { switch ((int)t) { case P: return 1; case Q: return 2; } }
int f8(T t) { if (t) { switch (t) { case P: return 1; case Q: return 2; } } else return 0; }
struct S { T t; }; int f9(struct S *s) { switch (s->t) { case P: return 1; case Q: return 2; } }
int f10(T t) { while (1) { switch (t) { case P: return 1; case Q: continue; } } }
int f11(T t) { switch (t) { case P: return 1; case Q: t = P; } }
int main(void) { return f1(A) + f2(B) + f3(P) + f4(P) + f5(0) + f6() + f7(P) + f8(P) + f10(P) + f11(P); }
