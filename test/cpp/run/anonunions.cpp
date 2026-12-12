// C++'S ANONYMOUS UNION AT NAMESPACE AND AT BLOCK SCOPE (1.6.131; [class.union.anon]/1 and /2; found at 1.6.129): the
// union declares an unnamed object, and its members' names are names of the scope -- at namespace scope a static
// object, in a namespace, in a block, in a loop's body, and a block's static one. Each use of a name is its member's
// place: read, written, its address taken, its size asked. The reader declared the union's type and no name, `use of
// undeclared identifier 'i''
#include <cstdio>
#include <cstring>
struct P { short x, y; };
static union { int gi; float gf; };
static union { P pt; int whole; const char *text; };
namespace ns { static union { long nl; char nc[8]; }; }
static int count() {
    static union { int calls; char raw[4]; };
    return ++calls;
}
int main() {
    union { int i; unsigned char b[4]; };
    i = 0x01020304;
    gi = 5;
    ns::nl = 0x41;
    union { double d; unsigned long long bits64; };
    d = 1.0;
    std::printf("%d %d %d %c %llx\n", b[0], gi, (int)sizeof(gf), ns::nc[0], bits64);
    pt.x = 1;
    pt.y = 2;
    std::printf("%d %d\n", whole, (int)sizeof(whole));
    text = "abc";
    std::printf("%s %zu\n", text, std::strlen(text));
    for (int k = 0; k < 3; k++) {
        union { int n; unsigned u; };
        n = -k;
        std::printf("%u ", u);
    }
    std::printf("\n");
    union { float f; unsigned bits; };
    f = 1.0f;
    unsigned *pb = &bits;
    *pb += 1;
    std::printf("%x %x %d %d\n", bits >> 20, bits, count() + count(), count());
    return 0;
}
