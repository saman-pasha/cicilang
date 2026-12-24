struct P { int v; int twice(); int once() { return ^{ return v; }(); } };
int P::twice() { return ^{ return v * 2; }(); }
