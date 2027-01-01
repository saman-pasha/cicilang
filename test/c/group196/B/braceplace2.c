int a =
  { 1 };
int b[2] = {
  { 1 },
  { 2 }
};
struct S { int x; int y; } s = {
  1,
  { 2 }
};
int f(void) {
  int c =
    { 3 };
  int d =
    {
      { 4 }
    };
  return c + d;
}
