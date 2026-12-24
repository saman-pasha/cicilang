struct P { int v; int once() { return ^int { return v; }(); } };
