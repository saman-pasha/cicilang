int a1[1 ? 2 : 1 / 0];
int a2[1 ? 2 : (3, 4)];
int a3[0 && (3, 4) ? 1 : 2];
int a4[1 || (3, 4)];
int a5[1 || 1 / 0];
int a6[1 && (3, 4)];
int a7[0 ? 2 : (3, 4)];
int k = 3;
enum { E1 = 1 ? 2 : (3, 4), E2 = 1 || 1 / 0, E3 = 0 && (3, 4) };
int a8[(1 ? 2 : 0 ? (3, 4) : 5) + 1];
struct S { int b : 1 ? 2 : (3, 4); int c : 1 || 1 / 0; };
void f(int i) { int m[1 ? 2 : (3, 4)]; int m2[1 || (3, 4)]; int m3[1 ? 2 : 1 / 0]; static int m4[1 ? 2 : (3, 4)]; switch (i) { case 1 ? 2 : 1 / 0: break; case 0 ? 1 : (3, 4): break; } }
enum { AA = 1 ? 2 : (3, 4), BB = 1 || (3, 4) };
int mm[1 ? 2 : (3, 4)];
struct S2 { int b : 1 ? 2 : (3, 4); };
_Static_assert(1 || (3, 4), "");
_Alignas(1 ? 8 : (3, 4)) int al;
void f2(int i) { int mm[1 ? 2 : (3, 4)]; switch (i) { case 1 ? 2 : (3, 4): break; } _Static_assert(1 || (3, 4), ""); }
int kk; int aa[0 ? kk : 2]; int ab[(3, 4) ? 2 : 1]; int ac[(3, 4) && 1]; int ad[0 ? (3, 4) : 2];
int main(void) { return 0; }
