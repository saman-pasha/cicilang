int x;
int a = ((1 == 1), 2);
int b = (((1 < 2)), 3);
int c = ((1 == 1) + 0, 2);
int d = (1 && 2, 3);
int e = (1 || 2, 3);
int f = (1 && 1, 3);
int g = 1 && 2;
int h = 0 || 5;
int i[(1 && 2) + 1];
enum { E1 = 1 && 3, E2 = (2 || 0) };
_Static_assert(1 && 2, "");
int j = ((1 == 1), (2 == 2), 3);
int k = (2 && 1, 3);
int l = (2 && 0, 3);
struct s { int w : (1 && 2) + 1; };
void fn(int v) { switch (v) { case (1 && 2): break; } static int st = (1 && 2, 4); int loc = (1 && 2, 4); (void)st; (void)loc; }
int lf1(void) { int loc = (1 && 2, 4); return loc; }
int lf2(void) { int y = 1 && 2; return y; }
int lf3(int v) { switch (v) { case (1 && 2): return 1; case (0 || 3) + 4: return 2; } return 0; }
int lf4(void) { static int st = (1 && 2, 4); return st; }
int lf5(void) { static int s2 = 1 && 2; return s2; }
int lf6(void) { int a[(1 && 2) + 1]; return sizeof a; }
int lf7(int v) { return (v, 1 && 2); }
int f8(int x) { int vb[(x && 2) + 1]; return sizeof vb; }
int f9(void) { static int a[(1, 2)]; static int s = 1 && 2; return a[0] + s; }
