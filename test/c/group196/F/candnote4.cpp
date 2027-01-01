struct Tag { int a; }; struct Plain { int b; };
void take(int n, Plain p);
void take2(int);
int main() { Tag t; take(1, t); return 0; }
