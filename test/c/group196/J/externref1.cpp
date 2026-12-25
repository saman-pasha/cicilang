extern "C" int printf(const char *, ...);
int f() { extern int &el; el += 2; return el; }
int g = 5; int &el = g;
int main() { printf("%d ", f()); printf("%d\n", g); return 0; }
