struct Tag { int a; }; struct Plain { int x; Plain(int); Plain(const char *, int); };
int main() { Tag t; Plain p(t); Plain q(1, 2, 3); Plain r; return 0; }
