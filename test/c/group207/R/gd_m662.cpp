namespace n { struct n { int a; }; int k = 2; } using namespace n; namespace q = ::n; int main() { q::n x; x.a = 2; return x.a - ::n::k; }
