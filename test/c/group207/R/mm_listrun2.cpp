extern "C" int printf(const char *, ...); struct C5 { operator const char *() const { return "q"; } operator bool() const { return true; } }; struct C2 { operator short() const { return 1; } };
int f0(long long) { return 1; } int f0(int &&) { return 2; } int f1(long) { return 1; } int f1(int &&) { return 2; } int f2(double &&) { return 1; } int f2(int &&) { return 2; }
int main() { C5 c5; C2 c2; short s = 1; printf("%d%d%d%d%d%d\n", f0(c5), f0(c2), f0(s), f1('c'), f2(2.5f), f2(s)); }
