int x;
int f();
int a = ((1 == 1), 2);
int b = (1 && 2, 3);
int c = 1 && 2;
int d[(1 && 2) + 1];
enum { E1 = 1 && 3 };
static_assert(1 && 2, "");
int g = (1 && 2) + 0;
int h = ((1 == 1) + 0, 2);
int k(int v) { switch (v) { case (1 && 2): return 1; } static int st = (1 && 2, 4); return st; }
struct S { int w : (1 && 2) + 1; };

int k2(int v) { static int st = (1 && 2, 4); static int s2 = (f(), 2 && 1); static int s3 = (v, 3); return st + s2 + s3; }
