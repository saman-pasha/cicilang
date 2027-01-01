struct S;
int g();
extern struct S h(void);
int f(struct S *p, struct S *q, int i, struct S **pp) {
  (void)((struct S){0});
  return 0;
}
