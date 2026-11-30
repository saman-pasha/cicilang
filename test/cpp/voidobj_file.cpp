void g() {}
struct Fo { int operator()(int x) const { return x; } } fo;
int main() { return fo(g()); }
