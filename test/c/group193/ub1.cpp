extern "C" int printf(const char *, ...);
namespace b { static union { unsigned q : 4; int w; }; int in() { return q; } int hid(int q) { return q; } }
struct T { int q; int g() { return q; } int h() { int w = 3; return w + this->q; } };
namespace c { static union { unsigned q : 3; long l; }; int in() { return q + 100; } namespace d { int q = 50; int in() { return q; } } int lo() { int q = 6; { int q = 7; (void)q; } for (int q = 0; q < 1; q++) ; return q; } }
static union { unsigned fs : 5; int fw; };
int main() { b::q = 5; c::q = 2; T t; t.q = 77; fs = 9; b::q += 1; printf("%d %d %d %d %d\n", (int)b::q, t.q, t.g(), t.h(), (int)c::q); printf("%d %d %d %d %d %d %d\n", b::in(), c::in(), c::d::in(), b::hid(8), c::lo(), (int)fs, b::w); { using namespace c::d; printf("%d\n", q); } { using namespace b; printf("%d %d\n", (int)q, w); } }
