struct Pt { struct { int x, y; }; const char *name; }; int use(Pt p) { return p.x + p.y; } int main() { return use({{2, "a"}, "u"}); }
