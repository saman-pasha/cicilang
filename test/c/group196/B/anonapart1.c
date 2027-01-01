typedef struct { int a; } A; typedef struct { int a; } B; void fa(A); void pa(A *);
void a1(A x, B y) { x = y; }
void a2(A x, B y) { fa(y); pa(&y); A z = y; A *p = &y; }
A a3(B y) { return y; }
union u { int i; float f; }; void fu(union u);
union u u1(void) { return 1; }
union u u2(float f) { union u x; x = f; x = 3; fu(2); fu(f); union u y = 3; return x; }
union v { char c; }; union v v1(void) { return 'a'; }
union w { double d[4]; }; union w w1(void) { return 1.5; }
int u3(union u x) { int i = x; i = x; x = x; return x; }
typedef struct { int k; } K1, K1b; typedef struct { int k; } K2; K1 k1; K1b k1b; K2 k2; K2 k3 = { 1 };
void b1(K1 *p, K2 *q, K1b *r) {
  p = q;
  p = r;
  k1 = k1b;
  k1 = k2;
  if (p == q) return;
  K1 l = k2;
  p = &k2;
  p = 0;
  q = (K2 *) p;
}
