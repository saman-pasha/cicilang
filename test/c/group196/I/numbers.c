/* A NUMBER OF ANOTHER TYPE THAN AN INSTANCE'S FUNCTION TAKES (1.6.214): converted where one function alone takes it; an element
   that [] gives as a value, assigned and complemented; an optional's place */
#include <stdio.h>
#include <string.pl>
#include <bitset.pl>
#include <optional.pl>
#include <variant.pl>
typedef struct pt { int x, y; } pt;
static optional<pt> mk(int k) { if (!k) return nullopt; return (pt){k, k + 1}; }
int main(void) {
    string s = "a"; long l = 66; s += l; unsigned char uc = 67; s += uc; s += (short)68; printf("%s %zu %zu\n", c_str(s), find(s, uc), (size_t)(find(s, 'z') == (size_t)-1));
    size_t n = 1; long k = 2; insert(s, n, "x"); insert(s, k, "y"); printf("%s\n", c_str(s));
    optional<double> f = 2.5f; optional<size_t> z = 3; optional<long> t = 'a'; printf("%d %d %d %d %d %d %ld\n", f == 2, f > 2, 3 <= f, z == 3, 3 == z, t != 97, *t);
    variant<double, char> v = 1.5f; short h = 3; variant<int, double> w = h; variant<int, string> y = "abc"; printf("%zu %zu %zu\n", index(v), index(w), index(y)); y = 5; printf("%zu\n", index(y));
    bitset<8> b; set(set(b, 1), 2); printf("%zu %zu\n", count(b), count(flip(b))); reset(flip(b), 1); printf("%d%d%d\n", b[0], b[1], b[2]);
    if (~b[2]) printf("wrong\n"); else printf("bit 2 set\n"); if (~b[1]) printf("bit 1 clear\n");
    int x = (b[3] = 5), i = 4, q = (b[i] = b[2]); printf("%d %d %d %d\n", x, b[3], q, b[4]);
    string a = "xx1011"; bitset<8> c, d = a = "1110"; set_text(c, "abba", 3, 'a', 'b'); printf("%zu %d %zu\n", count(c), c[1], count(d)); string e = "xx1011"; set_text(c, e, 2); printf("%zu", count(c)); set_text(c, e, 2, 2); printf(" %zu\n", count(c));
    optional<int> o = 5; *o += 1; printf("%d %d\n", *o, *o == value(o)); optional<pt> p = (pt){1, 2}; p->x = 7; printf("%d %d %d\n", p->x, (*p).y, mk(4)->y);
    if (mk(0)) printf("some\n"); else printf("none\n"); if (mk(1) && !mk(0)) printf("and\n");
    return 0;
}
