struct S;
union S { int a; };
struct T { int a; };
union T { int b; };
enum T { X1 };
struct U;
struct U;
struct U { int a; };
union U { int c; };
struct U u;
union U u2;
enum E { A };
struct E { int k; };
struct F {
  union E *p;
  enum F *q;
};
int f(struct E *e, struct T *s) {
  struct F ff;
  union F *p = &ff;
  return p == 0;
}
