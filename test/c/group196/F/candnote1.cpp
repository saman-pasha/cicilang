struct Tag { int a; }; struct Plain { int x; };
Plain f() { Tag t; return t; }
int main() { return 0; }
