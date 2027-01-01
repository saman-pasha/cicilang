// a file's asm with a fault (1.6.218): no parenthesis, a qualifier, which means nothing there, and no `;' after it
asm int f1;
int y1 = "a";
__asm__ int f2;
int y2 = "a";
asm 3;
int y3 = "a";
asm volatile("");
int y4 = "a";
asm inline("");
int y5 = "a";
asm("x") int f3;
int y6 = "a";
asm("x")
int f4;
int y7 = "a";
asm(
  "x"
  "y")
int f5;
int y8 = "a";
asm(3);
int y9 = "a";
asm(L"x");
int y10 = "a";
int f6 asm "x";
int y11 = "a";
int f7 asm;
int y12 = "a";
void f8(void) asm;
int y13 = "a";
asm("x" 3);
int y14 = "a";
