struct Tag { int a; }; struct Mid { Mid(Tag); }; struct Plain { Plain(Mid); };
void take(Plain p);
int main() { Tag t; take(t); return 0; }
