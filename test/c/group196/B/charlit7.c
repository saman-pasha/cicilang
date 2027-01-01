#define KEEP(x) x
#define KEEP2(x) (0 + x)
#define PC 'ab'
#define PS "\q"
#define DROP(x) 1
#define STR(x) #x
#define WIDE(s) L ## s
int a = KEEP('ab');
int a2 = KEEP2('ab');
const char *s1 = KEEP("\q");
const char *s2 = KEEP("a" "\q");
int b = PC;
const char *s = PS;
int d = DROP('ab') + DROP("\q"[0]) + DROP(1e-400) + DROP('');
const char *t = STR('ab') STR("\q");
int e = KEEP(KEEP2('abcde'));
__WCHAR_TYPE__ w[] = WIDE("\x1234");
double x = KEEP(1e-400), y = KEEP2(0x1p-2000), z = 0x1.8p-3000;
int main(void) { return 0; }
