void g() {}
namespace n { struct Fo { int operator()(int x) const { return x; } } fo; }
int main() { return n::fo(g()); }
