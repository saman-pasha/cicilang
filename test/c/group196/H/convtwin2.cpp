// a switch over a class value: its conversion to an integer or an enumeration
#include <cstdio>
enum K { red, green }; enum class M { on = 4, off };
struct A { operator int() const { return 6; } }; struct B { K k; operator K() const { return k; } }; struct D { operator M() { return M::off; } }; struct E : A {}; struct F { operator char() const { return 'x'; } explicit operator long() const { return 3; } };
template <class T> static int in(T t) { switch (t) { case 6: return 60; default: return 1; } }
int main() {
    A c; switch (c) { case 6: std::puts("six"); break; default: std::puts("other"); }
    B b{green}; switch (b) { case red: std::puts("red"); break; case green: std::puts("green"); }
    D d; switch (d) { case M::on: std::puts("on"); break; case M::off: std::puts("off"); }
    switch (E{}) { case 6: std::puts("e"); } switch (F f; f) { case 'x': std::puts("x"); }
    std::printf("%d %d\n", in(c), in(5)); return 0;
}
