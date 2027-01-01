namespace n1 { struct Q { }; int f(Q *) { return 2; } int g() { return f(1.5); } } int main() { n1::f(2.5); n1::Q q; n1::f(q); }
