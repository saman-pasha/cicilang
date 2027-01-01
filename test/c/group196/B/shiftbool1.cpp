int a1 = (1 << 4) ? 1 : 2;
int a2 = !(1 << 4);
int a3 = 0 || 1 << 4;
constexpr int b1 = (1 << 4) ? 1 : 2;
int k, a4 = k && 1 << 4;
void f() { int c1 = (1 << 4) ? 1 : 2; int c2 = !(1 << 4); if (1 << 4) k = 1; while (1 << 4) k = 2; static int c3 = !(1 << 4); }
enum { E1 = !(1 << 4), E2 = (1 << 4) ? 1 : 2, E3 = 0 && 1 << 4 };
int m[!(1 << 4) + 1];
int main() { return 0; }
