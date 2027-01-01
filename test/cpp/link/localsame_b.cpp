// the second unit of localsame_a.cpp (1.6.148)
static int pick() { struct Loc { int get() { return 2; } }; auto f = [] { return 20; }; return Loc().get() + f(); }
int pick_b() { return pick(); }
