struct S { [[deprecated]] S(int);
 [[deprecated("dc")]] S(); };
int use() {
  S s(1);
  S t;
  return 0;
}
