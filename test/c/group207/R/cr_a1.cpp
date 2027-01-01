int g[3]; struct M { int a, b[2]; }; int main() { int a[3]; M m;
constexpr int *p1 = a;
constexpr int *p2 = &a[1];
constexpr int *p3 = a + 1;
constexpr int *p4 = &m.a;
constexpr int *p5 = m.b;
constexpr int &r1 = a[1];
constexpr int &r2 = m.a;
constexpr const char *s = "x";
constexpr int *p6 = g + 1;
constexpr M *q = &m;
constexpr void *v = &m;
constexpr bool b = &m != nullptr;
constexpr unsigned long z = sizeof(m);
int &k = m.a;
constexpr int &r3 = k;
constexpr int *p7 = &k;
static constexpr int *p8 = &m.a;
const int *const p9 = &m.a;
constexpr int M::*pm = &M::a;
constexpr int (*fa)[3] = &a;
constexpr int n = 3; constexpr const int *pn = &n;
constexpr const int &rn = n;
constexpr const int *pc[2] = {&m.a, nullptr};
{ static int st[2]; constexpr int *ps = st; extern int ex; constexpr int *pe = &ex; }
return 0; }
