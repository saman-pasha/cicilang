// what the file declares further on, named in a function before it: each use an error, none of its type's words (1.6.214)
int printf(const char *, ...);
int f1(void) { return counter; }
int f2(void) { counter++; counter = 3; if (counter) return counter + 1; printf("%d %s\n", counter, name); return name[0]; }
int f3(int k) { while (k < limit) k++; return limit == k ? table[k] : sizeof(table); }
int f4(void) { cb = later; if (later) return 1; return later != 0; }
int counter; const char *name = "a"; int limit = 3, table[4]; int (*cb)(void); int later(void) { return 1; }
int f6(void) { return counter + limit + table[0] + cb() + later(); }
int g1(int k) { switch (k) { case LATE: return 1; } char s[LATE]; printf("%s", LATE); return LATE + sizeof s; }
int g2(void) { int counter2 = 1; { extern int counter2; counter2 = 3; } return counter2; }
int g3(void) { int nearby = 2; nearby++; return nearby; }
int g4(void) { return nearby + g3(); }
enum { LATE = 3 };
int counter2; int nearby;
int g5(void) { int *p = &thatobj; *p = thatobj.x; return manywords[1] + manywords; }
struct { int x; } thatobj; char *manywords[2];
int g6(void) { int k = solo; { char *solo = "a"; k = solo; if (solo) return *solo; } return k; }
double g7(int k) { return k * solo +
  (2.0 << k) +
  solo; }
double solo;
