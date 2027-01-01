int main() { auto c = [] { return 1; }, d = [] { return 2; }; return c() + d(); }
