#define BIG 300
#define BIG2 BIG
#define ID(x) x
#define PAR(x) (x)
#define ADD(x) (x + 1)
#define SETC(c) c = 300
#define DEC(n, v) signed char n = v
#define SUM (300 + 1)
#define PLUS +
#define NEG -300
int f(char a, char b);
char g1 = ADD(300);
char g2[] = { 1, ADD(300), BIG + 1 };
char t(int c) {
  char a = ID(300);
  char b = PAR(300);
  char d = ADD(300);
  char e; SETC(e);
  DEC(m, 300);
  DEC(n, BIG);
  char h = SUM;
  char i = 300 PLUS 1;
  char j = BIG + 1;
  char k = 1 + BIG;
  char l = NEG;
  char o = ID(BIG);
  char p = ID(ID(300));
  char q = PAR(BIG2);
  char r = c ? 300 : 1;
  char s = c ? BIG : ADD(400);
  char u = (300);
  char v =
    (300 +
     2);
  char w = c ? 1 :
     500;
  char x[2] = {
     1,
     400 + 2 };
  signed char y = 1.5 + 300;
  e = BIG; e = ADD(300); e = c ? 300 : 301;
  f(ADD(300), 1); f(1,
     500 + 3); f(ID(300), BIG);
  return ADD(300) ;
}
char z(void) { return
   300; }
unsigned char lc = 1.5, ld = ADD(1.5), le = BIG * 1.0;
struct S { char c; int i; } s = { ADD(300), 1.5 };
#define ONEP 1.5
int ii = ONEP; int ij = ID(ONEP); int ik = PAR(1.5); int il = -1.5; int im = -ONEP; int in = (1.5);
int main(void) { return 0; }
