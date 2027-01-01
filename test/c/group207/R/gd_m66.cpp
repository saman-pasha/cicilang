namespace n { struct n { int a; }; } using namespace n; int main() { ::n::n x; x.a = 0; return x.a; }
