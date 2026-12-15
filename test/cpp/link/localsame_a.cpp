// two units by cicilang++, each with a static function of one name whose local class and lambda differ (1.6.148): their
// members take one Itanium symbol in both units, and each unit keeps its own, `internal', as clang++'s are
#include <cstdio>
static int pick() { struct Loc { int get() { return 1; } }; auto f = [] { return 10; }; return Loc().get() + f(); }
int pick_b();
int main() { std::printf("%d %d\n", pick(), pick_b()); return 0; }
