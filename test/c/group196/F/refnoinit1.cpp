int g; int &ok = g; extern int &ext; namespace n { int &rn; }
int &rr;
const int &rc;
int &&rv;
static int &rs;
struct S { static int &sm; int &m; }; int &S::sm = g;
void f() { int &l; static int &sl; extern int &el; thread_local int &tl; }
int a = 1, &rm, b = 2;
