// the pointers of one auto that deduce two pointees, in a namespace (1.6.172): refused in clang++'s words
int g; double d;
namespace n { auto *p = &g, *q = &d; }
int main() { return *n::p; }
