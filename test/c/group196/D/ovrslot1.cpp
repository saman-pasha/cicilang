extern "C" int printf(const char *, ...);
// an overrider takes its slot and no other: the functions after it stand where the ABI puts them
struct A { virtual int f(int) { return 1; } virtual int f(long) { return 2; } virtual int g() { return 3; } };
struct B : A { int f(long) override { return 12; } int f(int) override { return 11; } virtual int h() { return 14; } virtual int f(char) { return 15; } };
struct C : B { int g() override { return 23; } int f(int) override { return 21; } virtual int k() { return 26; } };
typedef int (*fn0)(void *);
int main() { B b; C c; fn0 *tb = *(fn0 **)&b, *tc = *(fn0 **)&c; printf("%d %d %d\n", tb[2](&b), tb[3](&b), ((int (*)(void *, char))tb[4])(&b, 'a')); printf("%d %d %d\n", tc[2](&c), tc[3](&c), tc[5](&c)); return 0; }
