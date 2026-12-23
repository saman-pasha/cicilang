// an enumerator's note, C++'s arrays of no bound, its enumerations that nothing declares, C99's words in a parameter's bracket, a class's own field (1.6.196)
enum E2 { A }; int A;
enum E4 { A2 }; void A2();
int a5[];
static int a7[], a8[2];
extern int a9[]; extern "C" int a10[]; extern "C" { extern int a11[]; }
int f4(int a[static 3]);
int f5(int a[const]);
int a12[static 3];
enum E5; enum E6 : int; enum E6 e6; enum class E7; enum E8 { X8 }; enum E8 e8;
struct S1 { int a[]; int b; };
struct S2 { static int a[]; int b; };
struct S4 { struct S4 x; };
int last() { return zz; }
