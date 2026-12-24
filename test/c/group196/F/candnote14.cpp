struct Tag { int a; }; struct Plain { int p; Plain(int); }; struct S { void m(Plain); }; int main() { Tag x; S s; s.m(x); return 0; }
