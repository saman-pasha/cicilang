extern "C" int printf(const char *, ...);
#pragma pack(push, 1)
struct S { char c; int i; } s;
#pragma pack(pop)
int main() { printf("%d\n", (int)sizeof s); }
