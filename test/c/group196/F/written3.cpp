int main() { auto lam = [] { }; decltype(lam) l2 = lam; int x = l2; return x; }
