struct S { int a; int b }
;
struct T { int a, b; struct { int x } in; union { int u }; };
typedef struct { int z } Z;
int f(int) { return 1; }
int f2(int a, char *) { return a; }
int f3(int[3], int (*)(int)) { return 0; }
int f4(void) { return 0; }
int f5(int);
int main(int, char **) {
  switch (1) { int k; case 1: k = 2; default: }
  { lab: }
  { int q = 1; if (q) goto e; e: }
  goto lab;
  end: }
