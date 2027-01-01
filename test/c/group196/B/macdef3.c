#define CASE(x) case x: return x
#define DEF default: return 0
#define BRK break
#define GO goto nowhere
#define CONT continue;
int f(int n) {
  switch (n) { 
    CASE(1);
    DEF;
    DEF;
  }
  BRK;
  CONT
  GO;
  return 0;
}
#define VAR(t, n) t n
struct U;
VAR(void, v);
VAR(struct U, u);
int g(void) { VAR(void, w); VAR(struct U, u2); return 0; }
#define ARR(n) int arr[n]
int h(void) { ARR(-1); return 0; }
#define SZ(t) sizeof(t)
int k = SZ(struct U);
#define CALL(f) f(1, 2)
int one(int a);
int m(void) { return CALL(one) + one CALL(); }
