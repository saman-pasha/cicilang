struct S { int a = 3; };
struct T {
  int b;
  int c = 4;
  int d;
} t;
union U { int a[2] = { 1, 2 }, b; };
struct V { int a : 3 = 1; int b; };
int last = sizeof(struct T);
