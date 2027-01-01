#define W(x) x
#define DEF(n) char n = 300;
#define IN(n) W(char n = 300;)
#define OUT(n) DEF(n)
#define VAL(x) x
#define PAR(x) (x)
#define EQ(x) = x
#define OBJ char o1 = 300;
#define OW W(char o2 = 300;)
W(char a1 = 300;)
DEF(a2)
IN(a3)
OUT(a4)
W(DEF(a5))
W(OUT(a6))
char a7 = VAL(300);
char a8 = PAR(300);
char a9 EQ(300);
W(char b1 = VAL(300);)
W(char b2 = PAR(300);)
W(char b3 EQ(300);)
W(W(char b4 = 300;))
W(char b5 = W(300);)
OBJ
OW
char b6 = VAL(1 ? 300 : 2);
W(char b7 = 300 + VAL(0);)
W(char b8 = VAL(0) + 300;)
#define V(...) __VA_ARGS__
V(char b9[2] = { 1, 300 };)
W(char ca[2]) = { 1, 300 };
#define ARR(n) char n[2] = { 1, 300 };
W(ARR(cb))
W(DEF(cc) DEF(cd))
W(char ce = (300);)
W(char *cf = 0; char cg = 300;)
char ch = W(W(300));
