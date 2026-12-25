// A DELETE OF A POINTER TO AN ARRAY OF OBJECTS (1.6.219)
extern "C" int printf(const char *, ...);
static int live = 0;
struct S { int v; S() : v(3) { live++; } ~S() { live--; } };
int main() {
  S (*pp)[2] = new S[3][2];
  printf("%d\n", live);
  delete pp;
  printf("%d\n", live);
  return 0;
}
