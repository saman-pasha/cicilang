struct R { int &r; };
int h(R x) { return x.r; }
int main() { return h({}); }
