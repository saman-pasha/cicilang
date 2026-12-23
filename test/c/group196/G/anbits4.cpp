struct W { int i; int : 0; int j; W() : i(1), j(3) {} };
int main() { W w, w2 = w; return w2.i + w2.j; }
