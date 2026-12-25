// ... and their faults and words: a value of one for the other's, a pointer's typedef beside the record's (1.6.214)
typedef struct { float x, y; } Vec;
typedef struct { float x, y; } Point;
typedef struct { int a; } Node, *NodePtr;
typedef struct { int a; } Other, *OtherPtr;
typedef enum { e0 } En, *EnPtr, En2;
typedef struct { int a; } *OnlyPtr;
typedef struct Tg { int a; } Tn, *TnPtr;
typedef union { int a; } U, V;
Vec v; Point p; void take(Vec v); void ptr(Vec *v);
extern Vec e1; extern Point e1;
Vec g(void); Point g(void);
int t1(void) {
  v = p;
  take(p);
  ptr(&p);
  Vec *q = &p; Point r = v;
  int c = &v == &p;
  q = c ? &v : &p;
  return c;
}
Vec h(void) { return p; }
int f(NodePtr p, OtherPtr o, EnPtr e, OnlyPtr q, TnPtr t, V u) {
  int x = p;
  x = e; x = q; x = t; x = u;
  p = o;
  q = p;
  t = p;
  char *c = p;
  *p = *o;
  *t = *p;
  En2 *pe = c;
  return p + 1.5;
}
