// each number that is no constant, its uses silent (1.6.196)
int b = 1.5e;
int c = 0b12;
int d = 1ulll;
int g;
int main(void) {
  int a = 0x; int e = 08;
  float f = 1e;
  a = 12y + e;
  switch (a) { case 09: return 1; }
  return a + nosuch;
}
