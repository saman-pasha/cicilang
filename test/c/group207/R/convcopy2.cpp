// A copy-initialization asks the value's conversion function to the class, a direct one the constructors.
struct Plain { int x; Plain(int a) : x(a) {} };
struct Both { int v; operator int() const { return v; } operator Plain() const { return Plain(v + 100); } };
Plain g = Both{8};
Plain h(Both{8});
struct M { Plain p = Both{7}; Plain q{Both{7}}; };
int main() { M m; return g.x + h.x + m.p.x == 108 + h.x + 107 && h.x == Plain(Both{8}).x && m.q.x == Plain{Both{7}}.x ? 0 : 1; }
