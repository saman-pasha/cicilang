extern int g[];
int h(int w[], int k) { return sizeof(w) * k + (int)sizeof w; }
int main() { return h(0, 2) == 24 ? 0 : 1; }
int k() { return sizeof(g); }
