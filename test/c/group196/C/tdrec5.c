// 1.6.214: a second definition of an unnamed record's typedef is another type, a name declared again over itself, the second key of a line
typedef struct { int a; } T;
typedef struct { int a; } T;
typedef union { int a; } U;
typedef union { int b; } U;
typedef struct { int a; } A;
typedef A B;
typedef struct { int a; } B;
typedef struct { int a; } Q; typedef struct { int a; } *R;
struct { int c; } x1;
struct { int c; } x2;
int f(R r) {
  int *p = r;
  int *q = &x1;
  return 0;
}
