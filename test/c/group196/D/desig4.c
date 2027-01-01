typedef struct { int count; int width; struct { int left, right; } side; } Box; struct Z { Box b[2]; int *p; };
Box b1 = { .cuont = 1, .width = 2 }; Box b2 = { .side = { .rigth = 3 } };
struct Z z2 = { .b[1].side.rihgt = 4, .p = { .x = 1 } };
struct Z z3 = { { [0] = { 1 }, [1].side = { .top = 1 } } }; const Box cb = { .hight = 1 };
void f(void) {
  Box l = {
    .count = 1,
    .widt = 2,
    .side.lfet = 3,
  };
  static Box sb[] = { { .count = 1 }, [2] = { .cnt = 2 } };
  l = (Box){ .count = undecl1, .wdth = undecl2 };
  int k = undecl3;
}
