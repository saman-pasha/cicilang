int f(void); int k;
struct S { int a; int b; };
void g(void) {
  struct S s[3] = {
    { k, k,
      k },
    { k, k,
      k },
    { k, k }
  };
  (void)s;
}
int a = 3;
int *arr[2][1] = {
  { &a,
    &a },
  { &a,
    &a }
};
