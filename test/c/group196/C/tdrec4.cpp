// 1.6.214: C++'s words of a typedef's second name and of its pointers
typedef struct { int a; } Node, *NodePtr;
typedef struct { int a; } Other, *OtherPtr;
typedef enum { e0 } En, *EnPtr;
typedef struct { int a; } *OnlyPtr;
typedef struct { int a; } A, B;
typedef union { int a; } U, V;
typedef const struct { int a; } K, L;
int a1 = B{1};
int a2 = V{1};
int a7 = K{1};
int a8 = L{1};
B b6 = 1;
int f(NodePtr p, OtherPtr o, EnPtr e, OnlyPtr q) {
  int x = p;
  x = e;
  x = q;
  p = o;
  q = p;
  char *c = p;
  return p + 1.5;
}
