struct Tag { int a; }; struct Mid { Mid(Tag); }; struct Plain { Plain(Mid); };
int main() { Tag t; Plain p = t; return 0; }
