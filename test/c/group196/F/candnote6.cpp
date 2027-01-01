struct Tag { int a; }; struct Mid { int m; Mid(Tag t) : m(t.a) {} }; struct Plain { int p; Plain(Mid m) : p(m.m) {} };
int main() { Tag t; Plain p = t; return 0; }
