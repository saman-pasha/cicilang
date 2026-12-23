struct Tag { int a; }; struct Plain { int p; Plain(int); }; struct S { void m(Plain); }; int main() { Tag x; S().m(x); return 0; }
