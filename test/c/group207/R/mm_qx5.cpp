#include <cstdio>
#include <streambuf>
struct hb : std::basic_streambuf<char> { int uflow() override { return 1; } int_type overflow(int_type c) override { return 5; } int go() { return sputc(65); } }; struct hc : hb { int_type overflow(int_type c) override { return 6; } }; int main() { hb b; hc c; printf("%d %d\n", b.go(), c.go()); }
