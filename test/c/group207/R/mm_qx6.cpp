#include <cstdio>
#include <vector>
struct hb : std::vector<int> { virtual int w(value_type c) { return 1; } }; struct hc : hb { int w(value_type c) { return 2; } }; struct hd : hc { int w(int c) override { return 3; } }; int main() { hd d; hc c; hb *p = &c, *q = &d; printf("%d %d\n", p->w(3), q->w(1)); }
