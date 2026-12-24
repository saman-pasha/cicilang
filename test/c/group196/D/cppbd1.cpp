int a[2.5];
int b['a'];
int c[(int) 2.5];
struct S { int d[1.5]; };
enum class E { x = 2 };
int e[E::x];
int f[nullptr];
int g[true];
const double h = 3.0;
int i[h];
void k() { int l[2.5]; }
int main() { }
