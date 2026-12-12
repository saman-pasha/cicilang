// A BIT-FIELD OF AN ANONYMOUS UNION IN A LAMBDA'S BODY (1.6.134): a static union's object needs no capture, at namespace scope
// and in a block; a parameter and a local of the bit-field's name are the lambda's own; a nested lambda reaches it too
#include <cstdio>
static union { unsigned fa : 3; unsigned fw; };
int main() {
    static union { unsigned lo : 4; unsigned hi; };
    hi = 0; lo = 9; fw = 0; fa = 6;
    auto f = [](unsigned lo) { return lo + fa; };
    auto g = [=] { unsigned hi2 = hi; return hi2 + lo; };
    auto h = [&] { return [&] { lo = 2; return lo + hi; }(); };
    std::printf("%u %u %u\n", (unsigned)f(40), (unsigned)g(), (unsigned)h());
    auto k = [] { return lo + 1; };
    auto m = [&] { lo = 3; return hi; };
    auto n = [] { unsigned lo = 7; return lo + fa; };
    std::printf("%u %u %u\n", (unsigned)k(), (unsigned)m(), (unsigned)n());
    union { unsigned a : 3; unsigned b : 5; unsigned w; };
    w = 0; a = 5; b = 17;
    auto x = a; auto y = b + a;
    std::printf("%u %u %u\n", (unsigned)x, (unsigned)y, w);
    return 0;
}
