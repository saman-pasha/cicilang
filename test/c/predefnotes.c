#define BIG 300
#define BIG2 BIG
#define MYMAX __INT_MAX__
int main(void) { char a = BIG; char b = BIG2; char c = MYMAX; char d = __INT_MAX__; char e = __SCHAR_MAX__ * 4; char f = MYMAX; return a + b + c + d + e + f; }
char g1 = __SCHAR_MAX__ * 4;
char g2 = MYMAX;
char g3 = BIG2;
