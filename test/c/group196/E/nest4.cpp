int f(int x) { switch (x) { int b; case 0: { int c; c = 4; { case 1: x += 3; } } { int b = 2; x += b; } while (x > 9) { case 4: x--; } } return x; }
struct Z { int v; };
int h(int x) { int a = 1; switch (x) { case 2: { Z z; { case 3: z.v = 5; a = z.v; } } } return a; }
int printf_(int); extern "C" int printf(const char *, ...);
int main() { printf("%d %d %d %d %d\n", f(0), f(1), f(4), f(5), h(2)); printf("%d\n", h(3)); }
