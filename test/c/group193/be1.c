// FLAGS: -w -std=c23
int printf(const char *, ...);
enum E { Z = 1 }; int main(void) { int s = 0; { enum E { A = 1LL << 40 }; s += sizeof(enum E); } printf("%d\n", s); }
