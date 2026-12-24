#define W(x) x
#define ID(x) x
#define CALL(x) g(x)
#define RET(x) return x
#define ASN(v, x) v = x
#define ARM(c, x) c ? 1 : x
#define BIG 300
#define SET(v) v = 300
void g(char);
char f1(void) { W(return 300;) }
char f2(void) { RET(300); }
char f3(void) { return ID(300); }
char f4(void) { W(RET(300);) }
void g2(int, char);
struct { char c; } st;
char a[2], *pc;
void h(int n) {
  char c;
  W(c = 300;)
  c = ID(300);
  ASN(c, 300);
  W(ASN(c, 300);)
  SET(c);
  W(SET(c);)
  W(g(300);)
  g(ID(300));
  CALL(300);
  W(CALL(300);)
  c = ARM(n, 300);
  W(c = ARM(n, 300);)
  W(c = n ? 1 : 300;)
  c = n ? 1 : ID(300);
  c = W(n ? 1 : 300);
  W(c = BIG;)
  W(g(BIG);)
  c = ID(BIG);
  c = ID(ID(300));
  W(c = ID(ID(BIG));)
  W(W(c = 300;))
  W(char d = 300; char e = ID(300);)
  W(g((300));)
  W(c = 1, c = 300;)
  c = (n, W(300));
  W(g2(1, 300);)
  g2(W(1), 300);
  W(g2(W(1), 300);)
  W(if (n) c = 300; else c = 1;)
  W(d += 300;)
  W(st.c = 300;)
  W(a[0] = 300;)
  W(*pc = 300;)
}
