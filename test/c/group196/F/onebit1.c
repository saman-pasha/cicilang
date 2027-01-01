#include <stdbool.h>
struct S { int one : 1; int two : 1; int three : 1; int four; };
int main(void) {
  struct S a = { .two = 1, true };
  struct S b = { .two = true, 1 };
  struct S c = {
    .three = 1,
    2 };
  struct S d = {
    1,
    true,
    1
  };
  struct S e = { .two =
     1 };
  struct S f[2] = { { .two = true, 1 }, [1] = { 1 } };
  return a.three + b.three + c.four + d.one + e.two + f[0].one; }
