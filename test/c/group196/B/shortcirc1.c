int f(void); int k;
enum { E2 = 1 || f() };
enum { E3 = 0 && k };
enum { E4 = 1 ? 2 : k };
struct S { int c : 1 || k; };
_Static_assert(1 || k, "");
int a5[1 || k];
int a6[1 ? 2 : k];
int g = 1 || f();
int g2 = 1 ? 2 : f();
int g3 = 0 && 1 / 0;
int main(void) { return 0; }
