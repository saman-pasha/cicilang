struct Tag { int a; }; struct Mid { int m; Mid(Tag t) : m(t.a) {} }; struct Plain { int p; Plain(Mid m) : p(m.m) {} };
void t(Plain q); void u(const Plain &q); struct S { void m(Plain); };
int main() { Tag x; t(x); u(x); S().m(x); return 0; }
