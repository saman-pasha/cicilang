// the pointers of one auto that deduce two pointees, at file scope (1.6.172): refused in clang++'s words
int g; double d;
auto *p = &g, *q = &d;
int main() { return *p; }
