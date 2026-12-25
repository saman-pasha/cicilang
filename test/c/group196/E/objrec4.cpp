extern "C" int printf(const char *, ...);
struct Dm { int a = 3, b = 4; }; 
int f1() { typedef struct Lt { Dm d; } LT; LT z; return z.d.a; }
int f2() { typedef struct Lt { Dm d; } LT; Lt z; return z.d.a; }
int f3() { typedef struct Lt { Dm d; } LT; struct Lt z; return z.d.a; }
int f4() { struct Lt { Dm d; }; typedef Lt LT; LT z; return z.d.a; }
int f5() { struct Lt { Dm d; }; typedef struct Lt LT; LT z; return z.d.a; }
int f6() { typedef struct Lt { Dm d; int f() { return d.a; } } LT; LT z; return z.f(); }
int f7() { typedef struct Lt { Dm d; int f() { return d.a; } } LT; struct Lt z; return z.f(); }
int main() { printf("%d %d %d %d %d %d %d\n", f1(), f2(), f3(), f4(), f5(), f6(), f7()); return 0; }
