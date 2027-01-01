// 1.6.214: a namespace that holds a class and a typedef of its own name
namespace n { struct n { int k; }; n s = { 4 }; }
namespace e { typedef struct { int m; } e; e o = { 14 }; }
int main() { n::n x = { 5 }; e::e y{14}; return x.k + n::s.k - 9 + e::o.m - y.m; }
