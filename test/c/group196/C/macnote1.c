#define W(x) x
#define ID(x) x
#define BAD 300
#define MK(n, v) char n = v;
#define BB BAD
#define PAD(x) 1 ? x : 2
W(char d = BAD;)
ID(W(char e = BAD;))
MK(g, 300)
MK(g2, BAD)
W(char h = ID(300);)
W(char i = ID(BAD);)
W(MK(j, BAD))
W(char k = BB;)
char l = ID(BAD);
char m = ID(ID(BAD));
char o = BAD;
int f(void) { W(char c = BAD; return c;) }
