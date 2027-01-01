#define ESC "\x1ff"
#define OCT '\777'
#define OK "ok\x41"
#define ID(x) x
#define WIDE(s) L ## s
#define STR(x) #x
const char *p = ESC, *q = OK;
int c = OCT;
int d = ID('\777');
const int *w = WIDE("\x1234");
const char *t = STR("\x1ff");
int main(void) { return 0; }
