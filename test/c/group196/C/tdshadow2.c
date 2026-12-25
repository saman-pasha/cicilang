// ... and its words are the program's names (1.6.214)
typedef int T;
typedef struct { int a; } U;
int f(T t, U u) {
  { typedef struct { int q; } U; U v = { 1 }; int *p = &v; int k = v; u = v; int j = u; }
  { typedef char *T; T s = 1; t = s; }
  { typedef U *U; U w = 1.5; typedef U W; W x = &t; }
  { typedef int T; typedef long T; }
  return 0;
}
