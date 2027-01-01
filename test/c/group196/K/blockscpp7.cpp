struct P { int v; int k(); };
int v2 = 1;
int P::k() { return ^int { return v2 + 1; }(); }
