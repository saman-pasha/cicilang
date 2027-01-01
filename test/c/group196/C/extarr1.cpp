extern int a[]; int f() { return sizeof a; } int a[5]; int g() { return sizeof a; }
struct S { static int q[]; int m() { return sizeof q; } }; int h() { return sizeof S::q; } int S::q[] = {1}; int k() { return sizeof S::q; }
