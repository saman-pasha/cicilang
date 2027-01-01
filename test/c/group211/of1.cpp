extern "C" int printf(const char *, ...);
struct S { char c; int i; } __attribute__((packed));
int main() { printf("%d\n", (int)sizeof(S)); }
