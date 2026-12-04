/* The values of loops whose body is empty and of operators whose precedence clang warns of (1.6.108): a for's and a while's `;'
   on the `)''s line, before a statement right of the loop, a block, and one at the loop's column, a loop in an if's branch; a
   bitwise operator with one comparison operand and a shift with an additive one, as clang builds them with its warnings */
#include <stdio.h>
int main(int argc, char **argv) {
  int i, r = 0, a = argc, b = 1, c = 0;
  for (i = 0; i < argc; i++);
    r++;
  for (i = 0; i < argc; i++);
  r++;
  while (r < 0);
  { r++; }
  if (r) for (i = 0; i < 2; i++); r++;
  r += a & b == c;
  r += a == 1 & b;
  r += a << 1 + b;
  r += a + b >> 1;
  r += (a & b) == c;
  printf("%d %d %d", i, r, a | b != 0);
  putchar(10);
  return r;
}
