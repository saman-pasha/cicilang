struct Tag { int a; }; struct Plain { int x; Plain(int); Plain(const char *, int); };
Plain h() { Tag t; return t; }
int main() { Tag t; Plain p = t; return 0; }
