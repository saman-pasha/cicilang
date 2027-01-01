struct Tag { int a; }; struct Mid { int m; Mid(Tag t) : m(t.a) {} }; struct Plain { int p; Plain(Mid m) : p(m.m) {} };
Plain f(Tag t) { return t; } struct H { Plain p; H(Tag t) : p(t) {} }; 
int main() { return 0; }
