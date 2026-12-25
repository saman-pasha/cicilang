struct Tag { int v; operator int() const { return v; } };
struct Plain { int x; Plain(int *a) : x(*a) {} };
struct E1 { int q; };
Plain p = Tag{};
int main() { return p.x; }
