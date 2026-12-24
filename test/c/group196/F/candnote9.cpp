struct Tag { int a; }; struct Plain { int x; Plain(int); Plain(const char *, int); };
int main() { Tag t; Plain p = t; return 0; }
