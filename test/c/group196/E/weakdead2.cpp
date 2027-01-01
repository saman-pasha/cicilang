extern "C" int printf(const char *, ...);
extern "C" int h2(void) { return 9; }
#pragma weak h2 = g2
extern "C" int h2(void);
#pragma weak never1
namespace n { int never1; }
int main(void) { printf("%d\n", h2()); return 0; }
