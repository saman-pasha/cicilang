#define KEEP(x) x
#define BOTH(x) (x + x)
#define W KEEP('ab')
#define WS KEEP("\q")
#define IN(x) KEEP(x)
#define N9 KEEP(9999999999999999999)
int a = W;
char *s = WS;
char *s2 = IN("\q");
int c = IN('ab');
int d = IN('\q');
int e = KEEP('\qb');
unsigned long f = KEEP(9999999999999999999);
unsigned long g = N9;
unsigned long g2 = KEEP(0x1ffffffffffffffff);
int h = BOTH('ab');
int h2 = BOTH(IN('ab'));
char *s3 = KEEP("\xfff");
int s4 = KEEP('\xfff');
int k1 = 'abcdef', k2 = '\0\0\0\0a', k3 = '\0\0\0\0abcd';
int k4 = '\0\0\0\0\0';
int l1 = L'é', l2 = KEEP(L'ab');
