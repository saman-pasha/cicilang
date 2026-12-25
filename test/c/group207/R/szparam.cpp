extern int g[];
int h(int w[], int k) { auto l = [&](double d[]) { return sizeof(d); }; return (int)l(0) + sizeof(w) * k; }
int main() { return h(0, 2) == 24 ? 0 : 1; }
int k() { return sizeof(g); }
