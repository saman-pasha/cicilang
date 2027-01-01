struct S;
typedef struct S T;
int f(T *p) {
  T *q = p + 1;
  return q != p;
}
